from patch03 import digest,key
import patch04,zipfile,json,random,struct,zlib
from pathlib import Path
def patched(source):
    s=source
    a='function W.jadavpur(o,m,s,clear,take,ground)'
    b="    if log then log('I','mz06','Traffic booth emitted') end\n  end"
    assert s.count(a)==s.count(b)==1
    return s.replace(a,Path('forecourt07.lua').read_text()+'\n'+a).replace(b,b+'\n  W.forecourt(o,m,s,X,Y,clear,take,ground,sign)')
def png(name):
    rng=random.Random(87)
    def chunk(k,data):
        return struct.pack('>I',len(data))+k+data+struct.pack('>I',zlib.crc32(k+data))
    def colour(v):return bytes.fromhex(v)
    if name=='colour':
        w,h=512,32
        row=b''.join(colour(v)*32 for v in '121720 56616D E7E2D3 10549C F3AB19 B32A24 12685C 243849 79452A 87817D 843B66 42A5A9 A9603A 814326 283451 77462E'.split())
        data=(b'\0'+row)*h
    else:
        w=h=256
        brick=name=='brick'
        th,tw=(16,32) if brick else (64,64)
        shades={}
        data=bytearray()
        for y in range(h):
            data.append(0)
            for x in range(w):
                u=(x+(tw//2 if brick and y//th%2 else 0))%w
                k=(u//tw,y//th)
                if k not in shades: shades[k]=rng.randint(-12,12)
                d=min(y%th,u%tw)
                tint=shades[k]+rng.randint(-8,8)+(-53 if d==0 else 14 if d==1 else 0)
                data.extend(v+tint for v in ((159,111,87) if brick else (137,135,128)))
    return b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(data))+chunk(b'IEND',b'')
def art():
    mats={}
    doc=dict(schema='earthng-styles-v1',title='Mile Zero 8B forecourt',styles={'mzyard_v07':{'walls':'h_stain_cream 1','roofs':'clay 1','shapes':'flat 1'}},materials='mzyard.materials.json')
    with zipfile.ZipFile('mz_forecourt07.zip','w') as z:
        def emit(n,data):z.writestr(zipfile.ZipInfo(n),data,compress_type=zipfile.ZIP_DEFLATED)
        for name in ('brick','stone','colour'):
            path='art/mzyard/'+name+'.png'
            mat='e2rf_hw_mzyard_'+name
            mats[mat]={'class':'Material','name':mat,'mapTo':mat,'version':1.5,'Stages':[{'baseColorMap':'/'+path,'roughnessFactor':.89,'metallicFactor':0}],'groundType':'CONCRETE'}
            emit(path,png(name))
        emit('earthng/styles/mzyard.json',json.dumps(doc))
        emit('earthng/styles/mzyard.materials.json',json.dumps(mats))
    print(digest(Path('mz_forecourt07.zip')))
