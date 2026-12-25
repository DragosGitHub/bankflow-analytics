# settings come from the .env file in the project root
import os
from dataclasses import dataclass
from pathlib import Path

from dotenv import load_dotenv

PROJECT_ROOT = Path(__file__).resolve().parents[2]


@dataclass(frozen=True)
class Config:
    db_host: str
    db_port: int
    db_user: str
    db_password: str | None
    db_ssl: str
    s3_bucket: str | None
    aws_region: str
    lookback_days: int


def read_config() -> Config:
    load_dotenv(PROJECT_ROOT / ".env")

    not_set = [name for name in ("DB_HOST", "DB_USER") if not os.getenv(name)]
    if not_set:
        raise SystemExit(
            f"Missing environment variable(s): {', '.join(not_set)}. "
            "Copy .env.example to .env and fill it in."
        )

    return Config(
        db_host=os.environ["DB_HOST"],
        db_port=int(os.getenv("DB_PORT", "5432")),
        db_user=os.environ["DB_USER"],
        db_password=os.getenv("DB_PASSWORD") or None,
        db_ssl=os.getenv("DB_SSL", "false").lower(),
        s3_bucket=os.getenv("S3_BUCKET") or None,
        aws_region=os.getenv("AWS_REGION", "ap-southeast-2"),
        lookback_days=int(os.getenv("LOOKBACK_DAYS", "7")),
    )
