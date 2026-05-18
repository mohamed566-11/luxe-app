import { useState } from 'react';
import { useNavigate } from 'react-router';
import { Search, X, Camera, SlidersHorizontal, TrendingUp, Clock } from 'lucide-react';
import ProductCard from '../components/ProductCard';
import FilterSidebar from '../components/FilterSidebar';

const trendingSearches = [
  'Oversized Blazer', 'White Sneakers', 'Linen Set', 'Summer Dresses', 'Leather Bags', 'Denim Jeans'
];

const recentSearches = ['Black dress', 'Nike shoes', 'H&M jeans'];

const searchResults = [
  { id: '1', name: "Oversized Blazer", price: 159.99, image: "https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=600&q=80", colors: ['#F5F5DC', '#000000'] },
  { id: '2', name: "Classic Blazer", price: 129.99, originalPrice: 189.99, image: "https://images.unsplash.com/photo-1594633313593-bab3825d0caf?w=600&q=80", colors: ['#000000'] },
  { id: '3', name: "Casual Blazer", price: 149.99, image: "https://images.unsplash.com/photo-1507679799987-c73779587ccf?w=600&q=80", colors: ['#808080', '#000080'] },
];

export default function SearchScreen() {
  const [searchQuery, setSearchQuery] = useState('');
  const [showResults, setShowResults] = useState(false);
  const [showMobileFilter, setShowMobileFilter] = useState(false);
  const [suggestions, setSuggestions] = useState<string[]>([]);
  const navigate = useNavigate();

  const handleSearch = (query: string) => {
    setSearchQuery(query);
    setShowResults(query.length > 0);

    if (query.length > 0) {
      const filtered = trendingSearches.filter(item =>
        item.toLowerCase().includes(query.toLowerCase())
      ).slice(0, 5);
      setSuggestions(filtered);
    } else {
      setSuggestions([]);
    }
  };

  return (
    <div className="size-full overflow-auto bg-white">
      {/* Search Header */}
      <div className="sticky top-0 z-20 bg-white border-b border-border">
        <div className="max-w-[1440px] mx-auto px-4 sm:px-8 md:px-16 lg:px-[120px] py-4 sm:py-6">
          <div className="flex items-center gap-3">
            <div className="flex-1 relative">
              <Search className="absolute left-4 top-1/2 -translate-y-1/2 text-muted-foreground w-5 h-5" />
              <input
                type="text"
                placeholder="Search for products, brands, categories..."
                value={searchQuery}
                onChange={(e) => handleSearch(e.target.value)}
                className="w-full pl-12 pr-12 py-3 sm:py-4 bg-muted rounded-lg focus:outline-none focus:ring-2 focus:ring-black transition-all"
                autoFocus
              />
              {searchQuery && (
                <button
                  onClick={() => handleSearch('')}
                  className="absolute right-4 top-1/2 -translate-y-1/2 text-muted-foreground hover:text-foreground"
                >
                  <X className="w-5 h-5" />
                </button>
              )}

              {/* Search Suggestions Dropdown */}
              {searchQuery && suggestions.length > 0 && (
                <div className="absolute top-full left-0 right-0 mt-2 bg-white border border-border rounded-lg shadow-lg overflow-hidden">
                  {suggestions.map((suggestion, index) => (
                    <button
                      key={index}
                      onClick={() => handleSearch(suggestion)}
                      className="w-full px-4 py-3 text-left hover:bg-muted transition-colors flex items-center gap-3"
                    >
                      <Search className="w-4 h-4 text-muted-foreground" />
                      <span>{suggestion}</span>
                    </button>
                  ))}
                </div>
              )}
            </div>

            <button className="hidden sm:flex items-center gap-2 px-4 py-3 border border-border rounded-lg hover:bg-muted transition-colors">
              <Camera className="w-5 h-5" />
              <span className="hidden md:inline">Visual Search</span>
            </button>

            <button
              onClick={() => setShowMobileFilter(true)}
              className="md:hidden p-3 border border-border rounded-lg hover:bg-muted transition-colors"
            >
              <SlidersHorizontal className="w-5 h-5" />
            </button>
          </div>
        </div>
      </div>

      <div className="max-w-[1440px] mx-auto px-4 sm:px-8 md:px-16 lg:px-[120px] py-8">
        {!showResults ? (
          <div className="space-y-8">
            {/* Recent Searches */}
            {recentSearches.length > 0 && (
              <div>
                <h2 className="text-lg sm:text-xl font-medium mb-4 flex items-center gap-2">
                  <Clock className="w-5 h-5" />
                  Recent Searches
                </h2>
                <div className="flex flex-wrap gap-2">
                  {recentSearches.map((search, index) => (
                    <button
                      key={index}
                      onClick={() => handleSearch(search)}
                      className="px-4 py-2 bg-muted rounded-full hover:bg-border transition-colors flex items-center gap-2"
                    >
                      <span>{search}</span>
                      <X className="w-4 h-4" />
                    </button>
                  ))}
                </div>
              </div>
            )}

            {/* Trending Searches */}
            <div>
              <h2 className="text-lg sm:text-xl font-medium mb-4 flex items-center gap-2">
                <TrendingUp className="w-5 h-5" />
                Trending Now
              </h2>
              <div className="flex flex-wrap gap-2">
                {trendingSearches.map((search, index) => (
                  <button
                    key={index}
                    onClick={() => handleSearch(search)}
                    className="px-4 py-2 border border-border rounded-full hover:border-black hover:bg-muted transition-all"
                  >
                    {search}
                  </button>
                ))}
              </div>
            </div>

            {/* Popular Categories */}
            <div>
              <h2 className="text-lg sm:text-xl font-medium mb-4">Popular Categories</h2>
              <div className="grid grid-cols-2 sm:grid-cols-3 gap-4">
                {['New Arrivals', 'Summer Sale', 'Accessories', 'Dresses', 'Shoes', 'Bags'].map((category) => (
                  <button
                    key={category}
                    onClick={() => navigate(`/category/${category.toLowerCase().replace(' ', '-')}`)}
                    className="aspect-square rounded-lg bg-muted hover:bg-border transition-colors flex items-center justify-center text-center p-4"
                  >
                    <span className="font-medium">{category}</span>
                  </button>
                ))}
              </div>
            </div>
          </div>
        ) : (
          <div className="flex gap-8">
            {/* Filters Sidebar - Desktop */}
            <FilterSidebar />

            {/* Search Results */}
            <div className="flex-1">
              <div className="flex items-center justify-between mb-6">
                <h2 className="text-lg sm:text-xl font-medium">
                  {searchResults.length} results for "{searchQuery}"
                </h2>
                <select className="px-4 py-2 border border-border rounded-lg">
                  <option>Recommended</option>
                  <option>Price: Low to High</option>
                  <option>Price: High to Low</option>
                  <option>Newest</option>
                </select>
              </div>

              <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-3 gap-4 sm:gap-6">
                {searchResults.map((product) => (
                  <ProductCard
                    key={product.id}
                    id={product.id}
                    image={product.image}
                    name={product.name}
                    price={product.price}
                    originalPrice={product.originalPrice}
                    colors={product.colors}
                    rating={4.7}
                  />
                ))}
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Mobile Filter Modal */}
      <FilterSidebar isOpen={showMobileFilter} onClose={() => setShowMobileFilter(false)} isMobile />
    </div>
  );
}
