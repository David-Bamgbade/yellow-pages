from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from bs4 import BeautifulSoup
import time
import random

class SeleniumScraper:
    def __init__(self):
        chrome_options = Options()
        chrome_options.add_argument("--no-sandbox")
        chrome_options.add_argument("--disable-dev-shm-usage")
        chrome_options.add_argument("--user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36")
        
        self.driver = webdriver.Chrome(options=chrome_options)
    
    def search_businesses(self, query: str, location: str):
        """Search using real browser"""
        try:
            search_url = f"https://www.yellowpages.com/search?search_terms={query.replace(' ', '+')}&geo_location_terms={location.replace(' ', '+')}"
            
            print(f"🌐 Opening: {search_url}")
            self.driver.get(search_url)
            
            # Wait for page to load
            WebDriverWait(self.driver, 10).until(
                EC.presence_of_element_located((By.CSS_SELECTOR, "div.result"))
            )
            
            # Get page content
            soup = BeautifulSoup(self.driver.page_source, 'html.parser')
            
            # Extract businesses
            businesses = self.extract_businesses(soup, query, location)
            
            return businesses
            
        except Exception as e:
            print(f"❌ Selenium error: {e}")
            return []
    
    def extract_businesses(self, soup, query: str, location: str):
        businesses = []
        seen_names = set()
        
        listings = soup.select('div.result')
        
        for listing in listings:
            try:
                name_elem = listing.select_one('h2 a, .business-name')
                if not name_elem:
                    continue
                    
                name = name_elem.text.strip()
                
                if name in seen_names:
                    continue
                seen_names.add(name)
                
                phone_elem = listing.select_one('.phones, .phone')
                address_elem = listing.select_one('.address, .street-address')
                
                business = {
                    'name': name,
                    'phone': phone_elem.text.strip() if phone_elem else '',
                    'address': address_elem.text.strip() if address_elem else '',
                    'website': '',
                    'rating': 4.0,
                    'review_count': 0,
                    'category': query,
                    'city': location.split(',')[0].strip() if ',' in location else location,
                    'state': location.split(',')[1].strip() if ',' in location and len(location.split(',')) > 1 else '',
                    'description': f"{query} in {location}"
                }
                businesses.append(business)
                print(f"✅ Found: {business['name']}")
                
            except Exception as e:
                print(f"Error parsing listing: {e}")
        
        return businesses
    
    def close(self):
        self.driver.quit()

if __name__ == "__main__":
    scraper = SeleniumScraper()
    try:
        businesses = scraper.search_businesses('burger', 'Los angeles, LA')
        print(f"🎉 Found {len(businesses)} businesses!")
    finally:
        scraper.close()