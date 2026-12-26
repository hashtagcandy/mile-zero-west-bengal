from check_base import *
import patch11 as p,csv
data=json.load(open('city11.json',encoding='utf8'))
with open('Kolkata11.csv','w',encoding='utf-8-sig',newline='') as f:
    w=csv.writer(f)
    w.writerow(['ID','Location','Latitude','Longitude','Boarding','Near mapped stop'])
    for i,r in enumerate(data['buses'],1): w.writerow([i,r[2],r[3],r[4],bool(r[1]),i<=data['mapped']])
l.globals().catalog=table(data)
l.globals().current=l.execute(zipfile.ZipFile('dist/earthng_planet.zip').read(wb.key).decode().encode())
l.globals().motion=l.execute(open('motion11.lua','rb').read())
l.execute(b"""
package.loaded['ge/extensions/e2r/generator']=current
local X,Y=-20293.95446,45815.48963
local x,y=X,Y
local objects,stops=0,0
function log(level,tag,msg)
 if level=='E' then error(msg) end
 if msg=='8B boarding pause' then stops=stops+1 end
end
local native={localPoint=function() return X,Y end}
function getPlayerVehicle() return {getPosition=function() return {x=x,y=y,z=20} end} end
function vec3(x,y,z) return {x=x,y=y,z=z} end
be={getSurfaceHeightBelow=function() return 20 end}
local function nop() end
function createObject()
 objects=objects+1
 return {setHidden=nop,registerObject=nop,setField=nop,delete=function() objects=objects-1 end,
 createMesh=function(self,groups)
 for _,mesh in ipairs(groups[1]) do
 assert(#mesh.faces>0 and #mesh.faces%3==0)
 for _,f in ipairs(mesh.faces) do assert(mesh.verts[f.v+1] and mesh.normals[f.n+1] and mesh.uvs[f.u+1]) end
 end end,
 setPosRot=function(self,x,y,z,u,v,w,q)
 assert(math.abs(u*u+v*v+w*w+q*q-1)<.00001)
 self.p=vec3(x,y,z) end,
 getPosition=function(self) return self.p end}
end

function jsonReadFile() return catalog end
motion.tick(true,native,.02)
assert(motion.bus.home and #motion.bus.buses==2 and #motion.bus.people==5)
for i,r in ipairs(catalog.buses) do
 r.id=i;local a=motion.makeContext(r,0,0)
 assert(a.stop>65 and a.length>a.stop+96,i)
end
local spawned=0
function be:getObjectCount() return self.parked and 1 or 0 end
function be:getObjectActive() return true end
function be:getObject() return {getID=function() return 88 end,getJBeamFilename=function() return 'simple_traffic' end,getPosition=function() return be.parked end} end
function createVehiclePaint() return {} end
function quatFromDir(v) return v end
core_vehicles={spawnNewVehicle=function(model,opt)
 assert((opt.pos.x-be.parked.x)^2+(opt.pos.y-be.parked.y)^2>100);assert(model=='citybus' and not opt.autoEnterVehicle)
 assert(math.abs(opt.pos.x-x)<80 and math.abs(opt.pos.y-y)<80)
 spawned=spawned+1
 return {getID=function()return 40 end,getName=function()return opt.vehicleName end,queueLuaCommand=nop}
end}
function getObjectByID() return nil end
for _,id in ipairs({40,56,99}) do
 local r=catalog.buses[id]
 for _,dx in ipairs({0,10232}) do
  local dy=dx==0 and 0 or -116127
  native.localPoint=function() return X+dx,Y+dy end
  x,y=r[1][1]+dx,r[1][2]+dy
  motion.nextScan=0;motion.tick(true,native,.02)
  assert(motion.bus and not motion.bus.home)
  local n=0
  for _ in pairs(motion.people) do n=n+1 end
  assert(n>0 and n<=6)
  local a=motion.bus
  local sx,sy=a.route(a.stop-62)
  be.parked=vec3(a.x+dx+sx,a.y+dy+sy,20)
  local before=spawned
  local walker=select(2,next(motion.people))
  local old=walker.clock
  for j=1,49 do motion.tick(true,native,.02) end
  assert(spawned==before+1 and walker.clock>old)
  motion.tick(false,native,.02)
  assert(objects==0)
 end
end
""")
print('OK',len(data['buses']),sum(r[1] for r in data['buses']),len(data['walks']))




