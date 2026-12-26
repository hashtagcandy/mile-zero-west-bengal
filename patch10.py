from patch03 import digest,key
import patch04,zipfile
from pathlib import Path
world='lua/ge/extensions/e2r/world.lua'
motion='lua/ge/extensions/e2r/mzmotion.lua'
def patched(source):
    s=source
    a='  bus(-10,10,-1.52,3,4,1)'
    assert s.count(a)==1
    return s.replace(a,"""  -- Accessible island alongside the right-hand doors of the Wentward.
  for j=-4,10,2 do
    local x=8.25-.165*j
    for i=0,1 do
      if free(X+x+i*2+1,Y+j+1,.84) then slab(x+i*2,j,2,2,'hw_mzyard_brick') end
    end
    local t=frame(x+.35,j+1,1.735)
    block(t,4,0,0,0,1.94,.11,.023)
  end""")
def launch(source):
    return source
