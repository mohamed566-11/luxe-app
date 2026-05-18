import { useState, useEffect } from 'react';
import { useNavigate, useParams } from 'react-router';
import { motion } from 'motion/react';
import confetti from 'canvas-confetti';
import { Home, Package, CheckCircle } from 'lucide-react';

const orderStatuses = [
  { status: 'Order Placed', time: 'Today, 2:30 PM', complete: true },
  { status: 'Payment Confirmed', time: 'Today, 2:31 PM', complete: true },
  { status: 'Preparing Your Order', time: '', complete: false, active: true },
  { status: 'Shipped', time: '', complete: false },
  { status: 'Out for Delivery', time: '', complete: false },
  { status: 'Delivered', time: '', complete: false }
];

export default function OrderConfirmationScreen() {
  const { orderId } = useParams();
  const [showConfetti, setShowConfetti] = useState(true);
  const navigate = useNavigate();

  useEffect(() => {
    if (showConfetti) {
      confetti({
        particleCount: 100,
        spread: 70,
        origin: { y: 0.6 },
        colors: ['#E8593C', '#1A1A1A', '#FFFFFF']
      });
      setTimeout(() => setShowConfetti(false), 3000);
    }
  }, [showConfetti]);

  return (
    <div className="size-full bg-white overflow-auto">
      {/* Success Header */}
      <div className="bg-gradient-to-br from-green-50 to-emerald-50 px-6 sm:px-8 py-12 sm:py-16 text-center">
        <motion.div
          initial={{ scale: 0 }}
          animate={{ scale: 1 }}
          transition={{ type: "spring", duration: 0.6 }}
          className="w-24 h-24 bg-white rounded-full mx-auto mb-6 flex items-center justify-center shadow-lg"
        >
          <motion.div
            initial={{ pathLength: 0 }}
            animate={{ pathLength: 1 }}
            transition={{ duration: 0.6, delay: 0.3 }}
          >
            <CheckCircle size={48} className="text-green-500" />
          </motion.div>
        </motion.div>

        <motion.h1
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4 }}
          className="text-3xl mb-2"
        >
          Order Placed!
        </motion.h1>

        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          transition={{ delay: 0.5 }}
          className="space-y-2"
        >
          <div className="inline-flex items-center gap-2 bg-white rounded-full px-4 py-2 shadow-sm">
            <span className="text-gray-600">Order #</span>
            <button className="font-medium">{orderId}</button>
            <button className="text-xs text-gray-400">📋</button>
          </div>

          <p className="text-gray-600">
            Estimated delivery: <span className="font-medium text-black">Thursday, Dec 12</span>
          </p>
        </motion.div>

        {/* Mini Order Summary */}
        <div className="flex justify-center gap-2 mt-6">
          {[1, 2, 3].map((i) => (
            <img
              key={i}
              src={`https://images.unsplash.com/photo-${1572804013309 + i}-00000000000?w=100&q=80`}
              alt=""
              className="w-16 h-16 object-cover rounded-lg shadow-sm"
            />
          ))}
        </div>

        <div className="mt-4 text-sm text-gray-600">
          Total: <span className="font-medium text-black">EGP 3,267</span>
        </div>

        <div className="flex gap-3 mt-6">
          <button
            onClick={() => navigate('/order-confirmation/' + orderId)}
            className="flex-1 bg-[#1A1A1A] text-white py-3 rounded-xl hover:bg-black transition-colors"
          >
            Track Order
          </button>
          <button
            onClick={() => navigate('/home')}
            className="flex-1 border-2 border-gray-900 text-gray-900 py-3 rounded-xl hover:bg-gray-50 transition-colors"
          >
            Continue Shopping
          </button>
        </div>

        <button className="mt-3 text-sm text-gray-600 flex items-center justify-center gap-1 w-full">
          <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8.684 13.342C8.886 12.938 9 12.482 9 12c0-.482-.114-.938-.316-1.342m0 2.684a3 3 0 110-2.684m0 2.684l6.632 3.316m-6.632-6l6.632-3.316m0 0a3 3 0 105.367-2.684 3 3 0 00-5.367 2.684zm0 9.316a3 3 0 105.368 2.684 3 3 0 00-5.368-2.684z" />
          </svg>
          Share your order
        </button>
      </div>

      {/* Order Tracking */}
      <div className="px-6 py-8">
        <h2 className="text-xl mb-6">Order Status</h2>

        <div className="relative">
          {orderStatuses.map((item, index) => (
            <div key={index} className="flex gap-4 mb-6 last:mb-0">
              <div className="flex flex-col items-center">
                <div
                  className={`w-10 h-10 rounded-full flex items-center justify-center ${
                    item.complete
                      ? 'bg-green-500 text-white'
                      : item.active
                      ? 'bg-[#E8593C] text-white'
                      : 'bg-gray-200 text-gray-400'
                  }`}
                >
                  {item.complete ? (
                    <CheckCircle size={20} />
                  ) : item.active ? (
                    <motion.div
                      animate={{ scale: [1, 1.2, 1] }}
                      transition={{ duration: 1.5, repeat: Infinity }}
                    >
                      <Package size={20} />
                    </motion.div>
                  ) : index === 3 ? (
                    <Truck size={20} />
                  ) : index === 5 ? (
                    <Home size={20} />
                  ) : (
                    <div className="w-3 h-3 rounded-full bg-gray-400" />
                  )}
                </div>
                {index < orderStatuses.length - 1 && (
                  <div className={`w-0.5 h-16 ${item.complete ? 'bg-green-500' : 'bg-gray-200'}`} />
                )}
              </div>

              <div className="flex-1 pt-2">
                <div className="font-medium mb-1">{item.status}</div>
                {item.time && <div className="text-sm text-gray-500">{item.time}</div>}
                {item.active && (
                  <div className="flex gap-1 mt-2">
                    <motion.div
                      animate={{ opacity: [0.3, 1, 0.3] }}
                      transition={{ duration: 1.5, repeat: Infinity, delay: 0 }}
                      className="w-2 h-2 bg-[#E8593C] rounded-full"
                    />
                    <motion.div
                      animate={{ opacity: [0.3, 1, 0.3] }}
                      transition={{ duration: 1.5, repeat: Infinity, delay: 0.2 }}
                      className="w-2 h-2 bg-[#E8593C] rounded-full"
                    />
                    <motion.div
                      animate={{ opacity: [0.3, 1, 0.3] }}
                      transition={{ duration: 1.5, repeat: Infinity, delay: 0.4 }}
                      className="w-2 h-2 bg-[#E8593C] rounded-full"
                    />
                  </div>
                )}
              </div>
            </div>
          ))}
        </div>

        {/* Package Details */}
        <div className="mt-8 bg-gray-50 rounded-2xl p-6">
          <h3 className="font-medium mb-4">Package Details</h3>
          <div className="space-y-3">
            {[
              { name: 'Floral Maxi Dress', qty: 1, size: 'M' },
              { name: 'Leather Boots', qty: 1, size: '39' },
              { name: 'White Sneakers', qty: 1, size: '40' }
            ].map((item, i) => (
              <div key={i} className="flex justify-between text-sm">
                <span className="text-gray-600">
                  {item.name} <span className="text-xs">(Size: {item.size})</span>
                </span>
                <span>×{item.qty}</span>
              </div>
            ))}
          </div>

          <div className="mt-4 pt-4 border-t border-gray-200">
            <div className="text-sm text-gray-600 mb-2">
              📍 Delivering to: 123 Main St, Cairo, Egypt
            </div>
            <div className="text-sm text-gray-600">
              📞 Contact: +20 123 456 7890
            </div>
          </div>
        </div>

        {/* Need Help */}
        <div className="mt-6 bg-blue-50 border border-blue-200 rounded-2xl p-6 text-center">
          <Phone size={32} className="mx-auto mb-3 text-blue-600" />
          <h3 className="font-medium mb-2">Need Help?</h3>
          <p className="text-sm text-gray-600 mb-4">
            Our customer service team is here to help
          </p>
          <button className="w-full bg-blue-600 text-white py-3 rounded-xl hover:bg-blue-700 transition-colors">
            Contact Support
          </button>
        </div>

        {/* Actions */}
        <div className="mt-6 space-y-3">
          <button className="w-full py-3 border border-gray-300 rounded-xl hover:bg-gray-50 transition-colors">
            View Invoice
          </button>
          <button
            onClick={() => navigate('/home')}
            className="w-full py-3 border border-gray-300 rounded-xl hover:bg-gray-50 transition-colors"
          >
            Return to Home
          </button>
        </div>
      </div>
    </div>
  );
}
