import { useState } from 'react';
import { useNavigate } from 'react-router';
import { ArrowLeft, Plus, SlidersHorizontal, Calendar } from 'lucide-react';

const categories = ['All', 'Tops', 'Bottoms', 'Dresses', 'Shoes', 'Accessories'];

const wardrobeItems = [
  { id: 1, name: 'White Shirt', brand: 'Zara', image: 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=400&q=80', worn: 5, category: 'Tops' },
  { id: 2, name: 'Black Dress', brand: 'H&M', image: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=400&q=80', worn: 3, category: 'Dresses' },
  { id: 3, name: 'Blue Jeans', brand: 'Levi\'s', image: 'https://images.unsplash.com/photo-1542272604-787c3835535d?w=400&q=80', worn: 8, category: 'Bottoms' },
  { id: 4, name: 'Sneakers', brand: 'Nike', image: 'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=400&q=80', worn: 12, category: 'Shoes' }
];

export default function VirtualWardrobeScreen() {
  const [selectedCategory, setSelectedCategory] = useState('All');
  const [view, setView] = useState<'grid' | 'planner'>('grid');
  const navigate = useNavigate();

  const filteredItems = selectedCategory === 'All'
    ? wardrobeItems
    : wardrobeItems.filter(item => item.category === selectedCategory);

  return (
    <div className="size-full bg-white overflow-auto">
      <div className="sticky top-0 z-10 bg-white border-b border-gray-200">
        <div className="px-4 py-3 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <button onClick={() => navigate(-1)}>
              <ArrowLeft size={24} />
            </button>
            <h1 className="text-lg">My Wardrobe ({wardrobeItems.length} pieces)</h1>
          </div>
          <div className="flex gap-2">
            <button onClick={() => setView('grid')} className={view === 'grid' ? 'text-black' : 'text-gray-400'}>
              <svg className="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                <path d="M3 4a1 1 0 011-1h4a1 1 0 011 1v4a1 1 0 01-1 1H4a1 1 0 01-1-1V4zM3 12a1 1 0 011-1h4a1 1 0 011 1v4a1 1 0 01-1 1H4a1 1 0 01-1-1v-4zM11 4a1 1 0 011-1h4a1 1 0 011 1v4a1 1 0 01-1 1h-4a1 1 0 01-1-1V4zM11 12a1 1 0 011-1h4a1 1 0 011 1v4a1 1 0 01-1 1h-4a1 1 0 01-1-1v-4z"/>
              </svg>
            </button>
            <button onClick={() => setView('planner')} className={view === 'planner' ? 'text-black' : 'text-gray-400'}>
              <Calendar size={20} />
            </button>
            <button>
              <SlidersHorizontal size={20} />
            </button>
          </div>
        </div>

        <div className="flex gap-2 px-4 py-3 overflow-x-auto scrollbar-hide">
          {categories.map((category) => (
            <button
              key={category}
              onClick={() => setSelectedCategory(category)}
              className={`px-4 py-2 rounded-full text-sm whitespace-nowrap transition-colors ${
                selectedCategory === category
                  ? 'bg-[#1A1A1A] text-white'
                  : 'bg-gray-100 hover:bg-gray-200'
              }`}
            >
              {category}
            </button>
          ))}
        </div>
      </div>

      {view === 'grid' ? (
        <div className="p-4">
          <div className="grid grid-cols-3 gap-3 mb-6">
            {filteredItems.map((item) => (
              <div key={item.id} className="relative bg-white rounded-lg overflow-hidden border border-gray-200">
                <img src={item.image} alt={item.name} className="w-full aspect-square object-cover" />
                <div className="absolute top-2 left-2 bg-white/90 backdrop-blur-sm px-2 py-1 rounded text-xs">
                  Worn {item.worn}x
                </div>
                <div className="p-2">
                  <div className="text-xs text-gray-500">{item.brand}</div>
                  <div className="text-sm truncate">{item.name}</div>
                </div>
              </div>
            ))}

            <button className="aspect-square border-2 border-dashed border-gray-300 rounded-lg flex flex-col items-center justify-center gap-2 text-gray-400 hover:border-gray-400 hover:text-gray-600 transition-colors">
              <Plus size={32} />
              <span className="text-xs">Add Item</span>
            </button>
          </div>

          {/* Stats Section */}
          <div className="bg-gradient-to-br from-purple-50 to-pink-50 rounded-2xl p-6">
            <h3 className="font-medium mb-4">Wardrobe Insights</h3>
            <div className="grid grid-cols-2 gap-4 mb-4">
              <div className="bg-white rounded-xl p-4">
                <div className="text-2xl mb-1">EGP 45</div>
                <div className="text-xs text-gray-600">Avg. Cost Per Wear</div>
              </div>
              <div className="bg-white rounded-xl p-4">
                <div className="text-2xl mb-1">12</div>
                <div className="text-xs text-gray-600">Most Worn Items</div>
              </div>
            </div>
            <div className="bg-amber-50 border border-amber-200 rounded-xl p-4">
              <div className="text-sm font-medium mb-2">💡 Not Worn in 90 Days</div>
              <div className="text-xs text-gray-600 mb-3">3 items haven't been worn recently</div>
              <div className="flex gap-2">
                <button className="text-xs bg-white px-3 py-1 rounded-full border border-amber-200">Sell</button>
                <button className="text-xs bg-white px-3 py-1 rounded-full border border-amber-200">Donate</button>
              </div>
            </div>
          </div>
        </div>
      ) : (
        <div className="p-4">
          {/* Calendar View */}
          <div className="mb-6">
            <div className="flex items-center justify-between mb-4">
              <h3 className="font-medium">This Week's Outfits</h3>
              <button className="text-sm text-purple-600">Plan Week</button>
            </div>

            <div className="space-y-3">
              {['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'].map((day) => (
                <div key={day} className="bg-white border border-gray-200 rounded-xl p-4">
                  <div className="flex items-center justify-between mb-3">
                    <div>
                      <div className="font-medium">{day}</div>
                      <div className="text-xs text-gray-500">☀️ 24°C • Sunny</div>
                    </div>
                    <button className="text-sm text-purple-600">Edit</button>
                  </div>
                  <div className="flex gap-2 overflow-x-auto scrollbar-hide">
                    {wardrobeItems.slice(0, 3).map((item) => (
                      <img
                        key={item.id}
                        src={item.image}
                        alt={item.name}
                        className="w-16 h-16 object-cover rounded-lg flex-shrink-0"
                      />
                    ))}
                    <button className="w-16 h-16 border-2 border-dashed border-gray-300 rounded-lg flex items-center justify-center text-gray-400 flex-shrink-0">
                      <Plus size={20} />
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </div>

          {/* Mix & Match Lab */}
          <div className="bg-gradient-to-br from-purple-50 to-pink-50 rounded-2xl p-6">
            <h3 className="font-medium mb-4">Mix & Match Lab</h3>
            <div className="bg-white rounded-xl p-4 mb-4">
              <div className="aspect-[3/4] bg-gray-100 rounded-lg flex items-center justify-center mb-3">
                <span className="text-gray-400">Drag items here</span>
              </div>
              <div className="flex items-center justify-between">
                <span className="text-sm">Color Harmony:</span>
                <div className="flex items-center gap-1">
                  <div className="w-2 h-2 bg-green-500 rounded-full" />
                  <div className="w-2 h-2 bg-green-500 rounded-full" />
                  <div className="w-2 h-2 bg-green-500 rounded-full" />
                  <div className="w-2 h-2 bg-gray-300 rounded-full" />
                  <div className="w-2 h-2 bg-gray-300 rounded-full" />
                </div>
              </div>
            </div>
            <button className="w-full bg-purple-600 text-white py-3 rounded-xl hover:bg-purple-700 transition-colors">
              Get AI Suggestions
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
