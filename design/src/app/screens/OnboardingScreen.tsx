import { useState } from 'react';
import { useNavigate } from 'react-router';
import { motion, AnimatePresence } from 'motion/react';
import { ChevronRight } from 'lucide-react';

const slides = [
  {
    title: "Discover Fashion",
    description: "Explore curated collections from top brands",
    image: "https://images.unsplash.com/photo-1483985988355-763728e1935b?w=800&q=80"
  },
  {
    title: "Try Before You Buy",
    description: "AI Virtual Try-On technology",
    image: "https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=800&q=80",
    highlight: "AI Virtual Try-On"
  },
  {
    title: "Your Size, Perfectly",
    description: "Smart sizing with AI measurement",
    image: "https://images.unsplash.com/photo-1445205170230-053b83016050?w=800&q=80"
  }
];

export default function OnboardingScreen() {
  const [currentSlide, setCurrentSlide] = useState(0);
  const navigate = useNavigate();

  const handleNext = () => {
    if (currentSlide < slides.length - 1) {
      setCurrentSlide(currentSlide + 1);
    } else {
      navigate('/login');
    }
  };

  const handleSkip = () => {
    navigate('/login');
  };

  return (
    <div className="size-full bg-white overflow-hidden">
      <AnimatePresence mode="wait">
        <motion.div
          key={currentSlide}
          initial={{ opacity: 0, x: 50 }}
          animate={{ opacity: 1, x: 0 }}
          exit={{ opacity: 0, x: -50 }}
          transition={{ duration: 0.5 }}
          className="size-full flex flex-col"
        >
          {/* Image Section */}
          <div className="relative h-[60%] w-full overflow-hidden">
            <img
              src={slides[currentSlide].image}
              alt={slides[currentSlide].title}
              className="w-full h-full object-cover"
            />
            <div className="absolute inset-0 bg-gradient-to-t from-white via-white/20 to-transparent" />
          </div>

          {/* Content Section */}
          <div className="flex-1 px-6 pt-8 pb-12 flex flex-col">
            <h2 className="text-3xl mb-3" style={{ fontFamily: 'Playfair Display, serif' }}>
              {slides[currentSlide].title}
            </h2>
            <p className="text-gray-600 text-lg mb-8">
              {slides[currentSlide].description}
            </p>

            {slides[currentSlide].highlight && (
              <div className="mb-8">
                <span className="inline-block bg-[#E8593C] text-white px-4 py-2 rounded-full text-sm">
                  {slides[currentSlide].highlight}
                </span>
              </div>
            )}

            {/* Dot Indicators */}
            <div className="flex gap-2 mb-8">
              {slides.map((_, index) => (
                <div
                  key={index}
                  className={`h-2 rounded-full transition-all ${
                    index === currentSlide ? 'w-8 bg-[#1A1A1A]' : 'w-2 bg-gray-300'
                  }`}
                />
              ))}
            </div>

            {/* Buttons */}
            <div className="mt-auto space-y-4">
              <button
                onClick={handleNext}
                className="w-full bg-[#1A1A1A] text-white py-4 rounded-xl flex items-center justify-center gap-2 hover:bg-black transition-colors"
              >
                {currentSlide === slides.length - 1 ? 'Get Started' : 'Continue'}
                <ChevronRight size={20} />
              </button>
              <button
                onClick={handleSkip}
                className="w-full text-gray-600 py-2"
              >
                I have an account
              </button>
            </div>
          </div>
        </motion.div>
      </AnimatePresence>
    </div>
  );
}
