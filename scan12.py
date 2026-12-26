from check_base import *
from pathlib import Path
coords=l.execute(open('inspect/coordinates.lua','rb').read())
scan=l.eval(b"""function(cell,frame)
local rows={}
for _,k in ipairs({'points','buildings','areas','roads','lines'}) do
for _,p in ipairs(cell[k] or {}) do
 local t=p.tags or {}
 local name=t['name:en'] or t.name
 if name and (k~='roads' or t.bridge or name:lower():find('bridge')) then
 local r=p.points or (p.rings and p.rings[1]) or {p.pos}
 if r[1] then
 local x,y=r[1][1],r[1][2];local a,b=x,y
 for _,q in ipairs(r) do x=math.min(x,q[1]);y=math.min(y,q[2]);a=math.max(a,q[1]);b=math.max(b,q[2]) end
 local lon,lat=frame.geographic((x+a)/2,(y+b)/2)
 rows[#rows+1]=table.concat({k,p.id,name:gsub('[|%c]',' '),t.tourism or t.historic or t.amenity or t.shop or t.leisure or t.railway or t.building or p.kind or '',lat,lon,a-x,b-y},'|')
 end end end end
return table.concat(rows,string.char(10))
end""")
for pack in ['3e4c','e233','d99b','d2eb','5857','f2aa']:
 z=zipfile.ZipFile(next(wb.mods.glob('earthng_*area-'+pack+'*.zip')))
 m=json.loads(z.read(next(n for n in z.namelist() if n.endswith('manifest.json'))))
 frame=coords.frame(table(m['frame']))
 Path(pack+'12.json').write_text(json.dumps({k:m[k] for k in ['coverage','bounds','frame','id']}))
 with open(pack+'12.txt','wb') as out:
  for k,b in m['blocks'].items():
   i,j=map(int,k.split('_'))
   data=z.read(b['path'].lstrip('/'));slots=c.block(data)
   for a in range(64):
    slot=slots[a];x,y=i*8000+(a%8)*1000,j*8000+(a//8)*1000
    if slot:out.write(scan(c.cell(data,slot[1],slot[2],x,y,table([x,y,x+1000,y+1000])),frame)+b'\n')
 print(pack,flush=True)

