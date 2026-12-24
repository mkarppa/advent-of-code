
const TRACE_UNKNOWN = 1
const TRACE_OBSTRUCTION = 2
const TRACE_UD = 3
const TRACE_LR = 4
const TRACE_DR = 5
const TRACE_DL = 6
const TRACE_UR = 7
const TRACE_UL = 8

@enum Direction EAST NORTH WEST SOUTH

const DIR_AND_TRACE_TO_DI_DJ_DIR = Dict(
    (NORTH, TRACE_UD) => ([-1 0], NORTH),
    (NORTH, TRACE_DL) => ([0 -1], WEST),
    (NORTH, TRACE_DR) => ([0 1], EAST),
    (EAST, TRACE_LR) => ([0 1], EAST),
    (EAST, TRACE_UL) => ([-1 0], NORTH),
    (EAST, TRACE_DL) => ([1 0], SOUTH),
    (SOUTH, TRACE_UD) => ([1 0], SOUTH),
    (SOUTH, TRACE_UR) => ([0 1], EAST),
    (SOUTH, TRACE_UL) => ([0 -1], WEST),
    (WEST, TRACE_LR) => ([0 -1], WEST),
    (WEST, TRACE_DR) => ([1 0], SOUTH),
    (WEST, TRACE_UR) => ([-1 0], NORTH)
)

function trace_to_char(c)
    if c == TRACE_UNKNOWN
        return '.'
    elseif c == TRACE_OBSTRUCTION
        return '#'
    elseif c == TRACE_UD
        return '|'
    elseif c == TRACE_LR
        return '-'
    elseif c == TRACE_DR
        return 'F'
    elseif c == TRACE_DL
        return '7'
    elseif c == TRACE_UR
        return 'L'
    elseif c == TRACE_UL
        return 'J'
    else
        error("Unknown trace type $c")
    end
end

function print_map(M)
    for i in 2:size(M,1)-1
        for j in 2:size(M,2)-1
            c = M[i,j]
            print(trace_to_char(c))
        end
        println()
    end
end

function parse_input(lines)
    rows = length(lines)
    cols = length(lines[1])
    M = zeros(Int, rows+2, cols+2)
    M[1,:] .= TRACE_OBSTRUCTION
    M[end,:] .= TRACE_OBSTRUCTION
    M[:,1] .= TRACE_OBSTRUCTION
    M[:,end] .= TRACE_OBSTRUCTION
    for (i,line) in enumerate(lines)
        for (j,c) in enumerate(line)
            if c == '.'
                M[i+1,j+1] = TRACE_UNKNOWN
            elseif c == '#'
                M[i+1,j+1] = TRACE_OBSTRUCTION
            elseif c == '|'
                M[i+1,j+1] = TRACE_UD
            elseif c == '-'
                M[i+1,j+1] = TRACE_LR
            elseif c == 'F'
                M[i+1,j+1] = TRACE_DR
            elseif c == '7'
                M[i+1,j+1] = TRACE_DL
            elseif c == 'L'
                M[i+1,j+1] = TRACE_UR
            elseif c == 'J'
                M[i+1,j+1] = TRACE_UL
            else
                error("Unknown character $c")
            end
        end
    end
    M
end

function map_to_LRUD(M)
    LH = (M .== TRACE_LR) .| (M .== TRACE_UL) .| (M .== TRACE_DL)
    RH = (M .== TRACE_LR) .| (M .== TRACE_UR) .| (M .== TRACE_DR)
    UH = (M .== TRACE_UD) .| (M .== TRACE_UL) .| (M .== TRACE_UR)
    DH = (M .== TRACE_UD) .| (M .== TRACE_DL) .| (M .== TRACE_DR)
    L = LH .| (M .== TRACE_UNKNOWN)
    R = RH .| (M .== TRACE_UNKNOWN)
    U = UH .| (M .== TRACE_UNKNOWN)
    D = DH .| (M .== TRACE_UNKNOWN)
    L, R, U, D, LH, RH, UH, DH
end

function deduce!(N)
    changed = true
    L, R, U, D, LH, RH, UH, DH = map_to_LRUD(N)    
    
    while changed
        changed = false
        for i in 2:size(M,1)-1
            for j in 2:size(M,2)-1
                if N[i,j] == TRACE_UNKNOWN
                    possible_count = L[i,j+1] + R[i,j-1] + U[i+1,j] + D[i-1,j]
                    if possible_count == 2
                        if L[i,j+1] && R[i,j-1]
                            N[i,j] = TRACE_LR
                        elseif U[i+1,j] && D[i-1,j]
                            N[i,j] = TRACE_UD
                        elseif L[i,j+1] && D[i-1,j]
                            N[i,j] = TRACE_UR
                        elseif L[i,j+1] && U[i+1,j]
                            N[i,j] = TRACE_DR
                        elseif R[i,j-1] && D[i-1,j]
                            N[i,j] = TRACE_UL
                        elseif R[i,j-1] && U[i+1,j]
                            N[i,j] = TRACE_DL
                        else
                            error("Unexpected case at ($i,$j)")
                        end
                        changed = true
                    elseif LH[i,j+1] + RH[i,j-1] + UH[i+1,j] + DH[i-1,j] == 2
                        if LH[i,j+1] && RH[i,j-1]
                            N[i,j] = TRACE_LR
                        elseif UH[i+1,j] && DH[i-1,j]
                            N[i,j] = TRACE_UD
                        elseif LH[i,j+1] && DH[i-1,j]
                            N[i,j] = TRACE_UR
                        elseif LH[i,j+1] && UH[i+1,j]
                            N[i,j] = TRACE_DR
                        elseif RH[i,j-1] && DH[i-1,j]
                            N[i,j] = TRACE_UL
                        elseif RH[i,j-1] && UH[i+1,j]
                            N[i,j] = TRACE_DL
                        else
                            error("Unexpected case at ($i,$j)")
                        end
                        changed = true
                    elseif possible_count <= 1
                        return nothing
                    end

                    c = N[i,j]
                    if c != TRACE_UNKNOWN
                        LH[i,j] = L[i,j] = c in (TRACE_LR, TRACE_UL, TRACE_DL)
                        RH[i,j] = R[i,j] = c in (TRACE_LR, TRACE_UR, TRACE_DR)
                        UH[i,j] = U[i,j] = c in (TRACE_UD, TRACE_UL, TRACE_UR)
                        DH[i,j] = D[i,j] = c in (TRACE_UD, TRACE_DL, TRACE_DR)
                    end
                end
            end
        end
    end
    N
end

function deduce(M)
    N = copy(M)
    return deduce!(N)
end

function base_cost(c)
    if c == TRACE_UD
        return 2
    elseif c == TRACE_LR
        return 3
    elseif c == TRACE_DR
        return 5
    elseif c == TRACE_DL
        return 7
    elseif c == TRACE_UR
        return 11
    elseif c == TRACE_UL
        return 13
    else
        error("Unknown trace type $c")
    end
end

function compute_cost(M)
    S = 0
    for i in 2:size(M,1)-1
        for j in 2:size(M,2)-1
            c = M[i,j]
            if c != TRACE_UNKNOWN && c != TRACE_OBSTRUCTION
                S += base_cost(c) * ((i-1) + 1000(j-2))
            end
        end
    end
    S
end

function solve(M)
    M = deduce(M)
    compute_cost(M)
end

function remaining_connected(M, ij0, visited)
    visited = copy(visited)
    stack = [ij0]
    L = (M .== TRACE_UNKNOWN) .| (M .== TRACE_LR) .| (M .== TRACE_UL) .| (M .== TRACE_DL)
    R = (M .== TRACE_UNKNOWN) .| (M .== TRACE_LR) .| (M .== TRACE_UR) .| (M .== TRACE_DR)
    U = (M .== TRACE_UNKNOWN) .| (M .== TRACE_UD) .| (M .== TRACE_UL) .| (M .== TRACE_UR)
    D = (M .== TRACE_UNKNOWN) .| (M .== TRACE_UD) .| (M .== TRACE_DL) .| (M .== TRACE_DR)
    count = 0
    while !isempty(stack)
        ij = pop!(stack)
        if visited[ij[1], ij[2]]
            continue
        end
        count += 1
        visited[ij[1], ij[2]] = true
        if L[ij[1], ij[2]] && R[ij[1], ij[2]-1]
            push!(stack, ij .+ [0 -1])
        end
        if R[ij[1], ij[2]] && L[ij[1], ij[2]+1]
            push!(stack, ij .+ [0 1])
        end
        if U[ij[1], ij[2]] && D[ij[1]-1, ij[2]]
            push!(stack, ij .+ [-1 0])
        end
        if D[ij[1], ij[2]] && U[ij[1]+1, ij[2]]
            push!(stack, ij .+ [1 0])
        end
    end
    count
end

function solve_rec(M, ij0, dir, target_len, visited)
    # base cases:
    # success if target_len == 0 and ij0 is visited (full path traced)
    # failure if target_len > 0 and ij0 is visited (too short a cycle detected)
    # failure if ij0 is an obstruction (cannot trace through, path is invalid)
    c = M[ij0[1], ij0[2]]
    # println("solve_rec: ij0=$ij0, dir=$dir, target_len=$target_len, c=$c ($(trace_to_char(c)))")
    if target_len == 0
        @assert visited[ij0[1], ij0[2]]
        return M
    elseif visited[ij0[1], ij0[2]]
        @assert target_len > 0
        return nothing
    elseif c == TRACE_OBSTRUCTION
        return nothing
    end

    @assert !visited[ij0[1], ij0[2]]
    @assert c != TRACE_OBSTRUCTION
    N = nothing # the result of the recursive call
    if c != TRACE_UNKNOWN
        # if the cell is known, just follow the trace and recurse
        # assuming that the trace is valid (i.e. it leads to a valid path)
        if (dir,c) ∉ keys(DIR_AND_TRACE_TO_DI_DJ_DIR)
            # println("Invalid trace $c at $ij0 in direction $dir")
            return nothing
        end
        visited[ij0[1], ij0[2]] = true
        dij, new_dir = DIR_AND_TRACE_TO_DI_DJ_DIR[(dir, c)]
        # println("Following known trace from $ij0 in direction $dir to new direction $new_dir")
        ij1 = ij0 .+ dij
        N = solve_rec(M, ij1, new_dir, target_len-1, visited)
    else 
        # try all possible traces for the cell and recurse
        if dir == NORTH
            traces_to_try = [TRACE_UD, TRACE_DL, TRACE_DR]
        elseif dir == EAST
            traces_to_try = [TRACE_LR, TRACE_UL, TRACE_DL]
        elseif dir == SOUTH
            traces_to_try = [TRACE_UD, TRACE_UL, TRACE_UR]
        elseif dir == WEST
            traces_to_try = [TRACE_LR, TRACE_UR, TRACE_DR]
        else
            error("Unknown direction $dir")
        end
        for c_try in traces_to_try
            # check if the trace is valid (appropriate inputs exist)
            L = M[ij0[1], ij0[2]-1] in (TRACE_LR, TRACE_UR, TRACE_DR, TRACE_UNKNOWN)
            R = M[ij0[1], ij0[2]+1] in (TRACE_LR, TRACE_UL, TRACE_DL, TRACE_UNKNOWN)
            U = M[ij0[1]-1, ij0[2]] in (TRACE_UD, TRACE_DL, TRACE_DR, TRACE_UNKNOWN)
            D = M[ij0[1]+1, ij0[2]] in (TRACE_UD, TRACE_UL, TRACE_UR, TRACE_UNKNOWN)
            if c_try == TRACE_UD && !(U && D)
                continue
            elseif c_try == TRACE_LR && !(L && R)
                continue
            elseif c_try == TRACE_DR && !(D && R)
                continue
            elseif c_try == TRACE_DL && !(D && L)
                continue
            elseif c_try == TRACE_UR && !(U && R)
                continue
            elseif c_try == TRACE_UL && !(U && L)
                continue
            end

            N = copy(M)
            N[ij0[1], ij0[2]] = c_try
            N = deduce!(N)
            if N == nothing
                continue
            end
            count_remaining = remaining_connected(N, ij0, visited)
            if count_remaining < target_len
                N = nothing
                continue
            end
            N = solve_rec(N, ij0, dir, target_len, visited)
            if N != nothing
                break
            end
        end
    end

    if N == nothing
        visited[ij0[1], ij0[2]] = false
        return nothing
    else
        return N
    end
end

function solve2(M)
    N = deduce(M)
    target_len = sum(M .!= TRACE_OBSTRUCTION)
    start_coords = nothing
    for i in 2:size(N,1)-1
        for j in 2:size(N,2)-1
            if N[i,j] != TRACE_OBSTRUCTION
                start_coords = [i j]
                break
            end
        end
        if start_coords != nothing
            break
        end
    end
    c = N[start_coords[1], start_coords[2]]
    @assert c != TRACE_OBSTRUCTION
    @assert c == TRACE_DR
    start_dir = NORTH
    visited = falses(size(N))
    
    N = solve_rec(N, start_coords, start_dir, target_len, visited)
    compute_cost(N)
end

input_fn = ARGS[1]

println("Reading input from `$input_fn'")

lines = readlines(input_fn)
M = parse_input(lines)

t0 = time()
S = solve(M)
t1 = time()
dt = t1 - t0
println("Part 1:")
println("Time elapsed: $dt seconds")
println("Solution: $S")

t0 = time()
# S = solve2(M)
S = fetch(schedule(Task(() -> solve2(M), 256 * 1024^2)))
t1 = time()
dt = t1 - t0
println("Part 2:")
println("Time elapsed: $dt seconds")
println("Solution: $S")