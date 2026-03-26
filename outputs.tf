output "state_machine_arn" {
  value = module.step_function.state_machine_arn
}

output "state_machine_name" {
  value = module.step_function.state_machine_name
}

output "state_machine_status" {
  value = module.step_function.state_machine_status
}

output "role_arn" {
  value = module.step_function.role_arn
}

output "cloudwatch_log_group_name" {
  value = module.step_function.cloudwatch_log_group_name
}
