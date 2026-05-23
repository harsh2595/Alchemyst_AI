#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KEY_PATH="${KEY_PATH:-$ROOT_DIR/.ssh/alchemyst-devops-key}"
AWS_REGION="${AWS_REGION:-ap-south-1}"
ALLOWED_HTTP_CIDR="${ALLOWED_HTTP_CIDR:-0.0.0.0/0}"
ALLOWED_SSH_CIDR="${ALLOWED_SSH_CIDR:-0.0.0.0/0}"

if ! command -v terraform >/dev/null 2>&1; then
  echo "Missing required command: terraform" >&2
  exit 1
fi

mkdir -p "$ROOT_DIR/.ssh"

if [ ! -f "$KEY_PATH.pub" ]; then
  ssh-keygen -t ed25519 -N "" -f "$KEY_PATH" -C "alchemyst-devops"
fi

cd "$ROOT_DIR/terraform"
terraform init
terraform destroy -auto-approve \
  -var "aws_region=$AWS_REGION" \
  -var "allowed_http_cidr=$ALLOWED_HTTP_CIDR" \
  -var "allowed_ssh_cidr=$ALLOWED_SSH_CIDR" \
  -var "public_key_path=$KEY_PATH.pub"

rm -f "$ROOT_DIR/ansible/inventory.ini"

echo "Destroyed Terraform-managed AWS resources."
