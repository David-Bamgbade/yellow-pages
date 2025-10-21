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
