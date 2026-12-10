# How To

- Run tests:
```bash
python manage.py test
python manage.py test myapp.tests.test_commands.ReadS3fileTest
```

- Create an empty migration:
```bash
python manage.py makemigrations --empty your_app_name
```

- Execute migrations in all apps:
```bash
python manage.py migrate
```
