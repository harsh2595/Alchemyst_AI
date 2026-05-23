# Alchemyst DevOps Internship Assignment

AWS deployment for the Alchemyst May 2026 DevOps assignment. It provisions a VPC, a public API gateway VM, private worker VMs, firewall rules, systemd services, and a JSON inference API backed by the provided iii quickstart worker mesh.

## Architecture

```text
Client
  |
  | POST /v1/chat/completions
  v
Public API gateway EC2 (Nginx, public IP, SSH bastion)
  |
  | private HTTP :3111
  v
Private caller-worker EC2 (iii engine + iii-http + TypeScript worker)
  |
  | private iii RPC/WebSocket :49134
  v
Private inference-worker EC2 (Python worker + gemma-3-270m GGUF)
```

Only the API gateway is public. The caller and inference workers have no public IPs and communicate over private VPC addresses.

## Repository Layout

```text
terraform/                  # Modular AWS IaC
  modules/network/           # VPC, subnets, route tables, NAT
  modules/security/          # Security groups and private-only worker rules
  modules/compute/           # EC2 instances
ansible/                     # VM configuration and deployment
systemd/                     # Service units for iii engine/workers
quickstart/                  # Distributed iii inference app
docs/                        # Runbook and architecture notes
launch.sh                    # Provision and deploy
destroy.sh                   # Tear down everything Terraform created
```

## Launch

Prerequisites: AWS credentials, Terraform, Ansible, and SSH installed locally.

```bash
./launch.sh
```

Useful overrides:

```bash
AWS_REGION=ap-south-1 \
ALLOWED_SSH_CIDR="YOUR_IP/32" \
ALLOWED_HTTP_CIDR="0.0.0.0/0" \
./launch.sh
```

The script creates an SSH key, applies Terraform, generates an Ansible inventory from Terraform outputs, deploys the services, and prints the public API URL.

## API Test

```bash
API_URL="$(cd terraform && terraform output -raw api_url)"

curl -sS -X POST "$API_URL/v1/chat/completions" \
  -H 'Content-Type: application/json' \
  -d '{"messages":[{"role":"user","content":"Explain private subnets in one sentence."}],"max_new_tokens":64}'
```

Sample response shape:

```json
{
  "id": "chatcmpl-abc123",
  "object": "chat.completion",
  "model": "ggml-org/gemma-3-270m-GGUF",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "A private subnet contains resources that are reachable inside the VPC but not directly from the public internet."
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 32,
    "completion_tokens": 24,
    "total_tokens": 56
  }
}
```

## Redeploy From Scratch

1. Configure AWS credentials.
2. Optionally edit `terraform/terraform.tfvars.example` and copy it to `terraform/terraform.tfvars`.
3. Run `./launch.sh`.
4. Test the API with the curl command above.
5. Run `./destroy.sh` when finished to remove billable resources.

## Production Hardening

Before production I would add TLS through an ALB or CloudFront, replace wide CIDRs with known client/VPN ranges, use SSM Session Manager instead of SSH, put workers in multiple AZs, add IAM roles with least privilege, ship logs/metrics/traces to CloudWatch or OpenTelemetry, pin package hashes, add health checks and alarms, use Redis/RabbitMQ instead of file-backed iii state/queue storage, and move secrets/configuration into SSM Parameter Store or Secrets Manager.

## If The Model Were 100x Larger

I would move inference onto GPU instances or EKS node groups with GPU scheduling, store model artifacts in S3/EFS/FSx with warm caches, split API and engine scaling from inference scaling, add an async queue for long-running generations, use autoscaling on queue depth/GPU utilization, consider quantization or tensor parallel serving, and route requests through a load-balanced inference tier instead of a single Python worker.

## Destroy

```bash
./destroy.sh
```

More operational details are in `docs/RUNBOOK.md`.
