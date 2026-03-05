variable "aws_region" {
  description = "The AWS region to deploy to"
  type        = string
  default     = "eu-west-3" # Paris (Close to North Africa/Europe)
}

variable "vpc_cidr" {
  description = "CIDR block for the cloud VPC"
  type        = string
  default     = "10.100.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for Public Subnet"
  type        = string
  default     = "10.100.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR block for Private Subnet"
  type        = string
  default     = "10.100.2.0/24"
}
