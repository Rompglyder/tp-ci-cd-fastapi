# TP CI/CD — Application FastAPI sur Azure + GitHub Actions

Application FastAPI minimale testée avec `pytest`, conteneurisée, publiée sur GHCR et déployée automatiquement sur une VM Azure à chaque merge sur `main`.

## Architecture

- **Azure** (`terraform/`) : 1 VM Ubuntu 22.04 (`Standard_B1s`), NSG ouvert sur 22 (SSH) et 80 (HTTP), IP publique statique.
- **Ansible** (`ansible/provision.yml`) : installe `docker.io` et le plugin `docker compose`, prépare `/opt/app/docker-compose.yml`.
- **Application** (`app/main.py`, `Dockerfile`) : FastAPI servie par Uvicorn sur le port 8000, mappée sur le port 80 de la VM.
- **CI/CD GitHub Actions** (`.github/workflows/ci-cd.yml`) :
  1. `test` : `pytest` sur chaque push et pull request ;
  2. `build-and-push` (push/merge sur `main`) : build Docker et push sur `ghcr.io/rompglyder/tp-ci-cd-fastapi` (`latest` + SHA du commit), export de l'image en artefact ;
  3. `deploy` (push/merge sur `main`) : SSH sur la VM de prod, `docker load`, mise à jour de `.env` avec le tag du commit, `docker compose up -d`, puis vérification HTTP `/health`.

## Déploiement de l'infrastructure

Prérequis : Terraform, Azure CLI authentifié (`az login`), Ansible, GitHub CLI authentifié (`gh auth login`), `gh` ayant les droits sur le dépôt.

```bash
./deploy.sh
```

Le script :
- crée la clé SSH `~/.ssh/id_ed25519_tp_cicd` si absente ;
- lance `terraform init` + `terraform apply` ;
- attend SSH puis lance le playbook Ansible ;
- configure les secrets GitHub `VM_HOST`, `VM_USER`, `VM_SSH_KEY`.

Ensuite, pousser ou merger sur `main` déclenche la pipeline complète (tests → image → déploiement).

Pour détruire l'infrastructure :

```bash
./destroy.sh
```

## Secrets GitHub

Configurés automatiquement par `./deploy.sh` (ou manuellement dans `Settings > Secrets and variables > Actions`) :

| Secret | Rôle |
|---|---|
| `VM_HOST` | IP publique de la VM de prod |
| `VM_USER` | utilisateur SSH (`azureuser`) |
| `VM_SSH_KEY` | clé privée SSH de déploiement |

Aucune valeur sensible n'est stockée dans le dépôt.
