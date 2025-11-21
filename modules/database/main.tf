resource "aws_security_group" "database" {
  name        = "obelion-db-sg"
  description = "Allow MySQL from Backend"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.backend_sg_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "obelion-db-sg"
  }
}

# -----------------------------------------------------------------------------
# RDS Instance - COMMENTED OUT FOR LOCALSTACK COMPATIBILITY
# -----------------------------------------------------------------------------
# NOTE: RDS is a LocalStack Pro feature and not available in the free tier.
# For production AWS deployment, uncomment the following resource:
#
# resource "aws_db_instance" "default" {
#   allocated_storage = 20
#   engine            = "mysql"
#   engine_version    = "8.0"
#   instance_class    = "db.t2.micro"
#   db_name           = "obeliondb"
#   username          = var.db_username
#   password          = var.db_password
#   skip_final_snapshot = true
#   publicly_accessible = false
#   vpc_security_group_ids = [aws_security_group.database.id]
#   tags = {
#     Name = "obelion-mysql"
#   }
# }

# -----------------------------------------------------------------------------
# LocalStack Workaround: Simulated Database Resource
# -----------------------------------------------------------------------------
# This null_resource serves as a placeholder for the RDS instance
# in LocalStack environments where RDS is not available.

resource "null_resource" "database_placeholder" {
  triggers = {
    db_name     = "obeliondb"
    db_user     = var.db_username
    db_password = var.db_password
    db_engine   = "mysql"
    db_version  = "8.0"
    sg_id       = aws_security_group.database.id
  }

  provisioner "local-exec" {
    command = <<-EOT
      echo "==================================================================="
      echo "DATABASE CONFIGURATION (LocalStack Simulation)"
      echo "==================================================================="
      echo "Database Name: ${self.triggers.db_name}"
      echo "Database User: ${self.triggers.db_user}"
      echo "Database Engine: ${self.triggers.db_engine} ${self.triggers.db_version}"
      echo "Security Group: ${self.triggers.sg_id}"
      echo ""
      echo "NOTE: RDS is not available in LocalStack free tier."
      echo "In production AWS, this would create an actual RDS instance."
      echo "For local testing, use a Docker MySQL container:"
      echo "  docker run -d --name mysql-local -p 3306:3306 \\"
      echo "    -e MYSQL_ROOT_PASSWORD=${self.triggers.db_password} \\"
      echo "    -e MYSQL_DATABASE=${self.triggers.db_name} \\"
      echo "    -e MYSQL_USER=${self.triggers.db_user} \\"
      echo "    -e MYSQL_PASSWORD=${self.triggers.db_password} \\"
      echo "    mysql:8.0"
      echo "==================================================================="
    EOT
  }
}
