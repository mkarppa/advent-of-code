function color_to_num(color::Char)
    if color == 'r'
        return 1
    elseif color == 'o'
        return 2
    elseif color == 'y'
        return 3
    elseif color == 'g'
        return 4
    elseif color == 'b'
        return 5
    elseif color == 'v'
        return 6
    else
        error("Invalid color: $color")
    end
end

function distance(i::Int, j::Int)
    if j > i
        return j - i
    else
        return 6 + j - i
    end
end

function solve(input::String)
    state = 1
    total_distance = 0
    for c in input
        i = color_to_num(c)
        d = distance(state, i)
        state = i
        total_distance += d
    end
    total_distance
end

function solve2(input::String)
    budget = zeros(Int, 6)
    for c in input
        i = color_to_num(c)
        budget[i] += 1
    end

    pairwise_distances = [distance(i, j) for i in 1:6, j in 1:6]
    longest_indices = Array{Int,2}(undef, 6, 6)
    for i in 1:6
        longest_indices[i, :] = sortperm(pairwise_distances[i, :], rev=true)
    end

    state = 1
    total_distance = 0
    while sum(budget) > 0
        for j in longest_indices[state, :]
            if budget[j] > 0
                budget[j] -= 1
                total_distance += distance(state, j)
                state = j
                break
            end
        end
    end
    total_distance
end

input_fn = ARGS[1]

println("Reading input from `$input_fn'")

line = readline(input_fn)

t0 = time()
d = solve(line)
t1 = time()
dt = t1 - t0
println("Part 1:")
println("Time elapsed: $dt seconds")
println("Solution: $d")
println()

t0 = time()
d = solve2(line)
t1 = time()
dt = t1 - t0

println("Part 2:")
println("Time elapsed: $dt seconds")
println("Solution: $d")

#lines = readlines(input_fn)
#data = parse.(Int, lines)

