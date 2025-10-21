Write-Host "Step 3: Creating utility files..." -ForegroundColor Yellow
cd C:\Users\dell\OneDrive\Desktop\ad_test\yellowpages-frontend

# Create utils
$utilsContent = @'
import { type ClassValue, clsx } from "clsx"
import { twMerge } from "tailwind-merge"

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}

export function formatPhoneNumber(phone: string): string {
  const cleaned = phone.replace(/\D/g, '')
  const match = cleaned.match(/^(\d{3})(\d{3})(\d{4})$/)
  if (match) {
    return `(${match[1]}) ${match[2]}-${match[3]}`
  }
  return phone
}

export function formatAddress(address: string, city: string, state: string): string {
  return `${address}, ${city}, ${state}`
}
'@

$utilsContent | Out-File -FilePath "lib/utils.ts" -Encoding UTF8
Write-Host "Created lib/utils.ts" -ForegroundColor Green

# Create types
$typesContent = @'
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
'@

$typesContent | Out-File -FilePath "types/index.ts" -Encoding UTF8
Write-Host "Created types/index.ts" -ForegroundColor Green