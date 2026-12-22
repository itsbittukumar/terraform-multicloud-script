#!/usr/bin/env bash
# 3-tier PRE-PROD infra deployer for AWS / Azure / GCP
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

die() { echo "ERROR: $*" >&2; exit 1; }
ask() { # ask "Label" "default" -> REPLY_VAL
  local v
  read -rp "  $1${2:+ [$2]}: " v
  REPLY_VAL="${v:-$2}"
  [[ -n "$REPLY_VAL" ]] || die "$1 is required"
  [[ "$REPLY_VAL" != *[\"\\\$%]* ]] || die "Invalid characters in $1"
}

command -v terraform >/dev/null || die "Terraform is not installed"

echo "======================================"
echo "  3-TIER PRE-PROD MULTI-CLOUD FORM"
echo "======================================"
echo "  1) AWS"
echo "  2) Azure"
echo "  3) GCP"
ask "Select cloud" ""
case "$REPLY_VAL" in
  1) CLOUD=aws;   CLI=aws;    DEF_REGION=ap-south-1 ;;
  2) CLOUD=azure; CLI=az;     DEF_REGION=centralindia ;;
  3) CLOUD=gcp;   CLI=gcloud; DEF_REGION=asia-south1 ;;
  *) die "Choose 1, 2 or 3" ;;
esac

command -v "$CLI" >/dev/null || die "$CLI CLI is not installed"
case "$CLOUD" in
  aws)   aws sts get-caller-identity >/dev/null || die "Not logged in. Run: aws configure" ;;
  azure) az account show >/dev/null || die "Not logged in. Run: az login" ;;
  gcp)   gcloud auth application-default print-access-token >/dev/null || die "Not logged in. Run: gcloud auth application-default login" ;;
esac

echo
echo "  1) Create infra"
echo "  2) Destroy infra"
ask "Select action" "1"
ACTION="$REPLY_VAL"

cd "$ROOT/$CLOUD"

if [[ "$ACTION" == "2" ]]; then
  [[ -f terraform.tfvars ]] || die "No terraform.tfvars found. Nothing was created from this folder."
  terraform init -input=false
  terraform destroy
  if [[ -z "$(terraform state list)" ]]; then rm -f terraform.tfvars; fi
  exit 0
fi
[[ "$ACTION" == "1" ]] || die "Choose 1 or 2"

if [[ -f terraform.tfvars ]]; then
  echo
  echo "Saved form found for $CLOUD:"
  sed 's/^/    /' terraform.tfvars
  ask "Use these same values? (y/n)" "y"
  REUSE="$REPLY_VAL"
else
  REUSE=n
fi

if [[ "$REUSE" != "y" ]]; then
  if [[ -f terraform.tfstate ]] && [[ -n "$(terraform state list 2>/dev/null || true)" ]]; then
    die "Infra already exists for $CLOUD. Destroy it first, then fill a new form."
  fi
  echo
  echo "----- Fill the form ($CLOUD) -----"
  ask "Project name (lowercase, max 16 chars)" "preprod"
  NAME="$REPLY_VAL"
  [[ "$NAME" =~ ^[a-z][a-z0-9-]{0,14}[a-z0-9]$ ]] || die "Use lowercase letters, numbers, hyphens only"
  ask "Region" "$DEF_REGION";                    REGION="$REPLY_VAL"
  EXTRA=""
  case "$CLOUD" in
    azure)
      ask "Subscription ID" "$(az account show --query id -o tsv | tr -d '\r')"
      EXTRA="subscription_id = \"$REPLY_VAL\"" ;;
    gcp)
      ask "Project ID" "$(gcloud config get-value project 2>/dev/null | tr -d '\r')"
      EXTRA="project_id = \"$REPLY_VAL\"" ;;
  esac
  ask "Who can open the website? (CIDR)" "0.0.0.0/0"; CIDR="$REPLY_VAL"
  ask "Add CSPM test misconfig: open SSH/RDP? (y/n)" "n"
  [[ "$REPLY_VAL" == "y" ]] && TEST=true || TEST=false

  cat > terraform.tfvars <<EOF
name         = "$NAME"
region       = "$REGION"
allowed_cidr = "$CIDR"
cspm_test    = $TEST
$EXTRA
EOF
fi

if [[ "$CLOUD" == "gcp" ]]; then
  PID="$(sed -n 's/^project_id = "\(.*\)"/\1/p' terraform.tfvars)"
  echo "Enabling required GCP APIs..."
  gcloud services enable compute.googleapis.com sqladmin.googleapis.com servicenetworking.googleapis.com --project "$PID"
fi

terraform init -input=false
terraform apply

echo
echo "Done. Open the URL below after 5-10 minutes:"
terraform output -raw website_url
echo
