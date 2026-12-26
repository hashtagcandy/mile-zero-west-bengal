-- Local actor geometry uses the existing terminal materials and body designs.
function M.mzActor(kind,colour,band,bag)
  local parts,group={},'body'
  local m={}
  function m.polygon(name,points)
    local meshes=parts[group]
    if not meshes then meshes={}; parts[group]=meshes end
    local mesh
    for _,v in ipairs(meshes) do if v.material=='e2rf_'..name then mesh=v end end
    if not mesh then
      mesh={verts={},normals={},uvs={},faces={},material='e2rf_'..name}
      meshes[#meshes+1]=mesh
    end
    local a,b,c=points[1],points[2],points[3]
    local x,y,z=b[1]-a[1],b[2]-a[2],b[3]-a[3]
    local u,v,w=c[1]-a[1],c[2]-a[2],c[3]-a[3]
    local nx,ny,nz=y*w-z*v,z*u-x*w,x*v-y*u
    local length=math.sqrt(nx*nx+ny*ny+nz*nz)
    if length<1e-9 then return end
    local n,base=#mesh.normals,#mesh.verts
    mesh.normals[n+1]=POINT(nx/length,ny/length,nz/length)
    local pivot=group:sub(1,3)=='leg' and .88 or group:sub(1,3)=='arm' and 1.34 or 0
    for i,p in ipairs(points) do
      mesh.verts[base+i]=POINT(p[1],p[2],p[3]-pivot)
      mesh.uvs[base+i]=MESHUV(p[4],p[5])
    end
    for i=2,#points-1 do
      local f=mesh.faces
      f[#f+1]=CORNER(base,n,base)
      f[#f+1]=CORNER(base+i,n,base+i)
      f[#f+1]=CORNER(base+i-1,n,base+i-1)
    end
  end
  local mat='hw_mzyard_colour'
  local function block(t,c,x,y,z,w,d,h)
    SOLID.box(m,mat,c,t,x-w/2,y-d/2,z,x+w/2,y+d/2,z+h)
  end
  local function frame() return SOLID.frame(0,0,0,0) end
  local site=frame
  -- GEOMETRY
  if kind=='bus' then bus(0,0,0,colour,band,1)
  else person(0,0,0,colour,false,0,bag,1) end
  return parts
end
