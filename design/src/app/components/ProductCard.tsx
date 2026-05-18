import { Link } from 'react-router';
import { Heart, ShoppingCart, Eye } from 'lucide-react';
import { useState } from 'react';

interface ProductCardProps {
  id: string;
  image: string;
  name: string;
  price: number;
  originalPrice?: number;
  colors?: string[];
  rating?: number;
}

export default function ProductCard({
  id,
  image,
  name,
  price,
  originalPrice,
  colors = [],
  rating = 4.5,
}: ProductCardProps) {
  const [isHovered, setIsHovered] = useState(false);
  const [isWishlisted, setIsWishlisted] = useState(false);

  return (
    <div
      className="group relative"
      onMouseEnter={() => setIsHovered(true)}
      onMouseLeave={() => setIsHovered(false)}
    >
      <Link to={`/product/${id}`}>
        <div className="relative aspect-[3/4] bg-muted rounded-lg overflow-hidden mb-3">
          <img src={image} alt={name} className="w-full h-full object-cover" />

          <button
            onClick={(e) => {
              e.preventDefault();
              setIsWishlisted(!isWishlisted);
            }}
            className={`absolute top-3 right-3 w-8 h-8 rounded-full flex items-center justify-center transition-all ${
              isWishlisted ? 'bg-red-500 text-white' : 'bg-white/90 text-foreground'
            } sm:opacity-0 sm:group-hover:opacity-100`}
          >
            <Heart className={`w-4 h-4 ${isWishlisted ? 'fill-current' : ''}`} />
          </button>

          {isHovered && (
            <div className="hidden md:flex absolute inset-0 bg-black/20 items-center justify-center gap-2">
              <button className="bg-white text-foreground px-4 py-2 rounded-lg flex items-center gap-2 hover:bg-opacity-90 transition-all">
                <Eye className="w-4 h-4" />
                Quick View
              </button>
            </div>
          )}
        </div>

        <div className="space-y-1">
          <h3 className="text-sm md:text-base line-clamp-1">{name}</h3>
          <div className="flex items-center gap-2">
            <span className="font-medium text-sm md:text-base">${price}</span>
            {originalPrice && (
              <span className="text-xs md:text-sm text-muted-foreground line-through">
                ${originalPrice}
              </span>
            )}
          </div>

          {colors.length > 0 && (
            <div className="hidden md:flex items-center gap-1.5 pt-1">
              {colors.map((color, index) => (
                <div
                  key={index}
                  className="w-4 h-4 rounded-full border border-border"
                  style={{ backgroundColor: color }}
                />
              ))}
            </div>
          )}

          <div className="flex items-center gap-1 text-xs text-muted-foreground">
            <span>⭐</span>
            <span>{rating}</span>
          </div>
        </div>
      </Link>
    </div>
  );
}
