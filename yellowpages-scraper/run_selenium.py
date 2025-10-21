from scrapers.selenium_scraper import SeleniumScraper
from database.models import Session, Business
import time

def run_selenium():
    print("🚀 LAUNCHING SELENIUM SCRAPER")
    print("🌐 This will open a real browser window")
    
    session = Session()
    scraper = SeleniumScraper()
    
    try:
        searches = [
            ('pizza', 'New York, NY'),
            ('restaurants', 'Los Angeles, CA'),
        ]
        
        for query, location in searches:
            print(f"\n🔍 Searching: {query} in {location}")
            businesses = scraper.search_businesses(query, location)
            
            if businesses:
                for biz_data in businesses:
                    business = Business(**biz_data)
                    session.merge(business)
                session.commit()
                print(f"✅ Saved {len(businesses)} businesses")
            else:
                print("❌ No businesses found")
            
            # Wait between searches
            time.sleep(5)
    
    except Exception as e:
        print(f"❌ Error: {e}")
    finally:
        scraper.close()
        session.close()
        print("🎉 Selenium scraping completed!")

if __name__ == "__main__":
    run_selenium()