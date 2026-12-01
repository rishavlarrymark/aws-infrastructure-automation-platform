import os
import boto3

AWS_REGION = os.environ["AWS_REGION"]
S3_BUCKET_NAME = os.environ["S3_BUCKET_NAME"]
S3_UPLOAD_PREFIX = os.environ["S3_UPLOAD_PREFIX"].strip("/")

s3_client = boto3.client(
    "s3",
    region_name=AWS_REGION
)


def upload_file(file_obj, object_key: str, content_type: str):
    key = f"{S3_UPLOAD_PREFIX}/{object_key.lstrip('/')}"

    s3_client.upload_fileobj(
        file_obj, S3_BUCKET_NAME, key,
        ExtraArgs={
            "ContentType": content_type
        }
    )


def delete_file(object_key: str):
    key = f"{S3_UPLOAD_PREFIX}/{object_key.lstrip('/')}"

    s3_client.delete_object(
        Bucket=S3_BUCKET_NAME,
        Key=key
    )