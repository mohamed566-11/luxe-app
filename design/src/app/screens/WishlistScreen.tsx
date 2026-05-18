import { useState } from 'react';
import { useNavigate } from 'react-router';
import { Share2, Plus, ShoppingCart, Heart, Grid3x3 } from 'lucide-react';
import ProductCard from '../components/ProductCard';

const collections = [
  { id: 'all', name: 'All Items', count: 34 },
  { id: 'sale', name: 'Sale Picks', count: 12 },
  { id: 'wedding', name: 'Wedding', count: 8 },
  { id: 'shoes', name: 'Shoes', count: 14 }
];

const wishlistItems = [
  {
    id: '1',
    name: 'Floral Maxi Dress',
    brand: 'Zara',
    price: 129.99,
    originalPrice: 210,
    image: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=600&q=80',
    priceDropped: true,
    savedDays: 3,
    inStock: true,
    colors: ['#FFB6C1', '#FF69B4']
  },
  {
    id: '2',
    name: 'Leather Ankle Boots',
    brand: 'H&M',
    price: 89.99,
    originalPrice: 150,
    image: 'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=600&q=80',
    priceDropped: true,
    savedDays: 7,
    inStock: true,
    colors: ['#8B4513', '#000000']
  },
  {
    id: '3',
    name: 'White Sneakers',
    brand: 'Nike',
    price: 119.99,
    image: 'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=600&q=80',
    savedDays: 12,
    inStock: false,
    colors: ['#FFFFFF']
  },
  {
    id: '4',
    name: 'Summer Dress',
    brand: 'Mango',
    price: 99.99,
    image: 'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=600&q=80',
    savedDays: 2,
    inStock: true,
    lowStock: true,
    colors: ['#FFD700', '#FFFFFF']
  },
  {
    id: '5',
    name: 'Silk Blouse',
    brand: 'Zara',
    price: 79.99,
    image: 'https://images.unsplash.com/photo-1485968579580-b6d095142e6e?w=600&q=80',
    savedDays: 5,
    inStock: true,
    colors: ['#FFFFFF', '#FFB6C1']
  },
  {
    id: '6',
    name: 'Denim Jeans',
    brand: 'Levi\'s',
    price: 99.99,
    image: 'https://images.unsplash.com/photo-1542272604-787c3835535d?w=600&q=80',
    savedDays: 10,
    inStock: true,
    colors: ['#4169E1']
  }
];

export default function WishlistScreen() {
  const [selectedCollection, setSelectedCollection] = useState('all');
  const [showCreateList, setShowCreateList] = useState(false);
  const navigate = useNavigate();

  return (
    <div className="size-full bg-white overflow-auto">
      {/* Page Header */}
      <div className="border-b border-border px-4 sm:px-8 md:px-16 lg:px-[120px] py-6 md:py-8">
        <div className="max-w-[1440px] mx-auto">
          <div className="flex items-center justify-between mb-6">
            <div>
              <h1 className="text-[22px] sm:text-[28px] md:text-[36px] mb-1 flex items-center gap-3">
                <Heart className="w-6 h-6 sm:w-8 sm:h-8 fill-red-500 stroke-red-500" />
                My Wishlist
              </h1>
              <p className="text-sm sm:text-base text-muted-foreground">{wishlistItems.length} items saved</p>
            </div>
            <div className="flex gap-2">
              <button className="hidden sm:flex items-center gap-2 px-4 py-2 border border-border rounded-lg hover:bg-muted transition-colors">
                <Share2 className="w-4 h-4" />
                <span className="text-sm">Share</span>
              </button>
              <button className="sm:hidden p-2 border border-border rounded-lg hover:bg-muted transition-colors">
                <Share2 className="w-5 h-5" />
              </button>
            </div>
          </div>

          {/* Collections Tabs */}
          <div className="flex gap-2 overflow-x-auto pb-2 scrollbar-hide">
            {collections.map((collection) => (
              <button
                key={collection.id}
                onClick={() => setSelectedCollection(collection.id)}
                className={`flex items-center gap-2 px-4 py-2 rounded-full text-sm whitespace-nowrap transition-colors ${
                  selectedCollection === collection.id
                    ? 'bg-black text-white'
                    : 'bg-muted hover:bg-muted/70'
                }`}
              >
                <span>{collection.name}</span>
                <span className={`text-xs ${selectedCollection === collection.id ? 'text-white/70' : 'text-muted-foreground'}`}>
                  {collection.count}
                </span>
              </button>
            ))}
            <button
              onClick={() => setShowCreateList(true)}
              className="flex items-center gap-1 px-4 py-2 border-2 border-dashed border-border rounded-full text-sm whitespace-nowrap hover:border-black transition-colors"
            >
              <Plus className="w-4 h-4" />
              <span>New List</span>
            </button>
          </div>
        </div>
      </div>

      <div className="max-w-[1440px] mx-auto px-4 sm:px-8 md:px-16 lg:px-[120px] py-8 md:py-12">
        {/* Action Bar */}
        <div className="flex items-center justify-between mb-6 sm:mb-8">
          <p className="text-sm text-muted-foreground">
            {wishlistItems.filter(item => item.inStock).length} items available
          </p>
          <button
            onClick={() => navigate('/cart')}
            className="hidden md:flex items-center gap-2 px-6 py-3 bg-black text-white rounded-lg hover:bg-opacity-90 transition-all"
          >
            <ShoppingCart className="w-4 h-4" />
            <span>Add All to Cart</span>
          </button>
        </div>

        {/* Wishlist Grid - Responsive */}
        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-4 sm:gap-6 md:gap-8">
          {wishlistItems.map((item) => (
            <div key={item.id} className="relative group">
              <ProductCard
                id={item.id}
                image={item.image}
                name={item.name}
                price={item.price}
                originalPrice={item.originalPrice}
                colors={item.colors}
                rating={4.5}
              />

              {/* Additional Wishlist Info */}
              <div className="mt-2 space-y-1">
                {item.priceDropped && (
                  <div className="flex items-center gap-1 text-xs text-green-600">
                    <svg className="w-3 h-3" fill="currentColor" viewBox="0 0 20 20">
                      <path fillRule="evenodd" d="M5.293 7.293a1 1 0 011.414 0L10 10.586l3.293-3.293a1 1 0 111.414 1.414l-4 4a1 1 0 01-1.414 0l-4-4a1 1 0 010-1.414z" clipRule="evenodd" />
                    </svg>
                    <span>Price dropped!</span>
                  </div>
                )}
                {!item.inStock && (
                  <div className="text-xs text-red-500">Out of Stock</div>
                )}
                {item.lowStock && item.inStock && (
                  <div className="text-xs text-orange-500">Only few left!</div>
                )}
                <div className="text-xs text-muted-foreground">
                  Added {item.savedDays} days ago
                </div>
              </div>

              {/* Add to Cart Button - Desktop Hover */}
              <button
                onClick={() => navigate('/cart')}
                disabled={!item.inStock}
                className={`hidden md:block md:opacity-0 md:group-hover:opacity-100 absolute bottom-24 left-0 right-0 mx-3 py-3 rounded-lg text-sm font-medium transition-all ${
                  item.inStock
                    ? 'bg-black text-white hover:bg-opacity-90'
                    : 'bg-muted text-muted-foreground cursor-not-allowed'
                }`}
              >
                {item.inStock ? 'Add to Cart' : 'Notify Me'}
              </button>
            </div>
          ))}
        </div>

        {/* Empty State */}
        {wishlistItems.length === 0 && (
          <div className="text-center py-16 sm:py-24">
            <Heart className="w-16 h-16 sm:w-20 sm:h-20 mx-auto mb-6 text-muted-foreground" />
            <h3 className="text-xl sm:text-2xl font-medium mb-3">Your wishlist is empty</h3>
            <p className="text-muted-foreground mb-8 max-w-md mx-auto">
              Start saving items you love and we'll notify you when they go on sale
            </p>
            <button
              onClick={() => navigate('/home')}
              className="px-8 py-3 bg-black text-white rounded-lg hover:bg-opacity-90 transition-all"
            >
              Start Shopping
            </button>
          </div>
        )}

        {/* Share Wishlist CTA */}
        {wishlistItems.length > 0 && (
          <div className="mt-12 bg-gradient-to-br from-purple-50 to-pink-50 rounded-lg p-6 sm:p-8 text-center">
            <h3 className="text-lg sm:text-xl font-medium mb-2">Share Your Style</h3>
            <p className="text-sm sm:text-base text-muted-foreground mb-6 max-w-md mx-auto">
              Create a shareable wishlist and get feedback from friends
            </p>
            <button className="px-6 py-3 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-all">
              Generate Share Link
            </button>
          </div>
        )}
      </div>

      {/* Mobile Add All to Cart */}
      <div className="md:hidden fixed bottom-0 left-0 right-0 bg-white border-t border-border p-4">
        <button
          onClick={() => navigate('/cart')}
          className="w-full py-4 bg-black text-white rounded-lg text-base font-medium flex items-center justify-center gap-2"
        >
          <ShoppingCart className="w-5 h-5" />
          <span>Add All to Cart ({wishlistItems.filter(item => item.inStock).length})</span>
        </button>
      </div>

      {/* Create List Modal */}
      {showCreateList && (
        <div className="fixed inset-0 bg-black/50 z-50 flex items-end" onClick={() => setShowCreateList(false)}>
          <div
            className="bg-white rounded-t-3xl w-full p-6 pb-8"
            onClick={(e) => e.stopPropagation()}
          >
            <h3 className="text-xl mb-4">Create New List</h3>
            <input
              type="text"
              placeholder="List name (e.g., Summer Essentials)"
              className="w-full px-4 py-3 border border-gray-300 rounded-xl mb-4 focus:outline-none focus:border-gray-900"
            />
            <div className="mb-4">
              <label className="block text-sm text-gray-600 mb-2">Icon (optional)</label>
              <div className="flex gap-2 overflow-x-auto">
                {['❤️', '⭐', '🎉', '👗', '👠', '💼', '🎒'].map((emoji) => (
                  <button
                    key={emoji}
                    className="w-12 h-12 border-2 border-gray-200 rounded-lg flex items-center justify-center hover:border-gray-900 transition-colors"
                  >
                    <span className="text-2xl">{emoji}</span>
                  </button>
                ))}
              </div>
            </div>
            <label className="flex items-center gap-2 mb-6">
              <input type="checkbox" className="rounded" />
              <span className="text-sm">Make this list private</span>
            </label>
            <div className="flex gap-3">
              <button
                onClick={() => setShowCreateList(false)}
                className="flex-1 py-3 border border-gray-300 rounded-xl"
              >
                Cancel
              </button>
              <button
                onClick={() => setShowCreateList(false)}
                className="flex-1 py-3 bg-[#1A1A1A] text-white rounded-xl"
              >
                Create
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
