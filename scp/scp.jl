using JuMP, HiGHS

# Fonction de modélisation du problème de couverture d'ensemble à coût unique
function modelSCP(A::Vector{Vector{Int64}},nbvar::Int64,nbcontr::Int64)
    # Déclaration d'un modèle (initialement vide)
    m::Model = Model(HiGHS.Optimizer)
    #set_silent(m) # Mis en commentaire pour comprendre ce qu'il se passe pendant qu'on attend

    # Déclaration des variables
    @variable(m, x[1:nbvar], binary = true)

    # Déclaration de la fonction objectif (avec le sens d'optimisation)
    @objective(m, Min, sum(x[j] for j in 1:nbvar))

    # Déclaration des contraintes
    @constraint(m, Salle[i=1:nbcontr], sum(x[j] for j in A[i]) >= 1)

    # Retour
    return m
end

# Fonction de résolution de ce problème, puis d'affichage des résultats
function solveSCP(m::Model)
    # Résolution
    optimize!(m)
    status = termination_status(m)

    # Affichage des résultats (ici assez complet pour gérer certains cas d'"erreur")
    if status == MOI.OPTIMAL
        println("Problème résolu à l'optimalité")

        println("z = ",round(Int64,objective_value(m))) # affichage de la valeur optimale
        println("x = ",value.(m[:x])) # affichage des valeurs du vecteur de variables issues du modèle

        # On peut trouver le premier affichage lourd, et préférer se limiter aux variables fixées à 1 dans l'affichage
        print("Liste des variables fixées à 1 : ")
        for i in 1:num_variables(m)
            if isapprox(value(m[:x][i]),1)
                print(i," ")
            end
        end
        println()

    elseif status == MOI.INFEASIBLE
        println("Problème impossible")

    elseif status == MOI.INFEASIBLE_OR_UNBOUNDED
        println("Problème non-borné")
    end
end

#= Fonction qui parse un fichier (au format de l'ORLib) pour le problème de couverture d'ensemble à coût unique) et retourne :
   - le nombre de contraintes
   - le nombre de variables
   - un vecteur de vecteurs d'entiers représentant pour chaque contrainte, les variables y intervenant =#
function parseFichier(nomFichier::String)
    # Ouverture d'un fichier en lecture
    f::IOStream = open(nomFichier,"r")

    # Lecture de la première ligne pour connaître le nombre de contraintes et le nombre de variables
    s::String = readline(f) # lecture d'une ligne et stockage dans une chaîne de caractères
    tab::Vector{Int64} = parse.(Int64,split(s," ",keepempty = false)) # Segmentation de la ligne en plusieurs entiers, à stocker dans un tableau
    nbcontr::Int64 = tab[1]
    nbvar::Int64 = tab[2]

    # Allocation mémoire pour le vecteur de vecteur d'entiers
    A::Vector{Vector{Int64}} = Vector{Vector{Int64}}(undef,nbcontr)

    nb::Int64 = 0
    cpt::Int64 = 0 # simples déclarations qui ne sont pas possibles dans une boucle car une variable ne peut être déclarée qu'une seule fois

    # Lecture des contraintes
    for i in 1:nbcontr
        s = readline(f)
        tab = parse.(Int64,split(s," ",keepempty = false))
        nb = tab[1] # nombre de variables apparaissant dans la contrainte i
        A[i] = Vector{Int64}(undef,0)
        sizehint!(A[i],nb) # Indication de la taille du tableau au compilateur pour éviter des réallocations mémoires successives
        cpt = nb
        while (cpt > 0)
            s = readline(f)
            tab = parse.(Int64,split(s," ",keepempty = false)) # Chaque ligne contient un certain nombre d'éléments de la contrainte...
            append!(A[i],tab) #... que l'on ajoute au tableau stockant ces éléments
            cpt = cpt - length(tab)
        end
    end

    # Fermeture du fichier
    close(f)

    return nbcontr, nbvar, A
end

# fonction qui lit une instance numérique, construit le modèle et le résout
function mainSCP(nomFichier::String)
    nbcontr::Int64, nbvar::Int64, A::Vector{Vector{Int64}} = parseFichier(nomFichier) # Lecture des données du problème dans un fichier
    m = modelSCP(A,nbvar,nbcontr) # Construction du modèle
    solveSCP(m) # Résolution et affichage des résultats
end
