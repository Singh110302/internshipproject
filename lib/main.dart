import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'core/state/app_state.dart';
import 'core/services/api_service.dart';
import 'features/game/data/game_repository.dart';
import 'features/game/presentation/providers/game_provider.dart';
import 'features/product/data/product_repository.dart';
import 'features/product/data/providers/product_service.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/providers/user_service.dart';
import 'features/address/data/address_repository.dart';
import 'features/address/data/providers/address_service.dart';
import 'features/order/data/order_repository.dart';
import 'features/order/data/providers/order_service.dart';
import 'features/cart/data/cart_repository.dart';
import 'features/cart/data/cart_service.dart';
import 'features/cart/data/coupon_service.dart';
import 'features/wallet/data/wallet_repository.dart';
import 'features/wallet/data/providers/wallet_service.dart';
import 'features/categories/data/category_repository.dart';
import 'features/categories/data/providers/category_service.dart';
import 'features/search/data/search_service.dart';
import 'features/search/data/voice_search_service.dart';
import 'features/common/services/location_service.dart';
import 'features/auth/logic/auth_bloc.dart';
import 'features/auth/logic/auth_event.dart';
import 'features/auth/logic/auth_state.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/otp_screen.dart';
import 'features/dashboard/presentation/home_screen.dart';
import 'features/dashboard/presentation/splash_screen.dart';
import 'features/profile/presentation/profile_setup_screen.dart';
import 'core/utils/profile_picture_helper.dart';

void main() async {
  // Ensure Flutter widgets binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await ProfilePictureHelper.cleanupInvalidData();
    print('✅ Profile picture cleanup completed successfully');
  } catch (e) {
    print('⚠️ Error during profile picture cleanup: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        Provider<ApiService>(
          create: (_) => ApiService(baseUrl: 'http://13.61.23.154:5000', enableLogging: true),
        ),
        Provider<GameRepository>(
          create: (ctx) => GameRepository(apiService: ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => GameProvider(
            repository: ctx.read<GameRepository>(),
          ),
        ),
        Provider<AuthRepository>(
          create: (ctx) => AuthRepository(apiService: ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => UserService(repository: ctx.read<AuthRepository>()),
        ),
        Provider<ProductRepository>(
          create: (ctx) => ProductRepository(apiService: ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => ProductService(repository: ctx.read<ProductRepository>()),
        ),
        Provider<AddressRepository>(
          create: (ctx) => AddressRepository(apiService: ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => AddressService(repository: ctx.read<AddressRepository>()),
        ),
        Provider<OrderRepository>(
          create: (ctx) => OrderRepository(apiService: ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => OrderService(repository: ctx.read<OrderRepository>()),
        ),
        Provider<CartRepository>(
          create: (ctx) => CartRepository(apiService: ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => CouponService(apiService: ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => CartService(
            repository: ctx.read<CartRepository>(),
            addressService: ctx.read<AddressService>(),
            couponService: ctx.read<CouponService>(),
          ),
        ),
        Provider<WalletRepository>(
          create: (ctx) => WalletRepository(apiService: ctx.read<ApiService>()),
        ),
         ChangeNotifierProvider(
          create: (ctx) => WalletService(repository: ctx.read<WalletRepository>()),
        ),
        Provider<CategoryRepository>(
          create: (ctx) => CategoryRepository(apiService: ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => CategoryService(repository: ctx.read<CategoryRepository>()),
        ),
        ChangeNotifierProvider(
          create: (_) => SearchService(),
        ),
        ChangeNotifierProvider(
          create: (_) => VoiceSearchService(),
        ),
        ChangeNotifierProvider(
          create: (_) => LocationService(),
        ),

        BlocProvider(
          create: (context) => AuthBloc(context.read<AppState>(), context.read<AuthRepository>())
            ..add(const AuthAppStarted()),
        ),
      ],
      child: MaterialApp(
        title: 'Prontow App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
        ),
        home: const AppEntry(),
      ),
    );
  }
}

class AppEntry extends StatelessWidget {
  const AppEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.initializing:
            return const SplashScreen();
          case AuthStatus.unauthenticated:
            return const LoginScreen();
          case AuthStatus.otpSent:
            return const OtpScreen();
          case AuthStatus.authenticated:
            return const HomeScreen();
          case AuthStatus.profileNeeded:
            return const ProfileSetupScreen();
        }
      },
    );
  }
}

/*
class MainRouter extends StatefulWidget {
  const MainRouter({super.key});

  @override
  State<MainRouter> createState() => _MainRouterState();
}

class _MainRouterState extends State<MainRouter> {
  @override
  void initState() {
    super.initState();
    // Navigate from splash to login after a delay
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}

 */
