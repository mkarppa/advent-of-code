using LinearAlgebra

const INSTRUCTION_ISAT = 1
const INSTRUCTION_ISFROM = 2
const INSTRUCTION_ISBETWEEN = 3
        
struct Instruction
    type::Int
    x::Int
    y::Int
    target::String
    left::String
    right::String
end

function parse_input(lines::Vector{String})
    instructions = Dict{String,Vector{Instruction}}()
    instructions_list = Vector{Instruction}()
    for line in lines
        if (m = match(r"(\w*) is at (\d+),(\d+)", line)) !== nothing
            x = parse(Int, m[2])
            y = parse(Int, m[3])
            instr = Instruction(INSTRUCTION_ISAT, x, y, m[1], "","")
        elseif (m = match(r"(\w*) is ([+\-]\d+),([+\-]\d+) from (\w*)", line)) !== nothing
            x = parse(Int, m[2])
            y = parse(Int, m[3])
            instr = Instruction(INSTRUCTION_ISFROM, x, y, m[1], m[4], "")
        elseif (m = match(r"(\w*) is between (\w*) and (\w*)", line)) !== nothing
            instr = Instruction(INSTRUCTION_ISBETWEEN, 0, 0, m[1], m[2], m[3])
        else
            error("Invalid instruction: $line")
        end
        if !haskey(instructions, m[1])
            instructions[m[1]] = []
        end
        push!(instructions[m[1]], instr)
        push!(instructions_list, instr)
    end
    instructions, instructions_list
end

function solve_rec(instructions::Dict{String,Vector{Instruction}}, name::String, coords::Dict{String, Tuple{Int,Int}})
    if !haskey(coords, name)
        @assert haskey(instructions, name) "No instruction for $name"
        instr = instructions[name][1]
        if instr.type == INSTRUCTION_ISBETWEEN
            solve_rec(instructions, instr.left, coords)
            solve_rec(instructions, instr.right, coords)
            x1, y1 = coords[instr.left]
            x2, y2 = coords[instr.right]
            coords[name] = ((x1 + x2) ÷ 2, (y1 + y2) ÷ 2)
        elseif instr.type == INSTRUCTION_ISAT
            coords[name] = (instr.x, instr.y)
        elseif instr.type == INSTRUCTION_ISFROM
            solve_rec(instructions, instr.left, coords)
            x1, y1 = coords[instr.left]
            coords[name] = (x1 + instr.x, y1 + instr.y)
        else
            error("Instruction type $(instr.type) not implemented yet")
        end
    end
end

function solve(instructions::Dict{String,Vector{Instruction}})
    coords = Dict{String, Tuple{Int,Int}}()

    solve_rec(instructions, "SHOVEL", coords)

    coords["SHOVEL"]
end

function solve2(instructions::Vector{Instruction})
    G = Dict{String, Set{String}}()
    for instr in instructions
        if instr.type == INSTRUCTION_ISAT
            # do nothing
        elseif instr.type == INSTRUCTION_ISFROM
            if !haskey(G, instr.target)
                G[instr.target] = Set{String}()
            end
            if !haskey(G, instr.left)
                G[instr.left] = Set{String}()
            end
            push!(G[instr.target], instr.left)
            push!(G[instr.left], instr.target)
        elseif instr.type == INSTRUCTION_ISBETWEEN
            if !haskey(G, instr.target)
                G[instr.target] = Set{String}()
            end
            if !haskey(G, instr.left)
                G[instr.left] = Set{String}()
            end
            if !haskey(G, instr.right)
                G[instr.right] = Set{String}()
            end
            push!(G[instr.target], instr.left)
            push!(G[instr.target], instr.right)
            push!(G[instr.left], instr.target)
            push!(G[instr.left], instr.right)
            push!(G[instr.right], instr.target)
            push!(G[instr.right], instr.left)
        else
            error("Instruction type $(instr.type) not implemented yet")
        end
    end

    covered = Set{String}()
    stack::Vector{String} = ["X"]
    while !isempty(stack)
        u = pop!(stack)
        if !in(u, covered)
            push!(covered, u)
            for v in G[u]
                push!(stack, v)
            end
        end
    end

    node_to_index = Dict{String, Int}()
    for (i,v) in enumerate(covered)
        node_to_index["$v-x"] = 2*i - 1
        node_to_index["$v-y"] = 2*i
    end

    # equations
    A::Matrix{Int} = zeros(Int, 0, length(node_to_index))
    # RHs
    b::Vector{Int} = zeros(Int, 0)

    for instr in instructions
        if instr.type == INSTRUCTION_ISAT
            if instr.target in covered
                row = zeros(Int, length(node_to_index))
                row[node_to_index["$(instr.target)-x"]] = 1
                A = vcat(A, row')
                b = vcat(b, [instr.x])

                row = zeros(Int, length(node_to_index))
                row[node_to_index["$(instr.target)-y"]] = 1
                A = vcat(A, row')
                b = vcat(b, [instr.y])
            end
        elseif instr.type == INSTRUCTION_ISFROM
            if instr.target in covered && instr.left in covered
                row = zeros(Int, length(node_to_index))
                row[node_to_index["$(instr.target)-x"]] = 1
                row[node_to_index["$(instr.left)-x"]] = -1
                A = vcat(A, row')
                b = vcat(b, [instr.x])

                row = zeros(Int, length(node_to_index))
                row[node_to_index["$(instr.target)-y"]] = 1
                row[node_to_index["$(instr.left)-y"]] = -1
                A = vcat(A, row')
                b = vcat(b, [instr.y])
            end
        elseif instr.type == INSTRUCTION_ISBETWEEN
            if instr.target in covered && instr.left in covered && instr.right in covered
                row = zeros(Int, length(node_to_index))
                row[node_to_index["$(instr.target)-x"]] = -2
                row[node_to_index["$(instr.left)-x"]] = 1
                row[node_to_index["$(instr.right)-x"]] = 1
                A = vcat(A, row')
                b = vcat(b, [0])

                row = zeros(Int, length(node_to_index))
                row[node_to_index["$(instr.target)-y"]] = -2
                row[node_to_index["$(instr.left)-y"]] = 1
                row[node_to_index["$(instr.right)-y"]] = 1
                A = vcat(A, row')
                b = vcat(b, [0])
            end
        else
            error("Instruction type $(instr.type) not implemented yet")
        end
    end

    x = A \ b

    Int(round(Int, x[node_to_index["X-x"]])), Int(round(Int, x[node_to_index["X-y"]]))
    
end

input_fn = ARGS[1]

println("Reading input from `$input_fn'")

lines = readlines(input_fn)
instructions, instructions_list = parse_input(lines)

t0 = time()
c = solve(instructions)
t1 = time()
dt = t1 - t0
println("Part 1:")
println("Time elapsed: $dt seconds")
println("Solution: $c")

t0 = time()
c = solve2(instructions_list)
t1 = time()
dt = t1 - t0
println("Part 2:")
println("Time elapsed: $dt seconds")
println("Solution: $c")