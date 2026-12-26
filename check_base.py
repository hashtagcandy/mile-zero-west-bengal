import wb,zipfile,json,time,math
from lupa.luajit21 import LuaRuntime
l=LuaRuntime(encoding=None)
l.execute(b"""table.insert(package.loaders,1,function(n) local p=n:match('([^/]+)$'); if p:match('^%w+$') or p:match('^[%w_]+$') then return loadfile('inspect/'..p..'.lua') end end)""")
c=l.execute(open('inspect/cellformat.lua','rb').read())
g=[l.execute(s.encode()) for s in (wb.source,wb.patch().replace('local function build(cells, i, j, options)','M.mzBlocked,M.mzProfile,M.mzShelter=ROADS.mzBlocked,ROADS.mzProfile,ROADS.mzShelter\nlocal function build(cells, i, j, options)'))]
l.globals().m=g[1]
l.execute(b"""
local b={}
local a={bounds={10,0,15,50},poly={{10,0},{15,0},{15,50},{10,50}},ccw=true}
for x=0,1 do for y=0,4 do b[(x+32768)*65536+y+32768]={a} end end
assert(m.mzBlocked(b,12,20,1.6))
assert(m.mzBlocked(b,9,20,1.6))
assert(not m.mzBlocked(b,8,20,1.6))
assert(m.mzShelter(b,6,20,1,0))
assert(not m.mzShelter(b,6,20,0,1))
assert(m.mzBlocked(b,15.9,20,1.6))
local o={geo={0,0,10,10,0,0,0,0}}
assert(m.mzProfile(o,0,0)==o)
""")
z=zipfile.ZipFile(next(wb.mods.glob('earthng_eastern*3e4*')))
d=json.loads(z.read(next(n for n in z.namelist() if n.endswith('manifest.json'))))
geo=d['geo']
def table(o):
 if isinstance(o,str):return o.encode()
 if isinstance(o,dict):return l.table_from({k.encode():table(v) for k,v in o.items()})
 if isinstance(o,list):return l.table_from([table(v) for v in o])
 return o
opt=table(dict(geo=geo,look=d['look'],tileSize=500,seaLevel=20,realStyle=True,leftHand=True,propSpacing=12,maxGrass=4000,maxTrees=600,forestSpacing=6,groundSpacing=8))
assert g[1].mzProfile(opt,-39,94).mzWB
def cells(i,j):
 out=[]
 for x in range((i*500-120)//1000,(i*500+620)//1000+1):
  for y in range((j*500-120)//1000,(j*500+620)//1000+1):
   data=z.read(d['blocks'][f'{x//8}_{y//8}']['path'].lstrip('/'))
   slot=c.block(data)[x%8+8*(y%8)]
   a,b=x*1000,y*1000
   out.append(c.cell(data,slot[1],slot[2],a,b,table([a,b,a+1000,b+1000])))
 return l.table_from(out)

