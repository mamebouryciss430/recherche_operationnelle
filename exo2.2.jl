using JuMP, GLPK

# Définition des données
A = [1 0 0 1 1 0 0 0 0 0 0 0 0 0 0 0 0;
     1 1 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
     0 0 1 0 0 0 1 1 0 0 0 0 0 0 0 0 0;
     0 0 0 1 0 1 0 0 0 0 1 1 0 0 0 0 0;
     0 1 0 0 1 1 1 0 1 1 0 0 0 0 0 0 0;
     0 0 0 0 0 0 0 1 1 0 0 0 0 0 1 0 0;
     0 0 0 0 0 0 0 0 0 0 0 1 1 0 0 0 0;
     0 0 0 0 0 0 0 0 0 1 1 0 1 1 0 0 1;
     0 0 0 0 0 0 0 0 0 0 0 0 0 1 1 1 0;
     0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 1 1]

b = [1, 1, 1, 2, 1, 1, 1, 1, 1, 1]  # Contraintes minimales
n = size(A, 2)  # Nombre de variables

# Modèle de programmation linéaire
model = Model(GLPK.Optimizer)
@variable(model, x[1:n], Bin)

# Fonction objectif: minimiser le nombre total de x activés
@objective(model, Min, sum(x))

# Contraintes
for i in 1:length(b)
    @constraint(model, sum(A[i, j] * x[j] for j in 1:n) >= b[i])
end

# Résolution du modèle
optimize!(model)

# Affichage des résultats
println("Solution optimale:")
for j in 1:n
    println("x[\$j] = ", value(x[j]))
end
println("Nombre total sélectionné: ", objective_value(model))
