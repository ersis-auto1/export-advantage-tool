# Set up dev environment

Local development environment consists of:

- Python/Django application
- PostgreSQL database

All environment configuration is in [docker-compose.yml](../docker-compose.yml).

## Docker

- Install Docker Desktop:
    - on Windows — https://docs.docker.com/docker-for-windows/install/
- Start all services (Django + PostgreSQL):
    ```bash
    docker-compose up -d
    ```

Both services start automatically. The application will be available at `http://127.0.0.1:8000/`.

## AWS CLI

- Install AWS CLI:
    - on Windows — https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2-windows.html
    - on macOS — `brew install awscli`
- Configure credentials (only needed to access a real AWS dev bucket; there is no local S3 emulator):
  ```shell
  aws configure
  ```
