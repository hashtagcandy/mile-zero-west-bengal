  if options.wb4 and (options.propSpacing or 0)>0 then
    local s=options.wb4
    local function free(x,y,rad)
      if ROADS.mzBlocked(asphaltBins,x,y,rad+.25) or ROADS.waterAt(x,y) then return end
      for _,v in ipairs(lists.buildings) do
        local q=ringBounds(v.rings)
        if x>=q[1]-rad and x<=q[3]+rad and y>=q[2]-rad and y<=q[4]+rad
           and (inside(v.rings,x,y) or nearEdge(v.rings,x,y,rad)) then return end
      end
      return ground(x,y)
    end
    local function register(kind,x,y,rad)
      scene.streetReservations=scene.streetReservations or {}
      YARD.reserve(scene.streetReservations,{x-.01,y},{x+.01,y},rad+.55)
      s.sites[#s.sites+1]={x,y,rad}
      s.counts[kind]=(s.counts[kind] or 0)+1
      if options.mzAudit then options.mzAudit(kind,x,y,rad,ROADS.mzBlocked(asphaltBins,x,y,rad+.25)) end
    end
    BLD.mz4.jadavpur(options,sceneDecor,s,free,register,ground)
  end
