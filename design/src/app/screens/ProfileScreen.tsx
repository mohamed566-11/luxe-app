import { useState } from 'react';
import { useNavigate } from 'react-router';
import { ChevronRight, User, Package, Heart, MapPin, CreditCard, Bell, Globe, HelpCircle, LogOut, Settings, ShoppingBag, TrendingUp, Award, Camera } from 'lucide-react';

export default function ProfileScreen() {
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState('overview');

  const menuItems = [
    { id: 'overview', icon: User, label: 'Dashboard' },
    { id: 'orders', icon: Package, label: 'My Orders', badge: '2' },
    { id: 'wishlist', icon: Heart, label: 'Wishlist', badge: '34' },
    { id: 'addresses', icon: MapPin, label: 'Addresses' },
    { id: 'payments', icon: CreditCard, label: 'Payment Methods' },
    { id: 'settings', icon: Settings, label: 'Settings' },
  ];

  const stats = [
    { label: 'Total Orders', value: '12', icon: ShoppingBag, color: 'bg-blue-50 text-blue-600' },
    { label: 'Wishlist Items', value: '34', icon: Heart, color: 'bg-red-50 text-red-600' },
    { label: 'Loyalty Points', value: '1,840', icon: Award, color: 'bg-purple-50 text-purple-600' },
    { label: 'Total Spent', value: '$2,450', icon: TrendingUp, color: 'bg-green-50 text-green-600' },
  ];

  const recentOrders = [
    { id: 'LX-20492', status: 'Delivered', total: 339.97, date: '2026-04-25', items: 3 },
    { id: 'LX-20491', status: 'In Transit', total: 159.99, date: '2026-04-20', items: 2 },
  ];

  return (
    <div className="size-full bg-white overflow-auto">
      {/* Mobile: Profile Header */}
      <div className="md:hidden relative h-48 bg-gradient-to-br from-gray-900 to-gray-700">
        <div className="absolute bottom-0 left-0 right-0 px-6 pb-4 flex items-end gap-4">
          <div className="relative">
            <img
              src="https://i.pravatar.cc/150?img=1"
              alt="Profile"
              className="w-20 h-20 rounded-full border-4 border-white"
            />
            <button className="absolute bottom-0 right-0 w-8 h-8 bg-white rounded-full flex items-center justify-center shadow-md">
              <Camera className="w-4 h-4" />
            </button>
          </div>
          <div className="flex-1 pb-2">
            <h1 className="text-white text-xl">Sarah Ahmed</h1>
            <p className="text-white/80 text-sm">@sarahstyle</p>
          </div>
        </div>
      </div>

      <div className="max-w-[1440px] mx-auto">
        {/* Desktop: Page Header */}
        <div className="hidden md:block border-b border-border px-8 md:px-16 lg:px-[120px] py-8">
          <div className="flex items-center gap-6">
            <div className="relative">
              <img
                src="https://i.pravatar.cc/150?img=1"
                alt="Profile"
                className="w-20 h-20 lg:w-24 lg:h-24 rounded-full border-4 border-border"
              />
              <button className="absolute bottom-0 right-0 w-8 h-8 bg-white border-2 border-border rounded-full flex items-center justify-center hover:bg-muted transition-colors">
                <Camera className="w-4 h-4" />
              </button>
            </div>
            <div className="flex-1">
              <h1 className="text-2xl lg:text-3xl font-medium mb-1">Sarah Ahmed</h1>
              <p className="text-muted-foreground">sarah.ahmed@email.com</p>
            </div>
            <button className="px-6 py-2 border-2 border-black rounded-lg hover:bg-black hover:text-white transition-all">
              Edit Profile
            </button>
          </div>
        </div>

        <div className="flex">
          {/* Desktop: Sidebar Navigation (260px) */}
          <div className="hidden md:block w-[260px] border-r border-border flex-shrink-0">
            <div className="sticky top-0 p-6 space-y-2">
              {menuItems.map((item) => {
                const Icon = item.icon;
                const isActive = activeTab === item.id;
                return (
                  <button
                    key={item.id}
                    onClick={() => setActiveTab(item.id)}
                    className={`w-full flex items-center gap-3 px-4 py-3 rounded-lg transition-all ${
                      isActive
                        ? 'bg-black text-white'
                        : 'text-foreground hover:bg-muted'
                    }`}
                  >
                    <Icon className="w-5 h-5" />
                    <span className="flex-1 text-left">{item.label}</span>
                    {item.badge && (
                      <span className={`text-xs px-2 py-0.5 rounded-full ${
                        isActive ? 'bg-white text-black' : 'bg-red-500 text-white'
                      }`}>
                        {item.badge}
                      </span>
                    )}
                  </button>
                );
              })}

              <div className="pt-4 mt-4 border-t border-border">
                <button
                  onClick={() => navigate('/login')}
                  className="w-full flex items-center gap-3 px-4 py-3 rounded-lg text-red-500 hover:bg-red-50 transition-all"
                >
                  <LogOut className="w-5 h-5" />
                  <span>Logout</span>
                </button>
              </div>
            </div>
          </div>

          {/* Main Content */}
          <div className="flex-1 p-4 sm:p-6 md:p-8 lg:p-12">
            {activeTab === 'overview' && (
              <div className="space-y-8">
                {/* Dashboard Overview */}
                <div>
                  <h2 className="text-xl sm:text-2xl font-medium mb-6">Dashboard Overview</h2>

                  {/* Stats Grid */}
                  <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6">
                    {stats.map((stat) => {
                      const Icon = stat.icon;
                      return (
                        <div key={stat.label} className="p-4 sm:p-6 border border-border rounded-lg">
                          <div className={`w-10 h-10 sm:w-12 sm:h-12 rounded-lg ${stat.color} flex items-center justify-center mb-3`}>
                            <Icon className="w-5 h-5 sm:w-6 sm:h-6" />
                          </div>
                          <div className="text-2xl sm:text-3xl font-medium mb-1">{stat.value}</div>
                          <div className="text-xs sm:text-sm text-muted-foreground">{stat.label}</div>
                        </div>
                      );
                    })}
                  </div>
                </div>

                {/* Loyalty Status */}
                <div className="bg-gradient-to-br from-gray-900 to-gray-700 rounded-lg p-6 sm:p-8 text-white">
                  <div className="flex items-center justify-between mb-6">
                    <div>
                      <div className="text-sm opacity-80 mb-2">Loyalty Status</div>
                      <div className="text-2xl sm:text-3xl font-medium">Gold Member</div>
                    </div>
                    <div className="text-5xl">👑</div>
                  </div>

                  <div className="mb-6">
                    <div className="flex items-center justify-between text-sm mb-3">
                      <span>1,840 pts</span>
                      <span className="opacity-80">160 more for Platinum</span>
                    </div>
                    <div className="h-3 bg-white/20 rounded-full overflow-hidden">
                      <div className="h-full bg-white rounded-full transition-all" style={{ width: '75%' }} />
                    </div>
                  </div>

                  <div className="grid grid-cols-4 gap-2">
                    {['Bronze', 'Silver', 'Gold', 'Platinum'].map((tier, index) => (
                      <div
                        key={tier}
                        className={`flex flex-col items-center gap-2 py-2 rounded-lg ${
                          index === 2 ? 'bg-white/20' : index < 2 ? 'bg-white/10' : 'bg-white/5 opacity-50'
                        }`}
                      >
                        <div className={`w-2 h-2 rounded-full ${index === 2 ? 'bg-yellow-400' : index < 2 ? 'bg-gray-300' : 'bg-gray-500'}`} />
                        <span className="text-xs">{tier}</span>
                      </div>
                    ))}
                  </div>

                  <button className="w-full mt-6 py-3 bg-white text-gray-900 rounded-lg hover:bg-opacity-90 transition-all font-medium">
                    Redeem Points
                  </button>
                </div>

                {/* Recent Orders */}
                <div>
                  <div className="flex items-center justify-between mb-4">
                    <h3 className="text-lg sm:text-xl font-medium">Recent Orders</h3>
                    <button
                      onClick={() => setActiveTab('orders')}
                      className="text-sm text-primary hover:underline"
                    >
                      View All
                    </button>
                  </div>

                  <div className="space-y-3">
                    {recentOrders.map((order) => (
                      <div
                        key={order.id}
                        onClick={() => navigate(`/order-confirmation/${order.id}`)}
                        className="p-4 sm:p-6 border border-border rounded-lg hover:border-black transition-all cursor-pointer"
                      >
                        <div className="flex items-start justify-between mb-3">
                          <div>
                            <div className="font-medium mb-1">Order #{order.id}</div>
                            <div className="text-sm text-muted-foreground">{order.date}</div>
                          </div>
                          <span className={`text-xs px-3 py-1 rounded-full ${
                            order.status === 'Delivered'
                              ? 'bg-green-100 text-green-700'
                              : 'bg-blue-100 text-blue-700'
                          }`}>
                            {order.status}
                          </span>
                        </div>
                        <div className="flex items-center justify-between">
                          <span className="text-sm text-muted-foreground">{order.items} items</span>
                          <span className="font-medium">${order.total.toFixed(2)}</span>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>

                {/* Quick Actions */}
                <div className="grid grid-cols-2 sm:grid-cols-3 gap-4">
                  <button
                    onClick={() => navigate('/wishlist')}
                    className="p-4 border-2 border-dashed border-border rounded-lg hover:border-black transition-all text-center"
                  >
                    <Heart className="w-6 h-6 mx-auto mb-2 text-muted-foreground" />
                    <div className="text-sm font-medium">Wishlist</div>
                    <div className="text-xs text-muted-foreground">34 items</div>
                  </button>
                  <button
                    onClick={() => navigate('/virtual-wardrobe')}
                    className="p-4 border-2 border-dashed border-border rounded-lg hover:border-black transition-all text-center"
                  >
                    <Package className="w-6 h-6 mx-auto mb-2 text-muted-foreground" />
                    <div className="text-sm font-medium">Wardrobe</div>
                    <div className="text-xs text-muted-foreground">Manage</div>
                  </button>
                  <button
                    onClick={() => navigate('/ai-style-advisor')}
                    className="p-4 border-2 border-dashed border-border rounded-lg hover:border-black transition-all text-center"
                  >
                    <Settings className="w-6 h-6 mx-auto mb-2 text-muted-foreground" />
                    <div className="text-sm font-medium">Style Quiz</div>
                    <div className="text-xs text-muted-foreground">Take now</div>
                  </button>
                </div>
              </div>
            )}

            {activeTab !== 'overview' && (
              <div className="text-center py-16">
                <Package className="w-16 h-16 mx-auto mb-4 text-muted-foreground" />
                <h3 className="text-xl font-medium mb-2">{menuItems.find(item => item.id === activeTab)?.label}</h3>
                <p className="text-muted-foreground">Content for this section coming soon</p>
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Mobile Bottom Navigation Tabs */}
      <div className="md:hidden fixed bottom-0 left-0 right-0 bg-white border-t border-border">
        <div className="grid grid-cols-6 gap-1 p-2">
          {menuItems.map((item) => {
            const Icon = item.icon;
            const isActive = activeTab === item.id;
            return (
              <button
                key={item.id}
                onClick={() => setActiveTab(item.id)}
                className={`flex flex-col items-center gap-1 py-2 rounded-lg transition-colors ${
                  isActive ? 'text-primary bg-muted' : 'text-muted-foreground'
                }`}
              >
                <div className="relative">
                  <Icon className="w-5 h-5" />
                  {item.badge && (
                    <span className="absolute -top-1 -right-1 w-4 h-4 bg-red-500 text-white text-[10px] rounded-full flex items-center justify-center">
                      {item.badge}
                    </span>
                  )}
                </div>
                <span className="text-[10px]">{item.label.split(' ')[0]}</span>
              </button>
            );
          })}
        </div>
      </div>
    </div>
  );
}
