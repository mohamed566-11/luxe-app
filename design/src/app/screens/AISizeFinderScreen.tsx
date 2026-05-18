import { useState } from 'react';
import { useNavigate } from 'react-router';
import { ArrowLeft, Camera, Check } from 'lucide-react';
import { motion } from 'motion/react';

type Step = 'intro' | 'guide' | 'scanning' | 'results';

export default function AISizeFinderScreen() {
  const [step, setStep] = useState<Step>('intro');
  const [progress, setProgress] = useState(0);
  const navigate = useNavigate();

  const handleStart = () => {
    setStep('guide');
  };

  const handleScan = () => {
    setStep('scanning');
    let prog = 0;
    const interval = setInterval(() => {
      prog += 15;
      setProgress(prog);
      if (prog >= 100) {
        clearInterval(interval);
        setTimeout(() => setStep('results'), 500);
      }
    }, 500);
  };

  return (
    <div className="size-full bg-white overflow-auto">
      <div className="sticky top-0 z-10 bg-white border-b border-gray-200 px-4 py-3 flex items-center gap-3">
        <button onClick={() => navigate(-1)}>
          <ArrowLeft size={24} />
        </button>
        <h1 className="text-lg">AI Size Finder</h1>
      </div>

      {step === 'intro' && (
        <div className="px-6 py-8 flex flex-col items-center text-center">
          <motion.div
            initial={{ scale: 0.8, opacity: 0 }}
            animate={{ scale: 1, opacity: 1 }}
            className="mb-8"
          >
            <div className="w-64 h-64 mx-auto mb-6 bg-teal-50 rounded-3xl flex items-center justify-center">
              <svg className="w-32 h-32 text-teal-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={1.5} d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z" />
              </svg>
            </div>
          </motion.div>

          <h2 className="text-2xl mb-3">Find Your Perfect Size</h2>
          <p className="text-gray-600 mb-8">
            Take 2 quick photos and our AI measures you instantly
          </p>

          <div className="w-full max-w-md mb-8 space-y-4 text-left">
            <div className="flex items-start gap-3 p-4 bg-gray-50 rounded-xl">
              <div className="w-8 h-8 bg-teal-500 text-white rounded-full flex items-center justify-center shrink-0">1</div>
              <div>
                <div className="font-medium mb-1">Stand against wall</div>
                <div className="text-sm text-gray-600">Find a plain wall with good lighting</div>
              </div>
            </div>
            <div className="flex items-start gap-3 p-4 bg-gray-50 rounded-xl">
              <div className="w-8 h-8 bg-teal-500 text-white rounded-full flex items-center justify-center shrink-0">2</div>
              <div>
                <div className="font-medium mb-1">Take front photo</div>
                <div className="text-sm text-gray-600">Phone at chest height, arms by your sides</div>
              </div>
            </div>
            <div className="flex items-start gap-3 p-4 bg-gray-50 rounded-xl">
              <div className="w-8 h-8 bg-teal-500 text-white rounded-full flex items-center justify-center shrink-0">3</div>
              <div>
                <div className="font-medium mb-1">Get measurements</div>
                <div className="text-sm text-gray-600">AI analyzes and provides size recommendations</div>
              </div>
            </div>
          </div>

          <div className="w-full max-w-md mb-4">
            <button
              onClick={handleStart}
              className="w-full bg-teal-500 text-white py-4 rounded-xl hover:bg-teal-600 transition-colors"
            >
              Start Measuring
            </button>
          </div>

          <p className="text-xs text-gray-500">
            🔒 Photos processed locally, never stored
          </p>
        </div>
      )}

      {step === 'guide' && (
        <div className="p-6 flex flex-col items-center">
          <div className="w-full max-w-md mb-6">
            <div className="bg-teal-50 rounded-2xl p-6 mb-6">
              <div className="text-center mb-4">
                <Camera size={48} className="mx-auto text-teal-500 mb-2" />
                <h3 className="text-lg font-medium">Position Guide</h3>
              </div>
              <div className="space-y-3 text-sm">
                <label className="flex items-center gap-2">
                  <input type="checkbox" defaultChecked className="rounded" />
                  <span>Wear fitted clothes</span>
                </label>
                <label className="flex items-center gap-2">
                  <input type="checkbox" defaultChecked className="rounded" />
                  <span>Stand against plain wall</span>
                </label>
                <label className="flex items-center gap-2">
                  <input type="checkbox" defaultChecked className="rounded" />
                  <span>Phone at chest height</span>
                </label>
              </div>
            </div>

            <div className="relative h-96 bg-gradient-to-br from-gray-100 to-gray-200 rounded-2xl flex items-center justify-center mb-6">
              <div className="relative">
                <div className="w-48 h-80 border-4 border-dashed border-teal-500 rounded-lg" />
                <div className="absolute top-1/4 left-1/2 transform -translate-x-1/2 -translate-y-1/2 text-teal-500 text-sm">
                  Chest Height
                </div>
                <div className="absolute bottom-4 left-1/2 transform -translate-x-1/2 text-gray-500 text-sm">
                  Stand Here
                </div>
              </div>
            </div>

            <button
              onClick={handleScan}
              className="w-full bg-teal-500 text-white py-4 rounded-xl hover:bg-teal-600 transition-colors"
            >
              Take Front Photo
            </button>
          </div>
        </div>
      )}

      {step === 'scanning' && (
        <div className="h-full flex flex-col items-center justify-center px-6">
          <motion.div
            initial={{ scale: 0.8, opacity: 0 }}
            animate={{ scale: 1, opacity: 1 }}
            className="text-center"
          >
            <div className="relative w-64 h-96 mx-auto mb-8">
              <svg className="w-full h-full text-teal-500" viewBox="0 0 200 300" fill="none">
                <motion.path
                  d="M100 50 L100 250"
                  stroke="currentColor"
                  strokeWidth="2"
                  strokeDasharray="4 4"
                  initial={{ pathLength: 0 }}
                  animate={{ pathLength: 1 }}
                  transition={{ duration: 2, repeat: Infinity }}
                />
                <motion.line
                  x1="60" y1={80 + (progress * 1.7)}
                  x2="140" y2={80 + (progress * 1.7)}
                  stroke="currentColor"
                  strokeWidth="3"
                  animate={{ opacity: [1, 0.5, 1] }}
                  transition={{ duration: 1, repeat: Infinity }}
                />
              </svg>
              <motion.div
                animate={{ y: [0, 10, 0] }}
                transition={{ duration: 1.5, repeat: Infinity }}
                className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 text-4xl"
              >
                📏
              </motion.div>
            </div>

            <motion.h3
              animate={{ opacity: [0.5, 1, 0.5] }}
              transition={{ duration: 2, repeat: Infinity }}
              className="text-xl mb-2"
            >
              Scanning... {progress}%
            </motion.h3>

            <div className="space-y-1 text-sm text-teal-600 mb-4">
              {progress >= 0 && <p>Detecting body outline...</p>}
              {progress >= 30 && <p>Measuring height...</p>}
              {progress >= 60 && <p>Calculating proportions...</p>}
            </div>

            <div className="w-64 h-2 bg-gray-200 rounded-full overflow-hidden mx-auto">
              <motion.div
                className="h-full bg-teal-500"
                initial={{ width: 0 }}
                animate={{ width: `${progress}%` }}
                transition={{ duration: 0.3 }}
              />
            </div>
          </motion.div>
        </div>
      )}

      {step === 'results' && (
        <div className="px-6 py-8">
          <motion.div
            initial={{ scale: 0.9, opacity: 0 }}
            animate={{ scale: 1, opacity: 1 }}
          >
            <div className="bg-gradient-to-br from-teal-50 to-teal-100 rounded-3xl p-8 mb-6 text-center">
              <div className="w-16 h-16 bg-white rounded-full flex items-center justify-center mx-auto mb-4 shadow-lg">
                <Check size={32} className="text-teal-500" />
              </div>
              <h2 className="text-2xl mb-2">Measurements Complete!</h2>
              <p className="text-gray-600 text-sm">97% accuracy</p>
            </div>

            <div className="bg-white rounded-2xl border border-gray-200 p-6 mb-6">
              <div className="flex items-center justify-center mb-6">
                <svg className="w-32 h-48" viewBox="0 0 100 150" fill="none">
                  <ellipse cx="50" cy="25" rx="15" ry="20" fill="#E5E7EB" />
                  <rect x="35" y="45" width="30" height="40" rx="5" fill="#E5E7EB" />
                  <rect x="35" y="85" width="30" height="50" rx="5" fill="#E5E7EB" />

                  <line x1="70" y1="55" x2="90" y2="55" stroke="#10B981" strokeWidth="2" />
                  <text x="92" y="58" fontSize="8" fill="#10B981">92 cm</text>

                  <line x1="70" y1="75" x2="90" y2="75" stroke="#10B981" strokeWidth="2" />
                  <text x="92" y="78" fontSize="8" fill="#10B981">76 cm</text>

                  <line x1="70" y1="95" x2="90" y2="95" stroke="#10B981" strokeWidth="2" />
                  <text x="92" y="98" fontSize="8" fill="#10B981">98 cm</text>

                  <line x1="10" y1="25" x2="10" y2="135" stroke="#10B981" strokeWidth="2" strokeDasharray="2 2" />
                  <text x="3" y="80" fontSize="8" fill="#10B981">172 cm</text>
                </svg>
              </div>

              <div className="grid grid-cols-2 gap-4 mb-6">
                <div className="bg-gray-50 rounded-xl p-4">
                  <div className="text-sm text-gray-500 mb-1">Height</div>
                  <div className="text-2xl font-medium">172 cm</div>
                </div>
                <div className="bg-gray-50 rounded-xl p-4">
                  <div className="text-sm text-gray-500 mb-1">Chest</div>
                  <div className="text-2xl font-medium">92 cm</div>
                </div>
                <div className="bg-gray-50 rounded-xl p-4">
                  <div className="text-sm text-gray-500 mb-1">Waist</div>
                  <div className="text-2xl font-medium">76 cm</div>
                </div>
                <div className="bg-gray-50 rounded-xl p-4">
                  <div className="text-sm text-gray-500 mb-1">Hips</div>
                  <div className="text-2xl font-medium">98 cm</div>
                </div>
              </div>
            </div>

            <div className="bg-white rounded-2xl border border-gray-200 p-6 mb-6">
              <h3 className="font-medium mb-4">Size Recommendation</h3>
              <div className="space-y-3">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <img src="https://logo.clearbit.com/zara.com" alt="Zara" className="w-8 h-8 rounded" />
                    <span>Zara</span>
                  </div>
                  <span className="text-lg font-medium">M</span>
                </div>
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <img src="https://logo.clearbit.com/hm.com" alt="H&M" className="w-8 h-8 rounded" />
                    <span>H&M</span>
                  </div>
                  <span className="text-lg font-medium">L</span>
                </div>
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <img src="https://logo.clearbit.com/nike.com" alt="Nike" className="w-8 h-8 rounded" />
                    <span>Nike</span>
                  </div>
                  <span className="text-lg font-medium">M</span>
                </div>
              </div>
            </div>

            <button
              onClick={() => navigate('/profile')}
              className="w-full bg-teal-500 text-white py-4 rounded-xl hover:bg-teal-600 transition-colors"
            >
              Save to Profile
            </button>
          </motion.div>
        </div>
      )}
    </div>
  );
}
