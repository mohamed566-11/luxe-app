import { useState } from 'react';
import { useNavigate } from 'react-router';
import { Minus, Plus, Trash2, Heart, Tag } from 'lucide-react';

const cartItems = [
  {
    id: 1,
    name: 'Floral Maxi Dress',
    brand: 'Zara',
    size: 'M',
    color: 'Floral Ivory',
    price: 129.99,
    originalPrice: 210,
    quantity: 1,
    image: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=400&q=80',
    stock: 'Only 1 left!'
  },
  {
    id: 2,
    name: 'Leather Boots',
    brand: 'H&M',
    size: '39',
    color: 'Black',
    price: 89.99,
    originalPrice: 150,
    quantity: 1,
    image: 'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=400&q=80'
  },
  {
    id: 3,
    name: 'White Sneakers',
    brand: 'Nike',
    size: '40',
    color: 'White',
    price: 119.99,
    quantity: 1,
    image: 'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=400&q=80'
  }
];

const suggestedItems = [
  {
    id: 4,
    name: 'Summer Hat',
    price: 299,
    image: 'https://images.unsplash.com/photo-1521369909029-2afed882baee?w=300&q=80'
  },
  {
    id: 5,
    name: 'Sunglasses',
    price: 599,
    image: 'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=300&q=80'
  }
];

export default function CartScreen() {
  const [items, setItems] = useState(cartItems);
  const [promoCode, setPromoCode] = useState('');
  const [appliedPromo, setAppliedPromo] = useState(false);
  const navigate = useNavigate();

  const subtotal = items.reduce((sum, item) => sum + item.price * item.quantity, 0);
  const discount = appliedPromo ? 30 : 0;
  const delivery = subtotal > 200 ? 0 : 10;
  const total = subtotal - discount + delivery;

  const updateQuantity = (id: number, delta: number) => {
    setItems(items.map(item =>
      item.id === id
        ? { ...item, quantity: Math.max(1, item.quantity + delta) }
        : item
    ));
  };

  const removeItem = (id: number) => {
    setItems(items.filter(item => item.id !== id));
  };

  const applyPromo = () => {
    if (promoCode.toUpperCase() === 'SAVE10') {
      setAppliedPromo(true);
    }
  };

  return (
    <div className="size-full bg-white overflow-auto">
      {/* Page Header */}
      <div className="border-b border-border px-4 sm:px-8 md:px-16 lg:px-[120px] py-6 md:py-8">
        <div className="max-w-[1440px] mx-auto">
          <div className="flex items-center justify-between">
            <h1 className="text-[22px] sm:text-[28px] md:text-[36px]">Shopping Cart ({items.length})</h1>
            <button className="text-sm text-red-500 hover:text-red-700 transition-colors">Clear all</button>
          </div>
        </div>
      </div>

      <div className="max-w-[1440px] mx-auto px-4 sm:px-8 md:px-16 lg:px-[120px] py-8 md:py-12">
        <div className="flex flex-col md:flex-row gap-8 md:gap-12">{/* Left: Cart Items (65%) */}
          <div className="flex-1 md:max-w-[65%]">
            <div className="space-y-6">
              {items.map((item) => (
                <div key={item.id} className="flex gap-4 sm:gap-6 border border-border rounded-lg p-4 sm:p-6">
                  <img
                    src={item.image}
                    alt={item.name}
                    className="w-20 h-20 sm:w-32 sm:h-32 md:w-[120px] md:h-[120px] object-cover rounded-lg flex-shrink-0"
                  />
                  <div className="flex-1 min-w-0">
                    <div className="flex items-start justify-between mb-3">
                      <div className="flex-1">
                        <div className="text-xs text-muted-foreground mb-1">{item.brand}</div>
                        <h3 className="text-sm sm:text-base font-medium mb-2">{item.name}</h3>
                        <div className="text-xs sm:text-sm text-muted-foreground">
                          Size: {item.size} • {item.color}
                        </div>
                      </div>
                      <button
                        onClick={() => removeItem(item.id)}
                        className="text-muted-foreground hover:text-red-500 transition-colors"
                      >
                        <Trash2 className="w-4 h-4 sm:w-5 sm:h-5" />
                      </button>
                    </div>

                    {item.stock && (
                      <div className="text-xs text-red-500 mb-3">{item.stock}</div>
                    )}

                    <div className="flex items-center justify-between">
                      <div className="flex items-center gap-2">
                        <span className="font-medium text-sm sm:text-base">${item.price.toFixed(2)}</span>
                        {item.originalPrice && (
                          <span className="text-xs sm:text-sm text-muted-foreground line-through">
                            ${item.originalPrice.toFixed(2)}
                          </span>
                        )}
                      </div>

                      <div className="flex items-center gap-3 border border-border rounded-lg">
                        <button
                          onClick={() => updateQuantity(item.id, -1)}
                          className="p-2 hover:bg-muted transition-colors"
                        >
                          <Minus className="w-3 h-3 sm:w-4 sm:h-4" />
                        </button>
                        <span className="text-sm sm:text-base">{item.quantity}</span>
                        <button
                          onClick={() => updateQuantity(item.id, 1)}
                          className="p-2 hover:bg-muted transition-colors"
                        >
                          <Plus className="w-3 h-3 sm:w-4 sm:h-4" />
                        </button>
                      </div>
                    </div>

                    <button className="text-xs sm:text-sm text-muted-foreground mt-3 flex items-center gap-1.5 hover:text-foreground transition-colors">
                      <Heart className="w-3 h-3 sm:w-4 sm:h-4" />
                      Save for Later
                    </button>
                  </div>
                </div>
              ))}
            </div>

            {/* Promo Code */}
            <div className="mt-8">
              <div className="flex gap-2">
                <div className="flex-1 relative">
                  <Tag className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
                  <input
                    type="text"
                    placeholder="Enter promo code"
                    value={promoCode}
                    onChange={(e) => setPromoCode(e.target.value)}
                    className="w-full pl-10 pr-4 py-3 border border-border rounded-lg focus:outline-none focus:border-black transition-colors"
                  />
                </div>
                <button
                  onClick={applyPromo}
                  className="px-6 py-3 bg-black text-white rounded-lg hover:bg-opacity-90 transition-all"
                >
                  Apply
                </button>
              </div>
              {appliedPromo && (
                <div className="mt-3 flex items-center gap-2 text-sm text-green-600">
                  <svg className="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                    <path fillRule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clipRule="evenodd" />
                  </svg>
                  SAVE10 applied — ${discount.toFixed(2)} saved
                </div>
              )}
            </div>
          </div>

          {/* Right: Order Summary (35%) - Sticky on Desktop */}
          <div className="flex-1 md:max-w-[35%]">
            <div className="md:sticky md:top-24">
              <div className="bg-muted/30 rounded-lg p-6 space-y-6">
                <h2 className="text-lg sm:text-xl font-medium">Order Summary</h2>

                <div className="space-y-3 text-sm sm:text-base">
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Subtotal</span>
                    <span>${subtotal.toFixed(2)}</span>
                  </div>
                  {discount > 0 && (
                    <div className="flex justify-between text-red-500">
                      <span>Discount</span>
                      <span>-${discount.toFixed(2)}</span>
                    </div>
                  )}
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">
                      Shipping
                      {delivery === 0 && <span className="ml-1 text-green-600">(Free)</span>}
                    </span>
                    <span>{delivery > 0 ? `$${delivery.toFixed(2)}` : 'Free'}</span>
                  </div>
                  {subtotal < 200 && (
                    <div className="text-xs text-muted-foreground bg-white rounded-lg p-3">
                      Add ${(200 - subtotal).toFixed(2)} more for free shipping
                    </div>
                  )}
                  <div className="pt-4 border-t border-border flex justify-between text-lg sm:text-xl font-medium">
                    <span>Total</span>
                    <span>${total.toFixed(2)}</span>
                  </div>
                </div>

                <button
                  onClick={() => navigate('/checkout')}
                  className="w-full py-4 bg-black text-white rounded-lg hover:bg-opacity-90 transition-all text-base"
                >
                  Proceed to Checkout
                </button>

                <div className="text-xs sm:text-sm text-muted-foreground bg-white rounded-lg p-4">
                  <p className="flex items-center gap-2">
                    <span>📦</span>
                    <span>Estimated delivery: 2-3 business days</span>
                  </p>
                </div>

                <div className="border-t border-border pt-6 space-y-2 text-sm">
                  <div className="flex items-center gap-2">
                    <span>✓</span>
                    <span>Free returns within 30 days</span>
                  </div>
                  <div className="flex items-center gap-2">
                    <span>✓</span>
                    <span>Secure checkout</span>
                  </div>
                  <div className="flex items-center gap-2">
                    <span>✓</span>
                    <span>Customer support 24/7</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Mobile Bottom Bar */}
      <div className="md:hidden fixed bottom-0 left-0 right-0 bg-white border-t border-border p-4">
        <button
          onClick={() => navigate('/checkout')}
          className="w-full py-4 bg-black text-white rounded-lg text-base font-medium"
        >
          Checkout • ${total.toFixed(2)}
        </button>
      </div>
    </div>
  );
}
