module "network" {
  source                  = "../../modules/network"
  name                    = var.name
  vpc_cidr                = var.vpc_cidr
  subnets                 = var.subnets
  flow_log_retention_days = var.log_retention_days
}

module "eks" {
  source             = "../../modules/eks"
  name               = var.name
  subnet_ids         = concat(module.network.subnet_ids["public"], module.network.subnet_ids["nodes"])
  node_subnet_ids    = module.network.subnet_ids["nodes"]
  api_allowed_cidr   = var.allowed_cidr
  kubernetes_version = var.kubernetes_version
  node_instance_type = var.node_instance_type
  node_count         = var.node_count
  node_max_count     = var.node_max_count
  depends_on         = [module.network]
}

# Database accepts connections only from the cluster (nodes and pods).
resource "aws_security_group" "db" {
  name   = "${var.name}-db-sg"
  vpc_id = module.network.vpc_id
  ingress {
    from_port       = var.db_port
    to_port         = var.db_port
    protocol        = "tcp"
    security_groups = [module.eks.cluster_security_group_id]
  }
}

module "database" {
  source                = "../../modules/database"
  name                  = var.name
  subnet_ids            = module.network.subnet_ids["db"]
  security_group_id     = aws_security_group.db.id
  port                  = var.db_port
  engine_version        = var.db_engine_version
  instance_class        = var.db_instance_class
  storage_gb            = var.db_storage_gb
  backup_retention_days = var.db_backup_retention_days
}

module "workloads" {
  source            = "../../modules/workloads"
  name              = var.name
  namespace         = var.name
  allowed_cidr      = var.allowed_cidr
  web_port          = var.web_port
  app_port          = var.app_port
  web_replicas      = var.web_replicas
  app_replicas      = var.app_replicas
  web_image         = var.web_image
  app_image         = var.app_image
  use_demo_app      = var.use_demo_app
  health_check_path = var.health_check_path
  db_host           = module.database.address
  db_port           = var.db_port
  # in-tree controller: creates a Network Load Balancer
  web_service_annotations = {
    "service.beta.kubernetes.io/aws-load-balancer-type" = "nlb"
  }
  depends_on = [module.eks]
}

# Intentionally insecure, for CSPM testing. Not attached to any resource.
resource "aws_security_group" "cspm_test" {
  count  = var.cspm_test ? 1 : 0
  name   = "${var.name}-cspm-test-sg"
  vpc_id = module.network.vpc_id
  dynamic "ingress" {
    for_each = [22, 3389]
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
}
