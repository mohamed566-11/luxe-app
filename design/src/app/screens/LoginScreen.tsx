import { useState } from 'react';
import { useNavigate } from 'react-router';
import { Eye, EyeOff, Mail, Lock } from 'lucide-react';

export default function LoginScreen() {
  const [activeTab, setActiveTab] = useState<'login' | 'register'>('login');
  const [showPassword, setShowPassword] = useState(false);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const navigate = useNavigate();

  const handleLogin = (e: React.FormEvent) => {
    e.preventDefault();
    navigate('/home');
  };

  return (
    <div className="size-full overflow-auto bg-white">
      {/* Header Image */}
      <div className="relative h-[35vh] md:h-[40vh] w-full">
        <img
          src="https://images.unsplash.com/photo-1469334031218-e382a71b716b?w=800&q=80"
          alt="Fashion"
          className="w-full h-full object-cover"
        />
        <div className="absolute inset-0 bg-gradient-to-b from-transparent to-white" />

        <div className="absolute bottom-6 left-0 right-0 text-center">
          <h1 className="text-4xl sm:text-5xl md:text-6xl">FASHION</h1>
        </div>
      </div>

      <div className="max-w-md mx-auto px-6 pb-8">
        {/* Tab Switcher */}
        <div className="flex bg-gray-100 rounded-full p-1 mb-8">
          <button
            onClick={() => setActiveTab('login')}
            className={`flex-1 py-3 rounded-full transition-all ${
              activeTab === 'login' ? 'bg-white shadow-sm' : 'text-gray-600'
            }`}
          >
            Login
          </button>
          <button
            onClick={() => setActiveTab('register')}
            className={`flex-1 py-3 rounded-full transition-all ${
              activeTab === 'register' ? 'bg-white shadow-sm' : 'text-gray-600'
            }`}
          >
            Register
          </button>
        </div>

        {activeTab === 'login' ? (
          <form onSubmit={handleLogin} className="space-y-4">
            {/* Email Input */}
            <div className="relative">
              <Mail className="absolute left-4 top-4 text-gray-400" size={20} />
              <input
                type="email"
                placeholder="Email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                className="w-full pl-12 pr-4 py-4 border border-gray-300 rounded-xl focus:outline-none focus:border-gray-900 transition-colors"
              />
            </div>

            {/* Password Input */}
            <div className="relative">
              <Lock className="absolute left-4 top-4 text-gray-400" size={20} />
              <input
                type={showPassword ? 'text' : 'password'}
                placeholder="Password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                className="w-full pl-12 pr-12 py-4 border border-gray-300 rounded-xl focus:outline-none focus:border-gray-900 transition-colors"
              />
              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                className="absolute right-4 top-4 text-gray-400"
              >
                {showPassword ? <EyeOff size={20} /> : <Eye size={20} />}
              </button>
            </div>

            {/* Remember Me & Forgot Password */}
            <div className="flex items-center justify-between">
              <label className="flex items-center gap-2">
                <input type="checkbox" className="rounded" />
                <span className="text-sm text-gray-600">Remember me</span>
              </label>
              <button type="button" className="text-sm text-gray-900">
                Forgot Password?
              </button>
            </div>

            {/* Login Button */}
            <button
              type="submit"
              className="w-full bg-[#1A1A1A] text-white py-4 rounded-xl hover:bg-black transition-colors"
            >
              Login
            </button>

            {/* Divider */}
            <div className="relative my-6">
              <div className="absolute inset-0 flex items-center">
                <div className="w-full border-t border-gray-300" />
              </div>
              <div className="relative flex justify-center text-sm">
                <span className="px-4 bg-white text-gray-500">or continue with</span>
              </div>
            </div>

            {/* Social Login */}
            <div className="flex gap-4">
              <button type="button" className="flex-1 border border-gray-300 rounded-xl py-3 flex items-center justify-center hover:bg-gray-50 transition-colors">
                <img src="https://www.google.com/favicon.ico" alt="Google" className="w-5 h-5" />
              </button>
              <button type="button" className="flex-1 border border-gray-300 rounded-xl py-3 flex items-center justify-center hover:bg-gray-50 transition-colors">
                <svg className="w-5 h-5" viewBox="0 0 24 24" fill="currentColor">
                  <path d="M16.365 1.43c0 1.14-.493 2.27-1.177 3.08-.744.9-1.99 1.57-2.987 1.57-.12 0-.23-.02-.3-.03-.01-.06-.04-.22-.04-.39 0-1.15.572-2.27 1.206-2.98.804-.94 2.142-1.64 3.248-1.68.03.13.05.28.05.43zm4.565 15.71c-.03.07-.463 1.58-1.518 3.12-.945 1.34-1.94 2.71-3.43 2.71-1.517 0-1.9-.88-3.63-.88-1.698 0-2.302.91-3.67.91-1.377 0-2.332-1.26-3.428-2.8-1.287-1.82-2.323-4.63-2.323-7.28 0-4.28 2.797-6.55 5.552-6.55 1.448 0 2.675.95 3.6.95.865 0 2.222-1.01 3.902-1.01.613 0 2.886.06 4.374 2.19-.13.09-2.383 1.37-2.383 4.19 0 3.26 2.854 4.42 2.957 4.45z"/>
                </svg>
              </button>
              <button type="button" className="flex-1 border border-gray-300 rounded-xl py-3 flex items-center justify-center hover:bg-gray-50 transition-colors">
                <svg className="w-5 h-5" fill="currentColor" viewBox="0 0 24 24">
                  <path d="M24 12.073c0-6.627-5.373-12-12-12s-12 5.373-12 12c0 5.99 4.388 10.954 10.125 11.854v-8.385H7.078v-3.47h3.047V9.43c0-3.007 1.792-4.669 4.533-4.669 1.312 0 2.686.235 2.686.235v2.953H15.83c-1.491 0-1.956.925-1.956 1.874v2.25h3.328l-.532 3.47h-2.796v8.385C19.612 23.027 24 18.062 24 12.073z"/>
                </svg>
              </button>
            </div>

            {/* Biometric Login */}
            <button
              type="button"
              className="w-full border border-gray-300 rounded-xl py-3 flex items-center justify-center gap-2 hover:bg-gray-50 transition-colors"
            >
              <Fingerprint size={20} />
              <span>Use Biometric Login</span>
            </button>
          </form>
        ) : (
          <form onSubmit={handleLogin} className="space-y-4">
            <input
              type="text"
              placeholder="Full Name"
              className="w-full px-4 py-4 border border-gray-300 rounded-xl focus:outline-none focus:border-gray-900"
            />
            <input
              type="email"
              placeholder="Email"
              className="w-full px-4 py-4 border border-gray-300 rounded-xl focus:outline-none focus:border-gray-900"
            />
            <div className="flex gap-2">
              <select className="px-4 py-4 border border-gray-300 rounded-xl focus:outline-none focus:border-gray-900">
                <option>🇪🇬 +20</option>
                <option>🇺🇸 +1</option>
                <option>🇬🇧 +44</option>
              </select>
              <input
                type="tel"
                placeholder="Phone Number"
                className="flex-1 px-4 py-4 border border-gray-300 rounded-xl focus:outline-none focus:border-gray-900"
              />
            </div>
            <div className="relative">
              <input
                type="password"
                placeholder="Password"
                className="w-full px-4 py-4 border border-gray-300 rounded-xl focus:outline-none focus:border-gray-900"
              />
              <div className="mt-2 h-1 bg-gray-200 rounded-full overflow-hidden">
                <div className="h-full w-1/3 bg-orange-500 transition-all" />
              </div>
              <p className="text-xs text-gray-500 mt-1">Weak</p>
            </div>
            <input
              type="password"
              placeholder="Confirm Password"
              className="w-full px-4 py-4 border border-gray-300 rounded-xl focus:outline-none focus:border-gray-900"
            />
            <label className="flex items-start gap-2">
              <input type="checkbox" className="mt-1 rounded" />
              <span className="text-sm text-gray-600">
                I agree to the <a href="#" className="text-gray-900 underline">Terms & Conditions</a>
              </span>
            </label>
            <button
              type="submit"
              className="w-full bg-[#1A1A1A] text-white py-4 rounded-xl hover:bg-black transition-colors"
            >
              Create Account
            </button>
          </form>
        )}
      </div>
    </div>
  );
}
