
#= Première modélisation vue en cours
   Il s'agit ici d'une modélisation explicite =#

# On utilisera les packages suivants
using JuMP, HiGHS

# Fonction instanciant le modéle et enchaînant immédiatement sur sa résolution
# L'utilisation d'une fonction pour cela (comme pour tout le reste) est préférable car cela évite l'utilisation de variables globales,
# et ne surcharge pas le REPL de variables.
# Après son chargement, on pourra appeler cette fonction dans le REPL
function model_solve_medoc1()
    # Déclaration d'un modèle (initialement vide), c'est ici qu'on spécifie le solveur utilisé (GLPK)
    m::Model = Model(HiGHS.Optimizer)
    set_silent(m) # Pour limiter les affichages de HiGHS

    # Déclaration des variables
    @variable(m,x1 >= 0)
    @variable(m,x2 >= 0)
    @variable(m,x3 >= 0)
    @variable(m,x4 >= 0)

    # Déclaration de la fonction objectif (avec le sens d'optimisation)
    @objective(m, Max, 15x1 + 60x2 + 4x3 + 20x4)

    # Déclaration des contraintes
    # (leur donner un nom est ici facultatif, mais s'imposera ensuite pour grouper des contraintes)
    @constraint(m, Toxine1, 20x1 + 20x2 + 10x3 + 40x4 <= 21)
    @constraint(m, Toxine2, 10x1 + 30x2 + 20x3 <= 6)
    @constraint(m, Toxine3, 20x1 + 40x2 + 30x3 + 10x4 <= 14)

    # Résolution
    optimize!(m)

    # Affichage des résultats (ici assez complet pour gérer certains cas d'"erreur")
    status = termination_status(m)

    if status == MOI.OPTIMAL
        println("Problème résolu à l'optimalité")
        println("z = ",objective_value(m)) # affichage de la valeur optimale
        println("x1 = ",value(x1))
        println("x2 = ",value(x2))
        println("x3 = ",value(x3))
        println("x4 = ",value(x4)) # affichage des valeurs des variables
    elseif status == MOI.INFEASIBLE
        println("Problème impossible!")
    elseif status == MOI.INFEASIBLE_OR_UNBOUNDED
        println("Problème non borné!")
    end
end
