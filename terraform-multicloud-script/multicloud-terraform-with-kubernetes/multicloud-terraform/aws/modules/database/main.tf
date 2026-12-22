data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name}-db"
  subnet_ids = var.subnet_ids
}

resource "aws_db_instance" "this" {
  identifier                  = "${var.name}-postgres"
  engine                      = "postgres"
  engine_version              = var.engine_version
  instance_class              = var.instance_class
  allocated_storage           = var.storage_gb
  storage_encrypted           = true
  db_name                     = "appdb"
  username                    = "dbadmin"
  manage_master_user_password = true
  port                        = var.port
  db_subnet_group_name        = aws_db_subnet_group.this.name
  vpc_security_group_ids      = [var.security_group_id]
  publicly_accessible         = false
  multi_az                    = false
  availability_zone           = data.aws_availability_zones.available.names[0]
  backup_retention_period     = var.backup_retention_days
  skip_final_snapshot         = true
  deletion_protection         = false
}
