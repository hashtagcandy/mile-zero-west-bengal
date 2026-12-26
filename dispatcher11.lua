-- Regional dispatcher. Project once into the southern map frame and search adjacent 180 m squares.
local D={people={},nextScan=0}
local hx,hy=-20293.95446,45815.48963
local function index()
  if D.cells then return end
  local raw=jsonReadFile('/art/milezero11/city.json')
  assert(raw and raw.walks and raw.buses,'Missing Kolkata service data')
  local cells={}
  local function add(x,y,item)
    local k=math.floor(x/180)*10000+math.floor(y/180)
    local cell=cells[k] or {}
    cells[k]=cell;cell[#cell+1]=item
  end
  for id,r in ipairs(raw.buses) do
    r.id=id;r.mapped=id<=raw.mapped
    add(r[1][1],r[1][2],r)
  end
  for id,w in ipairs(raw.walks) do
    w.walk=id
    add((w[1]+w[3])/2,(w[2]+w[4])/2,w)
  end
  D.cells=cells
  log('I','mz11',string.format('Kolkata loaded %d corridors, %d footways',#raw.buses,#raw.walks))
end
local function drop()
  if D.bus then D.bus.clear();D.bus=nil end
  for _,p in pairs(D.people) do p.clear() end
  D.people={};D.nextScan=0
end
function D.clear()
  drop();D.origin=nil;D.failed=nil
end
local function scan(x,y,dx,dy,z)
  local candidates={}
  local best,score=nil,1e9
  for i=math.floor(x/180)-1,math.floor(x/180)+1 do
    for j=math.floor(y/180)-1,math.floor(y/180)+1 do
      for _,r in ipairs(D.cells[i*10000+j] or {}) do
        if r.walk then
          local dist=(x-(r[1]+r[3])*.5)^2+(y-(r[2]+r[4])*.5)^2
          if dist<110^2 and not D.people[r.walk] then candidates[#candidates+1]={r,dist} end
        elseif not D.bus then
          local dist=(x-r[1][1])^2+(y-r[1][2])^2
          local rank=dist-(r.mapped and 3500 or 0)-r[2]*2500
          if dist<137^2 and rank<score then best,score=r,rank end
        end
      end
    end
  end
  local count=0
  for id,p in pairs(D.people) do
    if (x-p.x)^2+(y-p.y)^2>137^2 then p.clear();D.people[id]=nil
    else count=count+1 end
  end
  table.sort(candidates,function(a,b) return a[2]<b[2] end)
  for _,entry in ipairs(candidates) do
    if count>=6 then break end
    local w=entry[1]
    local p=makeContext(nil,dx,dy,w)
    D.people[w.walk]=p
    p.start(z);count=count+1
  end
  if best then
    D.bus=makeContext(best,dx,dy)
    D.bus.start(z)
    log('I','mz11',string.format('Corridor %d %s boarding=%d walkers=%d',best.id,best[3],best[2],count))
  end
  if count~=D.count then
    D.count=count;log('I','mz11','Active nearby walkers '..count)
  end
end
local function update(native,dt)
  local v=getPlayerVehicle(0)
  local p=v and v:getPosition()
  if not p then drop();return end
  D.nextScan=D.nextScan-dt
  if D.nextScan<=0 then
    local ox,oy=native.localPoint(22.49566,88.37056)
    if not ox then drop();return end
    local dx,dy=ox-hx,oy-hy
    if not ((math.abs(dx)<.6 and math.abs(dy)<.6) or
      (math.abs(dx-10232)<.6 and math.abs(dy+116127)<.6)) then drop();D.nextScan=1;return end
    if D.origin~=ox then drop();D.origin=ox end
    local x,y=p.x-dx,p.y-dy
    local home=(x-hx)^2+(y-hy)^2
    if home<128^2 or (D.bus and D.bus.home and home<155^2) then
      if not D.bus or not D.bus.home then
        drop();D.bus=makeContext(nil,dx,dy);D.bus.start(p.z)
      end
    else
      if D.bus and (D.bus.home or (x-D.bus.x)^2+(y-D.bus.y)^2>185^2) then
        D.bus.clear();D.bus=nil
      end
      if x>-32300 and x<-9000 and y>39000 and y<70000 then
        index();scan(x,y,dx,dy,p.z)
      else drop() end
    end
    D.nextScan=.65
  end
  if D.bus then
    local b=D.bus.buses[1]
    if not b.report or b.time>b.report then
      b.report=b.time+10
      local x,y=D.bus.route(D.bus.stop-62)
      log('I','mz11',string.format('Bus %s t=%.2f dt=%.4f player offset %.1f %.1f spawn offset %.1f %.1f',b.phase,b.time,dt,p.x-D.bus.x-(D.origin-hx),p.y-D.bus.y-(D.origin-hx>5000 and -116127 or 0),x,y))
    end
    D.bus.step(dt)
  end
  for _,walker in pairs(D.people) do walker.step(dt) end
end
function D.tick(active,native,dt)
  if not active then
    if D.origin or D.failed then D.clear() end
  elseif not D.failed then
    local ok,err=pcall(update,native,math.max(0,math.min(dt or 0,.1)))
    if not ok then drop();D.failed=true;log('E','mz11',tostring(err)) end
  end
end
function D.signals(fl,n) return n end
D.makeContext=makeContext
return D

