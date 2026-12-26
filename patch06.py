from patch03 import digest,key
import patch04,zipfile,json
from pathlib import Path
world='lua/ge/extensions/e2r/world.lua'
def patched(source):
    s=source
    a='function W.street(o,scene,m,strips,lists,blocked,ground,asphalt,pause,bin)'
    b='  local function shelter(point, p)'
    assert s.count(a)==s.count(b)==1
    return s.replace(a,Path('jadavpur06.lua').read_text()+'\n'+a).replace(b,Path('early06.lua').read_text()+'\n'+b+"""
    if options.wb4 and options.wb4.counts.jadavpur8B then
      for _,site in ipairs(options.wb4.sites) do
        if (p[1]-site[1])^2+(p[2]-site[2])^2<225 then return end
      end
    end""")
def launch(source):
    s=source
    a="if arg=='-mzKolkataBench02'"
    b='pcall(M.devLand,22.51955,88.37610)'
    assert s.count(a)==s.count(b)==1
    return s.replace(a,"if arg=='-mzJadavpur06' then LIMIT.mzRequested=true; LIMIT.mz8b=true end\n      "+a).replace(b,'pcall(M.devLand,LIMIT.mz8b and 22.495565 or 22.51955,LIMIT.mz8b and 88.37059 or 88.37610)')
def art():
    mat='e2rf_hw_mzjadavpur_board'
    path='art/mzjadavpur/stand.png'
    doc=dict(schema='earthng-styles-v1',title='Mile Zero Jadavpur 8B',styles={'mzjadavpur_v06':{'walls':'h_stain_cream 1','roofs':'clay 1','shapes':'flat 1'}},materials='mzjadavpur.materials.json')
    mats={mat:{'class':'Material','name':mat,'mapTo':mat,'version':1.5,'Stages':[{'baseColorMap':'/'+path,'roughnessFactor':.77,'metallicFactor':0}],'groundType':'PLASTIC'}}
    with zipfile.ZipFile('mz_jadavpur06.zip','w') as z:
        for n,data in [(path,Path('Jadavpur06.png').read_bytes()),('earthng/styles/mzjadavpur.json',json.dumps(doc)),('earthng/styles/mzjadavpur.materials.json',json.dumps(mats))]:
            z.writestr(zipfile.ZipInfo(n),data,compress_type=zipfile.ZIP_DEFLATED)
    print(digest(Path('mz_jadavpur06.zip')))
