variable "aws_region" {
  description = "AWS Region"
  type        = string
}

variable "frontend_instance_id" {
  description = "Frontend instance ID from compute stack"
  type        = string
}

variable "backend_instance_id" {
  description = "Backend instance ID from compute stack"
  type        = string
}

variable "alert_email" {
  description = "Email address for CPU alerts"
  type        = string
}
