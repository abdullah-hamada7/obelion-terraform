include "root" {
  path = find_in_parent_folders()
}

# Dependency on networking stack
dependency "networking" {
  config_path = "../networking"

  mock_outputs = {
    vpc_id           = "vpc-00000000"
    public_subnet_id = "subnet-00000000"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

terraform {
  source = "../modules//compute"
}

inputs = {
  vpc_id           = dependency.networking.outputs.vpc_id
  public_subnet_id = dependency.networking.outputs.public_subnet_id
  # key_name omitted for LocalStack - will use default null value
}
