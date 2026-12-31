@enum InstructionType begin
    ADD_X
    X_SUB
end

@enum ConditionType begin
    NIL
    LT
    GT
end

struct Instruction
    type::InstructionType
    X::Int
    condition::ConditionType
    condition_value::Int
end

function parse_input(lines)
    instructions = Instruction[]
    for line in lines
        if (m = match(r"^acc = acc \+ (\-?\d+)$", line)) !== nothing
            push!(instructions, Instruction(ADD_X, parse(Int, m[1]), NIL, 0))
        elseif (m = match(r"^acc = acc \+ (\-?\d+) if acc < (\-?\d+)$", line)) !== nothing
            push!(instructions, Instruction(ADD_X, parse(Int, m[1]), LT, parse(Int, m[2])))
        elseif (m = match(r"^acc = acc \+ (\-?\d+) if acc > (\-?\d+)$", line)) !== nothing
            push!(instructions, Instruction(ADD_X, parse(Int, m[1]), GT, parse(Int, m[2])))
        elseif (m = match(r"^acc = (\-?\d+) - acc$", line)) !== nothing
            push!(instructions, Instruction(X_SUB, parse(Int, m[1]), NIL, 0))
        elseif (m = match(r"^acc = (\-?\d+) - acc if acc < (\-?\d+)$", line)) !== nothing
            push!(instructions, Instruction(X_SUB, parse(Int, m[1]), LT, parse(Int, m[2])))
        elseif (m = match(r"^acc = (\-?\d+) - acc if acc > (\-?\d+)$", line)) !== nothing
            push!(instructions, Instruction(X_SUB, parse(Int, m[1]), GT, parse(Int, m[2])))
        else
            error("Unknown instruction: $line")
        end
    end
    instructions
end

function evaluate(acc, instructions)
    for instr in instructions
        if instr.condition == NIL || 
            (instr.condition == LT && acc < instr.condition_value) || 
            (instr.condition == GT && acc > instr.condition_value)
            if instr.type == ADD_X
                acc += instr.X
            elseif instr.type == X_SUB
                acc = instr.X - acc
            else
                error("Unknown instruction type: $(instr.type)")
            end
        end
    end
    acc
end

function solve(instructions)
    evaluate(2026, instructions)
end


# The unconditional case
# G[i;x] = F[i;x] for the NIL condition
function G(i, x, instructions, N, Δ)
    n = length(instructions)
    # Base case:
    # G[n+1;x] = 1 for all x > 2026, and G[n+1;x] = 0 for all x ≤ 2026. 
    if i == n + 1
        return x > 2026 ? 1 : 0 # base case
    elseif i > n + 1
        error("Invalid instruction index: $i")
    end
    ins = instructions[i]
    X = ins.X

    # Denote a = accumulator at step i and b = accumulator at step i+1.
    if ins.type == ADD_X
        # b = a + X, therefore if a < x, then b < x + X. 
        # Hence, G[i;x] = F[i+1;x+X].
        return F(i+1, x + X, instructions, N, Δ)
    elseif ins.type == X_SUB
        # b = X - a, therefore if a < x, then X - b < x, so b > X - x, or
        # b ≥ X - x + 1. Hence, G[i;x] = N[i+1] - F[i+1;X-x+1].
        return N[i+1] - F(i+1, X - x + 1, instructions, N, Δ)
    else
        error("Unknown instruction type: $(ins.type)")
    end
end

# F[i;x] = the number of accumulator values < x such that executing 
# instructions i, i+1, ..., n results in the final accumulator value being 
# 2026.
function F(i, x, instructions, N, Δ)
    # Base case:
    # F[n+1;x] = 1 for all x > 2026, and F[n+1;x] = 0 for all x ≤ 2026.
    n = length(instructions)
    if i == n + 1
        return x > 2026 ? 1 : 0 # base case
    elseif i > n + 1
        error("Invalid instruction index: $i")
    end

    ins = instructions[i]
    T = ins.condition_value

    if ins.condition == NIL
        # F[i;x] = G[i;x] for the unconditional case
        return G(i, x, instructions, N, Δ)
    elseif ins.condition == LT
        #          { G[i;x] if x ≤ T
        # F[i;x] = { 
        #          { F[i+1;x] + Δ[i] if x > T
        if x ≤ T
            return G(i, x, instructions, N, Δ)
        else
            return F(i+1, x, instructions, N, Δ) + Δ[i]
        end
    elseif ins.condition == GT
        #          { F[i+1;x] if x ≤ T+1
        # F[i;x] = { 
        #          { G[i;x] + Δ[i] if x > T+1
        if x ≤ T + 1
            return F(i+1, x, instructions, N, Δ)
        else
            return G(i, x, instructions, N, Δ) + Δ[i]
        end
    else
        error("Not implemented: $ins")
    end
end


function solve2(instructions)
    # Let F[i;x] be the number of accumulator values < x such that 
    # executing instructions i, i+1, ..., n results in the final 
    # accumulator value being 2026.
    #
    # Denote N[i] = lim x→∞ F[i;x], that is, the total number of 
    # accumulator values such that executing instructions i, i+1, ..., n 
    # results in the final accumulator value being 2026.
    n = length(instructions)
    N = zeros(Int, n+1)
    Δ = zeros(Int, n+1)

    # Base case:
    # F[n+1;x] = 1 for all x > 2026, and F[n+1;x] = 0 for all x ≤ 2026. 
    # Hence, N[n+1] = 1.
    N[n+1] = 1

    for i in n:-1:1
        ins = instructions[i]
        T = ins.condition_value

        if ins.condition == NIL
            Δ[i] = 0 
        elseif ins.condition == LT
            Δ[i] = G(i, T, instructions, N, Δ) - F(i+1, T, instructions, N, Δ)
        elseif ins.condition == GT
            Δ[i] = F(i+1, T + 1, instructions, N, Δ) - G(i, T + 1, instructions, N, Δ)
        else
            error("Not implemented: $ins")
        end
        N[i] = N[i+1] + Δ[i]
    end
    N[1]
end


input_fn = ARGS[1]

println("Reading input from `$input_fn'")

lines = readlines(input_fn)
instructions = parse_input(lines)

t0 = time()
S = solve(instructions)
t1 = time()
dt = t1 - t0
println("Part 1:")
println("Time elapsed: $dt seconds")
println("Solution: $S")

t0 = time()
S = solve2(instructions)
t1 = time()
dt = t1 - t0
println("Part 2:")
println("Time elapsed: $dt seconds")
println("Solution: $S")
