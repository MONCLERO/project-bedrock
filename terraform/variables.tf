
variable "project_name" {
  description = "Name used to identify project resources"
  type        = string
  default     = "project-bedrock"
}

variable "project_prefix" {
  description = "Short project prefix used in resource naming"
  type        = string
  default     = "bedrock"
}

variable "aws_region" {
  description = "AWS region for Project Bedrock"
  type        = string
  default     = "us-east-1"
}

variable "use_emulator" {
  description = "Whether to use the local AWS Emulator"
  type        = bool
  default     = false
}

variable "vpc_cidr" {
  description = "CIDR block for the Project Bedrock VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones for the VPC subnets"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "budget_notification_email" {
  description = "Email address for AWS budget notifications"
  type        = string
  default     = null
}