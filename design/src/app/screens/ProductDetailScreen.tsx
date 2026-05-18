import { useState } from 'react';
import { useNavigate, useParams } from 'react-router';
import { Share2, Heart, Star, ChevronRight, Minus, Plus } from 'lucide-react';

const productImages = [
  "https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=800&q=80",
  "https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=800&q=80",
  "https://images.unsplash.com/photo-1496747611176-843222e1e57c?w=800&q=80"
];

const colors = [
  { name: 'Floral Ivory', color: '#F5F5DC', selected: true },
  { name: 'Navy Blue', color: '#000080' },
  { name: 'Black', color: '#000000' },
  { name: 'Rose Pink', color: '#FFB6C1' }
];

const sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

const reviews = [
  {
    id: 1,
    user: "Sarah M.",
    rating: 5,
    date: "2 days ago",
    text: "Beautiful dress! The fabric is high quality and the fit is perfect.",
    verified: true,
    image: "https://i.pravatar.cc/150?img=1"
  },
  {
    id: 2,
    user: "Layla K.",
    rating: 4,
    date: "1 week ago",
    text: "Love the design but runs a bit large. Size down!",
    verified: true,
    image: "https://i.pravatar.cc/150?img=5"
  }
];

export default function ProductDetailScreen() {
  const [currentImage, setCurrentImage] = useState(0);
  const [selectedColor, setSelectedColor] = useState(0);
  const [selectedSize, setSelectedSize] = useState(2); // M
  const [quantity, setQuantity] = useState(1);
  const [isFavorite, setIsFavorite] = useState(false);
  const navigate = useNavigate();
  const { id } = useParams();

  return (
    <div className="size-full overflow-auto bg-white">
      {/* Mobile: Vertical Layout */}
      <div className="md:hidden">
        {/* Image Gallery */}
        <div className="relative h-[65vh]">
          <div
            className="flex h-full transition-transform duration-300"
            style={{ transform: `translateX(-${currentImage * 100}%)` }}
          >
            {productImages.map((image, index) => (
              <img
                key={index}
                src={image}
                alt={`Product ${index + 1}`}
                className="min-w-full h-full object-cover"
              />
            ))}
          </div>

          {/* Thumbnail Indicators */}
          <div className="absolute bottom-4 left-1/2 -translate-x-1/2 flex gap-2">
            {productImages.map((_, index) => (
              <button
                key={index}
                onClick={() => setCurrentImage(index)}
                className={`h-2 rounded-full transition-all ${
                  index === currentImage ? 'w-6 bg-white' : 'w-2 bg-white/50'
                }`}
              />
            ))}
          </div>
        </div>

        {/* Product Info */}
        <div className="px-4 py-4 pb-24">
        <div className="mb-2">
          <span className="inline-block bg-[#E8593C]/10 text-[#E8593C] text-xs px-2 py-1 rounded">Zara</span>
        </div>

        <h1 className="text-2xl mb-2">Floral Maxi Dress</h1>

        {/* Rating */}
        <div className="flex items-center gap-2 mb-3">
          <div className="flex">
            {[1, 2, 3, 4, 5].map((star) => (
              <Star key={star} size={16} fill="#FFC107" stroke="#FFC107" />
            ))}
          </div>
          <span className="text-sm">4.8</span>
          <button className="text-sm text-gray-600 underline">(342 reviews)</button>
          <span className="ml-auto bg-green-100 text-green-700 text-xs px-2 py-1 rounded">Verified Purchase</span>
        </div>

        {/* Price */}
        <div className="flex items-center gap-3 mb-4">
          <span className="text-3xl">EGP 1,299</span>
          <span className="text-xl text-gray-400 line-through">EGP 2,100</span>
          <span className="bg-[#E8593C] text-white px-3 py-1 rounded-full text-sm">38% OFF</span>
        </div>

        <p className="text-sm text-gray-600 mb-4">
          Or 4 payments of EGP 325 with <span className="font-medium">Tabby</span>
        </p>

        {/* Color Selector */}
        <div className="mb-6">
          <div className="flex items-center justify-between mb-3">
            <span className="text-sm">Color: {colors[selectedColor].name}</span>
          </div>
          <div className="flex gap-3">
            {colors.map((color, index) => (
              <button
                key={index}
                onClick={() => setSelectedColor(index)}
                className={`w-12 h-12 rounded-full border-2 ${
                  index === selectedColor ? 'border-gray-900' : 'border-gray-300'
                } flex items-center justify-center`}
              >
                <div
                  className="w-10 h-10 rounded-full"
                  style={{ backgroundColor: color.color }}
                />
                {index === selectedColor && (
                  <div className="absolute">
                    <svg className="w-5 h-5 text-white drop-shadow-lg" fill="currentColor" viewBox="0 0 20 20">
                      <path fillRule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clipRule="evenodd" />
                    </svg>
                  </div>
                )}
              </button>
            ))}
          </div>
        </div>

        {/* Size Selector */}
        <div className="mb-6">
          <div className="flex items-center justify-between mb-3">
            <span className="text-sm">Size: {sizes[selectedSize]}</span>
            <button
              onClick={() => navigate('/ai-size-finder')}
              className="text-sm text-[#E8593C] flex items-center gap-1"
            >
              Find My Size
              <ChevronRight size={16} />
            </button>
          </div>
          <div className="flex gap-2 flex-wrap">
            {sizes.map((size, index) => (
              <button
                key={size}
                onClick={() => setSelectedSize(index)}
                disabled={index === 0 || index === 5}
                className={`px-5 py-3 rounded-xl text-sm ${
                  index === selectedSize
                    ? 'bg-[#1A1A1A] text-white'
                    : index === 0 || index === 5
                    ? 'bg-gray-100 text-gray-400 line-through'
                    : 'border border-gray-300 hover:border-gray-900'
                }`}
              >
                {size}
              </button>
            ))}
          </div>
        </div>

        {/* Quantity */}
        <div className="mb-6">
          <span className="text-sm block mb-3">Quantity</span>
          <div className="flex items-center gap-3">
            <button
              onClick={() => setQuantity(Math.max(1, quantity - 1))}
              className="w-10 h-10 rounded-full border border-gray-300 flex items-center justify-center hover:border-gray-900"
            >
              −
            </button>
            <span className="w-12 text-center">{quantity}</span>
            <button
              onClick={() => setQuantity(quantity + 1)}
              className="w-10 h-10 rounded-full border border-gray-300 flex items-center justify-center hover:border-gray-900"
            >
              +
            </button>
          </div>
        </div>

        {/* Description */}
        <details className="mb-4">
          <summary className="cursor-pointer py-3 border-t border-b border-gray-200 flex items-center justify-between">
            <span>Description</span>
            <ChevronRight size={20} className="transform transition-transform" />
          </summary>
          <div className="py-4 text-sm text-gray-600">
            <p>Beautiful floral maxi dress perfect for summer occasions. Made from lightweight, breathable fabric with a flattering fit.</p>
            <ul className="mt-3 space-y-1">
              <li>• Material: 100% Cotton</li>
              <li>• Care: Machine wash cold</li>
              <li>• Fit: True to size</li>
            </ul>
          </div>
        </details>

        {/* Reviews */}
        <div className="py-4 border-t border-gray-200">
          <div className="flex items-center justify-between mb-4">
            <h3 className="text-lg">Reviews (342)</h3>
            <button className="text-sm text-[#E8593C]">See All</button>
          </div>

          <div className="space-y-4">
            {reviews.map((review) => (
              <div key={review.id} className="border-b border-gray-200 pb-4">
                <div className="flex items-start gap-3">
                  <img src={review.image} alt={review.user} className="w-10 h-10 rounded-full" />
                  <div className="flex-1">
                    <div className="flex items-center gap-2 mb-1">
                      <span className="font-medium">{review.user}</span>
                      {review.verified && (
                        <span className="text-xs bg-green-100 text-green-700 px-2 py-0.5 rounded">Verified</span>
                      )}
                    </div>
                    <div className="flex items-center gap-2 mb-2">
                      <div className="flex">
                        {[1, 2, 3, 4, 5].map((star) => (
                          <Star
                            key={star}
                            size={12}
                            fill={star <= review.rating ? "#FFC107" : "none"}
                            stroke={star <= review.rating ? "#FFC107" : "#D1D5DB"}
                          />
                        ))}
                      </div>
                      <span className="text-xs text-gray-500">{review.date}</span>
                    </div>
                    <p className="text-sm text-gray-600">{review.text}</p>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Similar Products */}
        <div className="py-6">
          <h3 className="text-lg mb-4">Similar Products</h3>
          <div className="flex gap-4 overflow-x-auto scrollbar-hide">
            {[1, 2, 3].map((item) => (
              <div key={item} className="min-w-[140px]">
                <img
                  src={`https://images.unsplash.com/photo-${1560243842 + item}-00000000000?w=400&q=80`}
                  alt=""
                  className="w-full h-40 object-cover rounded-lg mb-2"
                />
                <p className="text-sm truncate">Summer Dress</p>
                <p className="text-sm">EGP 999</p>
              </div>
            ))}
          </div>
        </div>
      </div>

        </div>

        {/* Bottom Action Bar - Mobile */}
        <div className="fixed bottom-0 left-0 right-0 bg-white border-t border-border p-4 flex gap-3">
          <button className="flex-1 py-3 border-2 border-black rounded-lg hover:bg-muted transition-colors">
            Add to Wishlist
          </button>
          <button
            onClick={() => navigate('/cart')}
            className="flex-1 py-3 bg-black text-white rounded-lg hover:bg-opacity-90 transition-colors"
          >
            Add to Cart
          </button>
        </div>
      </div>

      {/* Desktop: Two-Column Layout */}
      <div className="hidden md:block max-w-[1440px] mx-auto px-8 md:px-16 lg:px-[120px] py-12">
        <div className="flex gap-12 lg:gap-16">
          {/* Left: Image Gallery (55%) */}
          <div className="flex-1 max-w-[55%]">
            <div className="sticky top-24">
              <div className="mb-4 rounded-2xl overflow-hidden bg-muted">
                <img
                  src={productImages[currentImage]}
                  alt="Product"
                  className="w-full aspect-[3/4] object-cover"
                />
              </div>

              <div className="grid grid-cols-3 gap-3">
                {productImages.map((image, index) => (
                  <button
                    key={index}
                    onClick={() => setCurrentImage(index)}
                    className={`rounded-lg overflow-hidden border-2 transition-all ${
                      index === currentImage ? 'border-black' : 'border-border'
                    }`}
                  >
                    <img src={image} alt="" className="w-full aspect-[3/4] object-cover" />
                  </button>
                ))}
              </div>
            </div>
          </div>

          {/* Right: Product Details (45%) - Sticky */}
          <div className="flex-1 max-w-[45%]">
            <div className="sticky top-24 space-y-6">
              <div>
                <span className="inline-block bg-muted px-3 py-1 rounded-lg text-sm mb-3">Zara</span>
                <h1 className="text-[36px] lg:text-[48px] leading-tight mb-3">Floral Maxi Dress</h1>

                {/* Rating */}
                <div className="flex items-center gap-3 mb-4">
                  <div className="flex">
                    {[1, 2, 3, 4, 5].map((star) => (
                      <Star key={star} size={18} fill="#FFC107" stroke="#FFC107" />
                    ))}
                  </div>
                  <span className="text-base">4.8</span>
                  <button className="text-base text-muted-foreground underline">(342 reviews)</button>
                </div>

                {/* Price */}
                <div className="flex items-center gap-4 mb-6">
                  <span className="text-4xl font-medium">$129.99</span>
                  <span className="text-2xl text-muted-foreground line-through">$210.00</span>
                  <span className="bg-red-500 text-white px-3 py-1 rounded-lg">38% OFF</span>
                </div>
              </div>

              {/* Color Selector */}
              <div>
                <h3 className="font-medium mb-3">Color: {colors[selectedColor].name}</h3>
                <div className="flex gap-3">
                  {colors.map((color, index) => (
                    <button
                      key={index}
                      onClick={() => setSelectedColor(index)}
                      className={`w-12 h-12 rounded-full border-2 transition-all ${
                        index === selectedColor ? 'border-black scale-110' : 'border-border'
                      }`}
                      style={{ backgroundColor: color.color }}
                      title={color.name}
                    />
                  ))}
                </div>
              </div>

              {/* Size Selector */}
              <div>
                <div className="flex items-center justify-between mb-3">
                  <h3 className="font-medium">Size: {sizes[selectedSize]}</h3>
                  <button
                    onClick={() => navigate('/ai-size-finder')}
                    className="text-sm text-primary hover:underline"
                  >
                    Size Guide
                  </button>
                </div>
                <div className="grid grid-cols-6 gap-2">
                  {sizes.map((size, index) => (
                    <button
                      key={size}
                      onClick={() => setSelectedSize(index)}
                      disabled={index === 0 || index === 5}
                      className={`py-3 px-3 rounded-lg text-sm transition-all ${
                        index === selectedSize
                          ? 'bg-black text-white'
                          : index === 0 || index === 5
                          ? 'bg-muted text-muted-foreground line-through cursor-not-allowed'
                          : 'border border-border hover:border-black'
                      }`}
                    >
                      {size}
                    </button>
                  ))}
                </div>
              </div>

              {/* Quantity */}
              <div>
                <h3 className="font-medium mb-3">Quantity</h3>
                <div className="flex items-center gap-4">
                  <button
                    onClick={() => setQuantity(Math.max(1, quantity - 1))}
                    className="w-12 h-12 rounded-lg border border-border flex items-center justify-center hover:border-black transition-all"
                  >
                    <Minus className="w-4 h-4" />
                  </button>
                  <span className="text-lg font-medium w-12 text-center">{quantity}</span>
                  <button
                    onClick={() => setQuantity(quantity + 1)}
                    className="w-12 h-12 rounded-lg border border-border flex items-center justify-center hover:border-black transition-all"
                  >
                    <Plus className="w-4 h-4" />
                  </button>
                </div>
              </div>

              {/* Action Buttons */}
              <div className="space-y-3 pt-4">
                <button
                  onClick={() => navigate('/cart')}
                  className="w-full py-4 bg-black text-white rounded-lg hover:bg-opacity-90 transition-all text-base"
                >
                  Add to Cart
                </button>
                <button className="w-full py-4 border-2 border-black rounded-lg hover:bg-muted transition-all text-base flex items-center justify-center gap-2">
                  <Heart className="w-5 h-5" />
                  Add to Wishlist
                </button>
                <button className="w-full py-4 border border-border rounded-lg hover:border-black transition-all text-base flex items-center justify-center gap-2">
                  <Share2 className="w-5 h-5" />
                  Share
                </button>
              </div>

              {/* Product Details */}
              <div className="border-t border-border pt-6">
                <h3 className="font-medium mb-3">Product Details</h3>
                <ul className="space-y-2 text-sm text-muted-foreground">
                  <li>• Material: 100% Cotton</li>
                  <li>• Care: Machine wash cold</li>
                  <li>• Fit: True to size</li>
                  <li>• Origin: Made in Turkey</li>
                </ul>
              </div>
            </div>
          </div>
        </div>

        {/* Product Description & Reviews Tabs */}
        <div className="mt-16 border-t border-border pt-8">
          <div className="flex gap-8 mb-8 border-b border-border">
            <button className="pb-4 border-b-2 border-black font-medium">Description</button>
            <button className="pb-4 text-muted-foreground hover:text-foreground">Reviews (342)</button>
            <button className="pb-4 text-muted-foreground hover:text-foreground">Size Guide</button>
          </div>

          <div className="max-w-3xl">
            <p className="text-base text-muted-foreground mb-6">
              Beautiful floral maxi dress perfect for summer occasions. Made from lightweight, breathable fabric
              with a flattering fit. Features a flowing silhouette and delicate floral print that makes it ideal
              for both casual daytime events and evening gatherings.
            </p>
          </div>
        </div>

        {/* You May Also Like */}
        <div className="mt-16">
          <h2 className="text-[28px] lg:text-[36px] mb-8">You May Also Like</h2>
          <div className="grid grid-cols-4 gap-8">
            {[...Array(4)].map((_, index) => (
              <div key={index} className="group cursor-pointer">
                <div className="relative aspect-[3/4] bg-muted rounded-lg overflow-hidden mb-3">
                  <img
                    src={productImages[index % productImages.length]}
                    alt="Similar product"
                    className="w-full h-full object-cover"
                  />
                </div>
                <h3 className="text-base mb-1">Summer Dress</h3>
                <p className="font-medium">$99.99</p>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
