variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "ami_id" {
  description = "Amazon Linux 2 AMI ID"
  type        = string
  default     = "ami-018bef78e20688ef5" 
}

variable "key_name" {
  description = "Name of SSH key pair"
  default     = "monitoring-key"
}
