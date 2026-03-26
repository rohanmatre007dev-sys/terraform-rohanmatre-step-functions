module "step_function" {
  source  = "terraform-aws-modules/step-functions/aws"
  version = ">= 4.2"

  # Core
  create     = var.create
  name       = local.validated_name
  definition = var.definition
  type       = var.type
  publish    = var.publish

  encryption_configuration   = var.encryption_configuration
  sfn_state_machine_timeouts = var.sfn_state_machine_timeouts

  # IAM Role
  create_role       = var.create_role
  use_existing_role = var.use_existing_role
  role_arn          = var.role_arn
  role_name         = local.role_name

  role_description           = var.role_description
  role_path                  = var.role_path
  role_permissions_boundary  = var.role_permissions_boundary
  role_force_detach_policies = var.role_force_detach_policies
  role_tags                  = var.role_tags
  trusted_entities           = var.trusted_entities

  # Integrations
  attach_policies_for_integrations = var.attach_policies_for_integrations
  service_integrations             = var.service_integrations

  # Policies
  attach_policy            = var.attach_policy
  policy                   = var.policy
  attach_policies          = var.attach_policies
  policies                 = var.policies
  attach_policy_json       = var.attach_policy_json
  policy_json              = var.policy_json
  attach_policy_jsons      = var.attach_policy_jsons
  policy_jsons             = var.policy_jsons
  attach_policy_statements = var.attach_policy_statements
  policy_statements        = var.policy_statements

  # ✅ CloudWatch (module handles internally)
  attach_cloudwatch_logs_policy          = var.attach_cloudwatch_logs_policy
  use_existing_cloudwatch_log_group      = var.use_existing_cloudwatch_log_group
  cloudwatch_log_group_name              = local.cloudwatch_log_group_name
  cloudwatch_log_group_retention_in_days = var.cloudwatch_log_group_retention_in_days

  tags = var.tags
}
