locals {
  validated_name = var.name != null ? var.name : "sfn-${random_id.this.hex}"

  role_name = var.role_name != null ? var.role_name : "${local.validated_name}-role"

  cloudwatch_log_group_name = var.cloudwatch_log_group_name != null ? var.cloudwatch_log_group_name : "/aws/states/${local.validated_name}"
}

resource "random_id" "this" {
  byte_length = 4
}
