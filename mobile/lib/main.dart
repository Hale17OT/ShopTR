import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/loading_screen.dart';
import 'providers/auth_provider.dart';
import 'screens/home/home_screen.dart';
import 'screens/inventory/inventory_screen.dart';
import 'screens/products/products_screen.dart';
import 'screens/products/add_product_screen.dart';
import 'screens/products/edit_product_screen.dart';
import 'screens/products/product_details_screen.dart';
import 'screens/categories/categories_screen.dart';
import 'screens/profile/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('isDarkMode') ?? false;
  
  runApp(
    ProviderScope(
      overrides: [
        themeProvider.overrideWith((ref) => ThemeNotifier(isDarkMode)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    
    // Update router when auth state changes (for login/logout)
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (previous != next) {
        final router = GoRouter.of(context);
        final isLoggedIn = next is AuthenticatedAuthState;
        final currentLocation = router.routerDelegate.currentConfiguration.uri.path;
        
        if (isLoggedIn && currentLocation == '/login') {
          router.go('/home');
        } else if (!isLoggedIn && currentLocation != '/login' && currentLocation != '/') {
          router.go('/login');
        }
      }
    });
    
    return MaterialApp.router(
      title: 'Inventory Management',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

final _router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final authState = ProviderScope.containerOf(context).read(authProvider);
    final isLoggedIn = authState is AuthenticatedAuthState;
    final isLoginPage = state.matchedLocation == '/login';
    final isRoot = state.matchedLocation == '/';
    
    // Don't redirect if we're on the loading screen
    if (state.matchedLocation == '/') {
      return null;
    }
    
    // If logged in and on login page, go to home
    if (isLoggedIn && isLoginPage) {
      return '/home';
    }
    // If not logged in and not on login page, go to login
    if (!isLoggedIn && !isLoginPage && !isRoot) {
      return '/login';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LoadingScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/inventory',
      builder: (context, state) => const InventoryScreen(),
    ),
    GoRoute(
      path: '/products',
      builder: (context, state) => const ProductsScreen(),
    ),
    GoRoute(
      path: '/products/add',
      builder: (context, state) => const AddProductScreen(),
    ),
    GoRoute(
      path: '/products/details/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return ProductDetailsScreen(productId: id);
      },
    ),
    GoRoute(
      path: '/products/edit/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return EditProductScreen(productId: id);
      },
    ),
    GoRoute(
      path: '/categories',
      builder: (context, state) => const CategoriesScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);

