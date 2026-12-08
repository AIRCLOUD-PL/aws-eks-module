# Complete example: multiple managed node groups (a general-purpose pool and a
# larger-instance pool), both private and public endpoint access enabled,
# explicit kubernetes_version, and tags.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

resource "aws_vpc" "this" {
  cidr_block           = "10.1.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "complete-eks-example"
  }
}

resource "aws_subnet" "a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.1.0.0/24"
  availability_zone = "eu-west-1a"

  tags = {
    Name = "complete-eks-example-a"
  }
}

resource "aws_subnet" "b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.1.1.0/24"
  availability_zone = "eu-west-1b"

  tags = {
    Name = "complete-eks-example-b"
  }
}

resource "aws_subnet" "c" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.1.2.0/24"
  availability_zone = "eu-west-1c"

  tags = {
    Name = "complete-eks-example-c"
  }
}

module "eks" {
  source = "../.."

  cluster_name       = "complete-eks-example"
  kubernetes_version = "1.34"
  subnet_ids         = [aws_subnet.a.id, aws_subnet.b.id, aws_subnet.c.id]

  endpoint_private_access = true
  endpoint_public_access  = true

  node_groups = {
    general = {
      instance_types = ["t3.medium"]
      desired_size   = 3
      min_size       = 2
      max_size       = 5
    }
    large = {
      instance_types = ["m6i.xlarge"]
      ami_type       = "AL2023_x86_64_STANDARD"
      desired_size   = 2
      min_size       = 1
      max_size       = 4
    }
  }

  tags = {
    Environment = "test"
    Example     = "Complete"
  }
}

output "cluster_id" {
  value = module.eks.cluster_id
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  value     = module.eks.cluster_certificate_authority_data
  sensitive = true
}

output "node_group_names" {
  value = module.eks.node_group_names
}
