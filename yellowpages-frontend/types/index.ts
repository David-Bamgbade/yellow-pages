export interface Business {
  id: number
  name: string
  phone: string
  address: string
  city: string
  state: string
  zip_code: string
  category: string
  website?: string
  description?: string
  hours?: Record<string, string>
  rating: number
  review_count: number
  latitude?: number
  longitude?: number
}

export interface SearchResponse {
  query: string
  results: number
  businesses: Business[]
}

export interface Category {
  id: number
  name: string
  url: string
}

export interface SearchFilters {
  city: string
  category: string
  radius: number
  minRating: number
}
