################################################################################
# General
################################################################################

variable "create" {
  description = "Whether to create Step Function resource"
  type        = bool
  default     = true
}

variable "region" {
  description = "Region where the resource(s) will be managed. Defaults to the region set in the provider configuration"
  type        = string
  default     = null
}

variable "tags" {
  description = "Maps of tags to assign to the Step Function"
  type        = map(string)
  default     = {}
}

################################################################################
# State Machine
################################################################################

variable "name" {
  description = "Name of the Step Function"
  type        = string
  default     = null

  validation {
    condition     = var.name != ""
    error_message = "Step Function 'name' must not be empty."
  }
}

variable "definition" {
  description = "The Amazon States Language (ASL) definition of the Step Function. Must be valid JSON."
  type        = string
  default     = ""
}

variable "type" {
  description = "Determines whether a Standard or Express state machine is created. Valid values: STANDARD (up to 1 year, exactly-once execution) | EXPRESS (up to 5 minutes, at-least-once execution)"
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "EXPRESS"], var.type)
    error_message = "type must be either 'STANDARD' or 'EXPRESS'."
  }
}

variable "publish" {
  description = "Determines whether to set a version of the state machine when it is created."
  type        = bool
  default     = false
}

variable "encryption_configuration" {
  description = "Defines what encryption configuration is used to encrypt data in the State Machine."
  type        = any
  default     = {}
}

variable "logging_configuration" {
  description = "Defines what execution history events are logged and where they are logged. Keys: level, include_execution_data, log_destination."
  type        = map(string)
  default     = {}
}

variable "sfn_state_machine_timeouts" {
  description = "Create, update, and delete timeout configurations for the step function."
  type        = map(string)
  default     = {}
}

################################################################################
# IAM Role
################################################################################

variable "create_role" {
  description = "Whether to create IAM role for the Step Function"
  type        = bool
  default     = true
}

variable "use_existing_role" {
  description = "Whether to use an existing IAM role for this Step Function. Set to true and provide role_arn to skip role creation."
  type        = bool
  default     = false
}

variable "role_arn" {
  description = "The Amazon Resource Name (ARN) of the IAM role to use for this Step Function. Required when use_existing_role = true."
  type        = string
  default     = ""
}

variable "role_name" {
  description = "Name of IAM role to use for Step Function. Auto-derived as '<n>-role' via locals.tf when not set."
  type        = string
  default     = null
}

variable "role_description" {
  description = "Description of IAM role to use for Step Function"
  type        = string
  default     = null
}

variable "role_path" {
  description = "Path of IAM role to use for Step Function"
  type        = string
  default     = null
}

variable "role_permissions_boundary" {
  description = "The ARN of the policy that is used to set the permissions boundary for the IAM role used by Step Function"
  type        = string
  default     = null
}

variable "role_force_detach_policies" {
  description = "Specifies to force detaching any policies the IAM role has before destroying it."
  type        = bool
  default     = true
}

variable "role_tags" {
  description = "A map of tags to assign to IAM role"
  type        = map(string)
  default     = {}
}

variable "trusted_entities" {
  description = "Step Function additional trusted entities for assuming roles (trust relationship)"
  type        = list(string)
  default     = []
}

variable "aws_region_assume_role" {
  description = "Name of AWS regions where IAM role can be assumed by the Step Function"
  type        = string
  default     = ""
}

################################################################################
# Service Integrations
# See: https://github.com/terraform-aws-modules/terraform-aws-step-functions/blob/master/locals.tf
# Supported keys: lambda, dynamodb, sqs, sns, ecs, eks, batch, glue, sagemaker,
#                 xray, states, stepfunction, stepfunction_Sync, apigateway,
#                 eventbridge, athena, emr, iot, kinesis, s3, and more
################################################################################

variable "attach_policies_for_integrations" {
  description = "Whether to attach AWS Service policies to IAM role. Set to false if managing service policies externally."
  type        = bool
  default     = true
}

variable "service_integrations" {
  description = "Map of AWS service integrations to allow in IAM role policy. Keys map to predefined policies; values are lists of resource ARNs (or true to use defaults)."
  type        = any
  default     = {}
}

################################################################################
# IAM Policies (Additional)
# Six supported attachment methods — use one or combine as needed
################################################################################

variable "policy" {
  description = "An additional policy document ARN to attach to IAM role"
  type        = string
  default     = null
}

variable "attach_policy" {
  description = "Controls whether policy should be added to IAM role"
  type        = bool
  default     = false
}

variable "policies" {
  description = "List of policy statement ARNs to attach to IAM role"
  type        = list(string)
  default     = []
}

variable "attach_policies" {
  description = "Controls whether list of policies should be added to IAM role"
  type        = bool
  default     = false
}

variable "number_of_policies" {
  description = "Number of policies to attach to IAM role"
  type        = number
  default     = 0
}

variable "policy_json" {
  description = "An additional policy document as JSON to attach to IAM role"
  type        = string
  default     = null
}

variable "attach_policy_json" {
  description = "Controls whether policy_json should be added to IAM role"
  type        = bool
  default     = false
}

variable "policy_jsons" {
  description = "List of additional policy documents as JSON to attach to IAM role"
  type        = list(string)
  default     = []
}

variable "attach_policy_jsons" {
  description = "Controls whether policy_jsons should be added to IAM role"
  type        = bool
  default     = false
}

variable "number_of_policy_jsons" {
  description = "Number of policies JSON to attach to IAM role"
  type        = number
  default     = 0
}

variable "policy_statements" {
  description = "Map of dynamic policy statements to attach to IAM role"
  type        = any
  default     = {}
}

variable "attach_policy_statements" {
  description = "Controls whether policy_statements should be added to IAM role"
  type        = bool
  default     = false
}

variable "policy_path" {
  description = "Path of IAM policies to use for Step Function"
  type        = string
  default     = null
}

################################################################################
# CloudWatch Logs
################################################################################

variable "attach_cloudwatch_logs_policy" {
  description = "Controls whether CloudWatch Logs policy should be added to IAM role for the Step Function"
  type        = bool
  default     = true
}

variable "use_existing_cloudwatch_log_group" {
  description = "Whether to use an existing CloudWatch log group or create new. Set to true and provide cloudwatch_log_group_name to use an existing group."
  type        = bool
  default     = false
}

variable "cloudwatch_log_group_name" {
  description = "Name of CloudWatch Logs group. Auto-derived as '/aws/states/<n>' via locals.tf when not set."
  type        = string
  default     = null
}

variable "cloudwatch_log_group_retention_in_days" {
  description = "Specifies the number of days to retain log events. Possible values: 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653."
  type        = number
  default     = null
}

variable "cloudwatch_log_group_kms_key_id" {
  description = "The ARN of the KMS Key to use when encrypting log data."
  type        = string
  default     = null
}

variable "cloudwatch_log_group_tags" {
  description = "A map of tags to assign to the CloudWatch log group."
  type        = map(string)
  default     = {}
}
