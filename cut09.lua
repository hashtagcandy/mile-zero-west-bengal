    -- Clip the left side of the moving bus shell around both entrances.
    if kind=='bus' and group=='body' and not m.fitting and points[1][2]>1.19 then
      local side=true
      for _,v in ipairs(points) do
        if v[2]<1.19 or v[2]>1.27 or v[3]>2.6 then side=false end
      end
      if side then
        local function clip(poly,x,k)
          local out={}
          local p=poly[#poly]
          for _,q in ipairs(poly) do
            local l,r=(p[1]-x)*k>=0,(q[1]-x)*k>=0
            if l~=r then
              local t=(x-p[1])/(q[1]-p[1])
              local v={}
              for i=1,5 do v[i]=p[i]+t*(q[i]-p[i]) end
              out[#out+1]=v
            end
            if r then out[#out+1]=q end
            p=q
          end
          return out
        end
        m.fitting=true
        for _,seg in ipairs({{-6,-2.61},{-1.67,3.66},{4.60,6}}) do
          local poly=clip(clip(points,seg[1],1),seg[2],-1)
          if #poly>=3 then m.polygon(name,poly) end
        end
        m.fitting=false
        return
      end
    end
