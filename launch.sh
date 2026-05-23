#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KEY_PATH="${KEY_PATH:-$ROOT_DIR/.ssh/alchemyst-devops-key}"
AWS_REGION="${AWS_REGION:-ap-south-1}"
ALLOWED_HTTP_CIDR="${ALLOWED_HTTP_CIDR:-0.0.0.0/0}"
ALLOWED_SSH_CIDR="${ALLOWED_SSH_CIDR:-0.0.0.0/0}"

need() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing required command: $1" >&2
    exit 1
  fi
}

need terraform
need ansible
need ansible-playbook
need ssh-keygen

mkdir -p "$ROOT_DIR/.ssh"
chmod 700 "$ROOT_DIR/.ssh"

if [ ! -f "$KEY_PATH" ]; then
  ssh-keygen -t ed25519 -N "" -f "$KEY_PATH" -C "alchemyst-devops"
fi

chmod 600 "$KEY_PATH"

cd "$ROOT_DIR/terraform"
terraform init
terraform apply -auto-approve \
  -var "aws_region=$AWS_REGION" \
  -var "allowed_http_cidr=$ALLOWED_HTTP_CIDR" \
  -var "allowed_ssh_cidr=$ALLOWED_SSH_CIDR" \
  -var "public_key_path=$KEY_PATH.pub"

API_PUBLIC_IP="$(terraform output -raw api_public_ip)"
API_PRIVATE_IP="$(terraform output -raw api_gateway_private_ip)"
CALLER_PRIVATE_IP="$(terraform output -raw caller_private_ip)"
INFERENCE_PRIVATE_IP="$(terraform output -raw inference_private_ip)"
API_URL="$(terraform output -raw api_url)"

cd "$ROOT_DIR"
SSH_COMMON_ARGS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR"
cat > "$ROOT_DIR/ansible/inventory.ini" <<EOF
[api_gateway]
api ansible_host=$API_PUBLIC_IP private_ip=$API_PRIVATE_IP ansible_ssh_common_args='$SSH_COMMON_ARGS'

[caller_worker]
caller ansible_host=$CALLER_PRIVATE_IP private_ip=$CALLER_PRIVATE_IP ansible_ssh_common_args='$SSH_COMMON_ARGS -o ProxyCommand="ssh -i $KEY_PATH $SSH_COMMON_ARGS -W %h:%p ubuntu@$API_PUBLIC_IP"'

[inference_worker]
inference ansible_host=$INFERENCE_PRIVATE_IP private_ip=$INFERENCE_PRIVATE_IP ansible_ssh_common_args='$SSH_COMMON_ARGS -o ProxyCommand="ssh -i $KEY_PATH $SSH_COMMON_ARGS -W %h:%p ubuntu@$API_PUBLIC_IP"'

[all:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=$KEY_PATH
ansible_python_interpreter=/usr/bin/python3
EOF

echo "Waiting for SSH through the API gateway..."
for attempt in {1..30}; do
  if ANSIBLE_HOST_KEY_CHECKING=False ansible all -i "$ROOT_DIR/ansible/inventory.ini" -m ping >/dev/null 2>&1; then
    break
  fi

  if [ "$attempt" -eq 30 ]; then
    echo "Timed out waiting for SSH. Check EC2 instance status and security group rules." >&2
    exit 1
  fi

  sleep 10
done

ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i "$ROOT_DIR/ansible/inventory.ini" "$ROOT_DIR/ansible/site.yml"

cat <<EOF

Deployment complete.

API URL:
  $API_URL

Test command:
  curl -sS -X POST "$API_URL/v1/chat/completions" \\
    -H 'Content-Type: application/json' \\
    -d '{"messages":[{"role":"user","content":"Explain private subnets in one sentence."}],"max_new_tokens":64}'

EOF
