include "root" {
  path = find_in_parent_folders()
}

# Dependency on compute stack (for instance IDs)
dependency "compute" {
  config_path = "../compute"

  mock_outputs = {
    frontend_id = "i-00000000"
    backend_id  = "i-00000001"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

terraform {
  source = "../modules//monitoring"
}

inputs = {
  frontend_instance_id = dependency.compute.outputs.frontend_id
  backend_instance_id  = dependency.compute.outputs.backend_id
  alert_email          = "chief.abdullah14@gmail.com"  
}
