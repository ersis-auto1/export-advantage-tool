from unittest import mock

from django.test import SimpleTestCase

from myapp.management.commands.reads3file import Command


class ReadS3fileTest(SimpleTestCase):

    @mock.patch('myapp.management.commands.reads3file.DefaultStorage')
    def test_reads_file_content_from_bucket(self, storage_cls):
        body = storage_cls.return_value.bucket.Object.return_value.get.return_value['Body']
        body.read.return_value = b"Sample file"

        content = Command().handle(file_name='file.txt')

        storage_cls.return_value.bucket.Object.assert_called_once_with('file.txt')
        self.assertEqual(content, "Sample file")
