from patch03 import digest,key
import patch04,zipfile
from pathlib import Path
world='lua/ge/extensions/e2r/world.lua'
motion='lua/ge/extensions/e2r/mzmotion.lua'
def patched(source):
    s=source
    def section(a,b):return s[s.index(a):s.index(b,s.index(a)+1)]
    bus=section('  local function bus(x,y,a,c,band,id)',"    for _,k in ipairs({-1,1}) do b(2,0,k*1.95")+'  end\n'
    sign=section('  local function sign(t,row,x,y,z,w)','  local yaw=')
    person=section('  local function person(x,y,a,c,skirt,stride,bag,scale)',"    mark(s.counts,'pedestrian')")+'  end\n'
    person=person.replace('local d=stride*k',"group='leg'..k; local d=stride*k").replace('local arm=-d','group=\'arm\'..k; local arm=-d').replace('    if skirt then',"    group='body'; if skirt then")
    a='function W.forecourt(o,m,s,X,Y,free,take,ground,sign)'
    assert s.count(a)==1
    s=s.replace(a,Path('actors08.lua').read_text().replace('  -- GEOMETRY',sign+bus+person)+'\n'+a)
    s=s.replace('for i=-28,-2,2 do for j=-16,18,2 do','for i=-34,-2,2 do for j=-26,22,2 do')
    s=s.replace('  bus(-15,10,-1.52,2,3,2)\n  bus(-23,-3,-1.47,3,4,3)',"""  -- Keep street decoration outside the moving bus path.
  for i=-32,-18,2 do for j=-23,21,2 do
    YARD.reserve(m.mzReserve,{X+i,Y+j},{X+i+.01,Y+j},1.9)
  end end
  local t=frame(-18.6,-4,-math.pi/2)
  for _,k in ipairs({-1,1}) do block(t,2,0,k*1.69,.012,11,.09,.012) end""")
    s=s.replace('YARD.reserve(m.mzReserve','YARD.reserve(s.motionReserve').replace('    BLD.mz4.jadavpur(options','    scene.streetReservations=scene.streetReservations or {}\n    s.motionReserve=scene.streetReservations\n    BLD.mz4.jadavpur(options')
    s=s.replace('    if free(X+v[1],Y+v[2],.35) then person','    if i~=3 and i~=4 and i~=5 and i~=8 and i~=12 and free(X+v[1],Y+v[2],.35) then person')
    assert 'bus(-23' not in s
    return s
def launch(source):
    s=source
    for a in ['function M.onExtensionUnloaded()', 'function M.onClientEndMission()']:
        assert s.count(a)==1
        s=s.replace(a,a+'\n  if M.mzTraffic then M.mzTraffic.clear() end')
    a='function M.onUpdate(dtReal, dtSim)\n  local ours = inOurLevel()'
    assert s.count(a)==1
    return s.replace(a,a+"""
  M.mzTraffic=M.mzTraffic or require('ge/extensions/e2r/mzmotion')
  M.mzTraffic.tick(ours and NATIVE and S.state=='driving',native,dtSim)""")
