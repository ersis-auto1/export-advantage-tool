# Running commands

## Locally

- Attach to the container:
  ```bash
  docker container exec -it python-test-app-python-1 bash
  ```
- Run a test command:
  ```bash
  python manage.py testcommand
  ```
- List all available commands:
  ```bash
  python manage.py help
  ```

## With GitHub Actions

### On demand

- Go to the Actions panel in GitHub: https://github.com/auto1-corp-hq/python-test-app-corp-hq/actions
- On the left side choose `[PROD] Run command` (`prod_run_command`)
  - Choose the branch on which you want to run it
  - Fill in the command name:
    - `testcommand` — [definition](../myapp/management/commands/testcommand.py)
    - `testfailingcommand` — [definition](../myapp/management/commands/testfailingcommand.py) — example failing command; every command that exits with code > 0 will fail
- Click **Run workflow**
