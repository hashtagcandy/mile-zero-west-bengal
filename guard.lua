-- Limit changes to the footprint of the installed southern Bengal packs.
function M.mzProfile(o,i,j)
  if not o or not o.geo or not o.geo[8] then return o end
  if o.geo.tour then return o end
  -- Match the four Eastern Zone source frames, including their neighbouring cells.
  local origin=math.floor(o.geo[3]*10000+.5)
  if origin~=885632 and origin~=875325 and origin~=875618 and origin~=884752 then return o end
  local size=o.tileSize or 500
  local lon,lat=BLD.lonlat(o.geo,(i+.5)*size,(j+.5)*size)
  if lon<87.04 or lon>89.10 or lat<21.53 or lat>23.68 then return o end
  local t={}
  for k,v in pairs(o) do t[k]=v end
  t.mzWB=true
  t.maxTrees=math.min(t.maxTrees or 800,300)
  t.maxFarTrees=math.min(t.maxFarTrees or 267,70)
  t.maxGrass=math.min(t.maxGrass or 4000,1100)
  t.forestSpacing=math.max(t.forestSpacing or 5,8)
  t.groundSpacing=math.max(t.groundSpacing or 6,12)
  if (t.propSpacing or 0)>0 then t.propSpacing=math.max(24,t.propSpacing) end
  t.deepTrees=0
  t.fill=false
  t.yard=false
  t.streetBitsShare=math.min(t.streetBitsShare or 1,.4)
  t.detail=math.min(t.detail or 50,35)
  return t
end

-- Query the existing grid, including adjoining bins when a footprint crosses an edge.
function M.mzBlocked(bins,x,y,r)
  if ROADS.onAsphaltIn(bins,x,y) then return true end
  for by=floor((y-r)/ABIN),floor((y+r)/ABIN) do
    for bx=floor((x-r)/ABIN),floor((x+r)/ABIN) do
      local bin=bins[(bx+32768)*65536+by+32768]
      if bin then
        for _,e in ipairs(bin) do
          local b=e.bounds
          if not e.deck and x+r>=b[1] and x-r<=b[3] and y+r>=b[2] and y-r<=b[4] then
            local p=e.poly
            for k=1,#p do
              if segDistance(x,y,p[k],p[k%#p+1])<=r then return true end
            end
          end
        end
      end
    end
  end
  return false
end

function M.mzShelter(bins,x,y,ux,uy)
  for d=-3,3 do
    if M.mzBlocked(bins,x+d*ux,y+d*uy,2.1) then return true end
  end
  return false
end

