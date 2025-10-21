Write-Host "Step 5: Creating business components..." -ForegroundColor Yellow
cd C:\Users\dell\OneDrive\Desktop\ad_test\yellowpages-frontend

# Create business card component
$businessCard = @'
import { Card, CardContent } from "@/components/ui/card"
import { Phone, MapPin, Globe, Star, Clock } from "lucide-react"
import { formatPhoneNumber, formatAddress } from "@/lib/utils"
import { Business } from "@/types"

interface BusinessCardProps {
  business: Business
}

export function BusinessCard({ business }: BusinessCardProps) {
  return (
    <Card className="overflow-hidden border-0 bg-gradient-to-br from-white to-gray-50/50 backdrop-blur-sm hover:scale-105 transition-all duration-300 cursor-pointer group">
      <CardContent className="p-6">
        <div className="flex items-start justify-between mb-4">
          <div className="flex-1">
            <h3 className="text-xl font-semibold text-gray-900 group-hover:text-blue-600 transition-colors">
              {business.name}
            </h3>
            <p className="text-sm text-blue-600 font-medium mt-1">
              {business.category}
            </p>
          </div>
          {business.rating > 0 && (
            <div className="flex items-center space-x-1 bg-gradient-to-r from-yellow-400 to-orange-400 px-3 py-1 rounded-full shadow-sm">
              <Star className="w-4 h-4 text-white fill-current" />
              <span className="text-white font-semibold text-sm">
                {business.rating}
              </span>
              <span className="text-white/80 text-xs">
                ({business.review_count})
              </span>
            </div>
          )}
        </div>

        <div className="space-y-3">
          <div className="flex items-center space-x-3 text-gray-700">
            <Phone className="w-4 h-4 text-gray-400 flex-shrink-0" />
            <span className="text-sm font-medium">
              {formatPhoneNumber(business.phone)}
            </span>
          </div>
          
          <div className="flex items-start space-x-3 text-gray-700">
            <MapPin className="w-4 h-4 text-gray-400 flex-shrink-0 mt-0.5" />
            <span className="text-sm">
              {formatAddress(business.address, business.city, business.state)}
            </span>
          </div>

          {business.website && (
            <div className="flex items-center space-x-3 text-blue-600">
              <Globe className="w-4 h-4 flex-shrink-0" />
              <a 
                href={business.website} 
                target="_blank" 
                rel="noopener noreferrer"
                className="text-sm font-medium hover:underline"
              >
                Visit Website
              </a>
            </div>
          )}

          {business.hours && (
            <div className="flex items-center space-x-3 text-gray-700">
              <Clock className="w-4 h-4 text-gray-400 flex-shrink-0" />
              <span className="text-sm">
                {business.hours["Monday"] || "Hours vary"}
              </span>
            </div>
          )}
        </div>

        {business.description && (
          <p className="mt-4 text-sm text-gray-600 line-clamp-2">
            {business.description}
          </p>
        )}
      </CardContent>
    </Card>
  )
}
'@

$businessCard | Out-File -FilePath "components/business/business-card.tsx" -Encoding UTF8
Write-Host "Created components/business/business-card.tsx" -ForegroundColor Green