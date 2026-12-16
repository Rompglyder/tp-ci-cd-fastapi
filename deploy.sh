#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SSH_KEY="${SSH_KEY:-$HOME/.ssh/id_ed25519_tp_cicd}"
REPO="${GITHUB_REPOSITORY:-Rompglyder/tp-ci-cd-fastapi}"
ANSIBLE_PLAYBOOK="${ANSIBLE_PLAYBOOK:-$HOME/.venvs/ansible/bin/ansible-playbook}"
if [[ ! -x "$ANSIBLE_PLAYBOOK" ]]; then
  ANSIBLE_PLAYBOOK="$(command -v ansible-playbook)"
fi

if [[ ! -f "$SSH_KEY" ]]; then
  ssh-keygen -t ed25519 -f "$SSH_KEY" -N "" -C "tp-ci-cd-fastapi-deploy"
fi

terraform -chdir="$ROOT_DIR/terraform" init -input=false
terraform -chdir="$ROOT_DIR/terraform" apply -auto-approve -input=false

VM_IP="$(terraform -chdir="$ROOT_DIR/terraform" output -raw vm_public_ip)"
echo "VM de production : $VM_IP"

for i in $(seq 1 40); do
  if ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no \
    -o UserKnownHostsFile=/dev/null -i "$SSH_KEY" azureuser@"$VM_IP" true 2>/dev/null; then
    break
  fi
  if [[ "$i" -eq 40 ]]; then
    echo "SSH indisponible sur $VM_IP" >&2
    exit 1
  fi
  sleep 5
done

ANSIBLE_HOST_KEY_CHECKING=False "$ANSIBLE_PLAYBOOK" \
  -i "$VM_IP," -u azureuser --private-key "$SSH_KEY" \
  "$ROOT_DIR/ansible/provision.yml"

ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -i "$SSH_KEY" \
  azureuser@"$VM_IP" 'docker --version && docker compose version'

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  gh secret set VM_HOST --repo "$REPO" --body "$VM_IP"
  gh secret set VM_USER --repo "$REPO" --body "azureuser"
  gh secret set VM_SSH_KEY --repo "$REPO" < "$SSH_KEY"
  echo "Secrets GitHub (VM_HOST, VM_USER, VM_SSH_KEY) configures pour $REPO"
else
  echo "gh non authentifie : configurez VM_HOST=$VM_IP, VM_USER=azureuser et VM_SSH_KEY manuellement"
fi

echo "Infrastructure prete. Le deploiement applicatif se fait par GitHub Actions (push/merge sur main)."
echo "URL : http://$VM_IP"
