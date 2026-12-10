import sys

import django
from django.db import connection
from django.http import JsonResponse
from django.shortcuts import render


def health(request):
    return JsonResponse({"status": "ok"})


def welcome(request):
    python_version = f"{sys.version_info.major}.{sys.version_info.minor}.{sys.version_info.micro}"
    db_version = ""
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT version()")
            row = cursor.fetchone()
            if row:
                db_version = row[0].split(" on ")[0]
    except Exception:
        db_version = connection.vendor

    return render(request, "myapp/welcome.html", {
        "service_name": "export-advantage-tool",
        "python_version": python_version,
        "django_version": django.get_version(),
        "db_vendor": connection.vendor,
        "db_version": db_version,
    })
