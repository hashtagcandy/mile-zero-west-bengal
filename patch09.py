from patch03 import digest,key
import patch04,zipfile
from pathlib import Path
world='lua/ge/extensions/e2r/world.lua'
motion='lua/ge/extensions/e2r/mzmotion.lua'
def patched(source):
    s=source
    a=s.index('function M.mzActor')
    b=s.index('function W.forecourt',a)
    body=s[a:b]
    k=body.index('    for _,i in ipairs({-2.14,4.13})')
    j=body.index('    for _,i in ipairs({-2.8,0,2.8})',k)
    body=body[:k]+Path('doors09.lua').read_text()+body[j:]
    body=body.replace('    local meshes=parts[group]',Path('cut09.lua').read_text()+'    local meshes=parts[group]')
    s=s[:a]+body+s[b:]
    s=s.replace('if i~=3 and i~=4','if i~=2 and i~=3 and i~=4')
    return s
def launch(source):
    s=source
    def change(a,b):
        nonlocal s
        assert s.count(a)==1,a
        s=s.replace(a,b)
    change("S.state=='driving',native,dtSim)","S.state=='driving',native,dtSim,S.flow and S.flow.F and S.flow.F.cars)")
    change('  for k = #obs, n + 1, -1 do obs[k] = nil end','  if M.mzTraffic then n=M.mzTraffic.signals(fl,n,LIMIT.obstacle) end\n  for k = #obs, n + 1, -1 do obs[k] = nil end')
    change('22.495565','22.4959495')
    change('88.37059','88.3705046')
    return s
