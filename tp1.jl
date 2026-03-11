using JuMP, HiGHS

function model_solve_q1(solverSelected::DataType, ca::Int64, cs::Int64, nbmax::Int64, sinit::Int64, d::Vector{Int64})
    # Déduction du nombre de mois
    nbmois::Int64 = length(d)

    # Déclaration d'un modèle
    m::Model = Model(solverSelected)
    set_silent(m) # Limite les affichages

    # Déclaration des variables
    @variable(m, x[1:nbmois] >= 0, integer = true)  # Nombre de peaux achetées
    @variable(m, s[1:nbmois] >= 0, integer = true)  # Nombre de peaux stockées

    # Fonction objectif : Minimiser les coûts d'achat et de stockage
    @objective(m, Min, sum(ca*x[i] + cs*s[i] for i in 1:nbmois))

    # Contraintes d'équilibre des stocks
    @constraint(m, x[1] + sinit == d[1] + s[1])
    for i in 2:nbmois
        @constraint(m, x[i] + s[i-1] == d[i] + s[i])
    end

    # Contraintes de limite d'achat
    @constraint(m, [i=1:nbmois], x[i] <= nbmax)

    # Résolution
    optimize!(m)

    # Affichage des résultats
    status = termination_status(m)

    if status == MOI.OPTIMAL
        println("Problème résolu à l'optimalité")
        println("Coût minimal : ", objective_value(m))
        println("Achats : ", value.(x))
        println("Stocks : ", value.(s))
    elseif status == MOI.INFEASIBLE
        println("Problème impossible !")
    elseif status == MOI.INFEASIBLE_OR_UNBOUNDED
        println("Problème non borné !")
    end
end

function model_solve_tp1_q1()
    # Déclaration des données
    ca::Int64 = 200
    cs::Int64 = 6
    nbmax::Int64 = 500
    sinit::Int64 = 200
    d::Vector{Int64} = [400, 800, 400, 200, 300]

    # Appel de la fonction de résolution
    model_solve_q1(HiGHS.Optimizer, ca, cs, nbmax, sinit, d)
end

function model_solve_q2(solverSelected::DataType, ca::Int64, cs::Int64, cc::Int64, nbmax::Int64, sinit::Int64, d::Vector{Int64})
    # Déduction du nombre de mois
    nbmois::Int64 = length(d)

    # Déclaration d'un modèle
    m::Model = Model(solverSelected)
    set_silent(m)

    # Déclaration des variables
    @variable(m, x[1:nbmois] >= 0, integer = true)  # Nombre de peaux achetées
    @variable(m, s[1:nbmois] >= 0, integer = true)  # Nombre de peaux stockées
    @variable(m, t[1:nbmois], Bin)                  # Indicateur d'achat

    # Fonction objectif : Minimiser les coûts d'achat, de stockage et la commission
    @objective(m, Min, sum(ca*x[i] + cs*s[i] + cc*t[i] for i in 1:nbmois))

    # Contraintes d'équilibre des stocks
    @constraint(m, x[1] + sinit == d[1] + s[1])
    for i in 2:nbmois
        @constraint(m, x[i] + s[i-1] == d[i] + s[i])
    end

    # Contraintes de limite d'achat
    @constraint(m, [i=1:nbmois], x[i] <= nbmax)

    # Activation de la commission seulement si achat
    @constraint(m, [i=1:nbmois], x[i] <= nbmax * t[i])

    # Résolution
    optimize!(m)

    # Affichage des résultats
    status = termination_status(m)

    if status == MOI.OPTIMAL
        println("Problème résolu à l'optimalité")
        println("Coût minimal : ", objective_value(m))
        println("Achats : ", value.(x))
        println("Stocks : ", value.(s))
        println("Commissions : ", value.(t))
    elseif status == MOI.INFEASIBLE
        println("Problème impossible !")
    elseif status == MOI.INFEASIBLE_OR_UNBOUNDED
        println("Problème non borné !")
    end
end

function model_solve_tp1_q2()
    # Déclaration des données
    ca::Int64 = 200
    cs::Int64 = 6
    cc::Int64 = 8000
    nbmax::Int64 = 500
    sinit::Int64 = 200
    d::Vector{Int64} = [400, 800, 400, 200, 300]

    # Appel de la fonction de résolution
    model_solve_q2(HiGHS.Optimizer, ca, cs, cc, nbmax, sinit, d)
end
