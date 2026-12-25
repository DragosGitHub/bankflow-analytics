# save files to S3, or to a local folder with the same layout
import json
from pathlib import Path

import boto3
from botocore.exceptions import ClientError


class LocalStorage:
    def __init__(self, root):
        self.root = Path(root).resolve()

    def uri(self, file_path):
        return str(self.root / file_path)

    def write_bytes(self, file_path, content):
        full_path = self.root / file_path
        full_path.parent.mkdir(parents=True, exist_ok=True)
        # write to a temp file first so we never leave half a file
        tmp_file = full_path.with_name(full_path.name + ".tmp")
        tmp_file.write_bytes(content)
        tmp_file.replace(full_path)

    def read_json(self, file_path):
        full_path = self.root / file_path
        return json.loads(full_path.read_text()) if full_path.exists() else None

    def write_json(self, file_path, payload):
        self.write_bytes(file_path, json.dumps(payload, indent=2).encode())


class S3Storage:
    def __init__(self, bucket, region, client=None):
        self.bucket = bucket
        self.client = client or boto3.client("s3", region_name=region)

    def uri(self, file_path):
        return f"s3://{self.bucket}/{file_path}"

    def write_bytes(self, file_path, content):
        self.client.put_object(Bucket=self.bucket, Key=file_path, Body=content)

    def read_json(self, file_path):
        try:
            stream = self.client.get_object(Bucket=self.bucket, Key=file_path)["Body"]
        except ClientError as err:
            # a missing file is fine, any other error is a real problem
            if err.response["Error"]["Code"] == "NoSuchKey":
                return None
            raise
        return json.loads(stream.read())

    def write_json(self, file_path, payload):
        self.write_bytes(file_path, json.dumps(payload, indent=2).encode())
