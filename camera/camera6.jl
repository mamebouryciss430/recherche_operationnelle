#= Ex 2.2 problème de couverture d'ensemble modèle implicite
   Une solution un peu moins efficace : remplacer le vecteur de vecteurs,
   par un dictionnaire qui associe une clé entière à un vecteur de caractères
   Cette solution ne se justifie pas ici, mais elle serait utile si les indices des contraintes n'étaient pas entiers =#

using JuMP, HiGHS

# Fonction de modélisation implicite du problème

function model_musee_implicite6(solverSelected::DataType, indCam::Vector{Char}, A::Dict{Int64,Vector{Char}}, b::Vector{Int})
    # Déclaration d'un modèle (initialement vide)
    m::Model = Model(solverSelected)
    set_silent(m) # Pour limiter les affichages de HiGHS

    # Déduction du nombre de salles à partir des données
    nbSalles::Int64 = length(b)

    # Déclaration des variables
    @variable(m, x[indCam], binary = true)

    # Déclaration de la fonction objectif (avec le sens d'optimisation)
    @objective(m, Min, sum(x[j] for j in indCam))

    # Déclaration des contraintes
    @constraint(m, Salle[i=1:nbSalles], sum(x[j] for j in A[i]) >= b[i])

    # Valeur retournée
    return m
end


function model_solve_musee6()
    # Déclaration des données
    indCam::Vector{Char} = collect(Char,'B':'R') # Définition du tableau ['B','C','D',...,'Q','R']
    A::Dict{Int64,Vector{Char}} = Dict(1 => ['B','E','F'],
                                        2 => ['B','C','D'],
                                        3 => ['D','H','I'],
                                        4 => ['E','G','L','M'],
                                        5 => ['C','F','G','H','J','K'],
                                        6 => ['I','J','P'],
                                        7 => ['M','N'],
                                        8 => ['K','L','N','O','R'],
                                        9 => ['O','P','Q'],
                                        10 => ['Q','R'])
    b::Vector{Int64} = [if i != 4 1 else 2 end for i in 1:10]

    # Création d'un modèle complété à partir des données
    m::Model = model_musee_implicite6(HiGHS.Optimizer,indCam,A,b)

    #print(m)

    # Résolution
    optimize!(m)

    # Affichage des résultats (ici assez complet pour gérer certains cas d'"erreur")
    status = termination_status(m)

    if status == MOI.OPTIMAL
        println("Problème résolu à l'optimalité")

        println("z = ",objective_value(m)) # affichage de la valeur optimale
        println("x = ",value.(m[:x])) # affichage des valeurs du vecteur de variables issues du modèle

        # On peut trouver le premier affichage lourd, et préférer se limiter aux variables fixées à 1 dans l'affichage
        print("Liste des portes sélectionnées pour le positionnement d'une caméra : ")
        for i in indCam
            if isapprox(value(m[:x][i]),1) # isapprox est utilisée pour tester l'égalité (approximative) entre des nombres flottants
                print(i," ")
            end
        end
        println()
    elseif status == MOI.INFEASIBLE
        println("Problème non-borné")

    elseif status == MOI.INFEASIBLE_OR_UNBOUNDED
        println("Problème impossible")
    end
end
