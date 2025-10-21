from sqlalchemy import Column, Integer, String, Text, Float, JSON, DateTime, create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
import datetime
import os
from dotenv import load_dotenv

load_dotenv()

Base = declarative_base()

# MySQL Database connection
DATABASE_URL = os.getenv('DATABASE_URL', 'mysql+pymysql://yellowpages_user:password123@localhost:3306/yellowpages_db')
engine = create_engine(DATABASE_URL, pool_pre_ping=True, pool_recycle=3600)
Session = sessionmaker(bind=engine)

class Category(Base):
    __tablename__ = "categories"
    
    id = Column(Integer, primary_key=True, autoincrement=True)
    name = Column(String(200), unique=True, nullable=False)
    url = Column(String(500))
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

class City(Base):
    __tablename__ = "cities"
    
    id = Column(Integer, primary_key=True, autoincrement=True)
    name = Column(String(100), nullable=False)
    state = Column(String(50), nullable=False)
    url = Column(String(500))
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

class Business(Base):
    __tablename__ = "businesses"
    
    id = Column(Integer, primary_key=True, autoincrement=True)
    name = Column(String(300), nullable=False, index=True)
    phone = Column(String(50))
    address = Column(Text)
    city = Column(String(100), index=True)
    state = Column(String(50))
    zip_code = Column(String(20))
    category = Column(String(200), index=True)
    website = Column(String(500))
    description = Column(Text)
    hours = Column(JSON)  # MySQL supports JSON type
    rating = Column(Float, index=True)
    review_count = Column(Integer)
    # Removed embedding column since MySQL doesn't support ARRAY type well
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

# Create tables
def create_tables():
    Base.metadata.create_all(engine)
    print("✅ MySQL tables created successfully!")

if __name__ == "__main__":
    create_tables()