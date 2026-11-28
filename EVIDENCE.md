# Preuves des tests

Tests réalisés le 28 novembre 2026.

## 1. Venv Python

```powershell
.\.venv\Scripts\python.exe -c "import sys; print(sys.executable)"
.\.venv\Scripts\python.exe worker/app.py
```

Dans un autre terminal :

```powershell
Invoke-RestMethod http://localhost:8000/health
Invoke-RestMethod -Uri http://localhost:8000/analyze -Method Post -ContentType 'application/json' -Body '{"numbers":[10,20,30]}'
```

Résultat : Python utilise .venv, la santé renvoie ok, la moyenne vaut 20 et le maximum 30. Arrêter le worker local avec Ctrl+C.

## 2. Construction et lancement

```powershell
docker compose config -q
docker compose up -d --build
docker compose ps -a
```

Résultat : configuration valide, trois images construites et quatre services démarrés. `db` et `api` sont `healthy`.

## 3. Calcul et historique

```powershell
Invoke-RestMethod http://localhost:5000/status
Invoke-RestMethod -Uri http://localhost:5000/analyze -Method Post -ContentType 'application/json' -Body '{"numbers":[10,20,30]}'
Invoke-RestMethod http://localhost:5000/history
```

Résultat : `api`, `db` et `worker` à `ok`. Moyenne `20`, maximum `30`, analyse enregistrée dans l’historique.

## 4. Persistance

```powershell
docker compose up -d --force-recreate --wait db api
Invoke-RestMethod http://localhost:5000/history
```

Résultat : l’analyse de test (id `9`) est toujours présente après recréation des conteneurs grâce au volume `db_data`.

## 5. Réseaux et ports

```powershell
docker inspect ecotrack-api --format '{{json .NetworkSettings.Networks}}'
docker network inspect r509_projet_final_ecotrack_backend --format '{{.Internal}}'
docker compose ps
```

Résultat : l’API est sur les deux réseaux, le backend est interne (`true`) et seuls les ports 3000 et 5000 sont publiés. Le préfixe du réseau dépend du nom du projet Compose.

## 6. Secret

```powershell
docker compose exec -T db test -s /run/secrets/db_password
$LASTEXITCODE
docker compose exec -T api test -s /run/secrets/db_password
$LASTEXITCODE
```

Résultat : code `0` dans les deux cas ; le secret est présent et non vide sans afficher le mot de passe.
