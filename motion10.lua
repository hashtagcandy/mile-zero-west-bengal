local A={objects={},clock=0}
local pi,sin,cos=math.pi,math.sin,math.cos
local X,Y=-20293.95446,45815.48963
-- Northbound SH1, one-way service lane, then the northbound merge.
local nodes={{80,-142},{63,-100},{48,-64},{38.4,-42},{32,-27},{29,-21},{26,-17.6},{22,-15.8},{16,-15.2},{11,-13.25},{7.4,-9.55},{5.55,-5.2},{4.35,1.7},{3.32,7.7},{3.6,12.5},{5.7,17.8},{9,22.6},{11.9,27.4},{11.6,33},{9.1,46},{6.5,62},{2.8,84},{-.5,103},{-4.6,125},{-8,144}}
local path={}
local total=0
local function append(x,y)
  local last=path[#path]
  if last then total=total+math.sqrt((last.x-x)^2+(last.y-y)^2) end
  path[#path+1]={x=x,y=y,d=total}
end
for i=1,#nodes-1 do
  local a,b,c,d=nodes[math.max(1,i-1)],nodes[i],nodes[i+1],nodes[math.min(#nodes,i+2)]
  for j=0,39 do
    local t=j/40
    local function q(k)
      local u,v,w,z=a[k],b[k],c[k],d[k]
      return v+.5*t*(w-u+t*(2*u-5*v+4*w-z+t*(3*(v-w)+z-u)))
    end
    append(q(1),q(2))
    if i==13 and j==0 then A.stop=total end
  end
end
append(-8,144)
A.length=total
local function point(s)
  s=math.max(0,math.min(s,total))
  local l,r=1,#path
  while r-l>1 do local m=math.floor((l+r)/2);if path[m].d<s then l=m else r=m end end
  local a,b=path[l],path[r]
  local t=(s-a.d)/(b.d-a.d)
  return a.x+t*(b.x-a.x),a.y+t*(b.y-a.y)
end
function A.route(s)
  local x,y=point(s)
  local u,v=point(s-2.8)
  local p,q=point(s+2.8)
  return x,y,math.atan2(q-v,p-u)
end
local walk={
  {-5.85,-12,-5.85,9,11,true},
  {-7.75,3,-7.75,-13,4,false},
  {-16,1,-16,-13,6,true},
  {-3,11,-13,11,2,false},
  {-8.8,-14,-3,-14,5,true}
}
walk[4]={-2,17,-14,17,2,false}
function A.walk(i,t)
  local r=walk[i]
  local dx,dy=r[3]-r[1],r[4]-r[2]
  local dist=math.sqrt(dx*dx+dy*dy)
  local duration=dist/(1.04+i*.049)
  local turn=1.7+i*.21
  local h=duration+turn
  t=(t+i*2.21)%(2*h)
  local back=t>=h
  if back then t=t-h end
  local u=math.min(t/duration,1)
  local yaw=math.atan2(dy,dx)+pi/2+(back and pi or 0)
  local f=math.min(1,math.max(0,(t-duration-.35)/.9))
  yaw=yaw+pi*f*f*(3-2*f)
  local phase=2*pi*u*dist/1.28
  local swing=.36*sin(phase)*math.min(1,u*dist*3,(1-u)*dist*3)
  if back then u=1-u end
  return r[1]+dx*u,r[2]+dy*u,yaw,swing
end
function A.clear()
  if A.buses then
    for _,b in ipairs(A.buses) do
      if b.id then
        local v=getObjectByID(b.id)
        if v and v:getJBeamFilename()=='citybus' and v:getName()==b.name and v~=getPlayerVehicle(0) then v:delete() end
      end
    end
  end
  for _,obj in ipairs(A.objects) do pcall(function() obj:delete() end) end
  A.objects={}; A.buses=nil; A.people=nil; A.riders=nil; A.service=nil; A.clock=0; A.sample=nil
end
local function make(kind,c,b,bag)
  local parts=require('ge/extensions/e2r/generator').mzActor(kind,c,b,bag)
  local actor={}
  for key,meshes in pairs(parts) do
    local obj=createObject('ProceduralMesh')
    obj:registerObject('mz8bMotion_'..(#A.objects+1))
    A.objects[#A.objects+1]=obj
    obj.canSave=false
    obj:setField('collisionType',0,'None')
    obj:createMesh({meshes})
    actor[key]=obj
  end
  return actor
end
local function pose(obj,x,y,z,yaw,pitch)
  local a,b=sin(yaw*.5),cos(yaw*.5)
  local c,d=sin(pitch*.5),cos(pitch*.5)
  obj:setPosRot(X+x,Y+y,z,b*c,a*c,a*d,b*d)
end
local function floorZ(x,y)
  local h=be:getSurfaceHeightBelow(vec3(X+x,Y+y,A.ref+3))
  if not h or math.abs(h-A.ref)>2.2 then h=A.ref end
  return h+.085
end

local function clamp(v) return math.max(0,math.min(1,v)) end
local function smooth(v) v=clamp(v);return v*v*(3-2*v) end
local function figure(p,x,y,z,yaw,swing)
  z=z-.36*swing*swing
  pose(p.body,x,y,z,yaw,0)
  for _,k in ipairs({-1,1}) do
    pose(p['leg'..k],x,y,z+.88,yaw,k*swing)
    pose(p['arm'..k],x,y,z+1.34,yaw,-k*swing*.84)
  end
end
local function show(p,visible)
  if p.visible==visible then return end
  for k,obj in pairs(p) do if k~='visible' then obj:setHidden(not visible) end end
  p.visible=visible
end
-- The native Script AI follows a time-stamped trace with the bus front, without resetting or applying external forces.
local function note(msg,...) log('I','mz10',string.format(msg,...)) end
local function state(b,k)
  b.phase=k;b.time=0;b.nextLog=0
  note('%s %s at %.1f %.1f speed %.2f',b.name,k,b.x or 0,b.y or 0,b.speed or 0)
end
local function near(x,y)
  local d,best=math.huge,0
  for _,p in ipairs(path) do
    local r=(x-p.x)^2+(y-p.y)^2
    if r<d then d=r;best=p.d end
  end
  return best,math.sqrt(d)
end
local function capture(b,v)
  local dir=v:getDirectionVector()
  local p=v:getSpawnWorldOOBB():getCenter()
  b.dx,b.dy=dir.x,dir.y
  b.x,b.y=p.x-X,p.y-Y
  b.fx,b.fy=b.x+6*dir.x,b.y+6*dir.y
  b.speed=v:getVelocity():length()
  b.s,b.err=near(b.fx,b.fy)
end
local function trace(b,v,depart)
  local s=b.s
  local finish=depart and A.stop+96 or A.stop+6.2
  local list={}
  local t=0
  local prev=math.min(b.speed,5)
  local function add(x,y)
    list[#list+1]={x=X+x,y=Y+y,z=floorZ(x,y)-.065,t=t}
  end
  add(b.fx,b.fy)
  while s<finish-.01 do
    local ds=math.min(2,finish-s)
    if finish-s<2.8 then ds=finish-s end
    s=s+ds
    local x,y=A.route(s)
    local vel=math.min(math.sqrt(prev*prev+2.2*ds), math.abs(s-A.stop)<38 and 3.5 or 5.8,math.sqrt(math.max(0,2.35*(finish-s))))
    t=t+2*ds/math.max(.5,vel+prev)
    add(x,y)
    prev=vel
  end
  if #list<3 then return end
  v:queueLuaCommand('input.event("parkingbrake",0,1);input.event("brake",0,1);ai.startFollowing({path='..serialize(list)..',externalForce=false},0,1,"neverReset",false)')
  state(b,depart and 'outbound' or 'inbound')
end
local function stop(v)
  v:queueLuaCommand('ai.stopFollowing(true,true);input.event("throttle",0,1);input.event("brake",1,1);input.event("parkingbrake",1,1)')
end
local function doors(v,open)
  v:queueLuaCommand('controller.getController("bus").setState({bus_doorsRequestedOpen='..tostring(open)..'})')
end
local function sensors(v,b)
  if not b.nodes then
    local data=core_vehicle_manager.getVehicleData(v:getID())
    if not data or not data.vdata then return end
    b.nodes={}
    for _,n in pairs(data.vdata.nodes) do
      if n.name then b.nodes[n.name]=n.cid end
    end
  end
  local function node(name)
    local id=b.nodes[name]
    if id then return v:getNodePosition(id) end
  end
  local function portal(prefix)
    local a,c=node(prefix..'dd1l'),node(prefix..'dd1r')
    local e,f=node(prefix..'db1l'),node(prefix..'db1r')
    if not (a and c and e and f) then return end
    local p=v:getPosition()+(e+f)*.5
    return {x=p.x-X,y=p.y-Y,z=p.z,gap=(a-c):length()}
  end
  b.front,b.rear=portal('f'),portal('')
  return b.front and b.rear
end
local function exchange(b,t)
  local a=math.atan2(b.dy,b.dx)
  for i,p in ipairs(A.riders) do
    local boarding=i>2
    local port=boarding and b.front or b.rear
    local offset=(i-1)%2
    local f=clamp((t-(boarding and 4.1 or .1)-offset*1.55)/3.45)
    local u=boarding and 1-f or f
    local along=(offset==0 and -.78 or .78)*smooth((u-.29)/.7)
    local side=-.91+3.92*u
    local x=port.x+b.dx*along+b.dy*side
    local y=port.y+b.dy*along-b.dx*side
    local z=port.z+(floorZ(x,y)-port.z)*smooth((side+.08)/.73)
    local visible=boarding and f<1 or not boarding and f>0
    show(p,visible)
    if visible then figure(p,x,y,z,a+(boarding and pi or 0),.33*sin(7*pi*f)) end
  end
end
local function clearRoad(b,x,y,r)
  for j=0,be:getObjectCount()-1 do
    local other=be:getObject(j)
    if other and other:getID()~=b.id and be:getObjectActive(other:getID()) then
      local q=other:getPosition()
      if (q.x-X-x)^2+(q.y-Y-y)^2<r*r and math.abs(q.z-A.ref)<6 then return false end
    end
  end
  return true
end
local function spawnBus(b)
  local s=A.stop-62
  local x,y,a=A.route(s)
  if not clearRoad(b,x,y,13) then return end
  local paint=createVehiclePaint({x=.045,y=.26,z=.73,w=1},{metallic=.2,roughness=.45,clearcoat=.35,clearcoatRoughness=.3})
  local gold=createVehiclePaint({x=.95,y=.57,z=.04,w=1},{metallic=.15,roughness=.5,clearcoat=.3,clearcoatRoughness=.4})
  local v=core_vehicles.spawnNewVehicle('citybus',{config='vehicles/citybus/city.pc',pos=vec3(X+x,Y+y,floorZ(x,y)+.5),
    rot=quatFromDir(vec3(cos(a),sin(a),0),vec3(0,0,1)),autoEnterVehicle=false,vehicleName=b.name,
    paint=paint,paint2=gold,paint3=paint,canSpawnAnotherVehicleCheck=false})
  if not v then return end
  b.id=v:getID();b.name=v:getName();b.nodes=nil
  v.playerUsable=false
  v:queueLuaCommand('electrics.setIgnitionLevel(3);input.event("parkingbrake",1,1)')
  state(b,'settle')
end
local function release(b,v)
  if A.service==b then
    A.service=nil
    for _,p in ipairs(A.riders) do show(p,false) end
  end
  if v and v~=getPlayerVehicle(0) then v:delete() end
  b.id=nil;b.nodes=nil;b.delay=14;state(b,'waiting')
end
local function stepBus(b,dt)
  b.time=b.time+dt
  if not b.id then
    if b.time>=b.delay then
      for _,q in ipairs(A.buses) do
        if q~=b and q.id and q.phase~='outbound' then return end
      end
      b.delay=b.time+2;spawnBus(b)
    end
    return
  end
  local v=getObjectByID(b.id)
  if not v or v:getJBeamFilename()~='citybus' or v:getName()~=b.name then release(b,nil);return end
  if v==getPlayerVehicle(0) then return end
  capture(b,v)
  if b.time>=b.nextLog then
    note('%s %s t %.1f front %.1f %.1f remaining %.1f offset %.2f v %.2f',b.name,b.phase,b.time,b.fx,b.fy,A.stop+6.2-b.s,b.err,b.speed)
    b.nextLog=b.time+4
  end
  if b.phase=='settle' and b.time>3 then
    local ok=sensors(v,b)
    note('Native id %s direction %.2f %.2f door sensors %s',b.id,b.dx,b.dy,tostring(ok~=nil))
    v:queueLuaCommand('controller.onGameplayEvent("bus_onRouteChange",{direction="JADAVPUR",routeID="8B"})')
    trace(b,v,false)
  elseif b.phase=='inbound' or b.phase=='outbound' then
    local depart=b.phase=='outbound'
    if depart and b.s>A.stop+82 and clearRoad(b,b.x,b.y,16) then
      note('Completed 8B run back on SH1');release(b,v);return
    elseif not depart and (b.s>=A.stop+5.6 or (b.speed<.45 and b.s>=A.stop+4.4)) and b.err<2.8 then
      stop(v);state(b,'braking')
    elseif b.err>6 or b.time>70 then
      stop(v);state(b,'interrupted')
    elseif b.time>1 and not clearRoad(b,b.fx+4*b.dx,b.fy+4*b.dy,3.85) then
      b.depart=depart;stop(v);state(b,'yield')
    end
  elseif b.phase=='yield' then
    if b.time>65 or b.err>6 then state(b,'interrupted') elseif b.time>1 and b.speed<.16 and clearRoad(b,b.fx+4*b.dx,b.fy+4*b.dy,4.15) then trace(b,v,b.depart) end
  elseif b.phase=='braking' and b.speed<.12 and b.time>.5 then
    if sensors(v,b) and math.abs(b.x-4.35)<3 and math.abs(b.y-1.7)<4 and b.dy>.8 then
      doors(v,true);state(b,'opening')
    else state(b,'interrupted') end
  elseif b.phase=='opening' then
    if sensors(v,b) and b.front.gap>.58 and b.rear.gap>.58 and b.speed<.1 and b.time>2.7 and not A.service then
      note('Open gaps %.2f %.2f',b.front.gap,b.rear.gap)
      A.service=b;b.on=false;b.off=false;state(b,'boarding')
    elseif b.time>8 then
      note('Door timeout %.2f %.2f',b.front.gap,b.rear.gap);doors(v,false);state(b,'interrupted')
    end
  elseif b.phase=='boarding' then
    if b.speed>.25 or not sensors(v,b) or b.front.gap<.48 or b.rear.gap<.48 then
      for _,p in ipairs(A.riders) do show(p,false) end
      A.service=nil;doors(v,false);state(b,'interrupted')
    elseif b.time>=10 then
      for _,p in ipairs(A.riders) do show(p,false) end
      A.service=nil;doors(v,false);state(b,'closing')
    else
      exchange(b,b.time)
      if b.time>=3.9 and not b.off then b.off=true; note('%s rear exit complete',b.name) end
      if b.time>=9.3 and not b.on then b.on=true;note('%s front entry complete',b.name) end
    end
  elseif b.phase=='closing' then
    if sensors(v,b) and b.front.gap<.14 and b.rear.gap<.14 and b.time>1.6 then
      note('Closed gaps %.2f %.2f',b.front.gap,b.rear.gap);trace(b,v,true)
    elseif b.time>9 then state(b,'interrupted') end
  elseif b.phase=='interrupted' and b.time>12 and clearRoad(b,b.x,b.y,19) then release(b,v) end
end
function A.signals(fl,n,add) return n end -- EarthNG already sees every physical vehicle.
function A.step(dt)
  A.clock=A.clock+dt
  for _,b in ipairs(A.buses) do stepBus(b,dt) end
  for i,p in ipairs(A.people) do
    local x,y,yaw,swing=A.walk(i,A.clock)
    local z=floorZ(x,y)
    p.z=p.z and p.z+(z-p.z)*math.min(1,dt*9) or z
    figure(p,x,y,p.z,yaw,swing)
  end
end
local function update(native,dt,flow)
  local veh=getPlayerVehicle(0)
  local p=veh and veh:getPosition()
  if not p then return end
  local px,py=p.x-X,p.y-Y
  if px*px+py*py> (A.buses and 155 or 120)^2 then
    if A.buses then A.clear() end
    return
  end
  if not A.buses then
    local x,y=native.localPoint(22.49566,88.37056)
    if not x or math.abs(x-X)+math.abs(y-Y)>.5 then return end
    A.ref=p.z
    A.ref=floorZ(-6,0)-.085

    A.buses={{name='mz8B_A',delay=1,time=0,phase='waiting'},{name='mz8B_B',delay=31,time=0,phase='waiting'}}
    A.riders={}
    for i=1,4 do
      A.riders[i]=make('walk',({4,11,5,6})[i],0,i%2==0)
      show(A.riders[i],false)
    end
    A.people={}
    for i,r in ipairs(walk) do A.people[i]=make('walk',r[5],0,r[6]) end
    log('I','mz10','Scheduled 2 physical city buses and 5 walkers')
  end
  A.step(math.max(0,math.min(dt or 0,.1)),px,py,flow)
end
function A.tick(active,native,dt,flow)
  if not active then
    if #A.objects>0 then A.clear() end
    A.failed=nil
  elseif not A.failed then
    local ok,err=pcall(update,native,dt,flow)
    if not ok then A.clear(); A.failed=true;log('E','mz10',tostring(err)) end
  end
end
return A






