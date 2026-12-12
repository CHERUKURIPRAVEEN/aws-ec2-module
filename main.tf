/*
* AWS EC2 Module
* Managed by Praveen Cherukuri
*/
#-------------------------------------------------EC2 Instance Module-------------------------------------------------#

data "aws_ami" "this" {
  count       = var.ami_id == null ? 1 : 0
  most_recent = true

  filter {
    name   = "name"
    values = [var.ami_name]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = [var.ami_owner]
}
#local for tags to be applied to EC2 instance
locals {
  # local to create a map of tags to be applied to EC2 instance by merging the default tags with the user provided tags
  mandatory_tags = ({
    application      = var.application
    application_code = var.application_code
    environment      = var.environment
    environment_code = var.environment_code
    project          = var.project
    backup           = var.backup
    owner            = var.owner
    app_owner        = var.app_owner
    description      = var.description
  })

  # local to determine the instance role based on the provided instance_role variable
  instance_role = (var.instance_role != null ? var.instance_role : "V-EC2-SSM")
}

# Data source to get the VPC details based on the provided vpc_name variable
data "aws_vpc" "this" {
  filter {
    name   = "tag:Name"
    values = [upper(var.required_vpc_name)]
  }
}

data "aws_subnets" "public" {
  count = local.public_requested ? 1 : 0

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.this.id]
  }

  filter {
    name   = "tag:Name"
    values = [upper("${data.aws_vpc.this.id}-subnet-${var.required_public_subnet_name}-*")]
  }
}

data "aws_subnet" "public" {
  for_each = local.public_requested ? toset(data.aws_subnets.public[0].ids) : toset([])

  id = each.value
}

data "aws_subnets" "private" {
  count = local.private_requested ? 1 : 0

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.this.id]
  }

  filter {
    name   = "tag:Name"
    values = [upper("${data.aws_vpc.this.id}-subnet-${var.required_private_subnet_name}-*")]
  }
}

data "aws_subnet" "private" {
  for_each = local.private_requested ? toset(data.aws_subnets.private[0].ids) : toset([])
  id       = each.value
}


locals {

  public_requested  = trimspace(var.required_public_subnet_name) != ""
  private_requested = trimspace(var.required_private_subnet_name) != ""

  both_passed = local.public_requested && local.private_requested

  public_subnets = local.public_requested ? [
    for s in data.aws_subnet.public :
    s if s.availability_zone == var.availability_zone
  ] : []

  private_subnets = local.private_requested ? [
    for s in data.aws_subnet.private :
    s if s.availability_zone == var.availability_zone
  ] : []

  # IMPORTANT: choose based on what user passed
  selected_subnet_id = (
    local.public_requested && length(local.public_subnets) > 0
    ? local.public_subnets[0].id
    : local.private_requested && length(local.private_subnets) > 0
    ? local.private_subnets[0].id
    : null
  )
}

resource "aws_instance" "this" {
  ami                    = var.ami_id != null ? var.ami_id : data.aws_ami.this[0].id
  region                 = var.region
  iam_instance_profile   = local.instance_role
  instance_type          = var.instance_type
  subnet_id              = local.selected_subnet_id
  vpc_security_group_ids = var.security_groups
  key_name               = var.key_pair
  count                  = var.number_of_instances
  monitoring             = var.detailed_monitoring
  ebs_optimized          = var.ebs_optimized

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  user_data = var.user_data != null ? var.user_data : templatefile("${path.module}/scripts/userdata/${var.user_data_template_name}.sh",
    {
      environment = var.environment
    }
  )

  lifecycle {

    precondition {
      condition     = local.both_passed == false
      error_message = "Pass either required_public_subnet_name OR required_private_subnet_name, not both."
    }

    precondition {
      condition     = local.selected_subnet_id != null
      error_message = "No matching subnet found for selected AZ."
    }
  }

  tags = merge(
    var.tags,
    local.mandatory_tags,
    {
      Name = upper("${var.environment}-${var.environment_code}-${var.application_code}-${format("%02d", count.index + 1)}")
    }
  )

  root_block_device {
    delete_on_termination = true
    encrypted             = true
    volume_type           = "gp3"
    volume_size           = var.os_disk_size

    tags = merge(
      var.tags,
      local.mandatory_tags,
      {
        Name = upper("${var.environment}-${var.environment_code}-${var.application_code}-osdisk")
      }
    )
  }
}
