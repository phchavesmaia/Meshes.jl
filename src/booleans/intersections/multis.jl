# ------------------------------------------------------------------
# Licensed under the MIT License. See LICENSE in the project root.
# ------------------------------------------------------------------

function intersection(f, multi::Multi, geom::Geometry)
  geoms = parent(multi)
  method = BBoxSearch(tree(multi))

  # intersect each candidate geometry
  inter = [intersection(f, geoms[i], geom) for i in sort!(search(geom, method))]

  # filter out non-intersecting results
  valid = filter(i -> type(i) ≠ NotIntersecting, inter)

  # return valid intersection when it exists
  if isempty(valid)
    return @IT NotIntersecting nothing f
  else
    m = maybemulti(map(get, valid))
    return @IT Intersecting m f
  end
end

function intersection(f, multi₁::Multi, multi₂::Multi)
  geoms₁ = parent(multi₁)
  geoms₂ = parent(multi₂)
  boxes₁ = tree(multi₁).boxes
  method = BBoxSearch(tree(multi₂))

  # intersect each candidate geometry
  inter = [intersection(f, geoms₁[i], geoms₂[j]) for i in eachindex(geoms₁) for j in sort!(search(boxes₁[i], method))]

  # filter out non-intersecting results
  valid = filter(i -> type(i) ≠ NotIntersecting, inter)

  # return valid intersection when it exists
  if isempty(valid)
    return @IT NotIntersecting nothing f
  else
    m = maybemulti(map(get, valid))
    return @IT Intersecting m f
  end
end
