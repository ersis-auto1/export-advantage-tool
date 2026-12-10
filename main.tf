# following vars are set via tvars files, just need to define empty variables here
variable "lb_name" {}
variable "app_version" {}
variable "cpu" {}
variable "ecs_cluster" {}
variable "memory" {}
variable "registry" {}
variable "repo_name" {}
variable "service_name" { default = "template-python" }
variable "tasks_max_count" {}
variable "tasks_min_count" {}
variable "team" {}
variable "vpc_id" {}
variable "launch_type" { default = "FARGATE" }
variable "http_enabled" { default = true }
variable "https_enabled" { default = true }
variable "region" {}
# we don't need manual IAM role for new account but will override that for legacy
variable "log_group" {}
variable "create_iam_role" { default = false }
variable "environment_variables" { type = list(any) }
variable "dynamic_envs" { default = [] }
variable "iam_role" { default = "" }
variable "iam_role_policies" { default = [] }
variable "secrets" { default = [] }
variable "override_names" { default = false }
variable "enable_app_autoscaling" { default = false }
variable "scheduled_scaling" { default = null }
# needs to be filled only for non-standard environments like eagle
variable "env_files" { default = [] }
variable "container_port" {}
variable "host_port" {}
variable "network_configuration" {}
variable "health_check_code" {}
variable "topics" { default = [] }
variable "fargate_spot_capacity_percent" {
  default = 0
}
# Check if you need to change health_check_grace_period or health_check url
module "application" {
  source = "git@github.com:wkda/ops-tf-module-ecs-app?ref=v2.0.3"

  alb_container                 = "python"
  lb_name                       = var.lb_name
  app_version                   = var.app_version
  autoscaling_min_capacity      = var.tasks_min_count
  autoscaling_max_capacity      = var.tasks_max_count
  container_port                = var.container_port
  host_port                     = var.host_port
  cpu                           = var.cpu
  create_iam_role               = var.create_iam_role
  environment_variables         = var.environment_variables
  enable_app_autoscaling        = var.enable_app_autoscaling
  dynamic_envs                  = var.dynamic_envs
  env_files                     = var.env_files
  launch_type                   = "FARGATE"
  health_check_grace_period     = 150
  iam_role_policies             = var.iam_role_policies
  ecs_cluster                   = var.ecs_cluster
  health_check                  = "/health/"
  health_check_code             = var.health_check_code
  log_group                     = var.log_group
  iam_role                      = var.iam_role
  memory                        = var.memory
  registry                      = var.registry
  repo_name                     = var.repo_name
  secrets                       = var.secrets
  service_name                  = var.service_name
  task_type                     = "python"
  team                          = var.team
  vpc_id                        = var.vpc_id
  override_names                = var.override_names
  scheduled_scaling             = var.scheduled_scaling
  network_configuration         = var.network_configuration
  https_enabled                 = var.https_enabled
  region                        = var.region
  enable_execute_command        = true
  fargate_spot_capacity_percent = var.fargate_spot_capacity_percent
}

resource "aws_cloudwatch_log_group" "service-logs" {
  name = var.log_group

  retention_in_days = 7

  tags = {
    Application = var.service_name
  }
}

output "url" {
  value = module.application.url
}
