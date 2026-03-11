


# On utilisera les packages suivants
using JuMP, HiGHS



function model_solve_distanciel11_implicite(solverSelected::DataType, c::Vector{Int64}, A::Matrix{Int64},b::Vector{Int64})
    # Déclaration d'un modèle (initialement vide)
    m::Model = Model(solverSelected)
    set_silent(m) # Pour limiter les affichages de HiGHS

    # Déduction du nombre de variables et du nombre de contraintes à partir des données
    lignes::Int64 = size(A,1) 
    variables::Int64 = size(A,2) 

    # Déclaration des variables
    @variable(m,x[1:variables] >= 0, integer = true)

    # Déclaration de la fonction objectif (avec le sens d'optimisation)
    @objective(m, Max, sum(c[j]x[j] for j in 1:variables))

    # Déclaration des contraintes
    @constraint(m, Toxine[i=1:lignes], sum(A[i,j]x[j] for j in 1:variables) <= b[i])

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

# fonction initialisant des données avant de faire appel à la fonction model_solve_medoc_implicite
# C'est cette fonction qu'on appellera dans le REPL
function model_solve_distanciel11()
    # Déclaration des données

    c::Vector{Int64} = [3,2]
    A::Matrix{Int64} =  [-3 4;
                         2 2;
                         4 -5
                        ]
    b::Vector{Int64} = [6,11,10]

    # Création d'un modèle complété à partir des données
    model_solve_distanciel11_implicite(HiGHS.Optimizer,c,A,b)
end



function model_solve_distanciel12_implicite(solverSelected::DataType, c::Vector{Int64}, A::Matrix{Int64},b::Vector{Int64})
    # Déclaration d'un modèle (initialement vide)
    m::Model = Model(solverSelected)
    set_silent(m) # Pour limiter les affichages de HiGHS

    # Déduction du nombre de variables et du nombre de contraintes à partir des données
    lignes::Int64 = size(A,1) 
    variables::Int64 = size(A,2) 

    # Déclaration des variables
    @variable(m,x[1:variables] >= 0, integer = true)

    # Déclaration de la fonction objectif (avec le sens d'optimisation)
    @objective(m, Max, sum(c[j]x[j] for j in 1:variables))

    # Déclaration des contraintes
    @constraint(m, Toxine[i=1:lignes], sum(A[i,j]x[j] for j in 1:variables) <= b[i])

    # Résolution
    optimize!(m)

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

# fonction initialisant des données avant de faire appel à la fonction model_solve_medoc_implicite
# C'est cette fonction qu'on appellera dans le REPL
function model_solve_distanciel12()
    # Déclaration des données

    c::Vector{Int64} = [14, 4, 13, 12,3,20,4]
    A::Matrix{Int64} =  [8 9 4 2 6 6 9;
                         5 1 3 5 0 2 1;
                         5 4 6 4 1 4 2
                        ]
    b::Vector{Int64} = [200, 150, 175]

    # Création d'un modèle complété à partir des données
    model_solve_distanciel12_implicite(HiGHS.Optimizer,c,A,b)
end
