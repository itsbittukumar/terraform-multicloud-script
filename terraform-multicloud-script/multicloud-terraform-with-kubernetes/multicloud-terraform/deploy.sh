#!/usr/bin/env bash
# Pick a cloud and an action; runs Terraform in that cloud's environment folder.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
die() { echo "ERROR: $*" >&2; exit 1; }

command -v terraform >/dev/null || die "Terraform is not installed"

echo "Which cloud?   1) AWS   2) Azure   3) GCP"
read -rp "> " c
case "$c" in
  1) CLOUD=aws ;;
  2) CLOUD=azure ;;
  3) CLOUD=gcp ;;
  *) die "Choose 1, 2 or 3" ;;
esac

echo "What type?   1) VM based (EC2 / Azure VM / Compute Engine)   2) Serverless (ECS Fargate / Container Apps / Cloud Run)   3) Kubernetes (EKS / AKS / GKE)"
read -rp "> " t
case "$t" in
  1) ENV=preprod ;;
  2) ENV=preprod-serverless ;;
  3) ENV=preprod-k8s ;;
  *) die "Choose 1, 2 or 3" ;;
esac

if [[ "$ENV" == "preprod-k8s" && "$CLOUD" == "aws" ]]; then
  command -v aws >/dev/null || die "AWS CLI is required for EKS authentication"
fi

DIR="$ROOT/$CLOUD/environments/$ENV"
if [[ ! -f "$DIR/terraform.tfvars" ]]; then
  cp "$DIR/terraform.tfvars.example" "$DIR/terraform.tfvars"
  echo "Created $DIR/terraform.tfvars"
  echo "Edit your values in it, then run ./deploy.sh again."
  exit 0
fi

echo "What to do?   1) Validate   2) Plan   3) Apply   4) Destroy"
read -rp "> " a
cd "$DIR"
terraform init -input=false
case "$a" in
  1) terraform validate ;;
  2) terraform plan ;;
  3) terraform apply ;;
  4) terraform destroy ;;
  *) die "Choose 1, 2, 3 or 4" ;;
esac
