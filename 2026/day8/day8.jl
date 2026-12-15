function parse_input(lines)
    m = match(r"Seed: (.+)", lines[1])
    if m === nothing
        error("Failed to parse seed line")
    end
    seed = m[1]
    m = match(r"Password start: (\d+)", lines[2])
    if m === nothing
        error("Failed to parse password start line")
    end
    password_start = parse(Int, m[1])
    m = match(r"Password length: (\d+)", lines[3])
    if m === nothing
        error("Failed to parse password length line")
    end
    password_length = parse(Int, m[1])
    return seed, password_start, password_length
end

function solve(seed, start, len)
    p = seed
    i = 1
    while length(p) < start + len
        p *= p[i:2i-1][end:-1:1]
        i += 1
    end
    p[start:start+len-1]
end

function solve2(seed, start, len)
    pass = ""
    for idx in start:start+len-1
        while idx > length(seed)
            S = idx - length(seed) - 1
            n = floor(Int, -1/2 + sqrt(1/4 + 2*S))
            offset = S - n*(n+1)÷2
            idx = 2n - offset + 1
        end
        pass *= seed[idx]
    end
    pass
end

input_fn = ARGS[1]

println("Reading input from `$input_fn'")

lines = readlines(input_fn)
password_seed, password_start, password_length = parse_input(lines)

t0 = time()
p = solve(password_seed, password_start, password_length)
t1 = time()
dt = t1 - t0
println("Part 1:")
println("Time elapsed: $dt seconds")
println("Solution: $p")

t0 = time()
password_start += 100000000000000
p = solve2(password_seed, password_start, password_length)
t1 = time()
dt = t1 - t0
println("Part 2:")
println("Time elapsed: $dt seconds")
println("Solution: $p")