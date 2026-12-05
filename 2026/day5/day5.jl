const BUTTON_APPEND = 1
const BUTTON_MULTIPLY = 2
const BUTTON_DIVIDE = 3
const BUTTON_REPLACE = 4
const BUTTON_OCTAL = 5
const BUTTON_BACKSPACE = 6

function parse_buttons(button_strings::Vector{<:AbstractString})
    buttons::Vector{Tuple{Int, Int, Int}} = []
    for bs in button_strings
        if (m = match(r"\[([0-9]+)\]", bs)) !== nothing
            push!(buttons, (BUTTON_APPEND, parse(Int, m[1]), -1))
        elseif (m = match(r"\[\*([0-9]+)\]", bs)) !== nothing
            push!(buttons, (BUTTON_MULTIPLY, parse(Int, m[1]), -1))
        elseif (m = match(r"\[\/([0-9]+)\]", bs)) !== nothing
            push!(buttons, (BUTTON_DIVIDE, parse(Int, m[1]), -1))
        elseif (m = match(r"\[([0-9]+)->([0-9]+)\]", bs)) !== nothing
            push!(buttons, (BUTTON_REPLACE, parse(Int, m[1]), parse(Int, m[2])))
        elseif (m = match(r"\[oct\]", bs)) !== nothing
            push!(buttons, (BUTTON_OCTAL, -1, -1))
        elseif (m = match(r"\[bksp\]", bs)) !== nothing
            push!(buttons, (BUTTON_BACKSPACE, -1, -1))
        else
            error("Invalid button string: $bs")
        end
    end
    buttons
end

function apply_button(num::Int, button::Int, par_a::Int, par_b::Int)
    if button == BUTTON_APPEND
        return 10num + par_a
    elseif button == BUTTON_MULTIPLY
        return num * par_a
    elseif button == BUTTON_DIVIDE
        return div(num, par_a)
    elseif button == BUTTON_REPLACE
        return parse(Int, replace(string(num), string(par_a) => string(par_b)))
    elseif button == BUTTON_OCTAL
        return parse(Int, string(num, base=8))
    elseif button == BUTTON_BACKSPACE
        return div(num, 10)
    else
        error("Button $button not implemented yet")
    end
end

function solve(line::String)
    buttons = parse_buttons(split(line))
    MAX_DEPTH = 3
    
    # (current_value, path_length)
    queue = [(0,0)]
    sp_len = Dict{Int, Int}()
    while !isempty(queue)
        num, len = popfirst!(queue)
        if !haskey(sp_len, num) && len <= MAX_DEPTH
            sp_len[num] = len

            for (button, par_a, par_b) in buttons
                new_num = apply_button(num, button, par_a, par_b)

                push!(queue, (new_num, len + 1))
            end
        end
    end
    S = 0
    for k in sort(keys(sp_len))
        S += k
    end
    S
end

function solve2(line::String)
    buttons = parse_buttons(split(line))
    
    # (current_value, path_length)
    queue = [(0,0)]
    sp_len = Dict{Int, Int}()
    while !isempty(queue)
        num, len = popfirst!(queue)
        if !haskey(sp_len, num) && num < 10000
            sp_len[num] = len

            for (button, par_a, par_b) in buttons
                new_num = apply_button(num, button, par_a, par_b)

                push!(queue, (new_num, len + 1))
            end
        end
    end
    S = 0
    for k in sort(keys(sp_len))
        S += k
    end
    S
end

input_fn = ARGS[1]

println("Reading input from `$input_fn'")

line = readline(input_fn)

t0 = time()
S = solve(line)
t1 = time()
dt = t1 - t0
println("Part 1:")
println("Time elapsed: $dt seconds")
println("Solution: $S")

t0 = time()
S = solve2(line)
t1 = time()
dt = t1 - t0
println("Part 2:")
println("Time elapsed: $dt seconds")
println("Solution: $S")