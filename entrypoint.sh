#!/bin/bash

echo "Starting Job"

DEBUG_LOWER=$(echo "${DEBUG}" | tr '[:upper:]' '[:lower:]')

if [[ -n "${COMMAND}" ]]; then
  echo "Running console command: ${COMMAND}"
  python manage.py ${COMMAND}
  status=$?
  if [[ $status -ne 0 ]]; then
    echo "Command was not successful (exit code: $status)"
    exit $status
  fi
  echo "Execution done."
else
  echo "Waiting for required services..."
  /wait

  echo "Starting web app"
  echo "Step 1: Collecting static files..."
  python manage.py collectstatic --noinput

  if [[ "${DEBUG_LOWER}" == "true" || "${DEBUG_LOWER}" == "1" ]]; then
    # Development only - migrations are generated from model changes on the fly.
    echo "Step 2: Making migrations..."
    python manage.py makemigrations
  else
    echo "Step 2: Skipping makemigrations (production mode)"
  fi

  echo "Step 3: Applying migrations..."
  python manage.py migrate

  if [[ "${DEBUG_LOWER}" == "true" || "${DEBUG_LOWER}" == "1" ]]; then
    echo "Step 4: Starting Django development server..."
    exec python manage.py runserver 0.0.0.0:8000
  else
    echo "Step 4: Starting gunicorn..."
    exec gunicorn app.wsgi:application \
      --bind "0.0.0.0:${PORT:-8000}" \
      --workers "${GUNICORN_WORKERS:-3}" \
      --timeout "${GUNICORN_TIMEOUT:-60}" \
      --access-logfile - \
      --error-logfile - \
      --forwarded-allow-ips '*'
  fi
fi
