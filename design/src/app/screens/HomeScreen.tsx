import { useState } from 'react';
import { useNavigate } from 'react-router';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import ProductCard from '../components/ProductCard';

const banners = [
  {
    title: "New Season Collection",
    subtitle: "Shop Now",
    image: "https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=1200&q=80"
  },
  {
    title: "AI Try-On Now Live",
    subtitle: "Try It",
    image: "https://images.unsplash.com/photo-1483985988355-763728e1935b?w=1200&q=80"
  },
  {
    title: "Sale Up to 70% Off",
    subtitle: "Limited Time",
    image: "https://images.unsplash.com/photo-1445205170230-053b83016050?w=1200&q=80"
  }
];

const categories = [
  { name: 'Women', icon: '👗', id: 'women' },
  { name: 'Men', icon: '👔', id: 'men' },
  { name: 'Kids', icon: '👶', id: 'kids' },
  { name: 'Shoes', icon: '👟', id: 'shoes' },
  { name: 'Bags', icon: '👜', id: 'bags' },
  { name: 'Sport', icon: '⚽', id: 'sport' },
  { name: 'Sale', icon: '🏷️', id: 'sale' }
];

const products = [
  {
    id: '1',
    name: "Floral Maxi Dress",
    brand: "Zara",
    price: 129.99,
    originalPrice: 210,
    discount: 38,
    rating: 4.8,
    reviews: 342,
    image: "https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=600&q=80",
    badge: "NEW",
    colors: ['#FFB6C1', '#FF69B4', '#000000']
  },
  {
    id: '2',
    name: "Leather Ankle Boots",
    brand: "H&M",
    price: 89.99,
    originalPrice: 150,
    discount: 40,
    rating: 4.6,
    reviews: 128,
    image: "https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=600&q=80",
    badge: "SALE",
    colors: ['#8B4513', '#000000']
  },
  {
    id: '3',
    name: "Oversized Blazer",
    brand: "Mango",
    price: 159.99,
    rating: 4.9,
    reviews: 89,
    image: "https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=600&q=80",
    badge: "NEW",
    colors: ['#F5F5DC', '#000000', '#808080']
  },
  {
    id: '4',
    name: "White Sneakers",
    brand: "Nike",
    price: 119.99,
    originalPrice: 159.99,
    discount: 25,
    rating: 4.7,
    reviews: 256,
    image: "https://images.unsplash.com/photo-1549298916-b41d501d3772?w=600&q=80",
    colors: ['#FFFFFF', '#000000']
  },
  {
    id: '5',
    name: "Silk Blouse",
    brand: "Zara",
    price: 79.99,
    rating: 4.5,
    reviews: 156,
    image: "https://images.unsplash.com/photo-1485968579580-b6d095142e6e?w=600&q=80",
    colors: ['#FFFFFF', '#FFB6C1', '#000000']
  },
  {
    id: '6',
    name: "Denim Jeans",
    brand: "Levi's",
    price: 99.99,
    rating: 4.8,
    reviews: 423,
    image: "https://images.unsplash.com/photo-1542272604-787c3835535d?w=600&q=80",
    colors: ['#4169E1', '#000080']
  },
  {
    id: '7',
    name: "Summer Dress",
    brand: "H&M",
    price: 69.99,
    originalPrice: 99.99,
    rating: 4.4,
    reviews: 89,
    image: "https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=600&q=80",
    colors: ['#FFD700', '#FFFFFF']
  },
  {
    id: '8',
    name: "Leather Bag",
    brand: "Coach",
    price: 249.99,
    rating: 4.9,
    reviews: 234,
    image: "https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=600&q=80",
    colors: ['#8B4513', '#000000']
  }
];

export default function HomeScreen() {
  const [currentBanner, setCurrentBanner] = useState(0);
  const navigate = useNavigate();

  const nextBanner = () => {
    setCurrentBanner((prev) => (prev + 1) % banners.length);
  };

  const prevBanner = () => {
    setCurrentBanner((prev) => (prev - 1 + banners.length) % banners.length);
  };

  return (
    <div className="size-full overflow-auto bg-white">
      {/* Hero Banner - Responsive */}
      <section className="relative min-h-[400px] sm:min-h-[500px] md:min-h-[600px]">
        {/* Mobile: Full-width vertical layout */}
        <div className="block md:hidden relative h-full">
          <div className="flex transition-transform duration-500" style={{ transform: `translateX(-${currentBanner * 100}%)` }}>
            {banners.map((banner, index) => (
              <div key={index} className="min-w-full h-[400px] relative">
                <img src={banner.image} alt={banner.title} className="w-full h-full object-cover" />
                <div className="absolute inset-0 bg-gradient-to-t from-black/60 to-transparent flex flex-col justify-end p-6">
                  <h1 className="text-white text-[28px] leading-tight mb-3">{banner.title}</h1>
                  <button className="self-start bg-black text-white px-6 py-3 rounded-lg hover:bg-opacity-90 transition-all">
                    {banner.subtitle}
                  </button>
                </div>
              </div>
            ))}
          </div>
          <div className="absolute bottom-6 left-1/2 -translate-x-1/2 flex gap-2">
            {banners.map((_, index) => (
              <button
                key={index}
                onClick={() => setCurrentBanner(index)}
                className={`h-2 rounded-full transition-all ${
                  index === currentBanner ? 'w-6 bg-white' : 'w-2 bg-white/50'
                }`}
              />
            ))}
          </div>
        </div>

        {/* Tablet/Desktop: Split layout (text left, image right) */}
        <div className="hidden md:block">
          <div className="max-w-[1440px] mx-auto px-8 md:px-16 lg:px-[120px] py-12 lg:py-20">
            <div className="flex items-center gap-12 lg:gap-16 min-h-[500px] lg:min-h-[600px]">
              <div className="flex-1 space-y-6">
                <h1 className="text-[36px] lg:text-[48px] xl:text-[64px] leading-tight">
                  {banners[currentBanner].title}
                </h1>
                <p className="text-muted-foreground text-base lg:text-lg max-w-md">
                  Discover the latest trends in fashion and elevate your style with our curated collection
                </p>
                <div className="flex gap-4">
                  <button className="bg-black text-white px-8 py-4 rounded-lg hover:bg-opacity-90 transition-all text-base lg:text-lg">
                    {banners[currentBanner].subtitle}
                  </button>
                  <button className="border-2 border-black px-8 py-4 rounded-lg hover:bg-black hover:text-white transition-all text-base lg:text-lg">
                    Learn More
                  </button>
                </div>
              </div>
              <div className="flex-1 relative">
                <img
                  src={banners[currentBanner].image}
                  alt={banners[currentBanner].title}
                  className="w-full h-[500px] lg:h-[600px] object-cover rounded-2xl"
                />
              </div>
            </div>

            <div className="flex items-center justify-center gap-4 mt-8">
              <button
                onClick={prevBanner}
                className="w-12 h-12 rounded-full border border-border flex items-center justify-center hover:bg-muted transition-all"
              >
                <ChevronLeft className="w-5 h-5" />
              </button>
              <div className="flex gap-2">
                {banners.map((_, index) => (
                  <button
                    key={index}
                    onClick={() => setCurrentBanner(index)}
                    className={`h-2 rounded-full transition-all ${
                      index === currentBanner ? 'w-8 bg-black' : 'w-2 bg-border'
                    }`}
                  />
                ))}
              </div>
              <button
                onClick={nextBanner}
                className="w-12 h-12 rounded-full border border-border flex items-center justify-center hover:bg-muted transition-all"
              >
                <ChevronRight className="w-5 h-5" />
              </button>
            </div>
          </div>
        </div>
      </section>

      {/* Categories */}
      <section className="py-10 sm:py-12 md:py-16 px-4 sm:px-8 md:px-16 lg:px-[120px] max-w-[1440px] mx-auto">
        <h2 className="text-[22px] sm:text-[28px] md:text-[36px] mb-6 sm:mb-8">Shop by Category</h2>
        <div className="grid grid-cols-4 sm:grid-cols-4 md:grid-cols-7 gap-4 sm:gap-6">
          {categories.map((category) => (
            <button
              key={category.id}
              onClick={() => navigate(`/category/${category.id}`)}
              className="flex flex-col items-center gap-2 sm:gap-3 group"
            >
              <div className="w-16 h-16 sm:w-20 sm:h-20 md:w-24 md:h-24 bg-muted rounded-full flex items-center justify-center text-2xl sm:text-3xl md:text-4xl group-hover:bg-accent transition-colors">
                {category.icon}
              </div>
              <span className="text-xs sm:text-sm text-center">{category.name}</span>
            </button>
          ))}
        </div>
      </section>

      {/* Featured Products - Responsive Grid */}
      <section className="py-10 sm:py-12 md:py-16 px-4 sm:px-8 md:px-16 lg:px-[120px] max-w-[1440px] mx-auto">
        <div className="flex items-center justify-between mb-6 sm:mb-8">
          <h2 className="text-[22px] sm:text-[28px] md:text-[36px]">Featured Products</h2>
          <button className="text-sm sm:text-base text-muted-foreground hover:text-foreground transition-colors">
            View All
          </button>
        </div>
        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-4 gap-4 sm:gap-6 md:gap-8">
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
      </section>

      {/* New Arrivals Section */}
      <section className="py-10 sm:py-12 md:py-16 px-4 sm:px-8 md:px-16 lg:px-[120px] max-w-[1440px] mx-auto bg-muted/30">
        <div className="flex items-center justify-between mb-6 sm:mb-8">
          <div>
            <h2 className="text-[22px] sm:text-[28px] md:text-[36px] mb-2">New Arrivals</h2>
            <p className="text-sm sm:text-base text-muted-foreground">Check out the latest trends</p>
          </div>
          <button className="text-sm sm:text-base text-muted-foreground hover:text-foreground transition-colors">
            View All
          </button>
        </div>
        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-4 sm:gap-6 md:gap-8">
          {products.slice(0, 4).map((product) => (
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
      </section>

      {/* Best Sellers */}
      <section className="py-10 sm:py-12 md:py-16 px-4 sm:px-8 md:px-16 lg:px-[120px] max-w-[1440px] mx-auto">
        <div className="flex items-center justify-between mb-6 sm:mb-8">
          <h2 className="text-[22px] sm:text-[28px] md:text-[36px]">Best Sellers</h2>
          <button className="text-sm sm:text-base text-muted-foreground hover:text-foreground transition-colors">
            View All
          </button>
        </div>
        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4 sm:gap-6 md:gap-8">
          {products.slice(0, 5).map((product) => (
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
      </section>
    </div>
  );
}
