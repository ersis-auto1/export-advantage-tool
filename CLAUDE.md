# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Django 6.0.1 application for Auto1 Corp HQ, designed as a template for Python/Django projects with AWS ECS deployment via GitHub Actions. The app demonstrates Django management commands, S3 integration, and CI/CD patterns.

**Key identifiers:**
- Service name: `export-advantage-tool` (change this for new projects)
- Team: `auto1-tech`
- Tags: python, django

## Architecture

### Application Structure

The project follows standard Django conventions:
- `app/` - Main Django project configuration (settings, URLs, WSGI/ASGI)
- `myapp/` - Primary Django application containing business logic
  - `management/commands/` - Custom Django management commands
  - `tests/` - Test suite with S3 integration tests
  - `document_storage.py` - S3 storage backend wrapper

### AWS Integration

The application uses django-storages with S3Boto3Storage for file storage:
- Storage backend defined in `myapp/document_storage.py`
- Bucket name configured via `AWS_STORAGE_BUCKET_NAME` environment variable
- No local S3 emulator: the dev stack does not include one, so tests mock `DefaultStorage` and real S3 access needs AWS credentials for a dev bucket

### Database

PostgreSQL 17 is the default database, running as a Docker service in `docker-compose.yml`. Connection is configured entirely via environment variables (see Environment Variables section below). A commented-out SQLite configuration is available in `app/settings.py` for quick local development without Docker.

## Common Commands

### Local Development

Start the development environment (starts Django and PostgreSQL):
```bash
docker-compose up -d
```

Access the running application at `http://127.0.0.1:8000/`

Stop the environment:
```bash
docker-compose down
```

### Running Django Commands

Attach to the container:
```bash
docker exec -it export-advantage-tool-python-1 bash
```

List all available management commands:
```bash
python manage.py help
```

Run a specific command:
```bash
python manage.py testcommand
python manage.py reads3file <filename>
```

### Testing

Run tests inside the container:
```bash
docker exec -it export-advantage-tool-python-1 bash
python manage.py test
```

Run a specific test:
```bash
python manage.py test myapp.tests.test_commands.ReadS3fileTest
```

### Working with S3

There is no local S3 emulator. To exercise `reads3file` against real S3, export AWS credentials for a dev bucket (`DJANGO_AWS_ACCESS_KEY_ID`, `DJANGO_AWS_SECRET_ACCESS_KEY`, `AWS_STORAGE_BUCKET_NAME`) and run:
```bash
python manage.py reads3file README.md
```

## CI/CD and Deployment

### GitHub Actions Workflows

The repository uses Auto1's reusable workflows from `auto1-services/auto1-github-reusable-workflows`:

- `prod_build_deploy.yml` - Main CI/CD pipeline (triggered on push to master or manually)
- `prod_run_command.yml` - Run any Django management command on ECS Fargate
- `prod_run_s3_job.yml` - Execute S3-related jobs
- `prod_stop.yml` - Destroy the production environment via Terraform
- `prod_create_admin_user.yml` - Create a Django superuser on ECS Fargate
- `prod_deactivate_user.yml` - Deactivate a user account on ECS Fargate
- `prod_invite_user.yml` - Generate a user invite link on ECS Fargate
- `prod_manage_testers.yml` - Grant or revoke superuser rights for beta testers
- `prod_reset_password_link.yml` - Generate a password reset link on ECS Fargate

The main pipeline uses the `corp_python_build_deploy.yml` reusable workflow. The command workflows run ECS Fargate tasks directly via the AWS CLI.

### Deployment Configuration

Deployment uses ECS Fargate with Terraform. Key configuration files:
- `infrastructure/terraform/main.tf` - Infrastructure definition
- `infrastructure/terraform/prod.tfvars` - Production environment variables
- `descriptor.yml` - Service metadata (name, team, type, tags)

**Important values to update for new projects:**
- `repo_name` and `service_name` in Terraform tfvars
- `lb_name` and `ecs_cluster` for target environment
- `registry` ECR URL
- `vpc_id`, `subnets`, and `security_groups` for network configuration

### Required Secrets (Org/Repo Level)

Managed by DevOps team:
- `SSH_KEY_GITHUB_ACTIONS_RW_REPOSITORIES` - Private SSH key for repository access
- `SSH_PASS_GITHUB_ACTIONS_RW_REPOSITORIES` - SSH key passphrase

## Key Patterns

### Django Management Commands

Custom commands live in `myapp/management/commands/`:
- Each command is a separate Python file with a `Command` class
- Commands inherit from `django.core.management.base.BaseCommand`
- Use `add_arguments()` to define command-line arguments
- Implement logic in `handle()` method
- Exit with `sys.exit(1)` on failure (important for CI/CD)

Example commands:
- `testcommand.py` - Simple test command
- `testfailingcommand.py` - Example failing command (for testing CI/CD error handling)
- `reads3file.py` - Reads file from S3 bucket

### S3 Testing

S3 access is mocked in tests (`unittest.mock.patch` on `DefaultStorage`, see `myapp/tests/test_commands.py`), so no AWS credentials or emulator are needed.

## Environment Variables

Required for local development (see `docker-compose.yml`):

**Database (PostgreSQL):**
- `DATABASE_NAME` - Database name (default: `export_advantage_tool_db`)
- `DATABASE_USERNAME` - Database user (default: `export_advantage_tool_rw`)
- `DATABASE_PASSWORD` - Database password (default: `export_advantage_tool_password`)
- `DATABASE_HOST` - Database host (default: `postgres`)
- `DATABASE_PORT` - Database port (default: `5432`)

**AWS / S3:**
- `DJANGO_AWS_ACCESS_KEY_ID` - AWS access key (leave unset in production so boto3 uses the ECS task IAM role)
- `DJANGO_AWS_SECRET_ACCESS_KEY` - AWS secret key (leave unset in production)
- `AWS_STORAGE_BUCKET_NAME` - S3 bucket name
- `AWS_S3_REGION_NAME` - S3 region (default: `eu-west-1`)

**Django:**
- `DEBUG` - **Defaults to `False`** (production behaviour). Local development opts in via `DEBUG=True`, which `docker-compose.yml` sets.
- `DJANGO_SECRET_KEY` - **Required whenever `DEBUG` is off.** The app raises `ImproperlyConfigured` at startup if it is missing. Supplied via Secrets Manager in production; `docker-compose.yml` sets a throwaway value locally.
- `ALLOWED_HOSTS` - Comma-separated list of allowed hosts (default: `*`)
- `CSRF_TRUSTED_ORIGINS` - Comma-separated list of trusted origins for CSRF (required in production)
- `LOG_LEVEL` / `DJANGO_LOG_LEVEL` - Log levels for the stdout handler (default: `INFO`)
- `GUNICORN_WORKERS` / `GUNICORN_TIMEOUT` - Gunicorn tuning (defaults: `3`, `60`)

### Development vs Production Mode

`DEBUG` selects the whole runtime profile in `infrastructure/docker/entrypoint.sh` and `app/settings.py`:

| | `DEBUG=True` (local) | `DEBUG` unset/False (production) |
|---|---|---|
| Server | `manage.py runserver` | `gunicorn app.wsgi:application` |
| Migrations | `makemigrations` then `migrate` | `migrate` only |
| Static files | Django staticfiles | WhiteNoise, hashed + compressed manifest |
| HTTPS | off | `SECURE_SSL_REDIRECT`, HSTS, secure cookies |
| Secret key | throwaway fallback | `DJANGO_SECRET_KEY` required |

Security notes:
- The ALB terminates TLS, so `SECURE_PROXY_SSL_HEADER` trusts `X-Forwarded-Proto`.
- `SECURE_REDIRECT_EXEMPT` whitelists `^health/$` — ALB health checks arrive over plain HTTP without `X-Forwarded-Proto` and must return 200, not a 301.
- `SECURE_HSTS_PRELOAD` is off by default; only enable it once the domain is actually submitted to the browser preload list.

Verify production settings with:
```bash
docker compose exec -e DEBUG=False -e DJANGO_SECRET_KEY=<key> python python manage.py check --deploy
```

## Infrastructure as Code

The Terraform configuration follows Auto1's standard ECS Fargate pattern:
- Service runs on Fargate launch type
- IAM roles include: SecretsAccess, S3Access, CWLogsGroups
- Health check expects HTTP 200 on the configured port
- Network configuration uses private subnets without public IPs
- Container logs go to CloudWatch log group matching repo name

## Notes for New Projects

When using this as a template:
1. Update `descriptor.yml` with correct service name and team
2. Update `repo_name` and `service_name` in the Terraform tfvars file
3. Update bucket names in code if using S3
4. Update PostgreSQL credentials (`DATABASE_NAME`, `DATABASE_USERNAME`, `DATABASE_PASSWORD`) in `docker-compose.yml`
5. Configure VPC and security groups for target AWS account
6. Ensure GitHub runner has access to your repository (contact DevOps)
7. Update ECS cluster name and load balancer name for target environment
