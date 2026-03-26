provider "aws" {
  region = "ap-south-1"
}

module "step_function" {
  source = "../"

  name = "advanced-workflow"

  type = "STANDARD"

  definition = jsonencode({
    Comment = "Advanced Workflow"
    StartAt = "FirstState"
    States = {
      FirstState = {
        Type = "Pass"
        Next = "SecondState"
      }
      SecondState = {
        Type   = "Pass"
        Result = "Workflow Completed"
        End    = true
      }
    }
  })

  # Enable integrations (example)
  service_integrations = {
    lambda = {
      lambda = [
        "arn:aws:lambda:ap-south-1:075995348852:function:my-function"
      ]
    }
  }

  cloudwatch_log_group_retention_in_days = 30

  tags = {
    Env = "prod"
  }
}
