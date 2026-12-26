-- Applied to one exposed wall per building, in the existing street kit's local frame.
function W.arch(o,m,a,b,len,z,H,tags,h,building,bins,asphalt)
  local s=o.wb4
  if not s.arch or s.arch[building] or s.used>=96 or len<4.6 or len>38 or H<2.7 or H>46
    or tags.name or tags.brand or tags.amenity or tags.historic or tags.religion or tags.e2r_part
    or tags['e2r:shape'] or tags['building:part'] or tags['facade:material'] or BLD.isMonument(tags) then return end
  local u=tags.building or 'yes'
  local shop=u=='commercial' or u=='retail' or u=='office' or (u=='yes' and s.urban and h%17==3)
  if not shop and u~='yes' and u~='residential' and u~='house' and u~='detached' and u~='apartments' then return end
  local x,y=(a[1]+b[1])/2,(a[2]+b[2])/2
  local r=s.rect
  if x<r[1]+1 or x>=r[3]-1 or y<r[2]+1 or y>=r[4]-1 then return end
  local cell=math.floor((x-r[1])/100)*5+math.floor((y-r[2])/100)
  if s.urban and (s.blocks[cell] or 0)>=5 then return end
  local dx,dy=(b[1]-a[1])/len,(b[2]-a[2])/len
  local rural=not shop and not s.urban and H<5.95
  if not rural and not BLD.street(bins,x+dy*5,y-dx*5,10) then return end
  local w=math.min(len-.48,rural and 8 or 18)
  local d=rural and 1.12 or .54
  local n=math.ceil(w/1.3)
  for i=0,n do
    local p=w*(i/n-.5)
    if ROADS.mzBlocked(asphalt,x+dy*d*.5+p*dx,y-dx*d*.5+p*dy,1) then return end
  end
  local t=SOLID.frame(x,y,z,math.atan2(dy,dx))
  local c=({1,13,14,9})[1+h%4]
  local accent=({2,3,7,15,5})[1+math.floor(h/7)%5]
  local function slab(col,y0,z0,depth,thick) box(m,t,col,0,y0,z0,w,depth,thick) end
  local function posts(col,y0,z0,high,size)
    for _,k in ipairs({-1,1}) do box(m,t,col,k*(w/2-.14),y0,z0,size,size,high) end
  end
  local kind
  if rural then
    kind='veranda'
    local e=math.min(2.64,H-.22)
    posts(5,-.96,0,e,.13)
    slab(5,-.96,e-.16,.14,.16)
    local roof=h%2==0 and 12 or 10
    for _,side in ipairs({1,-1}) do
      local a1,b1=side*w/2,-side*w/2
      m.polygon(paint,{t(a1,-1.12,e,(roof+.5)/16,.5),t(b1,-1.12,e,(roof+.5)/16,.5),
        t(b1,0,e+.21,(roof+.5)/16,.5),t(a1,0,e+.21,(roof+.5)/16,.5)},false)
    end
    slab(roof,-1.07,e-.07,.09,.08)
    for _,k in ipairs({-1,1}) do
      local p=k*(w/2-.14)
      beam(m,t,5,{p,-.96,e-.52},{p-k*.44,-.96,e-.1},.08)
    end
  elseif shop then
    kind='market'
    posts(10,-.1,0,H,.2)
    local e=math.min(H-.17,3.55)
    slab(accent,-.25,e,.5,.15)
    if H>4.4 then slab(c,-.11,H-.28,.22,.24) end
    if H>6 then
      for i=-2,2 do box(m,t,accent,i*w*.16,-.15,3.86,.108,.3,H-4.18) end
    end
  elseif H>=9 or (H>=6 and h%3==1) or u=='apartments' and H>=6 then
    kind='flats'
    posts(c,-.12,0,H,.24)
    local floors=math.min(14,math.floor(H/3+.5))
    for i=1,floors do
      local top=H*i/floors
      if i==floors or top>6 or h%3~=1 then
        slab(i==floors and accent or c,-.24,top-.24,.48,.135)
      end
    end
    for _,k in ipairs({-1,1}) do box(m,t,accent,k*(w/2-.35),-.1,.24,.12,.2,H-.28) end
  else
    kind='paraHouse'
    posts(c,-.11,0,H-.12,.22)
    slab(c,-.19,H-.22,.38,.16)
    slab(accent,-.13,H-.39,.26,.09)
    for _,k in ipairs({-1,1}) do
      local p=k*(w/2-.16)
      for _,v in ipairs({.18,H-.59}) do box(m,t,accent,p,-.15,v,.32,.3,.18) end
    end
    if H>6.4 and h%3~=1 then slab(c,-.18,H*.5-.12,.36,.13) end
  end
  s.blocks[cell]=(s.blocks[cell] or 0)+1
  s.used=s.used+1
  s.arch[building]=kind
  mark(s.counts,kind)
end

