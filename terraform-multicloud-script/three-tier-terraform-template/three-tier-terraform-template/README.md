# 3-Tier Pre-Prod Infra, Single Zone (AWS / Azure / GCP)

All VMs and the database run in one zone. On AWS, extra subnets in a second AZ are created
only because ALB and RDS subnet groups require two AZs.

## Architecture
```
                     Internet
                         | :80
                [ PUBLIC LOAD BALANCER ]
                    |              |
                 WEB-1           WEB-2              private
                    |              |
                         | :8080
               [ INTERNAL LOAD BALANCER ]
                    |              |
                 APP-1           APP-2              private
                    |              |
                         | :5432
                [ MANAGED POSTGRESQL ]              private
```

## Components

| Component | AWS | Azure | GCP |
|---|---|---|---|
| Network | VPC, 7 subnets | VNet, 3 subnets | VPC, 2 subnets + private service range |
| Public LB | ALB | Standard LB | External passthrough NLB |
| Internal LB | Internal ALB | Internal Standard LB | Internal passthrough NLB |
| Web / App VMs | 4 x t3.micro | 4 x Standard_B2s | 4 x e2-small |
| Database | RDS PostgreSQL 16 | PostgreSQL Flexible Server 16 | Cloud SQL PostgreSQL 16 |
| Outbound | NAT Gateway | NAT Gateway | Cloud NAT |
| Flow logs | VPC flow logs | Not included | Subnet flow logs |

## Run
1. Install Terraform 1.5+ and the CLI of your cloud, then log in
   (`aws configure` / `az login` / `gcloud auth login` + `gcloud auth application-default login`).
2. `chmod +x deploy.sh && ./deploy.sh`
3. Fill the form, review the plan, type `yes`. Database creation takes 10-20 minutes.
4. Open the printed URL after 5-10 minutes. Refresh a few times to see different hostnames.

## Pre-prod test checklist

| # | Test | How | Expected |
|---|---|---|---|
| 1 | End to end | Open the URL | web, app and db all OK |
| 2 | Load balancing | Refresh 10-20 times | Both web and both app hostnames appear over time |
| 3 | Web failover | Stop WEB-1 from the console | Site stays up after health check detects it |
| 4 | App failover | Stop APP-1 from the console | Site stays up via APP-2 |
| 5 | Private VMs | Check VMs in the console | No public IP on any VM |
| 6 | Private DB | Check DB in the console | No public access |
| 7 | CSPM detection | Create with CSPM option = y | Cortex Cloud flags open SSH/RDP (some policies need an attached rule) |

The db check is a TCP connection to port 5432. It does not log in or run queries.

## Destroy
`./deploy.sh` -> same cloud -> `2) Destroy infra`.
On GCP the private service connection is abandoned on destroy; if the VPC delete fails,
wait and retry, or remove the peering from the console.

## Not included (needed before real production)
- HTTPS (needs your domain and certificate) and WAF
- Database HA / standby replica
- Autoscaling
- One NAT gateway per zone (AWS uses a single one here)
- Remote Terraform state with locking
- Alerts and monitoring dashboards
- Deletion protection and long backup retention

## Notes
- All resources are billable, especially NAT gateways, load balancers and databases.
- Do not commit `terraform.tfstate`: it is needed for destroy and can contain secrets.

## Folder structure (same in aws/, azure/, gcp/)

| File | Contents |
|---|---|
| `versions.tf` | Terraform and provider versions |
| `providers.tf` | Provider configuration |
| `variables.tf` | Input variables |
| `locals.tf` | Subnet, tier and VM definitions |
| `data.tf` | Lookups: AMI, zones (AWS, GCP) |
| `network.tf` | VPC/VNet, subnets, NAT, routes |
| `security.tf` | Security groups / NSGs / firewall rules |
| `compute.tf` | Web and app VMs |
| `loadbalancer.tf` | Public and internal load balancers |
| `database.tf` | Managed PostgreSQL |
| `logging.tf` | VPC flow logs (AWS only; GCP flow logs are set on the subnets) |
| `cspm_test.tf` | Optional open SSH/RDP rule for Cortex testing |
| `outputs.tf` | Website URL |
| `terraform.tfvars.example` | Sample values |

## Run without deploy.sh
```bash
cd aws   # or azure / gcp
cp terraform.tfvars.example terraform.tfvars   # edit values
terraform init
terraform validate
terraform plan
terraform apply
terraform destroy   # when done
```
On GCP, first enable: compute, sqladmin and servicenetworking APIs.
