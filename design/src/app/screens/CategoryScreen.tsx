import { useNavigate, useParams } from 'react-router';
import { SlidersHorizontal, Grid3x3, List } from 'lucide-react';
import { useState } from 'react';
import ProductCard from '../components/ProductCard';
import FilterSidebar from '../components/FilterSidebar';

const products = [
  {
    id: '1',
    name: "Elegant Evening Dress",
    brand: "Zara",
    price: 129.99,
    originalPrice: 210,
    rating: 4.8,
    reviews: 124,
    image: "https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=600&q=80",
    badge: "NEW",
    sizes: ['S', 'M', 'L'],
    colors: ['#000000', '#FF0000']
  },
  {
    id: '2',
    name: "Casual Summer Dress",
    brand: "H&M",
    price: 89.99,
    originalPrice: 150,
    rating: 4.6,
    reviews: 89,
    image: "https://images.unsplash.com/photo-1496747611176-843222e1e57c?w=600&q=80",
    badge: "SALE",
    sizes: ['S', 'M'],
    colors: ['#FFB6C1', '#FFFFFF']
  },
  {
    id: '3',
    name: "Floral Maxi Dress",
    brand: "Mango",
    price: 159.99,
    rating: 4.9,
    reviews: 156,
    image: "https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=600&q=80",
    badge: "NEW",
    sizes: ['M', 'L', 'XL'],
    colors: ['#FFD700', '#FF69B4']
  },
  {
    id: '4',
    name: "Black Cocktail Dress",
    brand: "Zara",
    price: 119.99,
    originalPrice: 159.99,
    rating: 4.7,
    reviews: 201,
    image: "https://images.unsplash.com/photo-1566174053879-31528523f8ae?w=600&q=80",
    sizes: ['S', 'M', 'L'],
    colors: ['#000000']
  },
  {
    id: '5',
    name: "Silk Blouse Dress",
    brand: "H&M",
    price: 79.99,
    rating: 4.5,
    image: "https://images.unsplash.com/photo-1485968579580-b6d095142e6e?w=600&q=80",
    colors: ['#FFFFFF', '#FFB6C1']
  },
  {
    id: '6',
    name: "Denim Dress",
    brand: "Levi's",
    price: 99.99,
    rating: 4.6,
    image: "https://images.unsplash.com/photo-1542272604-787c3835535d?w=600&q=80",
    colors: ['#4169E1']
  }
];

export default function CategoryScreen() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [showMobileFilter, setShowMobileFilter] = useState(false);
  const [viewMode, setViewMode] = useState<'grid' | 'list'>('grid');
  const [sortBy, setSortBy] = useState('recommended');

  const activeFilters = [
    { label: 'Size: M', value: 'size_m' },
    { label: 'Color: Black', value: 'color_black' },
    { label: 'Price: $0-$500', value: 'price_range' },
  ];

  return (
    <div className="size-full overflow-auto bg-white">
      <div className="max-w-[1440px] mx-auto">
        {/* Page Header */}
        <div className="px-4 sm:px-8 md:px-16 lg:px-[120px] py-6 md:py-8">
          <div className="flex items-center justify-between mb-4">
            <div>
              <h1 className="text-[22px] sm:text-[28px] md:text-[36px] mb-1">Women's {id}</h1>
              <p className="text-sm sm:text-base text-muted-foreground">245 Products</p>
            </div>
            <button
              onClick={() => setShowMobileFilter(true)}
              className="md:hidden flex items-center gap-2 px-4 py-2 border border-border rounded-lg"
            >
              <SlidersHorizontal className="w-4 h-4" />
              <span className="text-sm">Filter</span>
            </button>
          </div>

          {/* Active Filters */}
          {activeFilters.length > 0 && (
            <div className="flex flex-wrap gap-2 mb-4">
              {activeFilters.map((filter) => (
                <span
                  key={filter.value}
                  className="px-3 py-1.5 bg-black/5 rounded-full text-sm flex items-center gap-2"
                >
                  {filter.label}
                  <button className="hover:text-red-500">×</button>
                </span>
              ))}
              <button className="text-sm text-muted-foreground hover:text-foreground">
                Clear All
              </button>
            </div>
          )}

          {/* Sort & View Toggle */}
          <div className="flex items-center justify-between">
            <div className="hidden md:flex items-center gap-2">
              <span className="text-sm text-muted-foreground">Sort by:</span>
              <select
                value={sortBy}
                onChange={(e) => setSortBy(e.target.value)}
                className="text-sm border border-border rounded-lg px-3 py-2 bg-white"
              >
                <option value="recommended">Recommended</option>
                <option value="price-low">Price: Low to High</option>
                <option value="price-high">Price: High to Low</option>
                <option value="newest">Newest</option>
                <option value="rating">Highest Rated</option>
              </select>
            </div>

            <div className="hidden md:flex items-center gap-2 ml-auto">
              <button
                onClick={() => setViewMode('grid')}
                className={`p-2 rounded-lg transition-colors ${
                  viewMode === 'grid' ? 'bg-black text-white' : 'bg-muted text-foreground'
                }`}
              >
                <Grid3x3 className="w-4 h-4" />
              </button>
              <button
                onClick={() => setViewMode('list')}
                className={`p-2 rounded-lg transition-colors ${
                  viewMode === 'list' ? 'bg-black text-white' : 'bg-muted text-foreground'
                }`}
              >
                <List className="w-4 h-4" />
              </button>
            </div>
          </div>
        </div>

        {/* Main Content: Sidebar + Products */}
        <div className="flex gap-8 px-4 sm:px-8 md:px-16 lg:px-[120px] pb-12">
          {/* Sidebar - Desktop */}
          <FilterSidebar />

          {/* Products Grid */}
          <div className="flex-1">
            <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-3 lg:grid-cols-3 gap-4 sm:gap-6 md:gap-8">
              {products.map((product) => (
                <ProductCard
                  key={product.id}
                  id={product.id}
                  image={product.image}
                  name={product.name}
                  price={product.price}
                  originalPrice={product.originalPrice}
                  colors={product.colors}
                  rating={product.rating}
                />
              ))}
            </div>

            <div className="mt-12 text-center">
              <button className="px-8 py-3 border-2 border-black rounded-lg hover:bg-black hover:text-white transition-all">
                Load More Products
              </button>
            </div>
          </div>
        </div>
      </div>

      {/* Mobile Filter Modal */}
      <FilterSidebar isOpen={showMobileFilter} onClose={() => setShowMobileFilter(false)} isMobile />
    </div>
  );
}
