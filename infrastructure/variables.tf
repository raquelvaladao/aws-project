variable "prefix" {
  type        = string
  default     = "ssc-icmc"
  description = "Prefix for resource names"
}

variable "region" {
  type        = string
  default     = "sa-east-1"
  description = "AWS region to deploy resources"
}

variable "account_id" {
  type        = string
  description = "AWS Account ID"
}

variable "username" {
  type        = string
  default     = "sccadmin"
  description = "Master username for the RDS instance"
}