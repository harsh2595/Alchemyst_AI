# Runbook

## Prerequisites

- AWS credentials available through `aws configure`, environment variables, or an instance profile.
- Terraform `>= 1.5`.
- Ansible installed locally.
- An AWS account with EC2, VPC, EIP, and NAT gateway permissions.

## Launch

From the repository root:

```bash
./launch.sh
```

Optional overrides:

```bash
AWS_REGION=ap-south-1 \
ALLOWED_SSH_CIDR="$(curl -s https://checkip.amazonaws.com)/32" \
ALLOWED_HTTP_CIDR="0.0.0.0/0" \
./launch.sh
```

The script creates an SSH key under `.ssh/`, applies Terraform, writes `ansible/inventory.ini` from Terraform outputs, and runs `ansible/site.yml`.

## Test

```bash
API_URL="$(cd terraform && terraform output -raw api_url)"

curl -sS -X POST "$API_URL/v1/chat/completions" \
  -H 'Content-Type: application/json' \
  -d '{"messages":[{"role":"user","content":"Explain private subnets in one sentence."}],"max_new_tokens":64}'
```

## Debug

SSH to the gateway:

```bash
ssh -i .ssh/alchemyst-devops-key ubuntu@"$(cd terraform && terraform output -raw api_public_ip)"
```

Jump to the private caller worker:

```bash
ssh -i .ssh/alchemyst-devops-key \
  -J ubuntu@"$(cd terraform && terraform output -raw api_public_ip)" \
  ubuntu@"$(cd terraform && terraform output -raw caller_private_ip)"
```

Useful service checks:

```bash
sudo systemctl status nginx
sudo systemctl status alchemyst-iii-engine
sudo systemctl status alchemyst-caller-worker
sudo systemctl status alchemyst-inference-worker
sudo journalctl -u alchemyst-inference-worker -f
```

## Destroy

```bash
./destroy.sh
```

This destroys the Terraform-managed VPC, subnets, NAT gateway, security groups, EC2 instances, EBS root volumes, and generated AWS key pair.
