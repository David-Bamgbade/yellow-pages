import os
import sys
from dotenv import load_dotenv

# Add the current directory to Python path so we can import our modules
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

load_dotenv()

def setup_database():
    from sqlalchemy import create_engine, text
    from database.models import Base
    
    database_url = os.getenv('DATABASE_URL')
    print(f"🔗 Database URL: {database_url}")
    
    if not database_url:
        print("❌ DATABASE_URL not found in .env file")
        return
    
    try:
        engine = create_engine(database_url)
        
        # Test connection
        with engine.connect() as conn:
            print("✅ Database connection successful!")
        
        # Drop tables if they exist (for clean setup)
        print("🧹 Cleaning existing tables...")
        Base.metadata.drop_all(engine)
        print("✅ Old tables removed!")
        
        # Create tables
        print("🛠️ Creating tables...")
        Base.metadata.create_all(engine)
        print("✅ Database tables created successfully!")
        
        # Show created tables
        with engine.connect() as conn:
            result = conn.execute(text("SHOW TABLES"))
            tables = [row[0] for row in result]
            print(f"📋 Created tables: {tables}")
            
            # Show table structures
            for table in tables:
                print(f"\n🔍 Table structure: {table}")
                result = conn.execute(text(f"DESCRIBE {table}"))
                for column in result:
                    print(f"   - {column[0]} ({column[1]})")
                    
        print("\n🎉 MySQL database setup completed successfully!")
        
    except Exception as e:
        print(f"❌ Error: {e}")

if __name__ == "__main__":
    setup_database()