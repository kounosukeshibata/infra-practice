# ------------------------
# Terraform configuration
# ------------------------
terraform {
  required_version = ">-0.13" // Terraformのバージョン指定
  required_providers {        // プロバイダーの指定（required_providersはイコールが不要）
    aws = {
      source  = "hashicorp/aws"
      version = "~>3.0" // 3.0以上であることを指定
    }
  }
  backend "s3" { // 共有バケット設定
    bucket  = "tastylog-tfstate-bucket-akinaritsugo"
    key     = "tastylog-dev.tfstate"
    region  = "ap-northeast-1"
    profile = "terraform"
  }
}

# ------------------------
# Provider
# ------------------------
provider "aws" {
  profile = "terraform"
  region  = "ap-northeast-1"
}

# ------------------------
# Variables
# ------------------------
variable "project" {
  type = string
}

variable "environment" {
  type = string
}

# ------------------------
# 演習
# ------------------------
resource "aws_instance" "test" {
  
}