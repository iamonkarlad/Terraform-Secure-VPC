# Deployment of secure VPC using Terraform
terraform {
  backend "s3" {
    bucket = "my-terraform-state-bucket"
    key    = "vpc/terraform.tfstate"
    region = "us-west-2"
  }
}
provider "aws" {
  region = var.region
}
resource "aws_vpc" "my_vpc" {
   cidr_block = var.vpc_cidr
   tags = {
     Name = "MySecureVPC"
}
}
 resource "aws_subnet" "public_subnet" {
   vpc_id = aws_vpc.my_vpc.id
    cidr_block = var.public_cidr
    availability_zone = var.az1
    tags = {
      Name = "my-public-subnet"
    }
}

resource "aws_subnet" "private_subnet" {
  vpc_id = aws_vpc.my_vpc.id
  cidr_block = var.private_cidr
  availability_zone = var.az2
  tags = {
    Name = "my-private-subnet"
  }
}

resource "aws_internet_gateway" "my_igw" {
  vpc_id = aws_vpc.my_vpc.id
    tags = {
        Name = "MyIGW"
    }
}

resource "aws_default_route_table" "main_rt" {
  default_route_table_id = aws_vpc.my_vpc.default_route_table_id
    tags = {
      Name = "My-main-rt"
    }
}

resource "aws_route" "my_route" {
  route_table_id = aws_default_route_table.main_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.my_igw.id
}

resource "aws_security_group" "my_security_group" {
  name = "MySecurityGroup"
  description = "allow ssh, http, mysql"
  ingress {
    protocol = "tcp"
    to_port = "22"
    from_port = "22"
    cidr_blocks = ["0.0.0.0/0"]
     }

    ingress {
    protocol = "tcp"
    to_port = "80"
    from_port = "80"
    cidr_blocks = ["0.0.0.0/0"]
     }

    ingress {
    protocol = "tcp"
    to_port = "3306"
    from_port = "3306"
    cidr_blocks = ["0.0.0.0/0"]
     }

    egress {
        protocol = "-1"
        to_port = "0"
        from_port = "0"
        cidr_blocks = ["0.0.0.0/0"]
    }
    depends_on = [ aws_vpc.my_vpc ]

}
resource "aws_instance" "public_server" {
  subnet_id = aws_subnet.public_subnet.id
  ami = var.ami_id
  key_name = var.key_pair
  vpc_security_group_ids = aws_security_group.my_security_group.id
  tags = {
    Name = "My_public-server"
  }
  depends_on = [ aws_security_group.my_security_group ]
}

resource "aws_instance" "private_server" {
    subnet_id = aws_subnet.private_subnet.id
    ami = var.ami_id
    key_name = var.key_pair
    instance_type = var.instance_type
    vpc_security_group_ids = aws_security_group.my_security_group.id
    tags = {
        Name = "my-private-server"
    }
    depends_on = [ aws_security_group.my_security_group ]
}



