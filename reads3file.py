import sys

from botocore.exceptions import ClientError
from django.core.management.base import BaseCommand
from myapp.document_storage import DefaultStorage
import logging

class Command(BaseCommand):
    help = 'Example command reading from s3 bucket.'

    def add_arguments(self, parser):
        parser.add_argument('file_name', type=str, help='File name to be processed')

    def handle(self, *args, **options):
        logger = logging.getLogger(__name__)
        file_name = options['file_name']
        storage = DefaultStorage()

        try:
            return storage.bucket.Object(file_name).get()['Body'].read().decode(encoding="utf-8", errors="ignore")
        except ClientError as ex:
            logger.error('File {} does not exist!'.format(file_name))
            sys.exit(1)
