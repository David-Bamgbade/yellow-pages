Write-Host "Step 7: Updating main page..." -ForegroundColor Yellow
cd C:\Users\dell\OneDrive\Desktop\ad_test\yellowpages-frontend

# Create main page
$mainPage = @'
import { SearchComponent } from '@/components/search/search-component'
import { BusinessCard } from '@/components/business/business-card'
import { Card, CardContent } from '@/components/ui/card'
import { Building2, Users, MapPin, Search, Star, Zap } from 'lucide-react'

const stats = [
  { icon: Building2, label: 'Businesses', value: '2M+', color: 'from-blue-500 to-cyan-500' },
  { icon: MapPin, label: 'Cities', value: '20K+', color: 'from-green-500 to-emerald-500' },
  { icon: Users, label: 'Categories', value: '500+', color: 'from-purple-500 to-pink-500' },
  { icon: Search, label: 'Daily Searches', value: '50K+', color: 'from-orange-500 to-red-500' },
]

const features = [
  {
    icon: Search,
    title: 'Smart Search',
    description: 'AI-powered search that understands natural language and context.',
    gradient: 'from-blue-500 to-cyan-500'
  },
  {
    icon: Star,
    title: 'Verified Reviews',
    description: 'Trusted ratings and reviews from real customers.',
    gradient: 'from-yellow-500 to-orange-500'
  },
  {
    icon: Zap,
    title: 'Instant Results',
    description: 'Lightning-fast search results with our optimized platform.',
    gradient: 'from-purple-500 to-pink-500'
  },
]

export default function Home() {
  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 via-blue-50/30 to-purple-50/30">
      <div className="relative overflow-hidden">
        <div className="absolute inset-0 bg-gradient-to-br from-blue-500/10 via-transparent to-purple-500/10" />
        <div className="relative container mx-auto px-4 py-20">
          <div className="text-center space-y-8 mb-16">
            <div className="inline-flex items-center space-x-2 bg-white/80 backdrop-blur-sm border border-gray-200 rounded-2xl px-4 py-2 shadow-sm mb-4">
              <div className="w-2 h-2 bg-green-500 rounded-full animate-pulse" />
              <span className="text-sm font-medium text-gray-700">Live Business Directory</span>
            </div>
            
            <h1 className="text-6xl md:text-7xl font-bold text-gray-900 leading-tight">
              Find <span className="text-transparent bg-clip-text bg-gradient-to-r from-blue-600 to-purple-600">Any Business</span>
              <br />
              Across America
            </h1>
            
            <p className="text-xl text-gray-600 max-w-2xl mx-auto leading-relaxed">
              Discover millions of local businesses with our comprehensive directory. 
              From restaurants to contractors, find exactly what you need.
            </p>
          </div>

          <SearchComponent />

          <div className="grid grid-cols-2 lg:grid-cols-4 gap-6 mt-20 max-w-6xl mx-auto">
            {stats.map((stat, index) => (
              <Card key={index} className="border-0 bg-white/60 backdrop-blur-sm shadow-lg hover:shadow-xl transition-all duration-300 hover:scale-105">
                <CardContent className="p-6 text-center">
                  <div className={`inline-flex p-3 rounded-2xl bg-gradient-to-r ${stat.color} shadow-lg mb-4`}>
                    <stat.icon className="w-6 h-6 text-white" />
                  </div>
                  <div className="text-3xl font-bold text-gray-900 mb-1">{stat.value}</div>
                  <div className="text-sm text-gray-600 font-medium">{stat.label}</div>
                </CardContent>
              </Card>
            ))}
          </div>
        </div>
      </div>

      <div className="py-20 bg-white/50">
        <div className="container mx-auto px-4">
          <div className="text-center mb-16">
            <h2 className="text-4xl font-bold text-gray-900 mb-4">
              Why Choose YellowPages Pro?
            </h2>
            <p className="text-lg text-gray-600 max-w-2xl mx-auto">
              Experience the future of business discovery with our advanced platform.
            </p>
          </div>

          <div className="grid md:grid-cols-3 gap-8 max-w-6xl mx-auto">
            {features.map((feature, index) => (
              <Card key={index} className="border-0 bg-gradient-to-br from-white to-gray-50/50 shadow-xl hover:shadow-2xl transition-all duration-500 group hover:scale-105">
                <CardContent className="p-8 text-center">
                  <div className={`inline-flex p-4 rounded-3xl bg-gradient-to-r ${feature.gradient} shadow-lg mb-6 group-hover:scale-110 transition-transform duration-300`}>
                    <feature.icon className="w-8 h-8 text-white" />
                  </div>
                  <h3 className="text-2xl font-bold text-gray-900 mb-3">
                    {feature.title}
                  </h3>
                  <p className="text-gray-600 leading-relaxed">
                    {feature.description}
                  </p>
                </CardContent>
              </Card>
            ))}
          </div>
        </div>
      </div>
    </div>
  )
}
'@

$mainPage | Out-File -FilePath "app/page.tsx" -Encoding UTF8 -Force
Write-Host "Updated app/page.tsx" -ForegroundColor Green