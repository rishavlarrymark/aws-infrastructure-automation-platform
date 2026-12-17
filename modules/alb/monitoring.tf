
#---------------------------------------
# ALB Unhealthy Target CloudWatch Alarm
#---------------------------------------
resource "aws_cloudwatch_metric_alarm" "unhealthy_targets" {
  alarm_name          = "${var.name}-unhealthy-targets"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Maximum"
  threshold           = 0

  dimensions = {
    TargetGroup  = aws_lb_target_group.application.arn_suffix
    LoadBalancer = aws_lb.alb.arn_suffix
  }

  alarm_description  = "One or more application targets are unhealthy."
  treat_missing_data = "notBreaching"

  tags = var.tags
}