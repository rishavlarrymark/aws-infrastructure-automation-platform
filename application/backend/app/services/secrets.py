
import json

import boto3

from app.config import settings


def get_database_credentials() -> dict:
    if not settings.db_secret_arn:
        raise RuntimeError(
            "DB_SECRET_ARN is not configured."
        )

    client = boto3.client(
        "secretsmanager",
        region_name=settings.aws_region,
    )

    response = client.get_secret_value(
        SecretId=settings.db_secret_arn
    )

    credentials = json.loads(response["SecretString"])

    required_fields = [
        "host",
        "port",
        "dbname",
        "username",
        "password",
    ]

    missing_fields = [
        field for field in required_fields
        if field not in credentials
    ]

    if missing_fields:
        raise RuntimeError(
            "Database secret is missing required fields: "
            + ", ".join(missing_fields)
        )

    return credentials
