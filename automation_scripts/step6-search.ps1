Write-Host "Step 6: Creating search component..." -ForegroundColor Yellow
cd C:\Users\dell\OneDrive\Desktop\ad_test\yellowpages-frontend

# Create search component
$searchComponent = @'
"use client"

import { useState } from 'react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Card, CardContent } from '@/components/ui/card'
import { Search, MapPin, Building, Filter, X } from 'lucide-react'
import { SearchFilters } from '@/types'

export function SearchComponent() {
  const [query, setQuery] = useState('')
  const [filters, setFilters] = useState<SearchFilters>({ 
    city: '', 
    category: '', 
    radius: 10, 
    minRating: 0 
  })
  const [showFilters, setShowFilters] = useState(false)
  const [isLoading, setIsLoading] = useState(false)

  const handleSearch = async (e: React.FormEvent) => {
    e.preventDefault()
    setIsLoading(true)
    
    console.log('Searching for:', { query, filters })
    
    setTimeout(() => setIsLoading(false), 1000)
  }

  const clearFilters = () => {
    setFilters({ city: '', category: '', radius: 10, minRating: 0 })
  }

  return (
    <div className="w-full max-w-6xl mx-auto space-y-6">
      <Card className="border-0 shadow-2xl bg-white/80 backdrop-blur-xl">
        <CardContent className="p-8">
          <form onSubmit={handleSearch} className="space-y-6">
            <div className="flex gap-4">
              <div className="flex-1 relative">
                <Search className="absolute left-4 top-1/2 transform -translate-y-1/2 w-5 h-5 text-gray-400" />
                <Input
                  placeholder="Search for businesses..."
                  value={query}
                  onChange={(e) => setQuery(e.target.value)}
                  className="pl-12 h-14 text-lg border-0 bg-gray-50/50 focus:bg-white shadow-inner"
                />
              </div>
              <Button 
                type="submit" 
                size="lg"
                className="h-14 px-8 bg-gradient-to-r from-blue-600 to-blue-700 hover:from-blue-700 hover:to-blue-800 shadow-lg hover:shadow-xl transition-all"
                disabled={isLoading}
              >
                {isLoading ? (
                  <div className="flex items-center space-x-2">
                    <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" />
                    <span>Searching</span>
                  </div>
                ) : (
                  <div className="flex items-center space-x-2">
                    <Search className="w-5 h-5" />
                    <span>Search</span>
                  </div>
                )}
              </Button>
            </div>

            <div className="flex gap-4">
              <div className="flex-1 relative">
                <MapPin className="absolute left-4 top-1/2 transform -translate-y-1/2 w-4 h-4 text-gray-400" />
                <Input
                  placeholder="City or zip code"
                  value={filters.city}
                  onChange={(e) => setFilters(prev => ({ ...prev, city: e.target.value }))}
                  className="pl-12 bg-gray-50/50 focus:bg-white border-0 shadow-inner"
                />
              </div>
              <div className="flex-1 relative">
                <Building className="absolute left-4 top-1/2 transform -translate-y-1/2 w-4 h-4 text-gray-400" />
                <Input
                  placeholder="Category"
                  value={filters.category}
                  onChange={(e) => setFilters(prev => ({ ...prev, category: e.target.value }))}
                  className="pl-12 bg-gray-50/50 focus:bg-white border-0 shadow-inner"
                />
              </div>
              <Button
                type="button"
                variant="outline"
                size="lg"
                onClick={() => setShowFilters(!showFilters)}
                className="border-gray-300 bg-white hover:bg-gray-50"
              >
                <Filter className="w-4 h-4 mr-2" />
                Filters
              </Button>
            </div>
          </form>
        </CardContent>
      </Card>
    </div>
  )
}
'@

$searchComponent | Out-File -FilePath "components/search/search-component.tsx" -Encoding UTF8
Write-Host "Created components/search/search-component.tsx" -ForegroundColor Green