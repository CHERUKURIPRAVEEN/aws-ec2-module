variable "region" {
  description = "region details"
  type        = string
  default     = "us-east-1"
}

variable "ami_name" {
  description = "AMI name pattern used to discover the most recent AMI when ami_id is not provided."
  type        = string
  default     = "ubuntu"

  validation {
    condition     = var.ami_id != null || trimspace(var.ami_name) != ""
    error_message = "ami_name must not be empty when ami_id is not provided."
  }
}

variable "ami_id" {
  description = "AMI ID to use for the EC2 instance. When provided, ami_name and ami_owner are not used."
  type        = string
  default     = null

  validation {
    condition = (
      var.ami_id == null ||
      can(regex("^ami-[0-9a-fA-F]+$", var.ami_id))
    )

    error_message = "ami_id must be a valid AWS AMI ID such as ami-0123456789abcdef0."
  }
}

variable "ami_owner" {
  description = "AWS account ID that owns the AMI. Required when ami_id is not provided."
  type        = string
  default     = null

  validation {
    condition = (
      var.ami_id != null ||
      (
        var.ami_owner != null &&
        can(regex("^[0-9]{12}$", var.ami_owner))
      )
    )

    error_message = "ami_owner must be a valid 12-digit AWS account ID when ami_id is not provided."
  }
}

variable "application" {
  description = "Application tag value for the EC2 instance. Minimum of 7 characters."
  type        = string

  validation {
    condition     = length(var.application) <= 7
    error_message = "application value should be maximum of 7 characters"
  }
}

variable "application_code" {
  description = "Application code for the EC2 instance. Minimum of 3 characters."
  type        = string

  validation {
    condition     = length(var.application_code) <= 3
    error_message = "application code should be maximum of 3 characters"
  }
}

variable "environment" {
  description = "Environment of the EC2 instance. Possible values: 'Dev','Qa','Stage','PreProd','Production'"
  type        = string
  default     = "Dev"

  validation {
    condition     = contains(["Dev", "Qa", "Stage", "PreProd", "Production"], var.environment)
    error_message = "Environment should be 'Dev','Qa','Stage','PreProd','Production'"
  }
}

variable "environment_code" {
  description = "Environment code for the EC2 instance. Possible values: 'Dev','Qa','Stage','PreProd','Production'"
  type        = string
  default     = "A1"

  validation {
    condition     = length(var.environment_code) == 2
    error_message = "Environment code like 'A1','S1','S2','SX','P1','P2','PX','PR','PD'"
  }
}

variable "tags" {
  description = "default tags"
  type        = map(string)
  default = {
    "env" = "NP"
  }
}

variable "project" {
  description = "Project for which EC2 instance is being created"
  type        = string
  default     = ""

  validation {
    condition     = length(var.project) <= 7 || var.project == ""
    error_message = "Project value should be maximum of 7 characters or empty"
  }
}

variable "owner" {
  description = "Email address of the EC2 instance owner."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9._%+-]+@veen\\.com$", var.owner))
    error_message = "Owner email must be a valid @veen.com address."
  }
}

variable "app_owner" {
  description = "Email address of the application owner."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9._%+-]+@veen\\.com$", var.app_owner))
    error_message = "Application owner email must be a valid @veen.com address."
  }
}


variable "backup" {
  description = "Backup to which the EC2 instance belongs. Possible values: 'N/A', 'NonProd', 'Prod'"
  type        = string
  default     = "N/A"

  validation {
    condition     = contains(["N/A", "NonProd", "Prod"], var.backup)
    error_message = "Backup must be only these values 'N/A', 'NonProd', 'Prod'."
  }
}

variable "description" {
  description = "Description for which EC2 instance is being created"
  type        = string

  validation {
    condition     = length(var.description) > 9
    error_message = "Description value should be minimum of 10 characters"
  }
}

variable "availability_zone" {
  type    = string
  default = "us-east-1a"
}

variable "required_vpc_name" {
  description = "vpc name"
  type        = string
  default     = "MANAGEMENT_VPC"

  validation {
    condition     = contains(["MANAGEMENT_VPC", "DEV_VPC", "STAGE_VPC", "PREPROD_VPC", "PRODUCTION_VPC", "TF_VPC"], var.required_vpc_name)
    error_message = "VPC name should be one of the allowed values."
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "instance_role" {
  description = "Instance role for the EC2 instance"
  type        = string
  default     = null
}

variable "security_groups" {
  description = "Security Group to be included on the EC2 instance."
  type        = list(string)
  default     = []
}

variable "key_pair" {
  description = "Keypair to be used on the EC2 instance."
  type        = string
  default     = "MANAGED_KEY"
}

variable "number_of_instances" {
  description = "Number of EC2 instances to be created."
  type        = number
  default     = 1

  validation {
    condition     = var.number_of_instances >= 1 && var.number_of_instances <= 99
    error_message = "number_of_instances must be between 1 and 99."
  }
}

variable "user_data_template_name" {
  description = "Name of the user data template file (without extension)"
  type        = string
  default     = "userdata"
}

variable "os_disk_size" {
  description = "Size of the OS disk in GB"
  type        = number
  default     = 30

  validation {
    condition     = var.os_disk_size >= 8
    error_message = "os_disk_size must be at least 8 GiB."
  }
}

variable "required_public_subnet_name" {
  description = "Provide the pattern for the required public subnet name"
  type        = string
  default     = ""
}

variable "required_private_subnet_name" {
  description = "Provide the pattern for the required private subnet name"
  type        = string
  default     = ""
}

variable "detailed_monitoring" {
  description = "Enable detailed 1-minute EC2 monitoring."
  type        = bool
  default     = true
}

variable "ebs_optimized" {
  description = "Whether the EC2 instance is EBS optimized."
  type        = bool
  default     = true
}