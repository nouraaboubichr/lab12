# LAB 12 — Benchmark Spring Boot, Express.js et Laravel

Comparaison de trois API CRUD de produits sur la même base MySQL 8, avec JMeter et Docker Compose.

## Démarrage (Windows, Linux ou macOS)

Prérequis : Docker Desktop / Docker Compose, JMeter 5.6.x avec Java, et Python 3 pour le résumé CSV.
Docker construit les trois applications. Maven, Node, PHP et Composer sont fournis dans les images de build/runtime ; aucune installation de ces outils sur l'hôte n'est nécessaire.

Dans le dossier lab12 :

```bash
docker compose up -d --build
docker compose ps
```

MySQL initialise les trois produits via init.sql au premier démarrage du volume. Les API attendent que la table soit disponible. Si nécessaire consulter docker compose logs -f.
Les ports sont liés à localhost pour ce labo.

| API | URL |
|---|---|
| Spring Boot (Java 21, JPA) | http://localhost:8080/api/products |
| Express.js (Node 20, mysql2) | http://localhost:3000/api/products |
| Laravel (PHP 8.2, Laravel 12, Eloquent) | http://localhost:8000/api/products |

Importer LAB12.postman_collection.json, lancer les trois requêtes GET. Les trois API exposent GET, GET par id, POST (201), PUT (200), DELETE (204). Les réponses JSON présentent id, name, price.

## Tests JMeter

Il y a deux plans : jmeter/testplan.jmx (GET), jmeter/testplan-write.jmx (POST → PUT → DELETE). Le second extrait l'id créé par POST pour chaque utilisateur ; pas de suppression concurrente du produit 1. Les deux plans valident les codes HTTP.
Paramètres : -Jport, -Jhost, -Jthreads, -Jramp, -Jduration. Dans JMeter GUI, ouvrir le plan, modifier les paramètres si besoin ; utiliser la CLI pour les tests réels.

| Utilisateurs | Ramp-up (s) | Durée (s) |
|---:|---:|---:|
| 10 | 5 | 60 |
| 50 | 10 | 120 |
| 100 | 15 | 180 |
| 200 | 20 | 240 |

Exemple Windows CMD ou terminal :

```bash
jmeter -n -t jmeter/testplan.jmx -Jport=8080 -Jthreads=10 -Jramp=5 -Jduration=60 -l spring10.jtl -j spring10.log -e -o report-spring10
```

Pour les autres API, remplacer le port par 3000 ou 8000. Pour les écritures remplacer le plan par testplan-write.jmx. Utiliser un nom de fichier JTL et un dossier de rapport nouveaux à chaque test.

## Réinitialisation

La commande suivante supprime toutes les données de la table products de ce laboratoire et insère à nouveau les trois lignes de départ. Ne pas l'utiliser sur des données importantes.

Git Bash / Linux :

```bash
bash scripts/reset_db.sh
```

PowerShell :

```powershell
powershell -ExecutionPolicy Bypass -File scripts/reset_db.ps1
```

## Exécuter les scénarios automatiquement

Sous Git Bash/Linux : lancer bash scripts/benchmark.sh 10 pour un seul niveau, ou bash scripts/benchmark.sh pour tous les niveaux (24 scénarios, plusieurs dizaines de minutes).
Le script teste chaque API séparément, réinitialise la table avant chaque scénario, collecte les statistiques Docker toutes les cinq secondes et produit un rapport HTML JMeter et un résumé summary.csv. Python 3 est nécessaire. Les résultats sont enregistrés dans results/ avec un horodatage.
Sous Windows, exécuter les commandes JMeter individuelles et collecter Docker stats pendant les tests.
<img width="849" height="340" alt="image" src="https://github.com/user-attachments/assets/64f37b71-9cae-465f-b372-43a739914903" />
<img width="866" height="343" alt="image" src="https://github.com/user-attachments/assets/3169d84e-3358-4af3-b5d7-db892488b204" />

