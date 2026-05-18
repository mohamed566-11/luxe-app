import { Link, useLocation } from 'react-router';
import { Search, ShoppingCart, User, Heart, Menu } from 'lucide-react';
import { useState } from 'react';
import MegaMenu from './MegaMenu';

export default function TopNavigation() {
  const [showMegaMenu, setShowMegaMenu] = useState(false);
  const location = useLocation();

  const navLinks = [
    { label: 'Home', path: '/home' },
    { label: 'Shop', path: '/category/all' },
    { label: 'Categories', path: '/category/women', hasMegaMenu: true },
    { label: 'Wishlist', path: '/wishlist' },
    { label: 'Profile', path: '/profile' },
  ];

  return (
    <nav className="hidden sm:block sticky top-0 z-50 bg-white border-b border-border">
      <div className="max-w-[1440px] mx-auto px-4 sm:px-8 md:px-16 lg:px-[120px]">
        <div className="flex items-center justify-between h-16 lg:h-20">
          <Link to="/home" className="flex items-center space-x-2">
            <div className="w-8 h-8 bg-black rounded-full flex items-center justify-center">
              <span className="text-white text-sm font-bold">F</span>
            </div>
            <span className="font-bold text-lg lg:text-xl">FASHION</span>
          </Link>

          <div className="hidden md:flex items-center space-x-8">
            {navLinks.map((link) => (
              <div
                key={link.path}
                className="relative"
                onMouseEnter={() => link.hasMegaMenu && setShowMegaMenu(true)}
                onMouseLeave={() => link.hasMegaMenu && setShowMegaMenu(false)}
              >
                <Link
                  to={link.path}
                  className={`text-sm lg:text-base transition-colors hover:text-primary ${
                    location.pathname === link.path ? 'text-primary font-medium' : 'text-foreground'
                  }`}
                >
                  {link.label}
                </Link>
                {link.hasMegaMenu && showMegaMenu && <MegaMenu />}
              </div>
            ))}
          </div>

          <div className="flex items-center space-x-4 lg:space-x-6">
            <Link to="/search" className="hover:opacity-70 transition-opacity">
              <Search className="w-5 h-5 lg:w-6 lg:h-6" />
            </Link>
            <Link to="/wishlist" className="hover:opacity-70 transition-opacity hidden md:block">
              <Heart className="w-5 h-5 lg:w-6 lg:h-6" />
            </Link>
            <Link to="/cart" className="relative hover:opacity-70 transition-opacity">
              <ShoppingCart className="w-5 h-5 lg:w-6 lg:h-6" />
              <span className="absolute -top-2 -right-2 bg-black text-white text-xs w-5 h-5 rounded-full flex items-center justify-center">
                3
              </span>
            </Link>
            <Link to="/profile" className="hover:opacity-70 transition-opacity">
              <User className="w-5 h-5 lg:w-6 lg:h-6" />
            </Link>
            <button className="md:hidden hover:opacity-70 transition-opacity">
              <Menu className="w-5 h-5" />
            </button>
          </div>
        </div>
      </div>
    </nav>
  );
}
