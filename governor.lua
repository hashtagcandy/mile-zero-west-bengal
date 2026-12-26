-- Mile Zero v0.2. All times are milliseconds from EarthNG's wall timer.
LIMIT.mzRegions = {
  ['area-3e4c12369deb0b29']=true, ['area-d2eb8289dd9f6ca7']=true,
  ['area-d99baa5f00989296']=true, ['area-e233e417186425b2']=true
}
function LIMIT.mzFlush()
  local a=S.mz
  local w=a and a.window
  if not w or w.frames==0 then return end
  local cumulative=0
  for n=0,500 do
    cumulative=cumulative+(w.bins[n] or 0)
    if not w.p95ms and cumulative>=w.frames*.95 then w.p95ms=n end
    if cumulative>=w.frames*.99 then w.p99ms=n; break end
  end
  w.bins=nil
  w.fps=w.frames*1000/w.ms
  w.met60Percent=100*w.onTime/w.frames
  local rows=a.report.windows
  if #rows>=120 then table.remove(rows,1) end
  rows[#rows+1]=w
  a.window=nil
  if not a.failed then
    local ok,saved=pcall(jsonWriteFile,'settings/mzWestBengal02.json',a.report,false)
    if not ok or saved==false then
      a.failed=true
      log('W','mz02','Frame report unavailable')
    end
  end
end
function LIMIT.mzStart(region)
  LIMIT.mzFlush()
  S.mz=nil
  if not test and LIMIT.mzRegions[region] then
    S.mz={report={region=region,version='0.2',windows={}},pressure=0}
    log('I','mz02','West Bengal adaptive streaming enabled for '..region)
  end
end
function LIMIT.mzFrame(ms)
  local a=S.mz
  if not a then return end
  local driving=S.state=='driving'
  local live=driving and (S.dtSim or 0)>0 and not S.bigMap and not S.pickerOpen and S.mode~='screenshot'
  a.live=live
  local phase=live and 'drive' or S.state=='spawning' and 'spawn' or nil
  local previous=a.phase
  a.phase=phase
  if previous~=phase then
    LIMIT.mzFlush()
    a.pressure,a.mean,a.pending=0,nil,nil
    return
  end
  if not phase or ms<=0 then return end
  local w=a.window
  if not w then
    w={phase=phase,frames=0,ms=0,onTime=0,maxMs=0,over50=0,over100=0,bins={},
       nativeMs=0,queueMs=0,collisionMs=0,collisionMaxMs=0,backlogMax=0,limited=0}
    a.window=w
  end
  local k=math.min(500,math.ceil(ms))
  w.bins[k]=(w.bins[k] or 0)+1
  w.frames,w.ms=w.frames+1,w.ms+ms
  w.maxMs=math.max(w.maxMs,ms)
  if ms<=1000/60 then w.onTime=w.onTime+1 end
  if ms>50 then w.over50=w.over50+1 end
  if ms>100 then w.over100=w.over100+1 end
  if a.pending then
    w.nativeMs=w.nativeMs+a.native
    w.queueMs=w.queueMs+a.queue
    w.collisionMs=w.collisionMs+a.coll
    w.collisionMaxMs=math.max(w.collisionMaxMs,a.coll)
    w.backlogMax=math.max(w.backlogMax,a.depth)
    if a.limited then w.limited=w.limited+1 end
    a.pending=nil
  end
  a.limited=false
  a.mean=(a.mean or 16)*.9+.1*math.min(45,ms)
  -- Hysteresis prevents one expensive frame from throttling the next tile.
  if a.mean>17.2 then a.pressure=math.min(1,a.pressure+.06)
  elseif a.mean<15.9 then a.pressure=math.max(0,a.pressure-.04) end
  if w.ms>=30000 then LIMIT.mzFlush() end
end
function LIMIT.mzBudget(base,kind,speed,urgent)
  local a=S.mz
  if not a or not a.live or a.pressure==0 or urgent or S.shotBudget or S.turfSync
      or S.urgentRoad or (speed or 0)>=15 or LIMIT.armedDue() then return base end
  local n=S.queue and #S.queue or 0
  if n>=24 then return base end
  local share=a.pressure*math.min(1,(24-n)/16)
  -- Leave room for the engine after native work. Never raise an existing cap.
  local goal=kind=='native' and (speed<2 and 5 or 2.5)
      or math.max(3,7-math.min(4,S.nativeMs or 0))
  local out=base-share*math.max(0,base-goal)
  if out<base then a.limited=true end
  return out
end
-- Explicit benchmark launcher only. Normal sessions always use the picker.
function LIMIT.mzBenchmark()
  if LIMIT.mzTried or test or S.state~='pick' then return end
  if LIMIT.mzRequested==nil then
    LIMIT.mzRequested=false
    for _,arg in ipairs(Engine.getStartingArgs() or {}) do
      if arg=='-mzKolkataBench02' then LIMIT.mzRequested=true end
    end
  end
  if not LIMIT.mzRequested then return end
  LIMIT.mzReady=LIMIT.mzReady or S.now+3
  if S.now>=LIMIT.mzReady then
    LIMIT.mzTried=true
    local ok,landed=pcall(M.devLand,22.51955,88.37610)
    log('I','mz02','Benchmark landing requested: '..tostring(ok and landed))
  end
end
