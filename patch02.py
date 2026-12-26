from pathlib import Path
import hashlib,zipfile
from lupa.luajit21 import LuaRuntime
key='lua/ge/extensions/e2r/world.lua'
def digest(p):
    with p.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def patched(source):
    s=source
    def replace(a,b):
        nonlocal s
        assert s.count(a)==1,(a,s.count(a))
        s=s.replace(a,b)
    a='local function stepQueue(burst)'
    replace(a,Path('governor.lua').read_text()+'\n'+a)
    a='  S.stream = {region = job.region, country = job.country, tile = job.tileSize, generator = job.generator}'
    replace(a,a+'\n  LIMIT.mzStart(job.region)')
    for hook in ['onClientEndMission','onExtensionUnloaded']:
        a='function M.'+hook+'()'
        replace(a,a+'\n  LIMIT.mzFlush(); S.mz=nil')
    a='  local frameMs = frameTimer:stopAndReset()'
    replace(a,"  if S.state=='pick' then LIMIT.mzBenchmark() end\n"+a)
    replace(a,a+'\n  if S.mz then LIMIT.mzFrame(frameMs) end')
    a='    local genBudget = test and test.genBudget or (owed and LIMIT.loadNativeMs) or BUDGET_MS'
    replace(a,a+"""
    if S.mz and owed and S.state=='spawning' and (S.mz.mean or 0)>40 then
      genBudget=math.min(genBudget,40)
    end""")
    a='      elseif speed < 2 then genBudget = LIMIT.parkNativeMs end'
    replace(a,a+"""
      if S.mz then
        S.mz.speed=speed
        genBudget=LIMIT.mzBudget(genBudget,'native',speed,S.collisionDirty and S.now-S.collisionAt>=COLLISION_EVERY)
      end""")
    a='  local function over() return frame:stop() >= budget end'
    replace(a,"""  if S.mz and burst then budget=LIMIT.mzBudget(budget,'spawn',S.mz.speed or 0,urgent) end
"""+a)
    a='    local tQueue = timer:stopAndReset()'
    replace(a,a+"""
    if S.mz then
      S.mz.pending=true
      S.mz.queue,S.mz.native,S.mz.coll,S.mz.depth=tQueue,S.nativeMs or 0,tColl,#S.queue
    end""")
    # Move the pure missing-proxy query after the existing wait check. Do not change the wait.
    a="""  local points = NATIVE and collisionPoints(p, v) or {}
  local missing, missWho = false, nil
  if NATIVE and S.coll then missing, missWho = S.coll:missingProxies(points) end
  if not S.collisionDirty and not missing and not S.turfSync then return end"""
    query=a.replace("local points =", "points =").replace("  local missing, missWho = false, nil\n","")
    replace(a,"  local points,missing,missWho\n  if not S.mz then\n"+query+"\n  end")
    b='  if S.now - S.collisionAt < wait then return end'
    replace(b,b+"\n  if S.mz then\n"+query+"\n  end")
    return s
