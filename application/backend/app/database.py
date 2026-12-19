
from collections.abc import Generator

from sqlalchemy import create_engine
from sqlalchemy.engine import URL
from sqlalchemy.orm import DeclarativeBase, Session, sessionmaker

from app.config import settings
from app.services.secrets import get_database_credentials


# -------------------------------------
# DATABASE CREDENTIALS
# -------------------------------------

if settings.db_secret_arn:
    # AWS: Retrieve credentials from Secrets Manager
    credentials = get_database_credentials()

    db_host = credentials["host"]
    db_port = int(credentials["port"])
    db_name = credentials["dbname"]
    db_user = credentials["username"]
    db_password = credentials["password"]

    db_sslmode = credentials.get(
        "sslmode",
        settings.db_sslmode,
    )

else:
    # Local development: Read credentials from .env
    db_host = settings.db_host
    db_port = settings.db_port
    db_name = settings.db_name
    db_user = settings.db_user
    db_password = settings.db_password
    db_sslmode = settings.db_sslmode


# -------------------------------------
# DATABASE CONNECTION URL
# -------------------------------------

database_url = URL.create(
    drivername="postgresql+psycopg",
    username=db_user,
    password=db_password,
    host=db_host,
    port=db_port,
    database=db_name,
)


# -------------------------------------
# DATABASE ENGINE
# -------------------------------------

connect_args = {
    "connect_timeout": 5,
}

if db_sslmode != "disable":
    connect_args["sslmode"] = db_sslmode

engine = create_engine(
    database_url,
    pool_pre_ping=True,
    pool_recycle=300,
    connect_args=connect_args,
)


# -------------------------------------
# SESSION FACTORY
# -------------------------------------

SessionLocal = sessionmaker(
    bind=engine,
    autoflush=False,
    autocommit=False,
    expire_on_commit=False,
)


# -------------------------------------
# BASE MODEL
# -------------------------------------

class Base(DeclarativeBase):
    pass


# -------------------------------------
# DATABASE DEPENDENCY
# -------------------------------------

def get_db() -> Generator[Session, None, None]:
    db = SessionLocal()

    try:
        yield db
    finally:
        db.close()
