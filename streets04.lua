-- Original procedural street kit. Local X follows the frontage and -Y faces the road.
do
local W={}
BLD.mz4=W
local paint,ink='hw_mzstreet_paint','hw_mzstreet_boards'
local function box(m,t,c,x,y,z,w,d,h)
  SOLID.box(m,paint,c,t,x-w/2,y-d/2,z,x+w/2,y+d/2,z+h)
end
local function beam(m,t,c,a,b,w) SOLID.beam(m,paint,c,t,a,b,w) end
local function panel(m,t,row,x,y,z,w,h)
  local u,v=(row+.015)/16,(row+.985)/16
  m.polygon(ink,{t(x-w/2,y,z,.004,v),t(x+w/2,y,z,.996,v),t(x+w/2,y,z+h,.996,u),t(x-w/2,y,z+h,.004,u)},false)
end
local function mark(s,k) s[k]=(s[k] or 0)+1 end
local function canopy(m,t,y,z,w,d)
  box(m,t,15,0,y,z,w,d,.075)
  panel(m,t,14,0,y-d/2-.008,z-.20,w,.28)
  for _,x in ipairs({-.45*w,.45*w}) do beam(m,t,15,{x,y+d*.4,z-.54},{x,y-d*.42,z},.045) end
end
function W.balcony(m,t,h)
  local c=h%2==0 and 13 or 1
  box(m,t,c,0,-.43,3.04,3.38,.94,.16)
  box(m,t,15,0,-.86,4.09,3.32,.07,.07)
  for i=-5,5 do box(m,t,2,i*.32,-.86,3.19,.036,.04,.91) end
  for _,x in ipairs({-1.6,1.6}) do
    box(m,t,15,x,-.44,4.09,.06,.86,.07)
    box(m,t,c,x,-.81,3.19,.12,.12,2.42)
  end
  box(m,t,c,0,-.45,5.6,3.53,1,.11)
  box(m,t,3,.94,-.61,3.2,.7,.32,.28)
  box(m,t,7,.94,-.61,3.48,.63,.27,.20)
end
function W.front(m,t,h,row)
  local c=h%2==0 and 2 or 3
  box(m,t,0,0,-.065,0,3.35,.15,2.45)
  panel(m,t,h%3==0 and 15 or 12+h%2,0,-.15,.07,3.06,2.36)
  for _,x in ipairs({-1.62,1.62}) do box(m,t,c,x,-.12,0,.14,.21,2.55) end
  box(m,t,15,0,-.17,2.47,3.51,.33,.86)
  panel(m,t,row,0,-.34,2.48,3.48,.84)
  canopy(m,t,-.54,2.43,3.54,1.04)
end
function W.kiosk(m,t,h)
  local c=h%2==0 and 7 or 2
  box(m,t,10,0,0,-.22,3.24,1.9,.35)
  box(m,t,c,0,.73,.12,3,.12,2.32)
  for _,x in ipairs({-1.44,1.44}) do
    box(m,t,5,x,0,.12,.08,1.48,1.02)
    box(m,t,c,x,-.73,.15,.08,.08,2.3)
  end
  box(m,t,12,0,-.52,.12,2.86,.42,.9)
  box(m,t,1,0,-.52,1,3,.57,.09)
  box(m,t,5,0,.48,1.38,2.68,.37,.07)
  for i=-3,3 do
    local z=1.45
    box(m,t,({4,1,3,13})[(i+3)%4+1],i*.34,.47,z,.23,.23,.32)
    box(m,t,0,i*.34,.47,z+.32,.24,.24,.05)
  end
  box(m,t,6,-.88,-.54,1.09,.39,.36,.31)
  box(m,t,0,-.88,-.54,1.40,.32,.32,.055)
  beam(m,t,6,{-.7,-.54,1.19},{-.48,-.54,1.43},.08)
  for k=1,4 do box(m,t,12,.1+k*.17,-.63,1.09,.105,.1,.13) end
  canopy(m,t,-.09,2.44,3.46,2.13)
  box(m,t,c,0,-.92,2.52,3.32,.12,.81)
  panel(m,t,h%2==0 and 0 or 2,0,-.99,2.53,3.28,.79)
end
function W.stand(m,t,row)
  local c=row==4 and 7 or 11
  for _,x in ipairs({-1.63,1.63}) do
    box(m,t,c,x,.48,-.24,.13,.13,2.82)
    box(m,t,6,x,.48,-.25,.31,.31,.52)
    beam(m,t,c,{x,.48,1.96},{x,-.56,2.52},.07)
    box(m,t,0,x*.74,.08,-.12,.07,.46,.61)
  end
  box(m,t,5,0,.08,.48,3.16,.5,.1)
  box(m,t,c,0,.46,.69,3.33,.07,.37)
  box(m,t,c,0,-.14,2.49,3.8,1.76,.14)
  box(m,t,1,0,-.96,2.05,3.7,.12,.56)
  panel(m,t,row,0,-1.03,2.05,2.3,.56)
end
function W.wall(m,t,h)
  for _,x in ipairs({-2.93,-1.21,1.21,2.93}) do
    box(m,t,12,x,0,-.26,.23,.29,2.25)
    box(m,t,1,x,0,1.99,.33,.4,.09)
  end
  for _,x in ipairs({-2.07,2.07}) do
    box(m,t,1,x,0,-.25,1.54,.19,1.87)
    box(m,t,3,x,0,1.62,1.59,.26,.08)
    panel(m,t,9+((h+(x>0 and 1 or 0))%3),x,-.103,.75,1.47,.47)
  end
  for _,z in ipairs({.13,1.42,1.66}) do box(m,t,0,0,0,z,2.4,.08,.07) end
  for i=-6,6 do box(m,t,7,i*.17,0,.05,.045,.05,1.78) end
end
function W.drain(m,t)
  box(m,t,0,0,0,-.06,3.9,.55,.08)
  for _,y in ipairs({-.31,.31}) do box(m,t,6,0,y,-.17,4,.13,.26) end
  for i=-9,9 do box(m,t,10,i*.20,0,.025,.085,.54,.04) end
end
function W.pole(m,t)
  box(m,t,6,0,0,-.35,.19,.19,7.46)
  box(m,t,10,0,0,-.35,.32,.32,.86)
  for i=0,3 do box(m,t,i%2==0 and 14 or 11,0,0,.51+i*.21,.2,.2,.21) end
  box(m,t,15,0,0,6.73,.14,1.44,.11)
  for _,y in ipairs({-.56,.56}) do box(m,t,7,0,y,6.84,.11,.12,.21) end
  box(m,t,15,0,-.17,2.26,.39,.19,.55)
  box(m,t,4,0,-.275,2.48,.21,.02,.15)
end
function W.wire(m,x,y,z,x1,y1,z1)
  local dx,dy=x1-x,y1-y
  local len=math.sqrt(dx*dx+dy*dy)
  local t=SOLID.frame(x,y,z,math.atan2(dy,dx))
  for _,v in ipairs({-.56,.56}) do
    local a={0,v,7.05}
    for i=1,6 do
      local f=i/6
      local b={len*f,v,7.05+(z1-z)*f-2.5*f*(1-f)}
      beam(m,t,0,a,b,.032);a=b
    end
  end
end
function W.plant(m,t,h,coconut)
  local tall=coconut and 6.9+h%4 or 2.2+(h%5)*.19
  SOLID.prism(m,paint,coconut and 5 or 8,t,7,-.21,tall,coconut and .22 or .14,.09)
  local n=coconut and 11 or 8
  for i=1,n do
    local a=i*2.4+h
    local x,y=math.cos(a),math.sin(a)
    local len=(coconut and 3.1 or 1.62)*(.72+i/n*.32)
    local w=coconut and .29 or .34
    local z=tall+.6+i%3*.23
    local p={0,0,tall-.1}
    local l={x*len*.54-y*w,y*len*.54+x*w,z-.16}
    local r={x*len*.54+y*w,y*len*.54-x*w,z-.16}
    local q={x*len*.57,y*len*.57,z}
    local tip={x*len,y*len,tall-.76+(i%4)*.47}
    for _,v in ipairs({{p,r,q},{q,r,tip},{q,tip,l},{p,q,l}}) do
      SOLID.face(m,paint,i%2==0 and 7 or 8,t,v)
      SOLID.face(m,paint,7,t,{v[3],v[2],v[1]})
    end
  end
  if coconut then
    for i=0,2 do box(m,t,9,math.sin(i*2)*.18,math.cos(i*2)*.18,tall-.31,.23,.22,.26) end
  end
end

function W.start(o,rect)
  if o.mzWB and not o.far and not o.horizon and o.styles and o.styles.mzstreet_v04 then
    o.wb4={rect=rect,counts={},fronts={},sites={},urban=o.mzStripe}
    W.last=o.wb4.counts
  end
end
function W.facade(o,m,a,b,len,z,height,tags,h,building,bins,asphalt)
  local s=o.wb4
  if not s or len<4.2 or height<3.6 or tags.e2r_part or tags['e2r:shape'] or tags.amenity or tags.shop or tags.office or tags.name or tags.brand or BLD.isMonument(tags) then return end
  local u=tags.building or 'yes'
  if u~='yes' and u~='house' and u~='apartments' and u~='residential' and u~='retail' and u~='commercial' then return end
  if s.fronts[building] then return end
  local r=s.rect
  local x,y=(a[1]+b[1])/2,(a[2]+b[2])/2
  if x<r[1]+2 or x>=r[3]-2 or y<r[2]+2 or y>=r[4]-2 then return end
  local retail=u=='commercial' or u=='retail' or (u=='yes' and h%17==3 and s.urban)
  local balcony=height>=5.95 and h%3==1
  if not (retail or balcony) then return end
  local dx,dy=(b[1]-a[1])/len,(b[2]-a[2])/len
  if not BLD.street(bins,x+dy*5,y-dx*5,8) then return end
  for i=-1,1 do
    if ROADS.mzBlocked(asphalt,x+dy*.6+i*1.75*dx,y-dx*.6+i*1.75*dy,1.15) then return end
  end
  local t=SOLID.frame(x,y,z,math.atan2(dy,dx))
  if retail and (s.counts.shops or 0)<18 then
    W.front(m,t,h,math.floor(h/17)%4);mark(s.counts,'shops')
  elseif balcony and (s.counts.balconies or 0)<32 then
    W.balcony(m,t,h);mark(s.counts,'balconies')
  else return end
  s.fronts[building]=true
end
function W.petrol(m,a,b,len,lo,hi)
  if not (BLD.hsNow and BLD.hsNow.wb4) or len<6 or hi-lo<.38 then return false end
  local t=SOLID.frame((a[1]+b[1])*.5,(a[2]+b[2])*.5,lo,math.atan2(b[2]-a[2],b[1]-a[1]))
  local h=math.min(1,hi-lo-.06)
  panel(m,t,6,0,-.06,.04,h*4,h)
  mark(BLD.hsNow.wb4.counts,'fuelBoards')
  return true
end

function W.street(o,scene,m,strips,lists,blocked,ground,asphalt,pause,bin)
  local s=o.wb4
  if not s or (o.propSpacing or 0)<=0 then return end
  local r,c=s.rect,s.counts
  scene.streetReservations=scene.streetReservations or {}
  local reserve=scene.streetReservations
  local quiet=m.hooks.quiet
  m.hooks.quiet=true
  local function fits(x,y,pad)
    return x>=r[1]+pad and x<r[3]-pad and y>=r[2]+pad and y<r[4]-pad
  end
  local function clear(x,y,rad)
    if not fits(x,y,rad+.25) or ROADS.mzBlocked(asphalt,x,y,rad+.45)
       or blocked(x,y,rad+.4,rad+.25,false) or ROADS.waterAt(x,y) then return end
    for _,v in ipairs(s.sites) do
      if (x-v[1])^2+(y-v[2])^2<(rad+v[3]+.32)^2 then return end
    end
    local z=ground(x,y)
    for i=0,7 do
      local a=i*math.pi/4
      local u,v=x+rad*math.cos(a),y+rad*math.sin(a)
      if math.abs(ground(u,v)-z)>.24 or VEG.streetBlocked(reserve,u,v) or ROADS.waterAt(u,v) then return end
    end
    return z
  end
  local function take(kind,x,y,rad)
    YARD.reserve(reserve,{x-.01,y},{x+.01,y},rad+.55)
    s.sites[#s.sites+1]={x,y,rad}
    mark(c,kind)
    if o.mzAudit then o.mzAudit(kind,x,y,rad,ROADS.mzBlocked(asphalt,x,y,rad+.45)) end
  end
  local function plant(x,y,h,bank)
    if (c.palms or 0)+(c.banana or 0)>=20 or o.maxTrees==0 then return end
    local coconut=h%3==0
    local radius=coconut and 2.9 or 1.7
    local z=clear(x,y,radius)
    if z then
      W.plant(m,SOLID.frame(x,y,z,h%6),h,coconut)
      if bank and not c.pondBoard then
        box(m,SOLID.frame(x,y,z,0),5,0,-.35,-.18,.075,.09,1.5)
        panel(m,SOLID.frame(x,y,z,0),8,0,-.41,.96,1.52,.38)
        mark(c,'pondBoard')
      end
      take(coconut and 'palms' or 'banana',x,y,radius)
    end
  end
  -- Use existing shorelines, never create water or change the terrain.
  for _,area in ipairs(lists.areas) do
    if area.kind=='water' and area.rings and area.rings[1] then
      local pts=area.rings[1]
      for i=1,#pts,math.max(1,math.ceil(#pts/6)) do
        local a,b=pts[i],pts[i%#pts+1]
        local dx,dy=b[1]-a[1],b[2]-a[2]
        local l=math.sqrt(dx*dx+dy*dy)
        if l>1 and fits(a[1],a[2],1) then
          for sign=-1,1,2 do
            local x,y=a[1]-sign*dy/l*4.4,a[2]+sign*dx/l*4.4
            if not inside(area.rings,x,y) then plant(x,y,i,true);break end
          end
        end
      end
    end
  end
  local function settled(x,y,dist)
    for a=floor((x-dist)/50),floor((x+dist)/50) do
      for b=floor((y-dist)/50),floor((y+dist)/50) do
        for _,v in ipairs(bin.blockers[(a+32768)*65536+b+32768] or NONE) do
          if v.wall then
            local k=v.bounds
            if math.max(k[1]-x,0,x-k[3])^2 + math.max(k[2]-y,0,y-k[4])^2<=dist*dist then return true end
          end
        end
      end
    end
    return false
  end
  local candidates={}
  for j,strip in ipairs(strips) do
    local tags=strip.tags or NONE
    local way=tags.highway
    if strip.surface and strip.hw>=1.5 and strip.hw<=12 and not tags.bridge and not tags.tunnel
       and way~='motorway' and way~='motorway_link' and way~='service' and way~='track' then
      local pts=strip.points
      for k=1,#pts-1 do
        local a,b=pts[k],pts[k+1]
        local dx,dy=b[1]-a[1],b[2]-a[2]
        local l=math.sqrt(dx*dx+dy*dy)
        if l>4 and BOX.segment(r,a,b,strip.hw+10) then
          local n=math.max(1,math.floor(l/24))
          for f=1,n do
            local x,y=a[1]+dx*(f-.5)/n,a[2]+dy*(f-.5)/n
            local h=hash('mz4:'..floor(x*2)..'/'..floor(y*2))
            if l>=12 or h%4==0 then
              candidates[#candidates+1]={x=x,y=y,dx=dx/l,dy=dy/l,hw=strip.hw,h=h,l=l}
            end
          end
        end
      end
    end
    if j%64==0 then pause() end
  end
  table.sort(candidates,function(a,b) return a.h<b.h end)
  local previous={}
  local radii={tea=2.2,stands=2.3,gates=3.35,drains=2.15,poles=.48}
  local caps=s.urban and {tea=5,stands=3,gates=6,drains=10,poles=28}
    or {tea=2,stands=1,gates=3,drains=4,poles=18}
  local kinds={'poles','tea','gates','plant','drains','poles','stands','plant','drains','poles'}
  local function polePair(x,y,z,ux,uy)
    if #previous+2>caps.poles then return end
    for _,length in ipairs({24,-24,18,-18}) do
      local a,b=x+ux*length,y+uy*length
      if ROADS.mzBlocked(asphalt,a,b,3.6) then
        local top=clear(a,b,.48)
        if top and math.abs(top-z)<1.25 then
          local ok=true
          for _,q in ipairs(previous) do if (q.x-a)^2+(q.y-b)^2<14^2 then ok=false end end
          for k=1,8 do
            local f=k/9
            local u,v=x+ux*length*f,y+uy*length*f
            if blocked(u,v,.12,.7,true) or ROADS.mzBlocked(asphalt,u,v,.8) or ground(u,v)>z+1 then ok=false;break end
          end
          if ok then
            W.pole(m,SOLID.frame(a,b,top,math.atan2(uy,ux)))
            take('poles',a,b,.48)
            previous[#previous+1]={x=a,y=b,z=top,ux=ux,uy=uy}
            return
          end
        end
      end
    end
  end
  for j=1,math.min(480,#candidates) do
    local v=candidates[j]
    local h=v.h
    local kind=kinds[floor(h/13)%#kinds+1]
    if kind=='stands' and not s.urban and h%2==0 then kind='plant' end
    local rad=radii[kind] or 2
    if (c[kind] or 0)<(caps[kind] or 20) then
      for flip=1,2 do
        local sign=(h%2==0 and 1 or -1)*(flip==1 and 1 or -1)
        local ux,uy=sign*v.dx,sign*v.dy
        local d=v.hw+(kind=='drains' and 2.85 or kind=='poles' and 2.55 or rad+2.35)
        local x,y=v.x-uy*d,v.y+ux*d
        if kind=='plant' then plant(x,y,h); break end
        local plausible=kind=='poles' or (kind=='gates' and settled(x-uy*5,y+ux*5,5.5))
          or (kind=='drains' and settled(x,y,12)) or ((kind=='tea' or kind=='stands') and settled(x,y,24))
        local z=plausible and clear(x,y,rad)
        if z then
          local t=SOLID.frame(x,y,z,math.atan2(uy,ux))
          local ok=true
          if kind=='poles' then
            for _,p in ipairs(previous) do if (p.x-x)^2+(p.y-y)^2<14^2 then ok=false;break end end
          end
          if ok then
            if kind=='poles' then
              polePair(x,y,z,ux,uy)
              W.pole(m,t)
              if not c.slowBoard and settled(x,y,20) then
                panel(m,t,7,0,-.14,3.08,1.7,.44);mark(c,'slowBoard')
              end
              previous[#previous+1]={x=x,y=y,z=z,ux=ux,uy=uy}
            elseif kind=='tea' then W.kiosk(m,t,h)
            elseif kind=='gates' then W.wall(m,t,h)
            elseif kind=='drains' then W.drain(m,t)
            elseif kind=='stands' then W.stand(m,t,h%2==0 and 4 or 5) end
            take(kind,x,y,rad)
            break
          end
        end
      end
    end
    if j%24==0 then pause() end
  end
  for i,p in ipairs(previous) do
    local best,dist=nil,52
    for j,q in ipairs(previous) do
      local dx,dy=q.x-p.x,q.y-p.y
      local l=math.sqrt(dx*dx+dy*dy)
      if j>i and l<dist and not q.incoming and math.abs(dx*p.ux+dy*p.uy)>.957*l and math.abs(p.ux*q.ux+p.uy*q.uy)>.94 and math.abs(q.z-p.z)<1.4 then
        local ok=true
        for k=1,math.ceil(l/2)-1 do
          local a=k/math.ceil(l/2)
          local x,y=p.x+a*dx,p.y+a*dy
          if ROADS.mzBlocked(asphalt,x,y,.58) or ground(x,y)>p.z+1 or (k>1 and a<.94 and blocked(x,y,.2,.65,true)) then ok=false; break end
        end
        if ok then dist,best=l,q end
      end
    end
    if best then
      W.wire(m,p.x,p.y,p.z,best.x,best.y,best.z); best.incoming=true;mark(c,'wireSpans')
    end
  end
  m.hooks.quiet=quiet
end
end
