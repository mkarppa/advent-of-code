function parse_input(lines::Vector{String})
    G = Dict{Int, Vector{Int}}()
    for line in lines
        u, vs = split(line,"-")
        u = parse(Int, u)
        vs = parse.(Int, split(vs, ","))
        if !haskey(G, u)
            G[u] = []
        end
        for v in vs
            if !haskey(G, v)
                G[v] = []
            end
            if !(v in G[u])
                push!(G[u], v)
            end
            if !(u in G[v])
                push!(G[v], u)
            end
        end
    end
    G
end


function find_corners(G::Dict{Int, Vector{Int}})
    corners::Vector{Int} = []
    for u in keys(G)
        if length(G[u]) == 2
            push!(corners, u)
        end
    end
    corners
end

function distances_from_vertex(G::Dict{Int, Vector{Int}}, start::Int)
    distances = Dict{Int, Int}()
    queue = [(start, 0)]
    while !isempty(queue)
        u, d = popfirst!(queue)
        if !haskey(distances, u)
            distances[u] = d
            for v in G[u]
                push!(queue, (v, d + 1))
            end
        end
    end
    distances
end

function solve(G::Dict{Int, Vector{Int}})
    corners = find_corners(G)
    @assert length(corners) == 4 "Expected 4 corners, found $(length(corners))"

    ds1 = distances_from_vertex(G, corners[1])
    ds2 = distances_from_vertex(G, corners[2])
    ds3 = distances_from_vertex(G, corners[3])
    ds4 = distances_from_vertex(G, corners[4])

    for u in keys(G)
        d1 = ds1[u]
        d2 = ds2[u]
        d3 = ds3[u]
        d4 = ds4[u]
        if d1 == d2 == d3 == d4
            return u
        end
    end
    error("No vertex found that is equidistant from all corners")
end

function distances_to_offset(u, ds_tl, ds_tr, w)
    d1 = ds_tl[u]
    d2 = ds_tr[u]
    x = (d1 - d2 + w) ÷ 2
    y = (d1 + d2 - w) ÷ 2
    (x, y)
end

function offset_to_coord(offset, offset1, coord1, w, h, fliplr::Bool, flipud::Bool, transpose::Bool)
    x, y = offset
    x1, y1 = offset1
    if fliplr
        x = w - x
        x1 = w - x1
    end
    if flipud
        y = h - y
        y1 = h - y1
    end
    if transpose
        x, y = y, x
        x1, y1 = y1, x1
    end
    dx = x - x1
    dy = y - y1
    (coord1[1] + dx, coord1[2] + dy)
end

function solve2(G::Dict{Int, Vector{Int}})
    corners = find_corners(G)
    @assert length(corners) == 4 "Expected 4 corners, found $(length(corners))"

    tl = corners[1]

    ds_tl = distances_from_vertex(G, tl)

    d1 = ds_tl[corners[2]]
    d2 = ds_tl[corners[3]]
    d3 = ds_tl[corners[4]]

    if d1 == d2 + d3
        br = corners[2]
        tr = corners[3]
        bl = corners[4]
    elseif d2 == d1 + d3
        br = corners[3]
        tr = corners[4]
        bl = corners[2]
    elseif d3 == d1 + d2
        br = corners[4]
        tr = corners[2]
        bl = corners[3]
    else
        error("No corner found that is the farthest from $tl")
    end

    w = ds_tl[tr]
    h = ds_tl[bl]

    ds_br = distances_from_vertex(G, br)

    @assert ds_tl[br] == w + h "Distance from $tl to $br should be $w + $h = $(w+h), but got $(ds_tl[br])"
    @assert ds_br[tl] == w + h "Distance from $br to $tl should be $w + $h = $(w+h), but got $(ds_br[tl])"
    @assert ds_tl[tr] == w "Distance from $tl to $tr should be $w, but got $(ds_tl[tr])"
    @assert ds_tl[bl] == h "Distance from $tl to $bl should be $h, but got $(ds_tl[bl])"
    @assert ds_br[tr] == h "Distance from $br to $tr should be $h, but got $(ds_br[tr])"
    @assert ds_br[bl] == w "Distance from $br to $bl should be $w, but got $(ds_br[bl])"

    ds_tr = distances_from_vertex(G, tr)
    @assert ds_tr[tl] == w "Distance from $tr to $tl should be $w, but got $(ds_tr[tl])"
    @assert ds_tr[br] == h "Distance from $tr to $br should be $h, but got $(ds_tr[br])"
    @assert ds_tr[bl] == w + h "Distance from $tr to $bl should be $w + $h = $(w+h), but got $(ds_tr[bl])"

    offset1 = distances_to_offset(1, ds_tl, ds_tr, w)
    offset2 = distances_to_offset(2, ds_tl, ds_tr, w)
    offset3 = distances_to_offset(3, ds_tl, ds_tr, w)

    if w == h == 2
        target1 = (11, 20)
        target2 = (10, 22)
        target3 = (12, 20)
        target_vertex = 7
    elseif w == h == 40
        target1 = (47,30)
        target2 = (29,59)
        target3 = (56,35)
        target_vertex = 2026
    else
        error("Target coordinates for w=$w, h=$h not implemented yet")
    end

    target_offset = distances_to_offset(target_vertex, ds_tl, ds_tr, w)

    for fliplr in (false, true)
        for flipud in (false, true)
            for transpose in (false, true)
                c1 = offset_to_coord(offset1, offset1, target1, w, h, fliplr, flipud, transpose)
                c2 = offset_to_coord(offset2, offset1, target1, w, h, fliplr, flipud, transpose)
                c3 = offset_to_coord(offset3, offset1, target1, w, h, fliplr, flipud, transpose)

                if c1 == target1 && c2 == target2 && c3 == target3
                    c = offset_to_coord(target_offset, offset1, target1, w, h, fliplr, flipud, transpose)
                    return c
                end
            end
        end
    end

    error("No matching transformation found for target coordinates")
end

input_fn = ARGS[1]

println("Reading input from `$input_fn'")

lines = readlines(input_fn)
G = parse_input(lines)

t0 = time()
c = solve(G)
t1 = time()
dt = t1 - t0
println("Part 1:")
println("Time elapsed: $dt seconds")
println("Solution: $c")

t0 = time()
c = solve2(G)
t1 = time()
dt = t1 - t0
println("Part 2:")
println("Time elapsed: $dt seconds")
println("Solution: $c")