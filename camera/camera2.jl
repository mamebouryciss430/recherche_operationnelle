#= Ex 2.2 problème de couverture d'ensemble modèle implicite
   Pour commencer, les indices des caméras sont remplacés par des entiers dans la modélisation
   (Il n'y a pas de moyen direct d'indicer un tableau avec autre chose que des entiers en Julia)
   La matrice des contraintes (pleine) est maintenant remplacée par une matrice creuse =#

using JuMP, HiGHS
using Printf
using SparseArrays # Pour utiliser des matrices creuses

# Fonction de modélisation implicite du problème
function model_musee_implicite2(solverSelected::DataType, A::SparseMatrixCSC{Int64,Int64}, b::Vector{Int64})
    # Déclaration d'un modèle (initialement vide)
    m::Model = Model(solverSelected)
    set_silent(m) # Pour limiter les affichages de HiGHS

    # Déduction du nombre de salles à partir des données
    nbSalles::Int64, nbCam::Int64 = size(A)

    # Déclaration des variables
    @variable(m, x[1:nbCam], binary = true)

    # Déclaration de la fonction objectif (avec le sens d'optimisation)
    @objective(m, Min, sum(x[j] for j in 1:nbCam))

    # Déclaration des contraintes
    @constraint(m, Salle[i=1:nbSalles], sum(A[i,j]x[j] for j in findall(!iszero,A[i,:])) >= b[i])
    # Alternative (quand on sait d'avance que les valeurs de la matrice creuse sont des 1)
    # @constraint(m, Salle[i=1:nbSalles], sum(x[j] for j in findn(A[i,:])) >= b[i])

    # Valeur retournée
    return m
end

function model_solve_musee2()
    # Déclaration des données
    # Saisie d'une matrice creuse, en indiquant les indices des valeurs différentes de 0, puis les valeurs
    I::Vector{Int64} = [1, 1, 1,
        2, 2, 2,
        3, 3, 3,
        4, 4, 4, 4,
        5, 5, 5, 5, 5, 5,
        6, 6, 6,
        7, 7,
        8, 8, 8, 8, 8,
        9, 9, 9,
        10, 10]
    J::Vector{Int64} = [1, 4, 5,
        1, 2, 3,
        3, 7, 8,
        4, 6, 11, 12,
        2, 5, 6, 7, 9, 10,
        8, 9, 15,
        12, 13,
        10, 11, 13, 14, 17,
        14, 15, 16,
        16, 17]
    V = [1 for i in 1:length(I)]
    # Alternative pour le remplissage de V :
    # V = ones(Int64,lenght(I))

    A::SparseMatrixCSC{Int64,Int64} = sparse(I,J,V)

    b::Vector{Int64} = [if i != 4 1 else 2 end for i in 1:10] # Tableau de 10 cases initialisées à 1 sauf si i == 4, on a alors 2

    # Création d'un modèle complété à partir des données
    m = model_musee_implicite2(HiGHS.Optimizer,A,b)

    #print(m)

    # Résolution
    optimize!(m)

    # Affichage des résultats (ici assez complet pour gérer certains cas d'"erreur")
    status = termination_status(m)

    if status == MOI.OPTIMAL
        println("Problème résolu à l'optimalité")

        println("z = ",objective_value(m)) # affichage de la valeur optimale
        println("x = ",value.(m[:x])) # affichage des valeurs du vecteur de variables issues du modèle

        # Un autre affichage à l'adresse de l'utilisateur qui convertit les indices en lettres
        for i in 1:length(m[:x])
            @printf("x[%c] = %d\n",Char(65 + i),value(m[:x][i])) # On n'a jamais fait mieux que le langage C pour formater des affichages!
            #println("x[",Char(65 + i),"] = ",value(m[:x][i]))
        end

        # On peut trouver le premier affichage lourd, et préférer se limiter aux variables fixées à 1 dans l'affichage
        print("Liste des portes sélectionnées pour le positionnement d'une caméra : ")
        for i in 1:length(m[:x])
            if isapprox(value(m[:x][i]),1) # isapprox est utilisée pour tester l'égalité (approximative) entre des nombres flottants
                print(Char(65 + i)," ")
            end
        end
        println()
    elseif status == MOI.INFEASIBLE
        println("Problème non-borné")

    elseif status == MOI.INFEASIBLE_OR_UNBOUNDED
        println("Problème impossible")
    end
end
