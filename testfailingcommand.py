import sys

from django.core.management.base import BaseCommand

class Command(BaseCommand):
    help = 'Test failing command'

    def handle(self, *args, **options):
        print("Test command. Executing.")
        sys.exit(128)