resource "aws_db_subnet_group" "db" {
  name       = "${var.name}-db"
  subnet_ids = [aws_subnet.s["db-0"].id, aws_subnet.s["db-1"].id]
}

resource "aws_db_instance" "db" {
  identifier                  = "${var.name}-postgres"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = "db.t3.micro"
  allocated_storage           = 20
  storage_encrypted           = true
  db_name                     = "appdb"
  username                    = "dbadmin"
  manage_master_user_password = true
  db_subnet_group_name        = aws_db_subnet_group.db.name
  vpc_security_group_ids      = [aws_security_group.db.id]
  publicly_accessible         = false
  multi_az                    = false
  availability_zone           = data.aws_availability_zones.az.names[0]
  backup_retention_period     = 1
  skip_final_snapshot         = true
  deletion_protection         = false
}
