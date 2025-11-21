include "root" {
  path = find_in_parent_folders()
}

# Dependency on networking stack
dependency "networking" {
  config_path = "../networking"

  mock_outputs = {
    vpc_id              = "vpc-00000000"
    private_subnet_ids  = ["subnet-00000001", "subnet-00000002"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

# Dependency on compute stack (for backend security group)
dependency "compute" {
  config_path = "../compute"

  mock_outputs = {
    backend_sg_id = "sg-00000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

terraform {
  source = "../modules//database"
}

inputs = {
  vpc_id        = dependency.networking.outputs.vpc_id
  subnet_ids    = dependency.networking.outputs.private_subnet_ids
  backend_sg_id = dependency.compute.outputs.backend_sg_id
  db_username   = "admin"
  db_password   = "obelion-demo-password-123"  # For LocalStack testing only
}
