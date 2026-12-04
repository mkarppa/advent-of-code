function color_to_int(c::Char)
    if c == '?'
        return 0
    elseif c == 'r'
        return 1
    elseif c == 'o'
        return 2
    elseif c == 'y'
        return 3
    elseif c == 'g'
        return 4
    elseif c == 'b'
        return 5
    elseif c == 'v'
        return 6
    else
        error("Invalid color: $c")
    end
end

function solve(input::Vector{String})
    S = 0
    for v in map(s -> map(color_to_int, collect(s)), input)
        for l in 1:length(v)
            if all([length(setdiff(Set(v[i:l:end]), [0])) for i in 1:l] .<= 1)
                S += l
                break
            end
        end
    end
    S
end

function solve2(input::Vector{String})
    solve([join(input)])
end

input_fn = ARGS[1]

println("Reading input from `$input_fn'")

lines = readlines(input_fn)

t0 = time()
S = solve(lines)
t1 = time()
dt = t1 - t0
println("Part 1:")
println("Time elapsed: $dt seconds")
println("Solution: $S")

t0 = time()
S = solve2(lines)
t1 = time()
dt = t1 - t0
println("Part 2:")
println("Time elapsed: $dt seconds")
println("Solution: $S")