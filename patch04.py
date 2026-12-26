from pathlib import Path
import hashlib,zipfile,json
from lupa.luajit21 import LuaRuntime
from patch03 import digest,key
import struct,zlib
def rgb_png(name,w,h):
    def chunk(tag,data):
        return struct.pack('>I',len(data))+tag+data+struct.pack('>I',zlib.crc32(tag+data))
    data=Path(name+'.bgra').read_bytes()[:4*w*h]
    rgb=bytearray(w*h*3)
    for i in range(3):
        rgb[i::3]=data[2-i::4]
    rows=b''.join(b'\0'+rgb[i:i+w*3] for i in range(0,len(rgb),w*3))
    return (b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,2,0,0,0))
            +chunk(b'IDAT',zlib.compress(rows))+chunk(b'IEND',b''))
def patched(source):
    s=source
    def change(a,b):
        nonlocal s
        assert s.count(a)==1,(a,s.count(a))
        s=s.replace(a,b)
    a='local function build(cells, i, j, options)'
    change(a,Path('streets04.lua').read_text()+'\n'+a)
    a='  BLD.bengal(options,lists,rect)'
    change(a,a+"""
  BLD.mz4.start(options,rect)
  if BLD.hsNow then BLD.hsNow.wb4=options.wb4 end""")
    a='          local wallKind = kind'
    change(a,a+"""
          if options.wb4 and not hide and not lifted and not open and raw==rings[1] and not shopWalls
              and not BLD.kitShop and not BLD.smallPlan then
            BLD.mz4.facade(options,scene,a,b,length,base,height,tags,h,building,segmentBins,asphaltBins)
          end""")
    a='    -- The same world lattice, eligibility and ordering are used for near/far.'
    change(a,"""    if options.wb4 then
      BLD.mz4.street(options,scene,sceneDecor,strips,lists,blocked,ground,asphaltBins,pause,BIN)
    end
"""+a)
    change('    if length >= aspect * h + 1 then\n      local s, m, half = length / 2, (low + top) / 2, aspect * h / 2',"""    if not branded and BLD.mz4.petrol(scene,a,b,length,low,top) then
      -- The label uses the mapped canopy. Keep the original pumps and columns.
    elseif length >= aspect * h + 1 then
      local s, m, half = length / 2, (low + top) / 2, aspect * h / 2""")
    return s
packdoc={'schema':'earthng-styles-v1','title':'Mile Zero | West Bengal streets','styles':{'mzstreet_v04':{'walls':'h_stain_cream 1','roofs':'clay 1','shapes':'flat 1'}},'materials':'mzstreet.materials.json'}
def art():
    materials={}
    with zipfile.ZipFile('mz_environment04.zip','w',zipfile.ZIP_DEFLATED) as z:
        def emit(name,data):
            entry=zipfile.ZipInfo(name,(2026,12,25,0,0,0))
            z.writestr(entry,data,compress_type=zipfile.ZIP_DEFLATED)
        for name,w,h in [('paint',512,32),('boards',1024,4096)]:
            mat='e2rf_hw_mzstreet_'+name
            path='art/mzstreet/'+name+'.png'
            emit(path,rgb_png(name+'04',w,h))
            materials[mat]={'class':'Material','name':mat,'mapTo':mat,'version':1.5,'Stages':[{'baseColorMap':'/'+path,'roughnessFactor':.81,'metallicFactor':0}],'groundType':'PLASTIC'}
        emit('earthng/styles/mzstreet.json',json.dumps(packdoc))
        emit('earthng/styles/mzstreet.materials.json',json.dumps(materials))
    print('Art',digest(Path('mz_environment04.zip')))
