from pathlib import Path
import json,zipfile,hashlib,struct
from lupa.luajit21 import LuaRuntime
key='lua/ge/extensions/e2r/generator.lua'
def digest(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def patched(source):
    s=source
    def change(a,b,n=1):
        nonlocal s
        assert s.count(a)==n,(a,s.count(a))
        s=s.replace(a,b)
    a='function BLD.shopSign(scene, a, b, length, s, w, z0, z1, uv)'
    change(a,Path('bengal.lua').read_text()+'\n'+a)
    a='  BLD.hsNow = BLD.houseScope(options, look)'
    change(a,a+'\n  BLD.bengal(options,lists,rect)')
    change('function ROADS.curbSlab(polygon, material, pieces, quad, faces, height, onAsphalt)','function ROADS.curbSlab(polygon, material, pieces, quad, faces, height, onAsphalt, stripe)')
    change('}, nil, lists.onAsphalt)','}, nil, lists.onAsphalt, options.mzStripe)',3)
    a='local u1 = u0 + (strip.dist[k + 1] - strip.dist[k]) / DECAL.curbRepeat'
    change(a,a+"""
                if options.mzStripe then
                  u0=strip.dist[k]/2.4%1
                  u1=u0+(strip.dist[k+1]-strip.dist[k])/2.4
                end""")
    change("ROADS.curbSlab(roads.polygon, 'curb', subtract(band", "ROADS.curbSlab(roads.polygon, options.mzStripe and 'hw_mzb_kerb' or 'curb', subtract(band")
    change("ROADS.orient(polygon, 'curb', {{p[1]", """if stripe and material~='hw_mzb_kerb' then
              u0=((p[1]+p[2])/2.4)%1
              u1,v0,v1=u0+len/2.4,.02,.98
            end
            ROADS.orient(polygon, stripe and 'hw_mzb_kerb' or 'curb', {{p[1]""")
    a='BLD.shopSign(scene, wall.a, wall.b, wall.length, wall.length / 2, h * aspect, z1 - h, z1, uv)'
    change(a,'if not BLD.mzBoard(scene,wall.a,wall.b,wall.length,wall.length/2,wall.length,low,z1,own,info) then '+a+' end')
    a='BLD.shopSign(scene, a, b, length, s, h * aspect, m - h / 2, m + h / 2, uv)'
    change(a,'if not BLD.mzBoard(scene,a,b,length,s,span,z0,z1,poi.cell,poi) then '+a+' end')
    a='if not BLD.plane and BLD.flatKind(dress, options.far or open) then BLD.houseParapet(scene, rings, top, kind, dress, base) end'
    change(a,a[:-4]+'; BLD.mzTank(scene,rings,top-dress.rim,h) end')
    a='        if own or #points > 0 then BLD.shopSigns'
    change(a,"        if options.mzWB and not lifted and not BLD.isMonument(tags) then BLD.mzPlaque(scene,rings,box,base,height,segmentBins) end\n"+a)
    a='          local wallKind = kind'
    change(a,a+"""
          -- Shallow projecting roof trim on a subset of low apartment blocks.
          if options.mzStripe and not distant and not hide and not lifted and not open
              and raw==rings[1] and height>=8 and height<22 and length>2.5 and h%4==0
              and (use=='yes' or use=='apartments' or use=='residential')
              and not tags.e2r_part and not tags['roof:shape'] and not BLD.isMonument(tags) then
            BLD.cornice(scene,a,b,length,top)
          end""")
    return s
def style(walls,shapes,two,roofs='clay 5 tin 2 h_corr_silver 3',pitch=(18,28),windows='sa_grille 4 sa_shut 3 sa_jali 1'):
    return dict(walls=walls,shapes=shapes,roofs=roofs,win=windows,door='sa_door_steel 3 sa_door_carved 2',gable='wall',flat='h_flat_grey',plinth='none 1',pitch=pitch,rim=[.48,.78],two=two,chimney=0,attic=False,porch=False,cornice=False,eave=.42)
styles={
 'mzb_para':style('h_stain_cream 4 h_stain_pink 3 h_stain_green 3 h_stain_yellow 3 h_stain_blue 2 h_stain_lilac 1','flat 20 gabled 1',.8,windows='sa_grille 5 sa_shut 3 sa_arch 2'),
 'mzb_terrace':style('h_blockp_peach 3 h_stain_white 4 h_stain_blue 2 h_blockp_lime 1 h_cement 2','flat 12 gabled 1',.65,windows='sa_slide 5 sa_grille 4 sa_colour 1'),
 'mzb_brick':style('h_brick_common 4 h_frame_brick 3 brick_red 2 h_cement 1','flat 6 gabled 4',.35),
 'mzb_courtyard':style('h_whitewash 4 h_stain_yellow 2 h_brick_common 4 h_earth_tan 1','hipped 5 gabled 4 flat 1',.16,'clay 5 pantile 2 h_corr_silver 3'),
 'mzb_delta':style('h_bamboo 2 h_whitewash 3 h_earth_umber 1 h_brick_common 4','hipped 5 gabled 5',.06,'h_corr_silver 5 tin 3 h_reed 1 clay 1',(24,33),'sa_shut 5 sa_grille 2'),
 'mzb_laterite':style('h_laterite 3 h_earth_red 2 h_stain_cream 2 h_whitewash 3','gabled 3 hipped 6 flat 1',.12,'clay 7 tin 3')}
doc=dict(schema='earthng-styles-v1',title='Mile Zero Bengal',styles=styles,materials='mzb.materials.json')
materials={}
def dds(name,w,h):
    data=Path(name+'.bgra').read_bytes()
    levels=max(w,h).bit_length()
    assert len(data)==sum(max(1,w>>k)*max(1,h>>k)*4 for k in range(levels))
    return b'DDS '+struct.pack('<31I',124,0x2100f,h,w,w*4,0,levels,*([0]*11),32,65,0,32,0xff0000,0xff00,255,0xff000000,0x401008,0,0,0,0)+data
def art():
    with zipfile.ZipFile('mz_bengal.zip','w',zipfile.ZIP_DEFLATED) as z:
        for name,w,h in [('kerb',512,64),('signs',1024,2048),('tank',0,0)]:
            mat='e2rf_hw_mzb_'+name
            stage={'roughnessFactor':.84,'metallicFactor':0}
            if w:
                path='art/mzb/'+name+'.color.dds'
                stage['baseColorMap']='/'+path
                z.writestr(path,dds(name,w,h))
            else:stage['baseColorFactor']=[.025,.034,.041,1]
            materials[mat]={'class':'Material','name':mat,'mapTo':mat,'version':1.5,'Stages':[stage],'groundType':'ASPHALT' if name=='kerb' else 'PLASTIC'}
        z.writestr('earthng/styles/mzb.json',json.dumps(doc))
        z.writestr('earthng/styles/mzb.materials.json',json.dumps(materials))
    print('Art',digest(Path('mz_bengal.zip')))
