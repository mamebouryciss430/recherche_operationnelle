#= Ex 2.2 problème de couverture d'ensemble modèle implicite
   Pour commencer, les indices des caméras sont remplacés par des entiers dans la modélisation
   (Il n'y a pas de moyen direct d'indicer un tableau avec autre chose que des entiers en Julia)
   Nous partons sur une modélisation implicite du même type que pour le TP1 =#

using JuMP, HiGHS
using Printf # pour pouvoir faire des affichages "à la C"

# Fonction de modélisation implicite du problème retournant
function model_musee_implicite(solverSelected::DataType, A::Matrix{Int64}, b::Vector{Int64})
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
    @constraint(m, Salle[i=1:nbSalles], sum(A[i,j]x[j] for j in 1:nbCam) >= b[i])

    # Valeur retournée
    return m
end

# Fonction passant des données puis lançant la résolution
function model_solve_musee()
    # Déclaration des données
    #                    1 2 3 4 5 6 7 8 9 1011121314151617
    #                    B C D E F G H I J K L M N O P Q R
    A::Array{Int64,2} = [1 0 0 1 1 0 0 0 0 0 0 0 0 0 0 0 0;
                         1 1 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
                         0 0 1 0 0 0 1 1 0 0 0 0 0 0 0 0 0;
                         0 0 0 1 0 1 0 0 0 0 1 1 0 0 0 0 0;
                         0 1 0 0 1 1 1 0 1 1 0 0 0 0 0 0 0;
                         0 0 0 0 0 0 0 1 1 0 0 0 0 0 1 0 0;
                         0 0 0 0 0 0 0 0 0 0 0 1 1 0 0 0 0;
                         0 0 0 0 0 0 0 0 0 1 1 0 1 1 0 0 1;
                         0 0 0 0 0 0 0 0 0 0 0 0 0 1 1 1 0;
                         0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 1 1]

    b::Vector{Int64} = [if i != 4 1 else 2 end for i in 1:10] # Tableau de 10 cases initialisées à 1 sauf si i == 4, on a alors 2

    # Création d'un modèle complété à partir des données
    m::Model = model_musee_implicite(HiGHS.Optimizer,A,b)

    #println(m)

    # Résolution
    optimize!(m)

    # Affichage des résultats (ici assez complet pour gérer certains cas d'"erreur")
    status = termination_status(m)

    if status == MOI.OPTIMAL
        println("Problème résolu à l'optimalité")
        println("z = ",objective_value(m)) # affichage de la valeur optimale
        println("x = ",value.(m[:x])) # x est visible directement dans la fonction model_musee_implicite mais il faut ici passer par m pour le retrouver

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
        println("Problème impossible!")
    elseif status == MOI.INFEASIBLE_OR_UNBOUNDED
        println("Problème non borné!")
    end
end
