lb_name           = "eu-corp-hq-prod"
ecs_cluster       = "eu-corp-hq-prod-fargate-apps"
registry          = "021543049464.dkr.ecr.eu-west-1.amazonaws.com"
vpc_id            = "vpc-08e1dc6186c4cb1e3"
team              = "auto1-tech"
cpu               = 256
memory            = 512
repo_name         = "export-advantage-tool"
service_name      = "export-advantage-tool"
region            = "eu-west-1"
tasks_min_count   = 2
tasks_max_count   = 2
host_port         = 8000
log_group         = "export-advantage-tool"
container_port    = 8000
create_iam_role   = true
launch_type       = "FARGATE"
iam_role_policies = ["SecretsAccess", "S3Access"]
health_check_code = 200
network_configuration = [{
  subnets          = ["subnet-00f19e52a19a4cbd5", "subnet-0bc59bb0c84ec4879", "subnet-038505da95b511223"]
  security_groups  = ["sg-06e02b499f75140c3", "sg-04503a85d08a4f393"]
  assign_public_ip = false
}]

environment_variables = [
  {
    name  = "CONTAINER",
    value = "true"
  },
  {
    name  = "SERVICE_TAG",
    value = "python"
  },
  {
    name  = "DATABASE_NAME",
    value = "export_advantage_tool_db"
  },
  {
    name  = "DATABASE_USERNAME",
    value = "export_advantage_tool_rw"
  },
  {
    name  = "DATABASE_HOST",
    value = "eu-corp-hq-prod-postgres-master1.cxq2m6yqgdy0.eu-west-1.rds.amazonaws.com"
  },
  {
    name  = "DATABASE_PORT",
    value = "5432"
  },
  {
    name  = "DEBUG",
    value = "False"
  },
  {
    name  = "ALLOWED_HOSTS",
    value = "*"
  },
  {
    name  = "CSRF_TRUSTED_ORIGINS",
    value = "https://export-advantage-tool.int.prod.corp-hq.auto1.cloud"
  },
  {
    name  = "AWS_S3_REGION_NAME",
    value = "eu-west-1"
  },
  {
    name  = "GUNICORN_WORKERS",
    value = "3"
  },
]

secrets = [
  {
    name      = "DATABASE_PASSWORD",
    valueFrom = "arn:aws:secretsmanager:eu-west-1:021543049464:secret:/services/prod/eu-corp-hq-prod-postgres-master1/export_advantage_tool_rw-WCGKwc:password::"
  },
  {
    name      = "DJANGO_SECRET_KEY",
    valueFrom = "arn:aws:ssm:eu-west-1:021543049464:parameter/services/prod/export-advantage-tool/DJANGO_SECRET_KEY"
  },
]
