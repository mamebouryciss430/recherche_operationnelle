using JuMP, HiGHS

function model_distanciel11()
    # Déclaration d'un modèle (initialement vide), c'est ici qu'on spécifie le solveur utilisé (GLPK)
    m::Model = Model(HiGHS.Optimizer)
    set_silent(m) # Pour limiter les affichages de HiGHS

    # Déclaration des variables
    @variable(m,x[1:2] >= 0)

    # Déclaration de la fonction objectif (avec le sens d'optimisation)
    @objective(m, Max, 3x[1] + 2x[2])

    # Déclaration des contraintes
    # (leur donner un nom est ici facultatif, mais s'imposera ensuite pour grouper des contraintes)
    @constraint(m, sc11, -3x[1] + 4x[2] <= 6)
    @constraint(m, sc12, 2x[1] + 2x[2] <= 11)
    @constraint(m, sc13, 4x[1] -5x[2] <= 10)

    # Résolution
    optimize!(m)

    # Affichage des résultats (ici assez complet pour gérer certains cas d'"erreur")
    status = termination_status(m)

    if status == MOI.OPTIMAL
        println("Problème résolu à l'optimalité")
        println("z = ",objective_value(m)) # affichage de la valeur optimale
        println("x = ",value.(x))
    elseif status == MOI.INFEASIBLE
        println("Problème impossible!")
    elseif status == MOI.INFEASIBLE_OR_UNBOUNDED
        println("Problème non borné!")
    end
end

function model_distanciel12()
    # Déclaration d'un modèle (initialement vide), c'est ici qu'on spécifie le solveur utilisé (GLPK)
    m::Model = Model(HiGHS.Optimizer)
    set_silent(m) # Pour limiter les affichages de HiGHS

    # Déclaration des variables
    @variable(m,x[1:7] >= 0)

    # Déclaration de la fonction objectif (avec le sens d'optimisation)
    @objective(m, Max, 14x[1] + 4x[2] + 13x[3] + 12x[4] + 3x[5] + 20x[6] + 4x[7])

    # Déclaration des contraintes
    # (leur donner un nom est ici facultatif, mais s'imposera ensuite pour grouper des contraintes)
    @constraint(m, sc21, 8x[1] + 9x[2] + 4x[3] + 2x[4] + 6x[5] + 6x[6] + 9x[7] <= 200)
    @constraint(m, sc22, 5x[1] + 1x[2] + 3x[3] + 5x[4] + 2x[6] + 7x[7] <= 150)
    @constraint(m, sc23, 5x[1] + 4x[2] + 6x[3] + 4x[4] + 1x[5] + 4x[6] + 2x[7]<= 175)

    # Résolution
    optimize!(m)

    # Affichage des résultats (ici assez complet pour gérer certains cas d'"erreur")
    status = termination_status(m)

    if status == MOI.OPTIMAL
        println("Problème résolu à l'optimalité")
        println("z = ",objective_value(m)) # affichage de la valeur optimale
        println("x = ",value.(x))
    elseif status == MOI.INFEASIBLE
        println("Problème impossible!")
    elseif status == MOI.INFEASIBLE_OR_UNBOUNDED
        println("Problème non borné!")
    end
end