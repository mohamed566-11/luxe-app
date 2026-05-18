import { useState } from 'react';
import { useNavigate } from 'react-router';
import { ArrowLeft, Camera, Image as ImageIcon, Share2, ShoppingCart } from 'lucide-react';
import { motion } from 'motion/react';

type ViewState = 'select' | 'camera' | 'processing' | 'result';

export default function AITryOnScreen() {
  const [viewState, setViewState] = useState<ViewState>('select');
  const [progress, setProgress] = useState(0);
  const navigate = useNavigate();

  const handleCapture = () => {
    setViewState('processing');
    let prog = 0;
    const interval = setInterval(() => {
      prog += 12.5;
      setProgress(prog);
      if (prog >= 100) {
        clearInterval(interval);
        setTimeout(() => setViewState('result'), 500);
      }
    }, 1000);
  };

  return (
    <div className="size-full bg-black overflow-hidden">
      {/* Header */}
      <div className="relative z-10 flex items-center justify-between p-4 bg-gradient-to-b from-black/80 to-transparent">
        <button onClick={() => navigate(-1)} className="w-10 h-10 bg-white/10 backdrop-blur-sm rounded-full flex items-center justify-center">
          <ArrowLeft size={20} className="text-white" />
        </button>
        <h1 className="text-white text-lg">AI Virtual Try-On</h1>
        <div className="w-10" />
      </div>

      {viewState === 'select' && (
        <div className="absolute inset-0 flex flex-col items-center justify-center px-6">
          <motion.div
            initial={{ scale: 0.9, opacity: 0 }}
            animate={{ scale: 1, opacity: 1 }}
            className="text-center mb-12"
          >
            <div className="w-24 h-24 mx-auto mb-6 bg-gradient-to-br from-[#E8593C] to-[#d14b2f] rounded-full flex items-center justify-center">
              <svg className="w-12 h-12 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M5 3v4M3 5h4M6 17v4m-2-2h4m5-16l2.286 6.857L21 12l-5.714 2.143L13 21l-2.286-6.857L5 12l5.714-2.143L13 3z" />
              </svg>
            </div>
            <h2 className="text-white text-2xl mb-3">Try Before You Buy</h2>
            <p className="text-gray-400 text-sm">See how clothes look on you instantly with AI</p>
          </motion.div>

          <div className="w-full max-w-md space-y-4">
            <motion.button
              initial={{ y: 20, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ delay: 0.1 }}
              onClick={() => setViewState('camera')}
              className="w-full bg-[#E8593C] text-white py-5 rounded-2xl flex items-center justify-center gap-3 hover:bg-[#d14b2f] transition-colors"
            >
              <Camera size={24} />
              <span className="text-lg">Live Camera</span>
            </motion.button>

            <motion.button
              initial={{ y: 20, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ delay: 0.2 }}
              onClick={handleCapture}
              className="w-full bg-white/10 backdrop-blur-sm text-white py-5 rounded-2xl flex items-center justify-center gap-3 border border-white/20 hover:bg-white/20 transition-colors"
            >
              <ImageIcon size={24} />
              <span className="text-lg">Upload Photo</span>
            </motion.button>
          </div>

          <motion.p
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.3 }}
            className="text-gray-500 text-xs mt-8 text-center max-w-sm"
          >
            🔒 Photos processed locally, never stored
          </motion.p>
        </div>
      )}

      {viewState === 'camera' && (
        <div className="absolute inset-0 flex flex-col">
          <div className="flex-1 relative bg-gradient-to-br from-gray-900 to-gray-800">
            {/* Camera Viewfinder Simulation */}
            <div className="absolute inset-0 flex items-center justify-center">
              <div className="relative">
                <div className="w-64 h-96 border-2 border-[#E8593C] rounded-lg relative">
                  {/* Corner Markers */}
                  <div className="absolute top-0 left-0 w-8 h-8 border-t-4 border-l-4 border-[#E8593C]" />
                  <div className="absolute top-0 right-0 w-8 h-8 border-t-4 border-r-4 border-[#E8593C]" />
                  <div className="absolute bottom-0 left-0 w-8 h-8 border-b-4 border-l-4 border-[#E8593C]" />
                  <div className="absolute bottom-0 right-0 w-8 h-8 border-b-4 border-r-4 border-[#E8593C]" />

                  {/* Body Keypoints */}
                  <div className="absolute top-1/4 left-1/2 transform -translate-x-1/2">
                    <div className="w-3 h-3 bg-[#E8593C] rounded-full animate-pulse" />
                  </div>
                  <div className="absolute top-1/3 left-1/4">
                    <div className="w-3 h-3 bg-[#E8593C] rounded-full animate-pulse" style={{ animationDelay: '0.1s' }} />
                  </div>
                  <div className="absolute top-1/3 right-1/4">
                    <div className="w-3 h-3 bg-[#E8593C] rounded-full animate-pulse" style={{ animationDelay: '0.2s' }} />
                  </div>
                </div>
              </div>
            </div>

            <div className="absolute bottom-32 left-0 right-0 text-center">
              <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                className="bg-black/50 backdrop-blur-sm text-white px-4 py-2 rounded-full inline-block"
              >
                Stand straight, 2 meters from phone
              </motion.div>
            </div>
          </div>

          {/* Controls */}
          <div className="bg-black/90 backdrop-blur-sm p-8">
            <button
              onClick={handleCapture}
              className="w-20 h-20 bg-[#E8593C] rounded-full mx-auto flex items-center justify-center shadow-lg hover:scale-105 transition-transform"
            >
              <div className="w-16 h-16 border-4 border-white rounded-full" />
            </button>
          </div>
        </div>
      )}

      {viewState === 'processing' && (
        <div className="absolute inset-0 flex flex-col items-center justify-center px-6 bg-gradient-to-br from-gray-900 to-black">
          <motion.div
            initial={{ scale: 0.8, opacity: 0 }}
            animate={{ scale: 1, opacity: 1 }}
            className="text-center"
          >
            {/* AI Processing Animation */}
            <div className="relative w-64 h-64 mx-auto mb-8">
              <motion.div
                animate={{ rotate: 360 }}
                transition={{ duration: 3, repeat: Infinity, ease: "linear" }}
                className="absolute inset-0 border-t-4 border-[#E8593C] rounded-full"
              />
              <motion.div
                animate={{ rotate: -360 }}
                transition={{ duration: 2, repeat: Infinity, ease: "linear" }}
                className="absolute inset-8 border-r-4 border-purple-500 rounded-full"
              />
              <div className="absolute inset-0 flex items-center justify-center">
                <div className="text-center">
                  <div className="text-6xl mb-2">✨</div>
                  <div className="text-white text-2xl mb-2">{progress}%</div>
                </div>
              </div>
            </div>

            <motion.h3
              animate={{ opacity: [0.5, 1, 0.5] }}
              transition={{ duration: 2, repeat: Infinity }}
              className="text-white text-xl mb-2"
            >
              AI is styling you...
            </motion.h3>

            <div className="space-y-2 text-[#E8593C] text-sm">
              {progress >= 0 && <motion.p initial={{ opacity: 0 }} animate={{ opacity: 1 }}>Analyzing body shape...</motion.p>}
              {progress >= 30 && <motion.p initial={{ opacity: 0 }} animate={{ opacity: 1 }}>Placing garment...</motion.p>}
              {progress >= 70 && <motion.p initial={{ opacity: 0 }} animate={{ opacity: 1 }}>Finalizing...</motion.p>}
            </div>

            <p className="text-gray-500 text-xs mt-6">~{Math.ceil((100 - progress) / 12.5)} seconds remaining</p>
          </motion.div>
        </div>
      )}

      {viewState === 'result' && (
        <div className="absolute inset-0 flex flex-col bg-black">
          <div className="flex-1 relative overflow-hidden">
            {/* Before/After Slider */}
            <div className="absolute inset-0 grid grid-cols-2">
              <div className="relative">
                <img
                  src="https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=600&q=80"
                  alt="Before"
                  className="w-full h-full object-cover"
                />
                <div className="absolute top-4 left-4 bg-black/70 text-white px-3 py-1 rounded-full text-sm">
                  Before
                </div>
              </div>
              <div className="relative">
                <img
                  src="https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=600&q=80"
                  alt="After"
                  className="w-full h-full object-cover"
                />
                <div className="absolute top-4 right-4 bg-[#E8593C] text-white px-3 py-1 rounded-full text-sm">
                  After
                </div>
              </div>
            </div>

            {/* Slider Handle */}
            <div className="absolute inset-y-0 left-1/2 transform -translate-x-1/2 w-1 bg-white z-10" />
            <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-10 h-10 bg-white rounded-full shadow-lg z-10 flex items-center justify-center">
              <div className="flex gap-1">
                <div className="w-0.5 h-4 bg-gray-400" />
                <div className="w-0.5 h-4 bg-gray-400" />
              </div>
            </div>

            {/* Size Recommendation */}
            <div className="absolute bottom-4 left-4 right-4 bg-white/95 backdrop-blur-sm rounded-2xl p-4">
              <div className="flex items-center gap-2 mb-2">
                <div className="w-8 h-8 bg-green-100 rounded-full flex items-center justify-center">
                  ✓
                </div>
                <span className="font-medium">Great Fit!</span>
              </div>
              <p className="text-sm text-gray-600 mb-3">Based on your try-on, we recommend Size M</p>
              <div className="grid grid-cols-3 gap-2 text-xs">
                <div>
                  <span className="text-gray-500">Length:</span>
                  <div className="font-medium">Perfect</div>
                </div>
                <div>
                  <span className="text-gray-500">Chest:</span>
                  <div className="font-medium">Fitted</div>
                </div>
                <div>
                  <span className="text-gray-500">Hip:</span>
                  <div className="font-medium">True</div>
                </div>
              </div>
            </div>
          </div>

          {/* Actions */}
          <div className="bg-black/95 backdrop-blur-sm p-4 space-y-3">
            <div className="flex gap-3">
              <button className="flex-1 py-3 bg-white/10 text-white rounded-xl flex items-center justify-center gap-2 border border-white/20">
                <Share2 size={18} />
                Share
              </button>
              <button
                onClick={() => navigate('/virtual-wardrobe')}
                className="flex-1 py-3 bg-white/10 text-white rounded-xl flex items-center justify-center gap-2 border border-white/20"
              >
                Save to Wardrobe
              </button>
            </div>
            <div className="flex gap-3">
              <button
                onClick={() => navigate('/cart')}
                className="flex-1 py-4 bg-[#E8593C] text-white rounded-xl flex items-center justify-center gap-2 hover:bg-[#d14b2f] transition-colors"
              >
                <ShoppingCart size={20} />
                Add to Cart
              </button>
              <button
                onClick={() => setViewState('select')}
                className="py-4 px-6 bg-white/10 text-white rounded-xl border border-white/20"
              >
                Try Another
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
