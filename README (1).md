# Documentation index

A map of what lives where. The numbered guides are meant to be followed roughly in order when standing up a new service; the reference pages below cover day-to-day tasks.

## Getting started (in order)

| # | Guide | What you'll find |
|---|-------|------------------|
| 1 | [Adding people to the project](./1.%20adding_people.md) | Requesting GitHub and AWS (`dev-rw`) access via the identity portal |
| 2 | [Setting up a new application](./2.%20setting_up_new_application.md) | Creating a new repo from this template and renaming service identifiers |
| 3 | [Porting an existing application](./3.%20porting_existing_application.md) | Using Claude Code to move an existing app onto the builders platform |
| 4 | [Setting up a database](./4.%20setting_up_database.md) | Creating a Postgres DB and user via the `ops-dbusers` repo |
| 5 | [Working with logs](./5.%20working_with_logs.md) | Finding application logs in CloudWatch via the ECS console |
| 6 | [Creating secrets](./6.%20creating_secrets.md) | Creating secrets in AWS Secrets Manager (Jenkins job + naming convention) |
| 7 | [Working with secrets](./7.%20working_with_secrets.md) | Wiring a secret into `prod.tfvars` and reading it in the app |
| 8 | [Working with S3](./8.%20working_with_s3.md) | Provisioning an S3 bucket in Terraform and using it from Django |
| 9 | [Working with emails](./9.%20working_with_emails.md) | Choosing between SparkPost (external) and AWS SES (internal) for sending email |

## Reference & day-to-day

| Topic | Page | What you'll find |
|-------|------|------------------|
| Dev environment | [Set up dev environment](./setting_up_dev_environment.md) | Getting Django + Postgres running locally |
| Running the app | [Running web app](./running_web_app.md) | Starting and stopping the app with `docker-compose` |
| Management commands | [Running commands](./running_commands.md) | Running Django management commands locally and in production |
| Docker | [Docker commands](./docker_commands.md) | Handy `docker` / `docker-compose` commands for the container |
| Deployment | [CI/CD deployment](./deployment.md) | How pushes to `main` deploy to production |
| Custom hostnames | [Creating an alias](./creating_alias.md) | Exposing the app on a custom hostname via ALB listener rules |
| Quick recipes | [How To](./how_to.md) | Short snippets (running tests, common one-liners) |
