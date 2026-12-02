import os
from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base

load_dotenv()

DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "mysql+pymysql://root:password@localhost:3306/cinema_booking",
)

Base = declarative_base()


class Database:
    _instance = None

    def __new__(cls):
        if cls._instance is None:
            cls._instance = super(Database, cls).__new__(cls)

            cls._instance.engine = create_engine(
                DATABASE_URL,
                pool_pre_ping=True
            )

            cls._instance.SessionLocal = sessionmaker(
                autocommit=False,
                autoflush=False,
                bind=cls._instance.engine
            )

        return cls._instance

    def get_session(self):
        return self.SessionLocal()


database = Database()

# Preserve existing direct imports while using the same Singleton-owned objects.
engine = database.engine
SessionLocal = database.SessionLocal


def get_db():
    db = database.get_session()

    try:
        yield db
    finally:
        db.close()