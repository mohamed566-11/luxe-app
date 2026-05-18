import { useState } from 'react';
import { useNavigate } from 'react-router';
import { ArrowLeft, Settings, Package, Tag, TrendingDown, Sparkles, Star } from 'lucide-react';

const filterTabs = ['All', 'Orders', 'Offers & Deals', 'Price Drops', 'Style Tips', 'New Arrivals'];

const notifications = [
  {
    id: 1,
    type: 'order',
    icon: Package,
    title: 'Your order #LX-2049 is out for delivery!',
    subtitle: 'Courier: Ahmed M. • Track order',
    time: '10 min ago',
    unread: true,
    image: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=100&q=80'
  },
  {
    id: 2,
    type: 'price-drop',
    icon: TrendingDown,
    title: 'Item in your wishlist dropped 30%!',
    subtitle: 'Floral Maxi Dress • Was EGP 2,100 → Now EGP 1,299',
    time: '2 hours ago',
    unread: true,
    image: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=100&q=80'
  },
  {
    id: 3,
    type: 'offer',
    icon: Tag,
    title: 'Flash Sale: Up to 50% on Zara',
    subtitle: 'Ends in 2:30:00 • See Deals',
    time: '3 hours ago',
    unread: true,
    countdown: '02:30:00',
    brand: 'https://logo.clearbit.com/zara.com'
  },
  {
    id: 4,
    type: 'style',
    icon: Sparkles,
    title: 'New outfit ideas for your style profile',
    subtitle: 'Based on your Modern Minimalist style • Get Inspired',
    time: '1 day ago',
    unread: false,
    images: [
      'https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=100&q=80',
      'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=100&q=80',
      'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=100&q=80'
    ]
  },
  {
    id: 5,
    type: 'new-arrival',
    icon: Star,
    title: 'Zara released new collection',
    subtitle: 'Summer Essentials 2026 is now available',
    time: '1 day ago',
    unread: false,
    images: [
      'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=100&q=80',
      'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=100&q=80',
      'https://images.unsplash.com/photo-1445205170230-053b83016050?w=100&q=80'
    ],
    brand: 'https://logo.clearbit.com/zara.com'
  },
  {
    id: 6,
    type: 'order',
    icon: Package,
    title: 'Order delivered successfully',
    subtitle: 'Order #LX-2048 • Rate your experience',
    time: '2 days ago',
    unread: false
  }
];

export default function NotificationsScreen() {
  const [selectedFilter, setSelectedFilter] = useState('All');
  const [notificationList, setNotificationList] = useState(notifications);
  const navigate = useNavigate();

  const markAllRead = () => {
    setNotificationList(notificationList.map(n => ({ ...n, unread: false })));
  };

  const deleteNotification = (id: number) => {
    setNotificationList(notificationList.filter(n => n.id !== id));
  };

  const filteredNotifications = selectedFilter === 'All'
    ? notificationList
    : notificationList.filter(n => {
        const filterMap: Record<string, string> = {
          'Orders': 'order',
          'Offers & Deals': 'offer',
          'Price Drops': 'price-drop',
          'Style Tips': 'style',
          'New Arrivals': 'new-arrival'
        };
        return n.type === filterMap[selectedFilter];
      });

  const unreadCount = notificationList.filter(n => n.unread).length;

  return (
    <div className="size-full bg-white overflow-auto">
      <div className="sticky top-0 z-10 bg-white border-b border-gray-200">
        <div className="px-4 py-3 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <button onClick={() => navigate(-1)}>
              <ArrowLeft size={24} />
            </button>
            <div>
              <h1 className="text-lg">Notifications</h1>
              {unreadCount > 0 && (
                <p className="text-xs text-gray-500">{unreadCount} unread</p>
              )}
            </div>
          </div>
          <div className="flex gap-2">
            <button onClick={markAllRead} className="text-sm text-gray-600">
              Mark all read
            </button>
            <button>
              <Settings size={20} />
            </button>
          </div>
        </div>

        {/* Filter Tabs */}
        <div className="flex gap-2 px-4 py-3 overflow-x-auto scrollbar-hide">
          {filterTabs.map((tab) => (
            <button
              key={tab}
              onClick={() => setSelectedFilter(tab)}
              className={`px-4 py-2 rounded-full text-sm whitespace-nowrap transition-colors ${
                selectedFilter === tab
                  ? 'bg-[#1A1A1A] text-white'
                  : 'bg-gray-100 hover:bg-gray-200'
              }`}
            >
              {tab}
            </button>
          ))}
        </div>
      </div>

      <div className="divide-y divide-gray-200">
        {filteredNotifications.length > 0 ? (
          filteredNotifications.map((notification) => (
            <div
              key={notification.id}
              className={`px-4 py-4 hover:bg-gray-50 transition-colors ${
                notification.unread ? 'bg-blue-50/30' : ''
              }`}
            >
              <div className="flex gap-3">
                {/* Icon */}
                <div className={`w-10 h-10 rounded-full flex items-center justify-center flex-shrink-0 ${
                  notification.type === 'order' ? 'bg-blue-100 text-blue-600' :
                  notification.type === 'price-drop' ? 'bg-green-100 text-green-600' :
                  notification.type === 'offer' ? 'bg-orange-100 text-orange-600' :
                  notification.type === 'style' ? 'bg-purple-100 text-purple-600' :
                  'bg-gray-100 text-gray-600'
                }`}>
                  <notification.icon size={20} />
                </div>

                {/* Content */}
                <div className="flex-1 min-w-0">
                  <div className="flex items-start gap-2 mb-1">
                    <p className="flex-1 font-medium text-sm">{notification.title}</p>
                    {notification.unread && (
                      <div className="w-2 h-2 bg-blue-500 rounded-full flex-shrink-0 mt-1" />
                    )}
                  </div>

                  {notification.subtitle && (
                    <p className="text-sm text-gray-600 mb-2">{notification.subtitle}</p>
                  )}

                  {/* Images */}
                  {notification.images && (
                    <div className="flex gap-2 mb-2">
                      {notification.images.map((img, i) => (
                        <img
                          key={i}
                          src={img}
                          alt=""
                          className="w-16 h-16 object-cover rounded-lg"
                        />
                      ))}
                    </div>
                  )}

                  {notification.image && (
                    <img
                      src={notification.image}
                      alt=""
                      className="w-16 h-16 object-cover rounded-lg mb-2"
                    />
                  )}

                  {/* Countdown */}
                  {notification.countdown && (
                    <div className="inline-flex items-center gap-2 bg-orange-100 text-orange-700 px-3 py-1 rounded-full text-xs mb-2">
                      <svg className="w-3 h-3" fill="currentColor" viewBox="0 0 20 20">
                        <path fillRule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm1-12a1 1 0 10-2 0v4a1 1 0 00.293.707l2.828 2.829a1 1 0 101.415-1.415L11 9.586V6z" clipRule="evenodd" />
                      </svg>
                      <span>Ends in {notification.countdown}</span>
                    </div>
                  )}

                  {/* Brand Logo */}
                  {notification.brand && (
                    <img
                      src={notification.brand}
                      alt=""
                      className="w-6 h-6 rounded mb-2"
                    />
                  )}

                  <div className="flex items-center justify-between">
                    <span className="text-xs text-gray-500">{notification.time}</span>
                    <button
                      onClick={() => deleteNotification(notification.id)}
                      className="text-xs text-gray-400 hover:text-red-500"
                    >
                      Delete
                    </button>
                  </div>
                </div>
              </div>
            </div>
          ))
        ) : (
          <div className="text-center py-16 px-6">
            <div className="text-6xl mb-4">🔔</div>
            <h3 className="text-xl mb-2">No notifications</h3>
            <p className="text-gray-600">
              {selectedFilter === 'All'
                ? "You're all caught up!"
                : `No ${selectedFilter.toLowerCase()} notifications`}
            </p>
          </div>
        )}
      </div>
    </div>
  );
}
