import { useState } from 'react';
import { useNavigate } from 'react-router';
import { MapPin, Check, Lock } from 'lucide-react';

const steps = ['Address', 'Shipping', 'Payment'];

export default function CheckoutScreen() {
  const [currentStep, setCurrentStep] = useState(0);
  const [selectedAddress, setSelectedAddress] = useState(0);
  const [selectedShipping, setSelectedShipping] = useState(0);
  const [selectedPayment, setSelectedPayment] = useState(0);
  const navigate = useNavigate();

  const addresses = [
    { id: 0, name: 'Home', address: '123 Main St, Cairo, Egypt', phone: '+20 123 456 7890' },
    { id: 1, name: 'Work', address: '456 Business Ave, Cairo, Egypt', phone: '+20 123 456 7890' }
  ];

  const shippingMethods = [
    { id: 0, name: 'Standard', time: '3-5 days', price: 0 },
    { id: 1, name: 'Express', time: '1-2 days', price: 10 },
    { id: 2, name: 'Same Day', time: 'Today by 10 PM', price: 25 }
  ];

  const cartItems = [
    { id: 1, name: 'Floral Maxi Dress', size: 'M', color: 'Ivory', price: 129.99, qty: 1, image: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=200&q=80' },
    { id: 2, name: 'Leather Boots', size: '39', color: 'Black', price: 89.99, qty: 1, image: 'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=200&q=80' },
    { id: 3, name: 'White Sneakers', size: '40', color: 'White', price: 119.99, qty: 1, image: 'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=200&q=80' }
  ];

  const subtotal = cartItems.reduce((sum, item) => sum + item.price * item.qty, 0);
  const discount = 30;
  const delivery = shippingMethods[selectedShipping].price;
  const total = subtotal - discount + delivery;

  const paymentMethods = [
    { id: 0, name: 'Credit/Debit Card', icon: '💳' },
    { id: 1, name: 'Cash on Delivery', icon: '💵' },
    { id: 2, name: 'Vodafone Cash', icon: '📱' }
  ];

  const handleNext = () => {
    if (currentStep < steps.length - 1) {
      setCurrentStep(currentStep + 1);
    } else {
      navigate('/order-confirmation/LX-20492');
    }
  };

  return (
    <div className="size-full bg-white overflow-auto">
      {/* Page Header */}
      <div className="border-b border-border px-4 sm:px-8 md:px-16 lg:px-[120px] py-6 md:py-8">
        <div className="max-w-[1440px] mx-auto">
          <h1 className="text-[22px] sm:text-[28px] md:text-[36px] mb-6">Checkout</h1>

          {/* Progress Steps */}
          <div className="flex items-center justify-center max-w-2xl mx-auto">
            {['Shipping', 'Payment', 'Review'].map((step, index) => (
              <div key={step} className="flex items-center flex-1">
                <div className="flex flex-col items-center flex-1">
                  <div
                    className={`w-8 h-8 sm:w-10 sm:h-10 rounded-full flex items-center justify-center text-sm transition-all ${
                      index <= currentStep
                        ? 'bg-black text-white'
                        : 'bg-muted text-muted-foreground'
                    }`}
                  >
                    {index < currentStep ? <Check className="w-4 h-4" /> : index + 1}
                  </div>
                  <span className={`text-xs sm:text-sm mt-2 ${index <= currentStep ? 'text-foreground font-medium' : 'text-muted-foreground'}`}>
                    {step}
                  </span>
                </div>
                {index < 2 && (
                  <div className={`h-0.5 flex-1 mx-2 transition-all ${index < currentStep ? 'bg-black' : 'bg-border'}`} />
                )}
              </div>
            ))}
          </div>
        </div>
      </div>

      <div className="max-w-[1440px] mx-auto px-4 sm:px-8 md:px-16 lg:px-[120px] py-8 md:py-12">
        <div className="flex flex-col md:flex-row gap-8 md:gap-12">
          {/* Left: Checkout Form (60%) */}
          <div className="flex-1 md:max-w-[60%]">
            {currentStep === 0 && (
              <div className="space-y-6">
                <h2 className="text-xl sm:text-2xl font-medium">Shipping Address</h2>

                <div className="space-y-4">
                  {addresses.map((addr) => (
                    <label
                      key={addr.id}
                      className={`block p-4 sm:p-6 border-2 rounded-lg cursor-pointer transition-all ${
                        selectedAddress === addr.id
                          ? 'border-black bg-muted/30'
                          : 'border-border hover:border-black/50'
                      }`}
                    >
                      <input
                        type="radio"
                        name="address"
                        checked={selectedAddress === addr.id}
                        onChange={() => setSelectedAddress(addr.id)}
                        className="hidden"
                      />
                      <div className="flex items-start gap-4">
                        <MapPin className="w-5 h-5 mt-1 flex-shrink-0" />
                        <div className="flex-1">
                          <div className="flex items-center gap-2 mb-2">
                            <span className="font-medium">{addr.name}</span>
                            {selectedAddress === addr.id && (
                              <span className="text-xs bg-black text-white px-2 py-0.5 rounded">Selected</span>
                            )}
                          </div>
                          <div className="text-sm text-muted-foreground mb-1">{addr.address}</div>
                          <div className="text-sm text-muted-foreground">{addr.phone}</div>
                        </div>
                        <button className="text-sm text-primary hover:underline">Edit</button>
                      </div>
                    </label>
                  ))}

                  <button className="w-full py-4 border-2 border-dashed border-border rounded-lg text-muted-foreground hover:border-black hover:text-foreground transition-all">
                    + Add New Address
                  </button>
                </div>

                {/* Quick Form - Desktop */}
                <div className="hidden md:block mt-8 p-6 bg-muted/30 rounded-lg">
                  <h3 className="font-medium mb-4">Or enter a new address</h3>
                  <div className="grid grid-cols-2 gap-4">
                    <input type="text" placeholder="First Name" className="px-4 py-3 border border-border rounded-lg" />
                    <input type="text" placeholder="Last Name" className="px-4 py-3 border border-border rounded-lg" />
                    <input type="text" placeholder="Phone" className="col-span-2 px-4 py-3 border border-border rounded-lg" />
                    <input type="text" placeholder="Address Line 1" className="col-span-2 px-4 py-3 border border-border rounded-lg" />
                    <input type="text" placeholder="City" className="px-4 py-3 border border-border rounded-lg" />
                    <input type="text" placeholder="State" className="px-4 py-3 border border-border rounded-lg" />
                    <input type="text" placeholder="ZIP Code" className="px-4 py-3 border border-border rounded-lg" />
                    <input type="text" placeholder="Country" className="px-4 py-3 border border-border rounded-lg" />
                  </div>
                </div>
              </div>
            )}

            {currentStep === 1 && (
              <div className="space-y-6">
                <h2 className="text-xl sm:text-2xl font-medium">Payment Method</h2>

                <div className="space-y-4">
                  {paymentMethods.map((method) => (
                    <label
                      key={method.id}
                      className={`block p-4 sm:p-6 border-2 rounded-lg cursor-pointer transition-all ${
                        selectedPayment === method.id
                          ? 'border-black bg-muted/30'
                          : 'border-border hover:border-black/50'
                      }`}
                    >
                      <input
                        type="radio"
                        name="payment"
                        checked={selectedPayment === method.id}
                        onChange={() => setSelectedPayment(method.id)}
                        className="hidden"
                      />
                      <div className="flex items-center gap-4">
                        <span className="text-3xl">{method.icon}</span>
                        <div className="flex-1">
                          <span className="font-medium">{method.name}</span>
                        </div>
                        {selectedPayment === method.id && (
                          <Check className="w-5 h-5 text-black" />
                        )}
                      </div>
                    </label>
                  ))}
                </div>

                {selectedPayment === 0 && (
                  <div className="space-y-4 p-6 bg-muted/30 rounded-lg mt-6">
                    <h3 className="font-medium">Card Details</h3>
                    <input
                      type="text"
                      placeholder="Card Number"
                      className="w-full px-4 py-3 border border-border rounded-lg"
                    />
                    <input
                      type="text"
                      placeholder="Cardholder Name"
                      className="w-full px-4 py-3 border border-border rounded-lg"
                    />
                    <div className="grid grid-cols-2 gap-4">
                      <input
                        type="text"
                        placeholder="MM/YY"
                        className="px-4 py-3 border border-border rounded-lg"
                      />
                      <input
                        type="text"
                        placeholder="CVV"
                        className="px-4 py-3 border border-border rounded-lg"
                      />
                    </div>
                    <label className="flex items-center gap-2">
                      <input type="checkbox" className="rounded" />
                      <span className="text-sm">Save card for future purchases</span>
                    </label>
                  </div>
                )}
              </div>
            )}

            {currentStep === 2 && (
              <div className="space-y-6">
                <h2 className="text-xl sm:text-2xl font-medium">Review Order</h2>

                <div className="p-6 bg-muted/30 rounded-lg space-y-4">
                  <div>
                    <h3 className="font-medium mb-2">Shipping Address</h3>
                    <p className="text-sm text-muted-foreground">{addresses[selectedAddress].address}</p>
                    <p className="text-sm text-muted-foreground">{addresses[selectedAddress].phone}</p>
                  </div>

                  <div className="border-t border-border pt-4">
                    <h3 className="font-medium mb-2">Payment Method</h3>
                    <p className="text-sm text-muted-foreground">{paymentMethods[selectedPayment].name}</p>
                  </div>
                </div>

                <div className="flex items-center gap-2 text-sm text-muted-foreground">
                  <input type="checkbox" className="rounded" id="terms" />
                  <label htmlFor="terms">
                    I agree to the <button className="text-primary hover:underline">Terms & Conditions</button> and{' '}
                    <button className="text-primary hover:underline">Privacy Policy</button>
                  </label>
                </div>
              </div>
            )}
          </div>

          {/* Right: Order Summary (40%) - Sticky */}
          <div className="flex-1 md:max-w-[40%]">
            <div className="md:sticky md:top-24">
              <div className="bg-muted/30 rounded-lg p-6 space-y-6">
                <h2 className="text-lg sm:text-xl font-medium">Order Summary</h2>

                {/* Cart Items */}
                <div className="space-y-3">
                  {cartItems.map((item) => (
                    <div key={item.id} className="flex gap-3">
                      <img src={item.image} alt={item.name} className="w-16 h-16 object-cover rounded-lg" />
                      <div className="flex-1 min-w-0">
                        <h4 className="text-sm font-medium truncate">{item.name}</h4>
                        <p className="text-xs text-muted-foreground">
                          Size: {item.size} • {item.color}
                        </p>
                        <p className="text-sm font-medium mt-1">${item.price.toFixed(2)}</p>
                      </div>
                      <span className="text-sm text-muted-foreground">×{item.qty}</span>
                    </div>
                  ))}
                </div>

                <div className="border-t border-border pt-4 space-y-3 text-sm">
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Subtotal</span>
                    <span>${subtotal.toFixed(2)}</span>
                  </div>
                  <div className="flex justify-between text-red-500">
                    <span>Discount</span>
                    <span>-${discount.toFixed(2)}</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Shipping</span>
                    <span>{delivery === 0 ? 'Free' : `$${delivery.toFixed(2)}`}</span>
                  </div>
                  <div className="pt-3 border-t border-border flex justify-between text-lg font-medium">
                    <span>Total</span>
                    <span>${total.toFixed(2)}</span>
                  </div>
                </div>

                <button
                  onClick={handleNext}
                  className="w-full bg-black text-white py-4 rounded-lg hover:bg-opacity-90 transition-all flex items-center justify-center gap-2"
                >
                  {currentStep === 2 ? (
                    <>
                      <Lock className="w-5 h-5" />
                      <span>Place Order</span>
                    </>
                  ) : (
                    'Continue'
                  )}
                </button>

                <p className="text-xs text-center text-muted-foreground">
                  🔒 Secure 256-bit SSL encryption
                </p>

                <div className="border-t border-border pt-4 space-y-2 text-sm">
                  <div className="flex items-center gap-2">
                    <span>✓</span>
                    <span>Free returns within 30 days</span>
                  </div>
                  <div className="flex items-center gap-2">
                    <span>✓</span>
                    <span>Estimated delivery: {shippingMethods[selectedShipping].time}</span>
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
          onClick={handleNext}
          className="w-full bg-black text-white py-4 rounded-lg text-base font-medium flex items-center justify-center gap-2"
        >
          {currentStep === 2 ? (
            <>
              <Lock className="w-5 h-5" />
              <span>Place Order • ${total.toFixed(2)}</span>
            </>
          ) : (
            'Continue'
          )}
        </button>
      </div>
    </div>
  );
}
