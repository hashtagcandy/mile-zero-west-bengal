-- Regional style selector. Respect the player's house overrides and mapped materials.
function BLD.bengal(options,lists,rect)
  if not (options.mzWB and options.styles and options.styles.mzb_para and BLD.hsNow) then return end
  local n=0
  for _,b in ipairs(lists.buildings) do
    local p=b.rings and b.rings[1] and b.rings[1][1]
    if p and p[1]>=rect[1] and p[1]<rect[3] and p[2]>=rect[2] and p[2]<rect[4] then n=n+1 end
  end
  local lon,lat=BLD.lonlat(options.geo,(rect[1]+rect[3])/2,(rect[2]+rect[4])/2)
  local metro=((lon-88.36)/.135)^2+((lat-22.57)/.195)^2<1
  local mix
  if metro or n>=180 then mix='mzb_para 6 mzb_terrace 3 mzb_brick 1'
  elseif n>=55 then mix='mzb_terrace 4 mzb_brick 3 mzb_para 2 mzb_courtyard 2'
  elseif lat<22.28 and lon>88.05 then mix='mzb_delta 6 mzb_courtyard 2 mzb_brick 1'
  elseif lon<87.48 then mix='mzb_laterite 5 mzb_courtyard 3 mzb_brick 2'
  else mix='mzb_courtyard 5 mzb_brick 2 mzb_delta 2 mzb_terrace 1' end
  if not options.houseStyle and not options.houseCountry then BLD.hsNow.region={any=mix} end
  BLD.hsNow.bengal=true
  BLD.hsNow.tanks=0
  if not options.far and not options.horizon then BLD.mzIndex(BLD.hsNow,lists.points) end
  options.mzStripe=metro or n>=55
end

-- Keep names, branded businesses and fuel stations. Use category labels for plain shops.
BLD.mzTrades={[33]=0,[68]=1,[70]=2,[64]=3,[65]=4,[66]=5,[69]=6}
function BLD.mzBoard(scene,a,b,len,mid,width,lo,hi,cell,info)
  if not (BLD.hsNow and BLD.hsNow.bengal) or info.name or info.plain then return false end
  local row=info.row or BLD.mzTrades[cell]
  if info.shop=='books' or info.shop=='stationery' then row=7 end
  if not row or width<2.1 or hi-lo<.5 or info.class==4 then return false end
  local r=math.min(width*.47,(hi-lo)*1.94,3.5)
  local z=(hi+lo)*.5
  local function p(x,h,u,v) return wallPoint(a,b,len,mid+x,.125,z+h,u,(row+v)/8) end
  scene.polygon('hw_mzb_signs',{p(-r,-r*.25,.005,.99),p(r,-r*.25,.995,.99),
    p(r,r*.25,.995,.01),p(-r,r*.25,.005,.01)},false)
  return true
end

-- Small rooftop tanks are visual only. Keep an edge setback, reject courtyards.
function BLD.mzTank(scene,rings,roof,h)
  local scope=BLD.hsNow
  if not scope or not scope.bengal or h%5~=0 or scope.tanks>=16 or #rings~=1 then return end
  local pts=rings[1]
  local x,y=0,0
  for _,v in ipairs(pts) do x=x+v[1];y=y+v[2] end
  x,y=x/#pts,y/#pts
  if not inside(rings,x,y) then return end
  for i,p in ipairs(pts) do if segDistance(x,y,p,pts[i%#pts+1])<1.35 then return end end
  scope.tanks=scope.tanks+1
  local function point(k,r,z)
    local angle=k*math.pi/4
    return {x+math.cos(angle)*r,y+math.sin(angle)*r,roof+z,k/8,z}
  end
  local cap={}
  for i=0,7 do
    scene.polygon('hw_mzb_tank',{point(i,.61,0),point(i+1,.61,0),point(i+1,.61,1.2),point(i,.61,1.2)},false)
    scene.polygon('hw_mzb_tank',{point(i,.61,1.2),point(i+1,.61,1.2),point(i+1,.4,1.34),point(i,.4,1.34)},false)
    cap[i+1]=point(i,.4,1.34)
  end
  scene.polygon('hw_mzb_tank',cap,false)
end
-- A bilingual secondary panel on taller shop walls above the normal fascia.
-- A shop must be inside this exact footprint. Never snap to a different building.
BLD.mzType={convenience=0,general=0,grocery=0,food=0,pharmacy=1,cafe=2,fast_food=2,
  car_repair=3,tyres=4,car_wash=5,bank=6,books=7,stationery=7}
function BLD.mzIndex(scope,points)
  scope.panels={}
  for _,poi in ipairs(points) do
    local t=poi.tags or NONE
    local row=BLD.mzType[t.shop] or BLD.mzType[t.amenity]
    local p=poi.pos
    if row and p and not t.e2r_brand and not t.brand and not t.e2r_in then
      local key=floor(p[1]/100)*65536+floor(p[2]/100)
      local bin=scope.panels[key] or {}
      bin[#bin+1]={p,row}
      scope.panels[key]=bin
    end
  end
end
function BLD.mzPlaque(scene,rings,box,base,height,bins)
  local zone=BLD.hsNow
  if not zone or not zone.panels or height<5.6 then return end
  for ix=floor(box[1]/100),floor(box[3]/100) do
    for iy=floor(box[2]/100),floor(box[4]/100) do
      for _,rec in ipairs(zone.panels[ix*65536+iy] or NONE) do
        local p=rec[1]
        if inBox(box,p[1],p[2]) and inside(rings,p[1],p[2]) then
          local ring=BLD.orient(rings[1],rings)
          local best=math.huge
          local side
          for k,a in ipairs(ring) do
            local b=ring[k%#ring+1]
            local len=math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2)
            if len>3.5 then
              local d,t=segDistance(p[1],p[2],a,b)
              local s=math.min(len-1.65,math.max(1.65,t))
              local q=wallPoint(a,b,len,s,5,0)
              if d<best and BLD.street(bins,q[1],q[2],14) then best,side=d,{a,b,len,s} end
            end
          end
          if side then
            BLD.mzBoard(scene,side[1],side[2],side[3],side[4],3.2,base+4.16,base+4.94,nil,{row=rec[2]})
            return
          end
        end
      end
    end
  end
end
