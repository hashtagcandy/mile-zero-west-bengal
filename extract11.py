from check_base import *
from pathlib import Path
frame=l.execute(open('inspect/coordinates.lua','rb').read()).frame(table(d['frame']))
extract=l.eval(b"""function(cell,dx,dy,west,south,east,north)
local lines={}
local function inside(p) local x,y=p[1]+dx,p[2]+dy;return x>=west and x<east and y>=south and y<north end
local function line(kind,id,t,pts)
 local row={kind,id,t}
 for _,p in ipairs(pts) do row[#row+1]=p[1]+dx;row[#row+1]=p[2]+dy end
 lines[#lines+1]=table.concat(row,'|')
end
local function name(t) return (t.name or ''):gsub('[|%c]',' ') end
for _,r in ipairs(cell.roads) do
 local t=r.tags
 if #r.points>1 then
 line('r',r.id,table.concat({r.width,t.highway or '',t.oneway or '',(t.bridge or t.tunnel or t.junction or t.layer or ''),name(t)},'|'),r.points)
 end
end
for _,p in ipairs(cell.points) do
 if p.pos and inside(p.pos) and p.kind=='stop' and p.tags.bus~='no' then line('s',p.id,name(p.tags),{p.pos}) end
end
for _,set in ipairs({cell.buildings,cell.areas}) do
 for _,p in ipairs(set) do
 if (set==cell.buildings or p.kind=='water') and p.rings and p.rings[1] and #p.rings[1]>=3 then
 local r=p.rings[1];local x,y=r[1][1],r[1][2];local a,b=x,y
 for _,q in ipairs(r) do x=math.min(x,q[1]);y=math.min(y,q[2]);a=math.max(a,q[1]);b=math.max(b,q[2]) end
 line('b',p.id,'',{{x,y},{a,b}})
 end end end
return table.concat(lines,string.char(10))
end""".replace(b"'\\string.char(10)'",b"string.char(10)"))
for pack in ['3e4c','e233']:
 zz=zipfile.ZipFile(next(wb.mods.glob('earthng_eastern*'+pack+'*.zip')))
 dd=json.loads(zz.read(next(n for n in zz.namelist() if n.endswith('manifest.json'))))
 dx,dy=[a-b for a,b in zip(dd['frame']['origin'],d['frame']['origin'])]
 w,s=frame.localPoint(22.435 if pack=='3e4c' else 22.601,88.279)
 e,n=frame.localPoint(22.601 if pack=='3e4c' else 22.695,88.482)
 count=0
 with open('map11-'+pack+'.txt','wb') as out:
  for k,b in dd['blocks'].items():
   i,j=map(int,k.split('_'))
   if not (w-1200<dx+(i+1)*8000 and e+1200>dx+i*8000 and s-1200<dy+(j+1)*8000 and n+1200>dy+j*8000):continue
   data=zz.read(b['path'].lstrip('/'));slots=c.block(data)
   for a in range(64):
    slot=slots[a];x,y=i*8000+(a%8)*1000,j*8000+(a//8)*1000
    if not slot or not (w-1400<x+dx<e+400 and s-1400<y+dy<n+400):continue
    cell=c.cell(data,slot[1],slot[2],x,y,table([x,y,x+1000,y+1000]))
    out.write(extract(cell,dx,dy,w,s,e,n)+b'\n');count+=1
   print(pack,k,count,flush=True)

