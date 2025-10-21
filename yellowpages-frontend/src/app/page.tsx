"use client";

import { useState, FormEvent, ChangeEvent } from 'react';

// Type definitions
interface Business {
  id: number;
  name: string;
  category: string;
  address: string;
  phone: string;
  rating: number;
  description: string;
}

interface SearchBarProps {
  onSearch: (searchTerm: string, category: string) => void;
  onCategoryChange: (category: string) => void;
  categories: string[];
}

interface BusinessCardProps {
  business: Business;
}

interface BusinessGridProps {
  businesses: Business[];
}

// Mock data for businesses
const mockBusinesses: Business[] = [
  {
    id: 1,
    name: "Joe's Diner",
    category: "Restaurant",
    address: "123 Main St, Cityville",
    phone: "(555) 123-4567",
    rating: 4.5,
    description: "Classic American comfort food with a modern twist."
  },
  {
    id: 2,
    name: "Tech Solutions Inc.",
    category: "Technology",
    address: "456 Tech Ave, Tech City",
    phone: "(555) 987-6543",
    rating: 4.8,
    description: "Your one-stop IT support and software development."
  },
  {
    id: 3,
    name: "Green Thumb Landscaping",
    category: "Home Services",
    address: "789 Garden Rd, Greenville",
    phone: "(555) 456-7890",
    rating: 4.3,
    description: "Professional landscaping and garden maintenance."
  },
  {
    id: 4,
    name: "City Medical Center",
    category: "Healthcare",
    address: "321 Health Blvd, Medtown",
    phone: "(555) 234-5678",
    rating: 4.7,
    description: "Comprehensive healthcare services for the whole family."
  }
];

// Search Component
function SearchBar({ onSearch, onCategoryChange, categories }: SearchBarProps) {
  const [searchTerm, setSearchTerm] = useState<string>('');
  const [selectedCategory, setSelectedCategory] = useState<string>('');

  const handleSearch = (e: FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    onSearch(searchTerm, selectedCategory);
  };

  const handleCategoryChange = (e: ChangeEvent<HTMLSelectElement>) => {
    const category = e.target.value;
    setSelectedCategory(category);
    onCategoryChange(category);
  };

  return (
    <div className="w-full max-w-4xl mx-auto mb-12">
      <form onSubmit={handleSearch} className="flex flex-col md:flex-row gap-4">
        <div className="flex-1">
          <input
            type="text"
            placeholder="Search for businesses..."
            value={searchTerm}
            onChange={(e: ChangeEvent<HTMLInputElement>) => setSearchTerm(e.target.value)}
            className="w-full px-4 py-3 rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-blue-500 text-gray-800"
          />
        </div>
        <select
          value={selectedCategory}
          onChange={handleCategoryChange}
          className="px-4 py-3 rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-blue-500 text-gray-800"
        >
          <option value="">All Categories</option>
          {categories.map((category: string) => (
            <option key={category} value={category}>{category}</option>
          ))}
        </select>
        <button
          type="submit"
          className="px-8 py-3 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition duration-200 font-semibold"
        >
          Search
        </button>
      </form>
    </div>
  );
}

// Business Card Component
function BusinessCard({ business }: BusinessCardProps) {
  return (
    <div className="bg-white rounded-lg shadow-md p-6 hover:shadow-lg transition duration-200">
      <div className="flex justify-between items-start mb-3">
        <h3 className="text-xl font-bold text-gray-800">{business.name}</h3>
        <span className="bg-blue-100 text-blue-800 px-2 py-1 rounded text-sm font-semibold">
          {business.rating} ⭐
        </span>
      </div>
      <span className="inline-block bg-gray-100 text-gray-600 px-2 py-1 rounded text-sm mb-3">
        {business.category}
      </span>
      <p className="text-gray-600 mb-4">{business.description}</p>
      <div className="space-y-2">
        <p className="text-gray-700 flex items-center gap-2">
          📍 {business.address}
        </p>
        <p className="text-gray-700 flex items-center gap-2">
          📞 {business.phone}
        </p>
      </div>
      <button className="mt-4 w-full bg-blue-500 text-white py-2 rounded hover:bg-blue-600 transition duration-200">
        View Details
      </button>
    </div>
  );
}

// Business Grid Component
function BusinessGrid({ businesses }: BusinessGridProps) {
  return (
    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 w-full max-w-6xl mx-auto">
      {businesses.map((business: Business) => (
        <BusinessCard key={business.id} business={business} />
      ))}
    </div>
  );
}

export default function Home() {
  const [businesses] = useState<Business[]>(mockBusinesses);
  const [filteredBusinesses, setFilteredBusinesses] = useState<Business[]>(mockBusinesses);
  
  const categories = Array.from(new Set(mockBusinesses.map(business => business.category)));

  const handleSearch = (searchTerm: string, category: string) => {
    let filtered = mockBusinesses;
    
    if (searchTerm) {
      filtered = filtered.filter(business =>
        business.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
        business.description.toLowerCase().includes(searchTerm.toLowerCase())
      );
    }
    
    if (category) {
      filtered = filtered.filter(business => business.category === category);
    }
    
    setFilteredBusinesses(filtered);
  };

  const handleCategoryChange = (category: string) => {
    if (!category) {
      setFilteredBusinesses(mockBusinesses);
    } else {
      const filtered = mockBusinesses.filter(business => business.category === category);
      setFilteredBusinesses(filtered);
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-500 to-purple-600">
      {/* Hero Section */}
      <div className="text-center text-white py-16 px-4">
        <h1 className="text-5xl md:text-6xl font-bold mb-4">YellowPages Pro</h1>
        <p className="text-xl md:text-2xl mb-8">Find the Best Local Businesses</p>
        
        {/* Status Banner */}
       

        {/* Search Component */}
        <SearchBar 
          onSearch={handleSearch}
          onCategoryChange={handleCategoryChange}
          categories={categories}
        />
      </div>

      {/* Business Listings Section */}
      <div className="bg-white py-12 px-4">
        <div className="max-w-7xl mx-auto">
          <h2 className="text-3xl font-bold text-center text-gray-800 mb-8">
            Featured Businesses
          </h2>
          <p className="text-center text-gray-600 mb-12">
            Discover top-rated local businesses in your area
          </p>
          
          <BusinessGrid businesses={filteredBusinesses} />
          
          {filteredBusinesses.length === 0 && (
            <div className="text-center py-12">
              <p className="text-xl text-gray-500">No businesses found matching your criteria.</p>
            </div>
          )}
        </div>
      </div>

      {/* Stats Section */}
      <div className="bg-gray-100 py-12 px-4">
        <div className="max-w-7xl mx-auto text-center">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
            <div>
              <div className="text-3xl font-bold text-blue-600 mb-2">{mockBusinesses.length}+</div>
              <div className="text-gray-600">Local Businesses</div>
            </div>
            <div>
              <div className="text-3xl font-bold text-blue-600 mb-2">{categories.length}</div>
              <div className="text-gray-600">Categories</div>
            </div>
            <div>
              <div className="text-3xl font-bold text-blue-600 mb-2">100%</div>
              <div className="text-gray-600">Verified Listings</div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}