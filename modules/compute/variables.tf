variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

variable "public_subnet_id" {
  description = "The ID of the public subnet"
  type        = string
}

variable "key_name" {
  description = "The name of the SSH key pair (optional for LocalStack)"
  type        = string
  default     = null
}
