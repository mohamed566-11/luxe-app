import { useState } from 'react';
import { useNavigate } from 'react-router';
import { ArrowLeft, ChevronRight } from 'lucide-react';

const quizQuestions = [
  {
    question: "What's your style vibe?",
    options: [
      { label: 'Minimalist', image: 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=400&q=80' },
      { label: 'Streetwear', image: 'https://images.unsplash.com/photo-1529139574466-a303027c1d8b?w=400&q=80' },
      { label: 'Elegant', image: 'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=400&q=80' },
      { label: 'Bohemian', image: 'https://images.unsplash.com/photo-1496747611176-843222e1e57c?w=400&q=80' }
    ]
  },
  {
    question: "Your go-to occasion?",
    options: [
      { label: 'Work', icon: '💼' },
      { label: 'Casual', icon: '👟' },
      { label: 'Events', icon: '🎉' },
      { label: 'Sport', icon: '⚽' }
    ]
  }
];

export default function AIStyleAdvisorScreen() {
  const [currentQuestion, setCurrentQuestion] = useState(0);
  const [showResults, setShowResults] = useState(false);
  const navigate = useNavigate();

  const handleNext = () => {
    if (currentQuestion < quizQuestions.length - 1) {
      setCurrentQuestion(currentQuestion + 1);
    } else {
      setShowResults(true);
    }
  };

  return (
    <div className="size-full bg-white overflow-auto">
      <div className="sticky top-0 z-10 bg-white border-b border-gray-200 px-4 py-3 flex items-center gap-3">
        <button onClick={() => navigate(-1)}>
          <ArrowLeft size={24} />
        </button>
        <h1 className="text-lg">AI Style Advisor</h1>
      </div>

      {!showResults ? (
        <div className="px-6 py-8">
          {/* Progress */}
          <div className="mb-8">
            <div className="flex justify-between text-sm text-gray-600 mb-2">
              <span>Question {currentQuestion + 1} of {quizQuestions.length}</span>
              <span>{Math.round(((currentQuestion + 1) / quizQuestions.length) * 100)}%</span>
            </div>
            <div className="h-2 bg-gray-200 rounded-full overflow-hidden">
              <div
                className="h-full bg-gradient-to-r from-purple-500 to-pink-500 transition-all duration-300"
                style={{ width: `${((currentQuestion + 1) / quizQuestions.length) * 100}%` }}
              />
            </div>
          </div>

          {/* Question */}
          <h2 className="text-2xl mb-8">{quizQuestions[currentQuestion].question}</h2>

          {/* Options */}
          <div className="grid grid-cols-2 gap-4 mb-8">
            {quizQuestions[currentQuestion].options.map((option, index) => (
              <button
                key={index}
                onClick={handleNext}
                className="relative rounded-2xl overflow-hidden border-2 border-gray-200 hover:border-purple-500 transition-colors group"
              >
                {option.image ? (
                  <>
                    <img src={option.image} alt={option.label} className="w-full aspect-[3/4] object-cover" />
                    <div className="absolute inset-0 bg-gradient-to-t from-black/60 to-transparent flex items-end p-4">
                      <span className="text-white font-medium">{option.label}</span>
                    </div>
                  </>
                ) : (
                  <div className="aspect-square flex flex-col items-center justify-center gap-3 p-6">
                    <span className="text-4xl">{option.icon}</span>
                    <span className="font-medium">{option.label}</span>
                  </div>
                )}
              </button>
            ))}
          </div>
        </div>
      ) : (
        <div className="px-6 py-8">
          {/* Style Profile */}
          <div className="bg-gradient-to-br from-purple-50 to-pink-50 rounded-3xl p-8 mb-6 text-center">
            <div className="w-20 h-20 bg-white rounded-full flex items-center justify-center mx-auto mb-4 shadow-lg">
              <span className="text-4xl">✨</span>
            </div>
            <h2 className="text-2xl mb-2">Your Style DNA</h2>
            <div className="inline-flex items-center gap-2 bg-white rounded-full px-6 py-3 shadow-sm">
              <span className="text-2xl">👔</span>
              <span className="text-lg font-medium">The Modern Minimalist</span>
            </div>
          </div>

          {/* Trait Bars */}
          <div className="bg-white rounded-2xl border border-gray-200 p-6 mb-6">
            <h3 className="font-medium mb-4">Your Style Traits</h3>
            <div className="space-y-4">
              <div>
                <div className="flex justify-between text-sm mb-2">
                  <span>Classic</span>
                  <span>Trendy</span>
                </div>
                <div className="h-2 bg-gray-200 rounded-full overflow-hidden">
                  <div className="h-full bg-purple-500 w-3/4" />
                </div>
              </div>
              <div>
                <div className="flex justify-between text-sm mb-2">
                  <span>Casual</span>
                  <span>Formal</span>
                </div>
                <div className="h-2 bg-gray-200 rounded-full overflow-hidden">
                  <div className="h-full bg-purple-500 w-1/2" />
                </div>
              </div>
              <div>
                <div className="flex justify-between text-sm mb-2">
                  <span>Bold</span>
                  <span>Subtle</span>
                </div>
                <div className="h-2 bg-gray-200 rounded-full overflow-hidden">
                  <div className="h-full bg-purple-500 w-2/3" />
                </div>
              </div>
            </div>
            <button
              onClick={() => setShowResults(false)}
              className="w-full mt-4 text-sm text-purple-600"
            >
              Edit Profile
            </button>
          </div>

          {/* Outfit of the Day */}
          <div className="bg-white rounded-2xl border border-gray-200 p-6 mb-6">
            <div className="flex items-center justify-between mb-4">
              <div>
                <h3 className="font-medium mb-1">Today's Outfit</h3>
                <div className="text-sm text-gray-600 flex items-center gap-1">
                  <span>☀️ 24°C</span>
                  <span>•</span>
                  <span>Sunny</span>
                </div>
              </div>
              <button className="text-sm text-purple-600">Change</button>
            </div>
            <img
              src="https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=800&q=80"
              alt="Outfit"
              className="w-full aspect-square object-cover rounded-xl mb-4"
            />
            <div className="grid grid-cols-3 gap-3">
              <div className="aspect-square bg-gray-100 rounded-lg overflow-hidden">
                <img src="https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=200&q=80" alt="" className="w-full h-full object-cover" />
              </div>
              <div className="aspect-square bg-gray-100 rounded-lg overflow-hidden">
                <img src="https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=200&q=80" alt="" className="w-full h-full object-cover" />
              </div>
              <div className="aspect-square bg-gray-100 rounded-lg overflow-hidden">
                <img src="https://images.unsplash.com/photo-1549298916-b41d501d3772?w=200&q=80" alt="" className="w-full h-full object-cover" />
              </div>
            </div>
            <div className="mt-4 flex items-center justify-between">
              <span className="text-sm text-gray-600">Total: EGP 3,599</span>
              <button className="bg-purple-600 text-white px-6 py-2 rounded-full text-sm hover:bg-purple-700 transition-colors">
                Add All to Cart
              </button>
            </div>
          </div>

          <button
            onClick={() => navigate('/virtual-wardrobe')}
            className="w-full bg-gradient-to-r from-purple-600 to-pink-600 text-white py-4 rounded-xl flex items-center justify-center gap-2 hover:opacity-90 transition-opacity"
          >
            <span>Open My Wardrobe</span>
            <ChevronRight size={20} />
          </button>
        </div>
      )}
    </div>
  );
}
