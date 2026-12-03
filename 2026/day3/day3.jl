
function parse_map(lines::Vector{String})
    rows = length(lines)
    cols = length(lines[1])
    println("Parsing map with $rows rows and $cols columns")

    # store only trees
    M = Array{Int,2}(undef, 0, 2)

    for (i, line) in enumerate(lines)
        for (j, c) in enumerate(line)
            if c == '#'
                M = [M; [i j]]
            elseif c != '.'
                error("Unexpected character '$c' at ($i, $j)")
            end
        end
    end
    M
end

function solve(M::Array{Int,2})
    nzs = Set{Tuple{Int,Int}}(Tuple.(eachrow(M)))
    ct = 0
    for (tl_i, tl_j) in nzs
        for (br_i, br_j) in nzs
            if tl_i < br_i && tl_j < br_j && (br_i - tl_i) == (br_j - tl_j)
                if (br_i,tl_j) in nzs && (tl_i,br_j) in nzs
                    # println("Found square: $((tl_i, tl_j)) -> $((br_i, br_j))")
                    ct += 1
                end
            end
        end
    end
    ct
end

function canonicalize(ij0::Tuple{Int,Int}, ij1::Tuple{Int,Int}, ij2::Tuple{Int,Int}, ij3::Tuple{Int,Int})
    # sort by row first, then column
    sorted = sort([ij0, ij1, ij2, ij3])
    sorted
end

function solve2(M::Array{Int,2})
    nzs = Set{Tuple{Int,Int}}(Tuple.(eachrow(M)))
    found_squares = Set{Vector{Tuple{Int,Int}}}()
    for (i0,j0) in nzs
        for (i1,j1) in nzs
            di = i1 - i0
            dj = j1 - j0
            if di != 0 || dj != 0
                i2 = i1 + dj
                j2 = j1 - di
                i3 = i0 + dj
                j3 = j0 - di
                # println("Checking rotated square: $((i0, j0)) -> $((i1, j1)) -> $((i2, j2)) -> $((i3, j3))")
                canonical = canonicalize((i0,j0), (i1,j1), (i2,j2), (i3,j3))
                # println("Canonical form: $canonical")
                if !(canonical in found_squares)
                    if (i2,j2) in nzs && (i3,j3) in nzs
                        # println("Found rotated square: $((i0, j0)) -> $((i1, j1)) -> $((i2, j2)) -> $((i3, j3))")
                        push!(found_squares, canonical)
                    end
                else
                    # println("Already found this square: $canonical")
                end
            end
        end
    end
    length(found_squares)
end


input_fn = ARGS[1]

println("Reading input from `$input_fn'")

lines = readlines(input_fn)
M = parse_map(lines)

t0 = time()
squares = solve(M)
t1 = time()
dt = t1 - t0
println("Part 1:")
println("Time elapsed: $dt seconds")
println("Solution: $squares")
println()

t0 = time()
rotated_squares = solve2(M)
t1 = time()
dt = t1 - t0

println("Part 2:")
println("Time elapsed: $dt seconds")
println("Solution: $rotated_squares")

#lines = readlines(input_fn)
#data = parse.(Int, lines)

