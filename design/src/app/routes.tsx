import { createBrowserRouter } from 'react-router';
import Layout from './components/Layout';
import SplashScreen from './screens/SplashScreen';
import OnboardingScreen from './screens/OnboardingScreen';
import LoginScreen from './screens/LoginScreen';
import HomeScreen from './screens/HomeScreen';
import SearchScreen from './screens/SearchScreen';
import CategoryScreen from './screens/CategoryScreen';
import ProductDetailScreen from './screens/ProductDetailScreen';
import AITryOnScreen from './screens/AITryOnScreen';
import AISizeFinderScreen from './screens/AISizeFinderScreen';
import AIStyleAdvisorScreen from './screens/AIStyleAdvisorScreen';
import VirtualWardrobeScreen from './screens/VirtualWardrobeScreen';
import CartScreen from './screens/CartScreen';
import CheckoutScreen from './screens/CheckoutScreen';
import OrderConfirmationScreen from './screens/OrderConfirmationScreen';
import ProfileScreen from './screens/ProfileScreen';
import WishlistScreen from './screens/WishlistScreen';
import NotificationsScreen from './screens/NotificationsScreen';

export const router = createBrowserRouter([
  {
    path: '/',
    element: <SplashScreen />,
  },
  {
    path: '/onboarding',
    element: <OnboardingScreen />,
  },
  {
    path: '/login',
    element: <LoginScreen />,
  },
  {
    element: <Layout />,
    children: [
      {
        path: '/home',
        element: <HomeScreen />,
      },
      {
        path: '/search',
        element: <SearchScreen />,
      },
      {
        path: '/category/:id',
        element: <CategoryScreen />,
      },
      {
        path: '/product/:id',
        element: <ProductDetailScreen />,
      },
      {
        path: '/ai-tryon',
        element: <AITryOnScreen />,
      },
      {
        path: '/ai-size-finder',
        element: <AISizeFinderScreen />,
      },
      {
        path: '/ai-style-advisor',
        element: <AIStyleAdvisorScreen />,
      },
      {
        path: '/virtual-wardrobe',
        element: <VirtualWardrobeScreen />,
      },
      {
        path: '/cart',
        element: <CartScreen />,
      },
      {
        path: '/checkout',
        element: <CheckoutScreen />,
      },
      {
        path: '/order-confirmation/:orderId',
        element: <OrderConfirmationScreen />,
      },
      {
        path: '/profile',
        element: <ProfileScreen />,
      },
      {
        path: '/wishlist',
        element: <WishlistScreen />,
      },
      {
        path: '/notifications',
        element: <NotificationsScreen />,
      },
    ],
  },
]);
