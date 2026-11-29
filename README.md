# EcoTrack Analytics

> @author: Lucas Contreras Hodapp - Groupe B

Une organisation souhaite analyser des séries de mesures et conserver les résultats. Depuis une page React, l’utilisateur lance un calcul. L’API Node.js demande au service Python de calculer la moyenne et le maximum, puis enregistre le résultat dans PostgreSQL. La page affiche le résultat et l’historique.

```mermaid
flowchart TD
    F["Frontend React"] -->|"Requête depuis le navigateur"| A["API Node.js"]
    A -->|"Nombres"| W["Worker Python"]
    W -->|"Moyenne et maximum"| A
    A -->|"Sauvegarde et historique"| D["PostgreSQL"]
    A -->|"Résultat et historique"| F
```

Le JavaScript React s’exécute dans le navigateur. Le conteneur frontend sert les fichiers de la page. Le navigateur appelle localhost:5000 ; dans Docker, l’API contacte worker et db par leur nom de service.

## Votre mission

### 1. Identifier les services

| Dossier ou service | Technologie | Commande de lancement | Port |
|---|---|---|---|
| frontend | React et serveur Node.js | npm run build puis npm start | 3000 |
| api | Node.js Express | npm start | 5000 |
| worker | Python Flask | python app.py | 8000 |
| db | Image postgres:15-alpine | À configurer dans Compose | 5432 interne |


### 2. Tester Python avec un venv

Windows PowerShell :

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```

Linux ou macOS :

```bash
python3 -m venv .venv
source .venv/bin/activate
```

Puis :

```bash
python -m pip install -r worker/requirements.txt
python -c "import sys; print(sys.executable)"
python worker/app.py
```

Le chemin Python doit contenir .venv. Ouvrir http://localhost:8000/health : résultat attendu {"status":"ok"}.


### 3. Créer les images

Depuis la racine du projet :

```bash
docker build -f frontend/dockerfile -t ecotrack-frontend ./frontend
docker build -f api/dockerfile -t ecotrack-api ./api
docker build -f worker/dockerfile -t ecotrack-worker ./worker
```

Ou construire les trois images avec Compose :

```bash
docker compose build
```

### 4. Configurer Compose

Le fichier `compose.yaml` définit les quatre services, les deux réseaux `frontend` et `backend`, le volume `db_data` et le secret partagé entre `db` et `api`. Seuls les ports 3000 et 5000 sont publiés.

### 5. Ajouter le secret

Avant le premier lancement, créer le fichier `db_password.txt`.

Windows PowerShell :

```powershell
Set-Content db_password.txt 'mO2pace_' -Encoding ascii -NoNewline
```

Linux ou macOS :

```bash
printf 'mO2pace_' > db_password.txt
```

### 6. Lancer et vérifier

À la racine du projet :

```bash
docker compose config -q
docker compose up -d --build
docker compose ps -a
```

Ouvrir http://localhost:3000 pour l’interface et http://localhost:5000/status pour vérifier le backend : `api`, `db` et `worker` doivent être à `ok`.

Consulter les logs si nécessaire :

```bash
docker compose logs api
docker compose logs worker
docker compose logs db
docker compose logs frontend
```

Arrêter les conteneurs en conservant les données :

```bash
docker compose down
```

Arrêter et supprimer aussi les données PostgreSQL :

```bash
docker compose down -v
```

### 7. Compléter le dépôt et remettre

Inclure le code fourni, les trois Dockerfiles, les `.dockerignore`, `compose.yaml`, `worker/requirements.txt`, `.gitignore`, `EVIDENCE.md` et ce README complété.

Ajouter ici :

- Les noms du binôme et le groupe.

> Lucas Contreras Hodapp - groupe B

- Vos commandes de lancement et d’arrêt.

```bash
docker compose up -d --build
docker compose down
```

Pour supprimer aussi les données PostgreSQL :

```bash
docker compose down -v
```

- Vos preuves : commande ou action, résultat observé et explication.

Les commandes, résultats et explications des tests sont dans [EVIDENCE.md](EVIDENCE.md).

- Les vérifications du calcul, de la persistance, des réseaux et du secret.

Pour `[10,20,30]`, la moyenne est `20` et le maximum `30`. L’analyse est enregistrée et reste présente après recréation des conteneurs. L’API utilise les deux réseaux ; seuls les ports 3000 et 5000 sont publiés. Le secret est présent dans `db` et `api`.

Exclure `db_password.txt`, `.env`, `.venv` et `node_modules`. Après un nouveau clonage, un lecteur doit pouvoir recréer le secret (section 5) et démarrer l’application (section 6).


### Endpoints fournis

| Service | Méthode et chemin | Rôle |
|---|---|---|
| worker | GET /health | Vérifier Python |
| worker | POST /analyze | Recevoir {"numbers":[10,20,30]} et calculer |
| api | GET /health | Vérifier le processus Node.js |
| api | GET /status | Vérifier PostgreSQL et worker |
| api | POST /analyze | Calculer via Python et enregistrer |
| api | GET /history | Lire les 50 derniers résultats |

---

## TODO

- [x] Environnement Python : Dépendances installées dans le venv et calcul vérifié.
- [x] Images Docker avec Dockerfiles : Les trois images se construisent et lancent les services.
- [x] Déploiement Compose : Les quatre services fonctionnent : calcul et historique accessibles depuis React.
- [x] Réseaux et port : Deux réseaux conformes, ports adaptés et communications vérifiées.
- [x] Persistance de donne : Historique conservé
- [x] Dépôt et README : Fichiers attendus présents ; README permettant de relancer et vérifier l’application.
