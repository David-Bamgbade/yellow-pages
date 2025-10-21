import subprocess
import sys
import os

def install_dependencies():
    print("📦 Installing all required packages for YellowPages scraper...")
    
    packages = [
        "aiohttp",
        "beautifulsoup4", 
        "fake-useragent",
        "tenacity",
        "pandas",
        "sqlalchemy",
        "pymysql",
        "python-dotenv",
        "requests",
        "fastapi",
        "uvicorn"
    ]
    
    for package in packages:
        try:
            print(f"Installing {package}...")
            subprocess.check_call([sys.executable, "-m", "pip", "install", package])
            print(f"✅ {package} installed successfully!")
        except subprocess.CalledProcessError as e:
            print(f"❌ Failed to install {package}: {e}")
    
    print("\n🎉 All packages installed!")

if __name__ == "__main__":
    install_dependencies()