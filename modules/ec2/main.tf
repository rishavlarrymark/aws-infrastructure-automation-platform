
# -----------------------
# EC2 INSTANCE
# -----------------------

resource "aws_instance" "ec2" {
  ami                    = var.ec2_ami_id
  instance_type          = var.ec2_instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.application_security_group_id]

  iam_instance_profile = var.iam_instance_profile
  key_name             = var.key_name

  associate_public_ip_address = var.associate_public_ip_address
  monitoring                  = var.monitoring_enabled

  user_data                   = var.user_data
  user_data_replace_on_change = true

  # -----------------------
  # INSTANCE METADATA OPTIONS
  # -----------------------

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  # -----------------------
  # ROOT EBS VOLUME
  # -----------------------

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = var.root_volume_type
    encrypted             = true
    kms_key_id            = var.ebs_kms_key_id
    delete_on_termination = true

    tags = merge(var.tags, {
      Name = "${var.name}-root-volume"
    })
  }

  # -----------------------
  # RESOURCE TAGS
  # -----------------------

  tags = merge(var.tags, {
    Name = var.name
  })

  # -----------------------
  # LIFECYCLE
  # -----------------------

  lifecycle {
    precondition {
      condition = (
        var.root_volume_size >= 8 &&
        var.root_volume_size <= 16384
      )

      error_message = "Root volume size must be between 8 and 16384 GiB."
    }
  }
}