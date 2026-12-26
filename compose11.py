from pathlib import Path
s=Path('motion10.lua').read_text()
s='local function makeContext(route,ox,oy,foot)\n'+s
def cut(a,b,t):
 global s
 i=s.index(a);j=s.index(b,i)
 s=s[:i]+t+s[j:]
s=s.replace('-- Northbound',"""A.x=route and route[1][1] or foot and foot[1] or X
A.y=route and route[1][2] or foot and foot[2] or Y
A.home=not route and not foot
X,Y=A.x+ox,A.y+oy
local prefix=foot and 'mzP'..foot.walk or route and 'mzK'..route.id or 'mz8B'
-- Northbound""")
s=s.replace('for i=1,#nodes-1 do',"""if route then
  for i,p in ipairs(route[6]) do
    local x,y=p[1]-A.x,p[2]-A.y
    if i>1 then
      local a,b=path[#path].x,path[#path].y
      for j=1,7 do append(a+(x-a)*j/8,b+(y-b)*j/8) end
    end
    append(x,y)
    if i==19 then A.stop=total end
  end
elseif not foot then
for i=1,#nodes-1 do""").replace('append(-8,144)','append(-8,144)\nend')
s=s.replace('function A.walk(i,t)',"""if foot then
  walk={{0,0,foot[3]-foot[1],foot[4]-foot[2],({2,4,5,6,10,11})[1+foot.walk%6],foot.walk%3==0}}
elseif route then walk={} end
function A.walk(i,t)""")
s=s.replace("'mz8bMotion_'..","prefix..'_moving_'..").replace("'mz10'","'mz11'")
s=s.replace('v:queueLuaCommand(\'controller.onGameplayEvent("bus_onRouteChange",{direction="JADAVPUR",routeID="8B"})\')',"""local label=route and route[3]:gsub('[^%w ]',''):sub(1,19):upper() or 'JADAVPUR'
    if label=='' or label=='MAPPED STOP' then label='KOLKATA' end
    v:queueLuaCommand('controller.onGameplayEvent("bus_onRouteChange",'..serialize({direction=label,routeID=route and ('K'..route.id) or '8B'})..')')""")
s=s.replace('trace(b,v,false)','trace(b,v,route and route[2]==0)').replace("note('Completed 8B run back on SH1')","note('%s completed run',prefix)")
s=s.replace('math.abs(b.x-4.35)<3 and math.abs(b.y-1.7)<4 and b.dy>.8',"""(function()
      local x,y,a=A.route(A.stop)
      return math.abs(b.x-x)<3.6 and math.abs(b.y-y)<3.6 and b.dx*math.cos(a)+b.dy*math.sin(a)>.83
    end)()""")
s=s.replace('local side=-.91+3.92*u','local side=-.91+(route and 3.14 or 3.92)*u')
s=s.replace('b.delay=14','b.delay=route and 8 or 14')
s=s.replace('if not b.id then','if not b.id then')
s=s.replace("local s=A.stop-62","local s=A.stop-62")
s=s.replace('if v==getPlayerVehicle(0) then return end','if v==getPlayerVehicle(0) then return end')
cut('local function update(native,dt,flow)','    A.riders={}',"""function A.start(z)
    A.ref=z
    A.ref=floorZ(0,0)-.085
    A.buses={}
    if not foot then
      A.buses[1]={name=prefix..'_A',delay=1,time=0,phase='waiting'}
      if not route then A.buses[2]={name=prefix..'_B',delay=31,time=0,phase='waiting'} end
    end
""")
s=s.replace('    for i=1,4 do\n      A.riders','    for i=1,((not foot and (not route or route[2]==1)) and 4 or 0) do\n      A.riders')
s=s[:s.index("    log('I','mz11','Scheduled")]+"""    if foot then A.clock=foot.walk%17 end
end
return A
end
"""+Path('dispatcher11.lua').read_text()
Path('motion11.lua').write_text(s)
guard="""local function laneFree(x,y,a)
  local c,s=cos(a),sin(a)
  for i=0,be:getObjectCount()-1 do
    local v=be:getObject(i)
    if v and be:getObjectActive(v:getID()) then
      local q=v:getPosition()
      local u,w=q.x-X-x,q.y-Y-y
      if math.abs(q.z-A.ref)<6 and u*u+w*w<18*18 then
        local side=math.abs(w*c-u*s)
        local along=math.abs(u*c+w*s)
        local parked=v:getJBeamFilename()=='simple_traffic'
        if (not parked and along<15 and side<9) or (along<13 and side<5) then return false end
      end
    end
  end
  return true
end
"""
file=Path('motion11.lua')
s=file.read_text().replace('local function spawnBus(b)',guard+'local function spawnBus(b)')
s=s.replace('  if not clearRoad(b,x,y,13) then return end','''  if route then
    local found=false
    for _,back in ipairs({62,69,54,46,38,30}) do
      x,y,a=A.route(A.stop-back)
      if laneFree(x,y,a) then found=true;break end
    end
    if not found then return end
  elseif not clearRoad(b,x,y,13) then return end''')
s=s.replace('b.s>A.stop+82 and clearRoad(b,b.x,b.y,16)','b.s>A.stop+82 and ((route and laneFree(b.x,b.y,math.atan2(b.dy,b.dx),b.id)) or clearRoad(b,b.x,b.y,16))').replace('function laneFree(x,y,a)','function laneFree(x,y,a,ignore)').replace('if v and be:getObjectActive(v:getID())','if v and v:getID()~=ignore and be:getObjectActive(v:getID())')
file.write_text(s)
