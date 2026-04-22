variable "project_name"       { type = string }
variable "environment"        { type = string }
variable "aws_region"         { type = string }
variable "vpc_id"             { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "public_subnet_ids"  { type = list(string) }
variable "container_image"    { type = string }
variable "container_port"     { type = number }
variable "container_cpu"      { type = number }
variable "container_memory"   { type = number }
variable "desired_count"      { type = number }

variable "app_environment" {
  type    = map(string)
  default = {}
}
