-- Local coordinates relative to the OSM station node. Geometry lives in one near tile.
function W.jadavpur(o,m,s,clear,take,ground)
  local g=o.geo
  if not (g and o.styles and o.styles.mzjadavpur_v06) then return end
  -- EarthNG EPSG:32645 source frame for the Kolkata pack, projected by coordinates.frame.
  if math.abs(g[3]-88.56318549)>.000001 or math.abs(g[4]-22.08010823)>.000001 then return end
  local X,Y=-20293.95446,45815.48963
  local r=s.rect
  if X<r[1] or X>=r[3] or Y<r[2] or Y>=r[4] then return end
  local function sign(t,row,x,y,z,w)
    local lo,hi=(row+.008)/4,(row+.992)/4
    m.polygon('hw_mzjadavpur_board',{t(x-w/2,y,z,.003,hi),t(x+w/2,y,z,.997,hi),
      t(x+w/2,y,z+w/4,.997,lo),t(x-w/2,y,z+w/4,.003,lo)},false)
  end
  local yaw=math.pi/2+.12
  local function base(dx,dy,angle,sites,label)
    local x,y=X+dx,Y+dy
    local z=ground(x,y)
    local t=SOLID.frame(x,y,z,angle)
    for _,v in ipairs(sites) do
      local p=t(v[1],0,0)
      local h=clear(p[1],p[2],v[2])
      if not h or math.abs(h-z)>.45 then return end
    end
    for _,v in ipairs(sites) do
      local p=t(v[1],0,0)
      take(label,p[1],p[2],v[2])
    end
    return t
  end
  local t=base(-3,3,yaw,{{-4.5,2.23},{-1.5,2.23},{1.5,2.23},{4.5,2.23}},'mz8bFoot')
  if t then
    local function b(c,...) box(m,t,c,...) end
    b(10,0,0,-.32,11.9,2.94,.47)
    b(6,0,0,.15,11.9,2.94,.08)
    for i=0,15 do b(i%2==0 and 11 or 14,(i-7.5)*.74,-1.48,-.13,.74,.06,.36) end
    for _,x in ipairs({-5.6,-1.9,1.9,5.6}) do
      b(11,x,1.08,.23,.15,.15,3.05)
      b(14,x,1.08,.23,.26,.26,.52)
      beam(m,t,11,{x,1.08,2.27},{x,-.89,3.21},.105)
      b(15,x,0,3.15,.12,3,.11)
    end
    for _,x in ipairs({-3.75,0,3.75}) do
      for _,k in ipairs({-1,1}) do b(10,x+k*1.16,.49,.23,.15,.51,.42) end
      b(11,x,.49,.65,3.24,.53,.095)
      for j=0,2 do b(11,x,.76,.84+j*.15,3.24,.08,.115) end
      b(14,x,1.1,1.46,3.51,.09,.88)
      sign(t,x==0 and 3 or 2,x,1.04,1.48,3.4)
    end
    b(11,0,0,3.25,12,3.1,.14)
    for j=-12,12 do b(15,j*.49,0,3.39,.045,3.08,.045) end
    b(14,0,-1.48,3.02,12,.14,.32)
    b(11,0,-1.56,3.04,12,.05,.09)
    b(15,0,-1.48,2.71,6.3,.2,1.61)
    sign(t,0,0,-1.59,2.74,6.2)
    local p=t(0,-1.37,0)
    sign(SOLID.frame(p[1],p[2],p[3],yaw+math.pi),0,0,-.011,2.74,6.2)
    mark(s.counts,'jadavpur8B')
    if log then log('I','mz06','Jadavpur canopy emitted') end
  end
  -- Raised traffic booth faces east towards the north-south approach.
  t=base(-2,-7,-.5+math.pi/2,{{0,1.88}},'mzBoothFoot')
  if t then
    local function b(c,...) box(m,t,c,...) end
    b(10,0,0,-.3,1.56,1.56,.49)
    b(14,0,0,.19,.65,.65,1.21)
    for i=0,2 do b(11,0,0,.23+i*.38,.67,.67,.18) end
    b(11,0,0,1.4,2.14,2.14,.18)
    b(14,0,0,1.58,1.86,1.86,.87)
    b(15,0,0,2.45,1.81,1.81,1.02)
    for _,v in ipairs({-.91,0,.91}) do
      for _,k in ipairs({-1,1}) do
        b(14,v,k*.91,2.45,.055,.055,1.04)
        if v==0 then b(14,k*.91,v,2.45,.055,.055,1.04) end
      end
    end
    b(11,0,0,3.47,2.43,2.43,.18)
    b(14,0,0,3.65,2.24,2.24,.09)
    local p=t(0,0,0)
    for i=0,3 do sign(SOLID.frame(p[1],p[2],p[3],math.pi/2*i-.5),1,0,-.943,1.8,1.81) end
    mark(s.counts,'trafficBooth')
    if log then log('I','mz06','Traffic booth emitted') end
  end
end
 


