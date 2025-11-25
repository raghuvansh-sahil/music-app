from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

DATABASE_URL = 'postgresql://postgres:KNBLHGUARS@localhost:5432/musicapp'

engine = create_engine(DATABASE_URL)
session = sessionmaker(autocommit = False, autoflush = False, bind = engine)

def get_database():
    database = session()
    try:
        yield database
    finally:
        database.close()