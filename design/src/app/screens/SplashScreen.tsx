import { useEffect } from 'react';
import { useNavigate } from 'react-router';
import { motion } from 'motion/react';

export default function SplashScreen() {
  const navigate = useNavigate();

  useEffect(() => {
    const timer = setTimeout(() => {
      navigate('/onboarding');
    }, 3000);
    return () => clearTimeout(timer);
  }, [navigate]);

  return (
    <div className="size-full bg-[#0A0A0A] flex flex-col items-center justify-center">
      <motion.div
        initial={{ opacity: 0, scale: 0.8 }}
        animate={{ opacity: 1, scale: 1 }}
        transition={{ duration: 1, ease: "easeOut" }}
        className="text-center"
      >
        <h1 className="text-white text-6xl mb-4" style={{ fontFamily: 'Playfair Display, serif' }}>
          LUXE
        </h1>
        <p className="text-gray-400 text-lg tracking-wide">Wear Your Story</p>
      </motion.div>

      <div className="absolute bottom-12 left-0 right-0">
        <div className="w-48 h-1 bg-gray-800 mx-auto rounded-full overflow-hidden">
          <motion.div
            initial={{ width: 0 }}
            animate={{ width: '100%' }}
            transition={{ duration: 3, ease: "linear" }}
            className="h-full bg-[#E8593C]"
          />
        </div>
      </div>
    </div>
  );
}
