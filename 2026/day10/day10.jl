
# import Pkg
# Pkg.add("DataStructures")
using DataStructures
using LinearAlgebra

const CELL_PATH = 1
const CELL_CRYSTAL = 2

const POSSIBLE_MOVES = [(0,1), (1,0), (0,-1), (-1,0)]

function parse_map(lines)
    rows = length(lines)
    cols = length(lines[1])
    roboter::Vector{Tuple{Int, Int}} = []
    shelters::Vector{Tuple{Int, Int}} = []
    M = zeros(Int, rows, cols)
    for (i, line) in enumerate(lines)
        for (j, c) in enumerate(line)
            if c in ['.', '@', 'S']
                M[i, j] = CELL_PATH
                if c == '@'
                    push!(roboter, (i, j))
                elseif c == 'S'
                    push!(shelters, (i, j))
                end
            elseif c == '#'
                M[i, j] = CELL_CRYSTAL
            else
                error("Unknown cell type: $c")
            end
        end
    end

    (M, roboter, shelters)
end

function bfs(valid_moves, source, targets)
    Q = [(source, 0)]
    distances = Dict{Tuple{Int, Int}, Int}()

    while !isempty(Q)
        (ij0, d) = popfirst!(Q)
        if haskey(distances, ij0)
            continue
        end
        distances[ij0] = d
        for ij in valid_moves[ij0]
            if !haskey(distances, ij)
                push!(Q, (ij, d + 1))
            end
        end
    end
    for t in targets
        if !haskey(distances, t)
            distances[t] = typemax(Int)
        end
    end

    [distances[t] for t in targets]
end


function construct_valid_moves(M)
    valid_moves::Dict{Tuple{Int, Int}, Vector{Tuple{Int, Int}}} = Dict()
    for i in 2:size(M, 1)-1
        for j in 2:size(M, 2)-1
            ij0 = (i, j)
            if M[ij0...] == CELL_CRYSTAL
                continue
            end
            valid_moves[ij0] = []
            for dij in POSSIBLE_MOVES
                ij = ij0 .+ dij
                if M[ij...] == CELL_PATH
                    push!(valid_moves[ij0], ij)
                end
            end
        end
    end
    valid_moves
end


function solve_map(M, roboter, shelters)
    @assert length(roboter) == length(shelters)
    n = length(roboter)

    valid_moves = construct_valid_moves(M)
    D = vcat([reshape(bfs(valid_moves, roboter[i], shelters), 1, :) for i in 1:n]...)
    @assert all(sum(D .== typemax(Int), dims=2) .== n-1)
    @assert all(diag(D) .!= typemax(Int))
    sum(diag(D))
end

function solve(maps, roboters, shelterss)
    @assert length(maps) == length(roboters) == length(shelterss)
    S = Vector{Int}(undef, length(maps))

    for i in 1:length(maps)
        M = maps[i]
        roboter = roboters[i]
        shelters = shelterss[i]
        S[i] = solve_map(M, roboter, shelters)
    end

    prod(S)
end



function bfs2(valid_moves, sources)
    distances = Dict{Tuple{Int, Int}, Int}()

    for source in sources
        @assert !haskey(distances, source)
        Q = [(source, 0)]

        while !isempty(Q)
            (ij0, d) = popfirst!(Q)
            if haskey(distances, ij0)
                continue
            end
            distances[ij0] = d
            for ij in valid_moves[ij0]
                if !haskey(distances, ij)
                    push!(Q, (ij, d + 1))
                end
            end
        end
    end
    
    distances
end




function a_star(M, start::Set{Tuple{Int, Int}}, target::Set{Tuple{Int, Int}}, h::Function)
    @assert length(start) == length(target)
    n = length(start)

    f = PriorityQueue{Set{Tuple{Int, Int}}, Int}( start => h(start) )
    g = Dict{Set{Tuple{Int, Int}}, Int}( start => 0 )

    while !isempty(f)
        (state, d) = popfirst!(f)

        if state == target
            return d
        end

        for dij in POSSIBLE_MOVES
            next_state = Set{Tuple{Int, Int}}()
            for ij in state
                ij_next = ij .+ dij
                if M[ij_next...] == CELL_PATH
                    push!(next_state, ij_next)
                else
                    push!(next_state, ij)
                end
            end
            @assert length(next_state) == length(state)
            tentative_g = g[state] + 1
            if !haskey(g, next_state) || tentative_g < g[next_state]
                f[next_state] = tentative_g + h(next_state)
                g[next_state] = tentative_g
            end
        end
    end
    error("No path found from $start to $target")
end

function solve_map2(M, roboter, shelters)
    @assert length(roboter) == length(shelters)

    distances = bfs2(construct_valid_moves(M), shelters)

    a_star(M, Set(roboter), Set(shelters), state -> maximum([distances[ij] for ij in state]))
end



function solve2(maps, roboters, shelterss)
    @assert length(maps) == length(roboters) == length(shelterss)
    S = Vector{Int}(undef, length(maps))

    for i in 1:length(maps)
        M = maps[i]
        roboter = roboters[i]
        shelters = shelterss[i]
        S[i] = solve_map2(M, roboter, shelters)
    end
    println("Individual solutions: ", S)
    prod(S)
end



function print_map(M, roboter, shelters)
    for i in 1:size(M, 1)
        for j in 1:size(M, 2)
            if M[i, j] == CELL_PATH
                if (i, j) in roboter
                    print("@")
                elseif (i, j) in shelters
                    print("S")
                else
                    print(".")
                end
            elseif M[i, j] == CELL_CRYSTAL
                print("#")
            else
                error("Unknown cell type: $(M[i, j])")
            end
        end
        println()
    end
end

function parse_input(lines)
    map_lines = []
    maps = []
    roboters = []
    shelterss = []
    for line in lines
        if isempty(line)
            (M, roboter, shelters) = parse_map(map_lines)
            push!(maps, M)
            push!(roboters, roboter)
            push!(shelterss, shelters)
            map_lines = []
        else
            push!(map_lines, line)
        end
    end
    (M, roboter, shelters) = parse_map(map_lines)
    push!(maps, M)
    push!(roboters, roboter)
    push!(shelterss, shelters)
    (maps, roboters, shelterss)
end

input_fn = ARGS[1]

println("Reading input from `$input_fn'")

lines = readlines(input_fn)
maps, roboters, shelterss = parse_input(lines)

println(length(maps), " maps parsed")
println(length(roboters), " roboter positions parsed")
println(length(shelterss), " shelter positions parsed")

t0 = time()
S = solve(maps, roboters, shelterss)
t1 = time()
dt = t1 - t0
println("Part 1:")
println("Time elapsed: $dt seconds")
println("Solution: $S")

t0 = time()
S = solve2(maps, roboters, shelterss)
t1 = time()
dt = t1 - t0
println("Part 2:")
println("Time elapsed: $dt seconds")
println("Solution: $S")
