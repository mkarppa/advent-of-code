function day1a(data::Array{Int,1}) 
    max_val = maximum(data)
    counts = zeros(Int, max_val)
    for x in data
        counts[x] += 1
    end
    maxc = [[counts[1], 1], [counts[2], 2], [counts[3], 3]]
    maxc = sort(maxc)
    for i in 4:max_val
        if counts[i] > maxc[1][1]
            maxc[1] = [counts[i], i]
            maxc = sort(maxc)
        end
    end
    minc = deepcopy(maxc)

    for i in 4:max_val
        if counts[i] > 0 && counts[i] < minc[3][1]
            minc[3] = [counts[i], i]
            minc = sort(minc)
        end
    end

    maxc = map(x -> x[2], maxc)
    minc = map(x -> x[2], minc)
    prod(maxc), prod(minc)
end

input_fn = ARGS[1]

println("Reading input from `$input_fn'")

lines = readlines(input_fn)
data = parse.(Int, lines)

t0 = time()

solution_a, solution_b = day1a(data)

t1 = time()
dt = t1 - t0
println("Solution A: $solution_a")
println("Solution B: $solution_b")
println("Time elapsed: $dt seconds")