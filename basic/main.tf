provider "aws" {
  region = "ap-south-1"
}

module "step_function" {
  source = "../"

  name = "basic-workflow"

  type = "STANDARD"

  definition = jsonencode({
    Comment = "Basic Workflow"
    StartAt = "HelloState"
    States = {
      HelloState = {
        Type   = "Pass"
        Result = "Hello from Step Function"
        End    = true
      }
    }
  })

  cloudwatch_log_group_retention_in_days = 14

  tags = {
    Env = "dev"
  }
}
