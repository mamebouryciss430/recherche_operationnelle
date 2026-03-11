using JuMP, HiGHS

# Fonction générique de résolution d'un problème d'optimisation
function model_solve(solverSelected::DataType, c::Vector{Int64}, A::Vector{Vector{Tuple{Int64,Int64}}}, b::Vector{Int64}, problem_name::String)
    m = Model(solverSelected)
    set_silent(m)

    variables = length(c)
    lignes = length(b)

    @variable(m, x[1:variables], Bin)  # Variables binaires (0 ou 1)
    @objective(m, Max, sum(c[j] * x[j] for j in 1:variables))  # Fonction objectif
    @constraint(m, Constraints[i=1:lignes], sum(a_ij[2] * x[a_ij[1]] for a_ij in A[i]) <= b[i])

    optimize!(m)

    status = termination_status(m)
    println("\nRésolution de ", problem_name)
    if status == MOI.OPTIMAL
        println(" Solution optimale trouvée")
        println(" Valeur optimale z = ", objective_value(m))
        println(" Valeurs des variables x = ", value.(x))
    elseif status == MOI.INFEASIBLE
        println(" Problème impossible à résoudre !")
    elseif status == MOI.INFEASIBLE_OR_UNBOUNDED
        println("Problème non borné !")
    end
end

#  Problème 1
function model_solve_problem1()
    c1 = [10, 8, 10, 12, 7, 9]
    A1::Vector{Vector{Tuple{Int64,Int64}}} = Vector{Vector{Tuple{Int64,Int64}}}(undef,4)
    A1[1] = [(1, 1), (2, 1)]
    A1[2] = [(1, 1), (4, 1)]
    A1[3] = [(2, 1), (4, 1), (6, 1)]
    A1[4] = [(3, 1), (4, 1), (5, 1)]

    b1::Vector{Int64} = [1 for i in 1:4]

    model_solve(HiGHS.Optimizer, c1, A1, b1, "Problème 1")
end

#  Problème 2
function model_solve_problem2()
    c2 = [1, 3, 7, 3, 12, 4, 9, 4, 3]
    A2::Vector{Vector{Tuple{Int64,Int64}}} = Vector{Vector{Tuple{Int64,Int64}}}(undef,11)
    A2[1] = [(1, 1), (5, 1)]
    A2[2] = [(2, 1), (5, 1)]
    A2[3] = [(3, 1), (5, 1)]
    A2[4] = [(3, 1), (4, 1)]
    A2[5] = [(2, 1), (7, 1)]
    A2[6] = [(5, 1), (7, 1)]
    A2[7] = [(5, 1), (4, 1)]
    A2[8] = [(6, 1), (7, 1)]
    A2[9] = [(6, 1), (8, 1)]
    A2[10] = [(8, 1), (4, 1)]
    A2[11] = [(5, 1), (9, 1)]

    b2::Vector{Int64} = [1 for i in 1:11]
    model_solve(HiGHS.Optimizer, c2, A2, b2, "Problème 2")
end


# Exécuter les modèles
model_solve_problem1()
model_solve_problem2()

