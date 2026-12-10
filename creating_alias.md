# Creating an Alias for the Application

An alias lets the application respond to a custom hostname (e.g. `your_alias.int.prod.corp-hq.auto1.cloud`) via the shared ALB. The ALB forwards requests to this service when the incoming `Host` header matches one of the configured patterns.

This is done by passing `https_listener_rules` to the `ops-tf-module-ecs-app` module.

## 1. Declare the variable in `main.tf`

Add `variable "https_listener_rules" {}` to the variables block in `infrastructure/terraform/main.tf`:

```hcl
variable "log_group" {}
variable "create_iam_role" { default = false }
variable "environment_variables" { type = list(any) }
variable "https_listener_rules" {}
variable "dynamic_envs" { default = [] }
variable "iam_role" { default = "" }
variable "iam_role_policies" { default = [] }
```

## 2. Pass the variable to the module

Inside the `module "application"` block in `infrastructure/terraform/main.tf`, add `https_listener_rules = var.https_listener_rules`:

```hcl
  https_enabled                 = var.https_enabled
  region                        = var.region
  enable_execute_command        = true
  https_listener_rules          = var.https_listener_rules
  fargate_spot_capacity_percent = var.fargate_spot_capacity_percent
}
```

## 3. Define the alias in `prod.tfvars`

Add the `https_listener_rules` block to `infrastructure/terraform/prod.tfvars` (and any other environment tfvars file that should expose the alias):

```hcl
https_listener_rules = [
  {
    host_header    = ["your_alias.*"]
    path_pattern   = []
    request_method = []
  }
]
```

### Rule fields

| Field | Description |
|---|---|
| `host_header` | List of `Host` header patterns the ALB matches. Wildcards (`*`) are allowed. |
| `path_pattern` | Optional list of URL path patterns. Leave empty to match all paths. |
| `request_method` | Optional list of HTTP methods. Leave empty to match all methods. |

You can list multiple objects in `https_listener_rules` to register more than one alias for the same service.

## 4. Apply the change

Commit and push to `main` (or trigger the deploy workflow manually). The `corp_python_build_deploy.yml` pipeline runs Terraform, which registers the new listener rule on the ALB. Once applied, the alias hostname (e.g. `your_alias.*`) will route to this service.

Remember to also:
- Add the new hostname to `CSRF_TRUSTED_ORIGINS` in `environment_variables` if Django needs to accept POST requests from that domain.
- Coordinate the DNS record for the alias with the DevOps team if it is not already covered by an existing wildcard record.
