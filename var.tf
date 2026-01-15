variable "region" {
  default = "us-west-2"
}
variable "az1" {
  default = "us-west-2b"
}
variable "az2" {
  default = "us-west-2c"
}
variable "vpc_cidr" {
  default = "10.0.0.0/16"
}
variable "public_cidr" {
  default = "10.0.1.0/24"
}
variable "private_cidr" {
  default = "10.0.16.0/20"
}

variable "ami_id" {
  default = "ami-07ff62358b87c7116"
}
variable "instance_type" {
  default = "t2.micro"
}
variable "key_pair" {
  default = "linux-server-key"
}

