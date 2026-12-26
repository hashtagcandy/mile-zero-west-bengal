from pathlib import Path
from lupa.luajit21 import LuaRuntime
lua=LuaRuntime()
s=Path('motion11.lua').read_text()
lua.globals().A=lua.execute(s.replace('return A\n','A.testStep=stepBus; return A\n')).makeContext(None,0,0,None)
lua.execute("""
local X,Y=-20293.95446,45815.48963
local speed=0
local gap=.03
local x,y=3.4,7.0
local calls={}
local bus={}
function bus:getName() return 'A' end
function bus:getID() return 123 end
function bus:getJBeamFilename() return 'citybus' end
function bus:getDirectionVector() return {x=0,y=1} end
function bus:getSpawnWorldOOBB() return {getCenter=function() return {x=X+x,y=Y+y-6} end} end
function bus:getVelocity() return {length=function() return speed end} end
function bus:queueLuaCommand(cmd) calls[#calls+1]=cmd end
function getObjectByID() return bus end
function getPlayerVehicle() return nil end
function log() end
function serialize() return '{}' end
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},{
 __add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end,
 __sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end,
 __mul=function(a,b) return vec3(a.x*b,a.y*b,a.z*b) end,
 __index={length=function(a) return math.sqrt(a.x*a.x+a.y*a.y+a.z*a.z) end}}) end
function bus:getPosition() return vec3(X+x,Y+y-6,20) end
function bus:getNodePosition(k) return vec3(k,0,0) end
be={getSurfaceHeightBelow=function() return 20 end,getObjectCount=function() return 0 end}
A.ref=20
A.riders={}
for i=1,4 do
 local p={}
 for _,k in ipairs({'arm1','arm-1','leg1','leg-1','body'}) do
 p[k]={setHidden=function(self,h) self.h=h end,setPosRot=function(self,x) self.x=x end}
 end
 A.riders[i]=p
end
local b={phase='inbound',time=0,nextLog=0,id=123,name='A',nodes={}}
local function tick(n)
 for i=1,n do
 for _,p in ipairs({'','f'}) do
 b.nodes[p..'dd1l']=0;b.nodes[p..'dd1r']=gap;b.nodes[p..'db1l']=1;b.nodes[p..'db1r']=1
 end
 A.testStep(b,.05)
 end
end
speed=1;tick(1);assert(b.phase=='inbound')
speed=.02;tick(1);assert(b.phase=='braking')
speed=.4;tick(16);assert(b.phase=='braking')
speed=.01;tick(1);assert(b.phase=='opening')
tick(62);assert(b.phase=='opening')
gap=.76;tick(1);assert(b.phase=='boarding')
tick(42);assert(A.riders[1].visible and A.riders[3].visible)
tick(148);assert(b.on and b.off and not A.riders[3].visible and not A.riders[4].visible)
tick(50);assert(b.phase=='closing')
gap=.04;tick(1);assert(b.phase=='outbound')
assert(calls[#calls]:find('ai.startFollowing',1,true))
print('PASS: early stop, speed gate, pneumatic gap interlock, passenger visibility, departure')
""")

