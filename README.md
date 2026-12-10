# Python Test App (Corp HQ Template)

Django 6.0.1 template for Auto1 Corp HQ Python projects. Framework documentation: [https://docs.djangoproject.com/en/6.0/](https://docs.djangoproject.com/en/6.0/)

## Documentation

See the [documentation index](./docs/README.md) for a full map.

Getting started (in order):

1. [Adding people to the project](./docs/1.%20adding_people.md)
2. [Setting up a new application](./docs/2.%20setting_up_new_application.md)
3. [Porting an existing application](./docs/3.%20porting_existing_application.md)
4. [Setting up a database](./docs/4.%20setting_up_database.md)
5. [Working with logs](./docs/5.%20working_with_logs.md)
6. [Creating secrets](./docs/6.%20creating_secrets.md)
7. [Working with secrets](./docs/7.%20working_with_secrets.md)
8. [Working with S3](./docs/8.%20working_with_s3.md)
9. [Working with emails](./docs/9.%20working_with_emails.md)

Reference & day-to-day:

- [Setting up dev environment](./docs/setting_up_dev_environment.md)
- [Running web app](./docs/running_web_app.md)
- [Running commands](./docs/running_commands.md)
- [Docker commands](./docs/docker_commands.md)
- [Deployment](./docs/deployment.md)
- [Creating an alias](./docs/creating_alias.md)
- [How To](./docs/how_to.md)

## CI/CD Workflows

Reusable workflows: [https://github.com/auto1-services/auto1-github-reusable-workflows](https://github.com/auto1-services/auto1-github-reusable-workflows)

### `corp_python_build_deploy.yml`

Reusable workflow for building, pushing, and deploying applications with Docker, ECR, ECS, and Terraform for corp python repos.

**Create a Ticket to Create New Runners**

For any specific use cases please create a JIRA OPS Project ticket so the DevOps team can look into and create a runner for you.

**Update Caller Inputs**

| Name                      | Required | Type   | Description                                               |
| ------------------------- | -------- | ------ | --------------------------------------------------------- |
| `runner`                  | ✅        | string | Label of the GitHub runner to execute the job             |
| `environment`             | ✅        | string | Target environment (e.g., `prod`)                         |
| `terraform_bucket`        | ✅        | string | S3 bucket for Terraform remote state                      |
| `terraform_bucket_region` | ✅        | string | AWS region where Terraform remote state bucket is located |

## Infrastructure Setup

Update the Terraform tfvars file (`prod.tfvars`) with values for your project:

```hcl
lb_name           = "eu-corp-hq-prod"              # Change to appropriate value
ecs_cluster       = "eu-corp-hq-prod-fargate-apps" # Change to appropriate value
registry          = "021543049464.dkr.ecr.eu-west-1.amazonaws.com" # Change to appropriate value
vpc_id            = "vpc-08e1dc6186c4cb1e3"         # Change to appropriate value
team              = "devops"
cpu               = 256
memory            = 512
repo_name         = "python-example-app"            # Change to your repo name
service_name      = "python-example-app"            # Change to your service name
region            = "eu-west-1"
tasks_min_count   = 1
tasks_max_count   = 1
host_port         = 8000
log_group         = "python-example-app"            # Mostly repo name
container_port    = 8000
create_iam_role   = true
launch_type       = "FARGATE"
iam_role_policies = ["SecretsAccess", "S3Access", "CWLogsGroups"]
health_check_code = 200
network_configuration = [{  # Private subnet and security group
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
    value = "your_db_name"  # Change to your DB name
  },
  {
    name  = "DATABASE_USERNAME",
    value = "your_db_user"  # Change to your DB user
  },
  {
    name  = "DATABASE_HOST",
    value = "your-rds-endpoint.rds.amazonaws.com"  # Change to your RDS endpoint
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
    value = "https://your-app.int.prod.corp-hq.auto1.cloud"  # Change to your domain
  },
]

secrets = [
  {
    name      = "DATABASE_PASSWORD",
    valueFrom = "arn:aws:secretsmanager:eu-west-1:021543049464:secret:/services/prod/your-postgres/your_db_user-<suffix>:password::"
  },
]
```

## Repository Secrets

These secrets are managed by the DevOps team at org/repo level. If you see any SSH agent setup errors, reach out to the DevOps team.

| Name                                       | Required | Description                                |
| ------------------------------------------ | -------- | ------------------------------------------ |
| `SSH_KEY_GITHUB_ACTIONS_RW_REPOSITORIES`   | ✅        | Private SSH key used for repository access |
| `SSH_PASS_GITHUB_ACTIONS_RW_REPOSITORIES`  | ✅        | Passphrase for the SSH key                 |

## Best Practices

- Reach out to `devopsoftheday` or the deployment team for any help with workflows.
- Keep workflows in this repo **generic** so they can be used by multiple teams.
- Use **inputs** for environment-specific or project-specific configuration.
- Use **semantic versioning** (`v1`, `v2`) when releasing updates to avoid breaking changes.
- If you don't see a runner picked up and queued for a long time, reach out to the DevOps team to add your repo to the runner groups.

---

Maintained by **Auto1 DevOps Team**
