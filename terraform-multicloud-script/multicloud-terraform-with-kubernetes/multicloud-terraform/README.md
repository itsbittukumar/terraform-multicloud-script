# Multi-Cloud 3-Tier Pre-Prod (modular Terraform)

```
deploy.sh                 choose cloud + action
aws/ | azure/ | gcp/
  modules/                network, security, loadbalancer, compute, database
  environments/preprod/   main.tf + terraform.tfvars (your values)
```

## Option 1: script
```bash
chmod +x deploy.sh
./deploy.sh     # first run for a cloud creates terraform.tfvars
nano aws/environments/preprod/terraform.tfvars   # edit values
./deploy.sh     # run again: validate, plan, apply or destroy
```

## Option 2: Terraform directly
```bash
cd aws/environments/preprod        # or azure / gcp
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
terraform apply
```

## GCP, one time
```bash
gcloud services enable compute.googleapis.com sqladmin.googleapis.com servicenetworking.googleapis.com --project YOUR_PROJECT_ID
```

## Notes
- Each cloud has its own state. Destroying one does not touch the others.
- Change `allowed_cidr` to your public IP before applying.
- Destroy anything created by older templates first; their state is separate.
- Resources are billable.

## Serverless
Each cloud also has `environments/preprod-serverless` with a `modules/serverless` module.

| Cloud | Web + App run on | Public entry |
|---|---|---|
| AWS | ECS Fargate | Public ALB (internal ALB in front of app) |
| Azure | Container Apps | Built-in HTTPS ingress (app has internal ingress) |
| GCP | Cloud Run | Built-in HTTPS URL (app has internal ingress) |

Run it with `./deploy.sh` -> cloud -> `2) Serverless`, or `cd <cloud>/environments/preprod-serverless`.

- GCP also needs `run.googleapis.com` enabled. With `public_access = false`, open the site using
  `gcloud run services proxy sless-web --region asia-south1`. `allowed_cidr` does not apply to Cloud Run.
- On GCP the app service grants `allUsers` invoker and relies on internal-only ingress. An organization
  policy may block this, and Cortex CSPM may flag it.
- To run your own image, set `web_image` / `app_image` and `use_demo_app = false`. The image must listen on the configured port
  and answer the health check path.

## AWS serverless: single load balancer
`aws/environments/preprod-serverless` uses one public ALB (users -> web). Web calls app directly
through ECS Service Connect at `http://app:<app_port>`; there is no internal ALB.
The VM environment still uses two ALBs.

## Kubernetes (EKS / AKS / GKE)
`<cloud>/environments/preprod-k8s` creates a managed cluster, a managed PostgreSQL, and deploys web (2 pods) and app (2 pods).
Run it with `./deploy.sh` -> cloud -> `3) Kubernetes`.

| Cloud | Cluster | Public entry | Needs on your machine |
|---|---|---|---|
| AWS | EKS, managed node group in private subnets | Network Load Balancer (Service type LoadBalancer) | AWS CLI |
| Azure | AKS, Azure CNI Overlay | Azure Standard Load Balancer | nothing extra |
| GCP | GKE zonal, private nodes | Passthrough Network Load Balancer | nothing extra |

- Web -> app uses the in-cluster Service `http://app:<app_port>`. There is no second load balancer.
- `allowed_cidr` limits both the website and the Kubernetes API. Run Terraform from that IP.
- GCP also needs `container.googleapis.com` enabled (deploy-time list in the GCP section above is not enough).
- `app_port` must be 1024 or higher (pods run as non-root). Web pods listen on 8080 inside; `web_port` is the load balancer port.
- Destroy removes the Kubernetes Service first, which deletes the cloud load balancer, then the cluster and network.
- kubectl: run the `kubectl_setup` command shown in the Terraform output.
