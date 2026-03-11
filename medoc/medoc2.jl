
#= Première modélisation vue en cours
   Il s'agit ici encore d'une modélisation explicite
   Un tableau de variables est ici utilisé à la place des 4 variables =#

# On utilisera les packages suivants
using JuMP, HiGHS

# Fonction instanciant le modéle et enchaînant immédiatement sur sa résolution
# L'utilisation d'une fonction pour cela (comme pour tout le reste) est préférable car cela évite l'utilisation de variables globales,
# et ne surcharge pas le REPL de variables.
# Après son chargement, on pourra appeler cette fonction dans le REPL
function model_solve_medoc2()
    # Déclaration d'un modèle (initialement vide), c'est ici qu'on spécifie le solveur utilisé (GLPK)
    m::Model = Model(HiGHS.Optimizer)
    set_silent(m) # Pour limiter les affichages de HiGHS

    # Déclaration des variables
    @variable(m,x[1:4] >= 0)

    # Déclaration de la fonction objectif (avec le sens d'optimisation)
    @objective(m, Max, 15x[1] + 60x[2] + 4x[3] + 20x[4])

    # Déclaration des contraintes
    # (leur donner un nom est ici facultatif, mais s'imposera ensuite pour grouper des contraintes)
    @constraint(m, Toxine1, 20x[1] + 20x[2] + 10x[3] + 40x[4] <= 21)
    @constraint(m, Toxine2, 10x[1] + 30x[2] + 20x[3] <= 6)
    @constraint(m, Toxine3, 20x[1] + 40x[2] + 30x[3] + 10x[4] <= 14)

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
