# terraform-rohanmatre-step-functions

Terraform wrapper module for [terraform-aws-modules/step-functions/aws](https://registry.terraform.io/modules/terraform-aws-modules/step-functions/aws/latest).

This module exposes the full variable surface of the upstream Step Functions module with sensible defaults, input validation for `type` (STANDARD vs EXPRESS), and `locals.tf` guard-rails — including auto-deriving `role_name` and `cloudwatch_log_group_name` from the state machine name.

---

## Usage

### Simple Pass-Through State Machine

```hcl
module "step_function" {
  source = "../../"

  name = "hello-world"
  type = "STANDARD"

  definition = jsonencode({
    Comment = "Hello World"
    StartAt = "Hello"
    States = {
      Hello = {
        Type   = "Pass"
        Result = "Hello"
        Next   = "World"
      }
      World = {
        Type   = "Pass"
        Result = "World"
        End    = true
      }
    }
  })

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}
```

### State Machine with Lambda and DynamoDB Integrations

```hcl
module "step_function" {
  source = "../../"

  name = "patient-workflow"
  type = "STANDARD"

  definition = file("${path.module}/state-machine.json")

  service_integrations = {
    lambda = {
      lambda = [
        "arn:aws:lambda:us-east-1:012345678901:function:process-patient",
        "arn:aws:lambda:us-east-1:012345678901:function:send-alert",
      ]
    }
    dynamodb = {
      dynamodb = ["arn:aws:dynamodb:us-east-1:012345678901:table/PatientData"]
    }
    xray = {
      xray = true
    }
  }

  cloudwatch_log_group_retention_in_days = 30
  logging_configuration = {
    level                  = "ERROR"
    include_execution_data = "false"
  }

  tags = {
    Terraform   = "true"
    Environment = "prod"
  }
}
```

### EXPRESS State Machine (high-throughput event processing)

```hcl
module "step_function" {
  source = "../../"

  name = "alert-processor"
  type = "EXPRESS"   # up to 5 minutes, at-least-once, high throughput

  definition = jsonencode({
    Comment = "Express workflow for emergency alert processing"
    StartAt = "ProcessAlert"
    States = {
      ProcessAlert = {
        Type     = "Task"
        Resource = "arn:aws:lambda:us-east-1:012345678901:function:process-alert"
        End      = true
      }
    }
  })

  service_integrations = {
    lambda = {
      lambda = ["arn:aws:lambda:us-east-1:012345678901:function:process-alert"]
    }
    sns = {
      sns = ["arn:aws:sns:us-east-1:012345678901:emergency-alerts"]
    }
    sqs = {
      sqs = ["arn:aws:sqs:us-east-1:012345678901:alert-queue"]
    }
  }

  # EXPRESS type requires CloudWatch Logs for execution history (no built-in history)
  attach_cloudwatch_logs_policy          = true
  cloudwatch_log_group_retention_in_days = 7
  logging_configuration = {
    level                  = "ALL"
    include_execution_data = "true"
  }

  tags = { Terraform = "true", Environment = "prod" }
}
```

### State Machine with Custom IAM Policy (cross-account or fine-grained)

```hcl
module "step_function" {
  source = "../../"

  name       = "cross-region-sync"
  definition = file("${path.module}/sync-definition.json")

  attach_policy_json = true
  policy_json        = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["events:PutEvents"]
        Resource = "arn:aws:events:eu-west-1:012345678901:event-bus/healthcare"
      },
      {
        Effect   = "Allow"
        Action   = ["sns:Publish"]
        Resource = "arn:aws:sns:eu-west-1:012345678901:cross-region-alerts"
      }
    ]
  })

  role_permissions_boundary = "arn:aws:iam::012345678901:policy/OrgPermissionsBoundary"

  tags = { Terraform = "true", Environment = "prod" }
}
```

---

## STANDARD vs EXPRESS

| Feature | STANDARD | EXPRESS |
|---|---|---|
| Max duration | 1 year | 5 minutes |
| Execution model | Exactly-once | At-least-once |
| Execution history | Built-in console | CloudWatch Logs only |
| Pricing | Per state transition | Per execution + duration |
| Use case | Long-running workflows | High-volume event processing |

> **Note:** EXPRESS state machines require `logging_configuration` with `level = "ALL"` to have any execution visibility — without it, you cannot inspect individual executions.

---

## Service Integrations

Common integration keys for `service_integrations`:

| Key | Service | Value |
|---|---|---|
| `lambda` | AWS Lambda | List of function ARNs |
| `dynamodb` | DynamoDB | List of table ARNs |
| `sqs` | SQS | List of queue ARNs |
| `sns` | SNS | List of topic ARNs |
| `ecs` | ECS | List of cluster ARNs |
| `xray` | X-Ray | `true` (uses defaults) |
| `stepfunction_Sync` | Step Functions (sync) | List of state machine ARNs |
| `events` | EventBridge | `true` |
| `s3` | S3 | List of bucket ARNs |
| `glue` | Glue | List of job ARNs |

---

## Conditional Creation

| Variable | Default | Purpose |
|---|---|---|
| `create` | `true` | Toggle all resources |
| `create_role` | `true` | Toggle IAM role creation |
| `use_existing_role` | `false` | Use an externally managed role |
| `attach_policies_for_integrations` | `true` | Toggle service integration policies |

---

## Important Notes

- **`role_name`** is auto-derived as `<n>-role` via `locals.tf` when not set explicitly.
- **`cloudwatch_log_group_name`** is auto-derived as `/aws/states/<n>` via `locals.tf` when not set.
- **EXPRESS** state machines do not have built-in execution history — always set `logging_configuration` with `level = "ALL"` and enable `attach_cloudwatch_logs_policy`.
- **`service_integrations`** keys must match the predefined keys in the upstream module's `locals.tf`. Values are either lists of ARNs or `true` to use built-in defaults.
- **`state_machine_id`** and `state_machine_arn` return the same value (the ARN) — `state_machine_id` exists for Terraform resource ID compatibility.

---

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.7 |
| aws | >= 6.28 |

## Inputs

See [variables.tf](./variables.tf) for the full list. All variables are optional.

| Variable | Default | Description |
|---|---|---|
| `name` | `""` | State machine name |
| `type` | `STANDARD` | `STANDARD` or `EXPRESS` |
| `definition` | `""` | Amazon States Language JSON |
| `service_integrations` | `{}` | Map of AWS service integration policies |
| `attach_cloudwatch_logs_policy` | `true` | Attach CloudWatch Logs IAM policy |
| `logging_configuration` | `{}` | Execution history logging config |
| `publish` | `false` | Create a versioned state machine |

## Outputs

| Output | Description |
|--------|-------------|
| `state_machine_arn` | ARN of the Step Function |
| `state_machine_id` | ARN of the Step Function (Terraform resource ID) |
| `state_machine_name` | Name of the Step Function |
| `state_machine_status` | Current status (`ACTIVE`, `DELETING`) |
| `state_machine_creation_date` | Creation timestamp |
| `state_machine_version_arn` | ARN of the versioned state machine (when `publish = true`) |
| `role_arn` | ARN of the IAM role |
| `role_name` | Name of the IAM role |
| `cloudwatch_log_group_arn` | ARN of the CloudWatch log group |
| `cloudwatch_log_group_name` | Name of the CloudWatch log group |

## License

Apache-2.0 Licensed.
