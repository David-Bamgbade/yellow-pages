# Yellow Pages Scraper Project Creator
Write-Host "Creating Yellow Pages Scraper Project Structure..." -ForegroundColor Green

# Create root directory
$projectRoot = "yellowpages-scraper"
New-Item -ItemType Directory -Path $projectRoot -Force
Set-Location $projectRoot

Write-Host "Created project root: $projectRoot" -ForegroundColor Yellow

# Create folder structure
$folders = @(
    "scrapers",
    "database", 
    "api",
    "config",
    "utils",
    "data",
    "logs",
    "tests"
)

foreach ($folder in $folders) {
    New-Item -ItemType Directory -Path $folder -Force
    Write-Host "Created folder: $folder" -ForegroundColor Cyan
}

# Create requirements.txt
$requirements = @"
# Core scraping
requests==2.31.0
beautifulsoup4==4.12.2
selenium==4.15.0
playwright==1.40.0
scrapy==2.11.0
scrapy-playwright==0.0.33

# Database & API
fastapi==0.104.1
uvicorn==0.24.0
sqlalchemy==2.0.23
psycopg2-binary==2.9.9
asyncpg==0.29.0
alembic==1.12.1

# Data processing & embeddings
pandas==2.1.3
numpy==1.24.3
asyncio
aiohttp==3.9.1
sentence-transformers==2.2.2
faiss-cpu==1.7.4

# Environment & utilities
python-dotenv==1.0.0
fake-useragent==1.4.0
requests-ratelimiter==0.4.0
tenacity==8.2.3
"@

$requirements | Out-File -FilePath "requirements.txt" -Encoding UTF8
Write-Host "Created requirements.txt" -ForegroundColor Green

# Create environment file
$envContent = @"
# Database
DATABASE_URL=postgresql://username:password@localhost:5432/yellowpages_db

# Scraping
REQUEST_DELAY=1
MAX_CONCURRENT_REQUESTS=5

# API
API_HOST=0.0.0.0
API_PORT=8000

# Embeddings
EMBEDDING_MODEL=all-MiniLM-L6-v2
"@

$envContent | Out-File -FilePath ".env" -Encoding UTF8
Write-Host "Created .env file" -ForegroundColor Green

# Create database models
$modelsContent = @"
from sqlalchemy import Column, Integer, String, Text, Float, JSON, DateTime
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.dialects.postgresql import ARRAY
import datetime

Base = declarative_base()

class Category(Base):
    __tablename__ = "categories"
    id = Column(Integer, primary_key=True)
    name = Column(String(200), unique=True)
    url = Column(String(500))
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

class City(Base):
    __tablename__ = "cities"
    id = Column(Integer, primary_key=True)
    name = Column(String(100))
    state = Column(String(50))
    url = Column(String(500))
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

class Business(Base):
    __tablename__ = "businesses"
    id = Column(Integer, primary_key=True)
    name = Column(String(300))
    phone = Column(String(50))
    address = Column(Text)
    city = Column(String(100))
    state = Column(String(50))
    zip_code = Column(String(20))
    category = Column(String(200))
    website = Column(String(500))
    description = Column(Text)
    hours = Column(JSON)  # Store as JSON
    rating = Column(Float)
    review_count = Column(Integer)
    embedding = Column(ARRAY(Float))  # Vector embeddings for search
    created_at = Column(DateTime, default=datetime.datetime.utcnow)
"@

$modelsContent | Out-File -FilePath "database\models.py" -Encoding UTF8
Write-Host "Created database\models.py" -ForegroundColor Green

# Create base scraper
$scraperContent = @"
import asyncio
import aiohttp
from bs4 import BeautifulSoup
import pandas as pd
from typing import List, Dict
import time
import random
from fake_useragent import UserAgent

class YellowPagesScraper:
    def __init__(self):
        self.base_url = "https://www.yellowpages.com"
        self.ua = UserAgent()
        self.session = None
        
    async def __aenter__(self):
        self.session = aiohttp.ClientSession()
        return self
        
    async def __aexit__(self, exc_type, exc_val, exc_tb):
        await self.session.close()
    
    def get_headers(self):
        return {
            'User-Agent': self.ua.random,
            'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'Accept-Language': 'en-US,en;q=0.5',
            'Accept-Encoding': 'gzip, deflate',
            'Connection': 'keep-alive',
        }
    
    async def get_soup(self, url: str) -> BeautifulSoup:
        \"\"\"Get BeautifulSoup object from URL with error handling\"\"\"
        try:
            await asyncio.sleep(random.uniform(1, 3))  # Rate limiting
            
            async with self.session.get(url, headers=self.get_headers()) as response:
                if response.status == 200:
                    html = await response.text()
                    return BeautifulSoup(html, 'html.parser')
                else:
                    print(f"Error {response.status} for {url}")
                    return None
        except Exception as e:
            print(f"Error fetching {url}: {str(e)}")
            return None
    
    async def get_all_categories(self) -> List[Dict]:
        \"\"\"Extract all business categories from Yellow Pages\"\"\"
        soup = await self.get_soup(f"{self.base_url}/categories")
        categories = []
        
        if soup:
            # Find category links (adjust selector based on actual site structure)
            category_links = soup.select('div.categories-list a')
            for link in category_links:
                categories.append({
                    'name': link.text.strip(),
                    'url': self.base_url + link['href']
                })
        
        return categories
    
    async def get_all_cities(self) -> List[Dict]:
        \"\"\"Extract all US cities from Yellow Pages\"\"\"
        cities = []
        
        # Yellow Pages has state pages, then city listings
        states = ['al', 'ak', 'az', 'ca', 'co', 'ny', 'tx', 'fl']  # Add all states
        
        for state in states:
            soup = await self.get_soup(f"{self.base_url}/state/{state}")
            if soup:
                city_links = soup.select('div.cities-list a')  # Adjust selector
                for link in city_links:
                    cities.append({
                        'name': link.text.strip(),
                        'state': state.upper(),
                        'url': self.base_url + link['href']
                    })
        
        return cities
    
    async def scrape_businesses(self, category: str, city: str, max_pages: int = 10) -> List[Dict]:
        \"\"\"Scrape businesses for a specific category and city\"\"\"
        businesses = []
        
        for page in range(1, max_pages + 1):
            url = f"{self.base_url}/{city}/{category}?page={page}"
            soup = await self.get_soup(url)
            
            if not soup:
                break
                
            # Extract business cards (adjust selectors based on actual site)
            business_cards = soup.select('div.result')
            
            for card in business_cards:
                business = {
                    'name': self._extract_text(card, 'h2.business-name'),
                    'phone': self._extract_text(card, 'div.phones'),
                    'address': self._extract_text(card, 'div.address'),
                    'website': self._extract_attr(card, 'a.track-visit-website', 'href'),
                    'rating': self._extract_rating(card),
                    'review_count': self._extract_review_count(card),
                    'category': category,
                    'city': city
                }
                
                if business['name']:  # Only add if we have a name
                    businesses.append(business)
            
            # Check if there's a next page
            next_button = soup.select_one('a.next.ajax-page')
            if not next_button:
                break
        
        return businesses
    
    def _extract_text(self, soup, selector: str) -> str:
        element = soup.select_one(selector)
        return element.text.strip() if element else ""
    
    def _extract_attr(self, soup, selector: str, attr: str) -> str:
        element = soup.select_one(selector)
        return element[attr] if element and element.has_attr(attr) else ""
    
    def _extract_rating(self, soup) -> float:
        # Implement rating extraction
        return 0.0
    
    def _extract_review_count(self, soup) -> int:
        # Implement review count extraction
        return 0
"@

$scraperContent | Out-File -FilePath "scrapers\base_scraper.py" -Encoding UTF8
Write-Host "Created scrapers\base_scraper.py" -ForegroundColor Green

# Create main scraper controller
$mainScraperContent = @"
import asyncio
from scrapers.base_scraper import YellowPagesScraper
from database.models import Base, engine, Session
from database.models import Category, City, Business
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class ScrapingController:
    def __init__(self):
        self.scraper = YellowPagesScraper()
        self.session = Session()
    
    async def run_full_scrape(self):
        \"\"\"Run complete scraping pipeline\"\"\"
        logger.info("Starting Yellow Pages scraping...")
        
        async with self.scraper:
            # Step 1: Get all categories
            logger.info("Scraping categories...")
            categories = await self.scraper.get_all_categories()
            self._save_categories(categories)
            
            # Step 2: Get all cities
            logger.info("Scraping cities...")
            cities = await self.scraper.get_cities()
            self._save_cities(cities)
            
            # Step 3: Scrape businesses (sample for demo)
            logger.info("Scraping businesses...")
            sample_categories = categories[:3]  # Start with few categories
            sample_cities = cities[:2]          # Start with few cities
            
            for category in sample_categories:
                for city in sample_cities:
                    businesses = await self.scraper.scrape_businesses(
                        category['name'], 
                        city['name']
                    )
                    self._save_businesses(businesses)
    
    def _save_categories(self, categories):
        for cat_data in categories:
            category = Category(**cat_data)
            self.session.merge(category)  # Use merge to avoid duplicates
        self.session.commit()
    
    def _save_cities(self, cities):
        for city_data in cities:
            city = City(**city_data)
            self.session.merge(city)
        self.session.commit()
    
    def _save_businesses(self, businesses):
        for biz_data in businesses:
            business = Business(**biz_data)
            self.session.merge(business)
        self.session.commit()

if __name__ == "__main__":
    controller = ScrapingController()
    asyncio.run(controller.run_full_scrape())
"@

$mainScraperContent | Out-File -FilePath "main_scraper.py" -Encoding UTF8
Write-Host "Created main_scraper.py" -ForegroundColor Green

# Create FastAPI server
$apiContent = @"
from fastapi import FastAPI, HTTPException, Query
from typing import List, Optional
import asyncpg
from database.models import Business, Session
import os
from dotenv import load_dotenv

load_dotenv()

app = FastAPI(title="Yellow Pages API", version="1.0.0")

@app.get("/")
async def root():
    return {"message": "Yellow Pages Search API", "status": "running"}

@app.get("/businesses/search")
async def search_businesses(
    query: str = Query(..., description="Search query"),
    city: Optional[str] = Query(None, description="Filter by city"),
    category: Optional[str] = Query(None, description="Filter by category"),
    limit: int = Query(20, description="Number of results")
):
    \"\"\"Search businesses by name, category, or location\"\"\"
    session = Session()
    try:
        # Basic search implementation
        results = session.query(Business)
        
        if query:
            results = results.filter(Business.name.ilike(f"%{query}%"))
        
        if city:
            results = results.filter(Business.city.ilike(f"%{city}%"))
            
        if category:
            results = results.filter(Business.category.ilike(f"%{category}%"))
        
        businesses = results.limit(limit).all()
        
        return {
            "query": query,
            "results": len(businesses),
            "businesses": [
                {
                    "name": biz.name,
                    "phone": biz.phone,
                    "address": biz.address,
                    "city": biz.city,
                    "state": biz.state,
                    "category": biz.category,
                    "rating": biz.rating
                } for biz in businesses
            ]
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    finally:
        session.close()

@app.get("/categories")
async def get_categories():
    \"\"\"Get all available business categories\"\"\"
    session = Session()
    try:
        categories = session.query(Category).all()
        return {"categories": [cat.name for cat in categories]}
    finally:
        session.close()

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
"@

$apiContent | Out-File -FilePath "api\main.py" -Encoding UTF8
Write-Host "Created api\main.py" -ForegroundColor Green

# Create database setup file
$dbSetupContent = @"
from sqlalchemy import create_engine
from database.models import Base
import os
from dotenv import load_dotenv

load_dotenv()

def setup_database():
    \"\"\"Create database tables\"\"\"
    database_url = os.getenv('DATABASE_URL')
    engine = create_engine(database_url)
    Base.metadata.create_all(engine)
    print("Database tables created successfully!")

if __name__ == "__main__":
    setup_database()
"@

$dbSetupContent | Out-File -FilePath "database\setup.py" -Encoding UTF8
Write-Host "Created database\setup.py" -ForegroundColor Green
