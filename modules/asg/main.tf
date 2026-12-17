
# --------------------------------------------------
# EC2 LAUNCH TEMPLATE
# --------------------------------------------------

resource "aws_launch_template" "app" {
  name_prefix   = "${var.name}-"
  image_id      = var.ami_id
  instance_type = var.instance_type

  key_name = var.key_name

  iam_instance_profile { name = var.instance_profile_name }

  vpc_security_group_ids = [var.security_group_id]

  # Instance Metadata Options
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }


  # Monitoring & Optimization
  monitoring { enabled = true }
  ebs_optimized = true


  # Root EBS Volume
  block_device_mappings {
    device_name = var.root_device_name

    ebs {
      volume_size           = 30
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }


  # Application Bootstrap
  user_data = base64encode(var.user_data)

  # Resource Tags
  tag_specifications {
    resource_type = "instance"

    tags = merge(var.tags, {
      Name = "${var.name}-app"
    })
  }

  tag_specifications {
    resource_type = "volume"
    tags          = var.tags
  }

  lifecycle {
    create_before_destroy = true
  }
}


# --------------------------------------------------
# AUTO SCALING GROUP
# --------------------------------------------------

resource "aws_autoscaling_group" "app" {
  name = "${var.name}-asg"

  min_size         = var.min_size
  desired_capacity = var.desired_capacity
  max_size         = var.max_size

  # Network & Load Balancer
  vpc_zone_identifier = var.application_subnet_ids
  target_group_arns   = [var.target_group_arn]

  # Health Check & Warmup
  health_check_type         = "ELB"
  health_check_grace_period = var.health_check_grace_period
  default_instance_warmup   = var.default_instance_warmup

  # Launch Template
  launch_template {
    id      = aws_launch_template.app.id
    version = aws_launch_template.app.latest_version
  }

  # Rolling Instance Refresh
  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 90
      instance_warmup        = var.default_instance_warmup
      skip_matching          = true
    }
  }

  # Auto Scaling Group Tags
  dynamic "tag" {
    for_each = merge(var.tags, {
      Name = "${var.name}-asg-instance"
    })

    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}


# --------------------------------------------------
# CPU-BASED SCALING POLICY
# --------------------------------------------------

resource "aws_autoscaling_policy" "cpu_tracking" {
  name                   = "${var.name}-cpu-tracking"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 50.0
  }
}