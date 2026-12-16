import 'dart:async';

import 'package:nectar/app/routes.dart';
import 'package:nectar/features/auth/domain/entities/app_user.dart';
import 'package:nectar/features/auth/domain/repositories/auth_repository.dart';
import 'package:nectar/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nectar/features/auth/presentation/pages/email_otp_page.dart';
import 'package:nectar/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:nectar/features/auth/presentation/pages/login_page.dart';
import 'package:nectar/features/auth/presentation/pages/select_location_page.dart';
import 'package:nectar/features/auth/presentation/pages/sign_in_page.dart';
import 'package:nectar/features/auth/presentation/pages/sign_up_page.dart';
import 'package:nectar/features/cart/domain/entities/cart_item.dart';
import 'package:nectar/features/cart/domain/repositories/order_repository.dart';
import 'package:nectar/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:nectar/features/cart/presentation/pages/order_failed_page.dart';
import 'package:nectar/features/cart/presentation/pages/order_success_page.dart';
import 'package:nectar/features/catalog/domain/entities/product.dart';
import 'package:nectar/features/catalog/domain/repositories/product_repository.dart';
import 'package:nectar/features/explore/presentation/pages/beverages_page.dart';
import 'package:nectar/features/explore/presentation/pages/filters_page.dart';
import 'package:nectar/features/explore/presentation/pages/search_page.dart';
import 'package:nectar/features/favourites/presentation/bloc/favourites_bloc.dart';
import 'package:nectar/features/main_shell/presentation/cubit/navigation_cubit.dart';
import 'package:nectar/features/main_shell/presentation/pages/main_shell_page.dart';
import 'package:nectar/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:nectar/features/onboarding/presentation/pages/splash_page.dart';
import 'package:nectar/features/product_detail/presentation/pages/product_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _apple = Product(
  id: 'apple-1',
  name: 'Apple',
  price: 2.5,
  description: 'Fresh apple',
  image: 'https://example.com/apple.png',
  rating: 4.5,
  reviewCount: 12,
  quantity: '1kg',
);

const _testUser = AppUser(
  id: 'user-1',
  name: 'Test User',
  email: 'user@example.com',
  emailVerified: true,
);

class FakeAuthRepository implements AuthRepository {
  final StreamController<AppUser?> controller =
      StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => null;

  @override
  Stream<AppUser?> authStateChanges() => controller.stream;

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async =>
      _testUser;

  @override
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {}

  @override
  Future<AppUser?> signInWithGoogle() async => _testUser;

  @override
  Future<void> resendEmailOtp({required String email}) async {}

  @override
  Future<void> requestLoginOtp({required String email}) async {}

  @override
  Future<AppUser> verifyEmailOtp({
    required String email,
    required String code,
    bool isLoginOtp = false,
  }) async =>
      _testUser;

  @override
  Future<void> saveUserLocation({
    required String city,
    required String postalCode,
    String place = '',
    String label = 'Home',
    String street = '',
    String? landmark,
  }) async {}

  @override
  Stream<void> passwordRecoveryEvents() => const Stream.empty();

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> verifyRecoveryOtp({
    required String email,
    required String code,
  }) async {}

  @override
  Future<void> updatePassword(String newPassword) async {}

  @override
  Future<AppUser> updateProfile({
    required String name,
    String? phone,
    String? photoUrl,
    bool clearPhoto = false,
  }) async =>
      _testUser.copyWith(
        name: name,
        phoneNumber: phone,
        photoUrl: photoUrl,
        clearPhotoUrl: clearPhoto,
      );

  @override
  Future<void> signOut() async {
    controller.add(null);
  }
}

class FakeProductRepository implements ProductRepository {
  @override
  Stream<List<Product>> watchExclusive() => Stream.value([_apple]);

  @override
  Stream<List<Product>> watchBestSelling() => Stream.value([_apple]);

  @override
  Stream<List<Product>> watchGroceries() => Stream.value([_apple]);

  @override
  Stream<List<Product>> watchBeverages() => Stream.value([_apple]);
}

class FakeOrderRepository implements OrderRepository {
  @override
  Future<void> placeOrder(List<CartItem> items) async {}
}

/// Mirrors the harness in `app_smoke_test.dart` (same fakes, same
/// ScreenUtilInit design size, same 0.55 textScaler to cope with the
/// flutter_test Ahem font), parameterised by view size.
Widget _buildApp({
  required Widget home,
  required FakeAuthRepository authRepository,
}) {
  final productRepository = FakeProductRepository();
  final orderRepository = FakeOrderRepository();
  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AuthRepository>.value(value: authRepository),
      RepositoryProvider<ProductRepository>.value(value: productRepository),
      RepositoryProvider<OrderRepository>.value(value: orderRepository),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(authRepository)),
        BlocProvider(create: (_) => CartBloc(orderRepository)),
        BlocProvider(create: (_) => FavouritesBloc()),
        BlocProvider(create: (_) => NavigationCubit()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(0.55)),
          child: MaterialApp(
            home: home,
            onGenerateRoute: AppRoutes.onGenerateRoute,
          ),
        ),
      ),
    ),
  );
}

/// Small phone, small Android, design size, large phone, tablet
/// portrait and short-height landscape phone.
const _sizes = [
  Size(320, 568),
  Size(360, 640),
  Size(390, 844),
  Size(430, 932),
  Size(768, 1024),
  Size(844, 390),
];

void main() {
  Future<void> pumpAtSize(
    WidgetTester tester,
    Size size,
    Widget home,
    FakeAuthRepository authRepository,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      _buildApp(home: home, authRepository: authRepository),
    );
    authRepository.controller.add(null);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> disposeTree(WidgetTester tester) async {
    // Dispose the tree so carousel timers / splash timers do not
    // leak into the next pump at a different size.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  }

  void expectNoOverflow(WidgetTester tester, String label, Size size) {
    expect(
      tester.takeException(),
      isNull,
      reason: '$label overflowed at ${size.width}x${size.height}',
    );
  }

  testWidgets('main shell (all 5 tabs) fits every size', (tester) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in _sizes) {
      await pumpAtSize(tester, size, const MainShellPage(), authRepository);
      expectNoOverflow(tester, 'MainShellPage', size);
      await disposeTree(tester);
    }
  });

  testWidgets('loaded shell fits every size (cart/favourite/account rows)', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in _sizes) {
      await pumpAtSize(tester, size, const MainShellPage(), authRepository);

      // Give the IndexedStack tabs real content to lay out: a cart
      // line, a favourite and a signed-in user (account header).
      final context = tester.element(find.byType(MainShellPage));
      context.read<CartBloc>().add(const CartItemAdded(_apple));
      context.read<FavouritesBloc>().add(const FavouriteToggled(_apple));
      authRepository.controller.add(_testUser);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expectNoOverflow(tester, 'loaded MainShellPage', size);
      await disposeTree(tester);
    }
  });

  testWidgets('product detail fits every size', (tester) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in _sizes) {
      await pumpAtSize(
        tester,
        size,
        const ProductDetailPage(product: _apple),
        authRepository,
      );
      expectNoOverflow(tester, 'ProductDetailPage', size);
      await disposeTree(tester);
    }
  });

  testWidgets('beverages grid fits every size', (tester) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in _sizes) {
      await pumpAtSize(tester, size, const BeveragesPage(), authRepository);
      expectNoOverflow(tester, 'BeveragesPage', size);
      await disposeTree(tester);
    }
  });

  testWidgets('auth, phone, location, onboarding and splash fit every size', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final pages = <(String, Widget)>[
      ('LoginPage', const LoginPage()),
      ('SignUpPage', const SignUpPage()),
      ('SignInPage', const SignInPage()),
      ('EmailOtpPage', const EmailOtpPage(email: 'user@example.com')),
      ('ForgotPasswordPage', const ForgotPasswordPage()),
      ('SelectLocationPage', const SelectLocationPage()),
      ('OnboardingPage', const OnboardingPage()),
      ('SplashPage', const SplashPage()),
      ('SearchPage', const SearchPage()),
      ('FiltersPage', const FiltersPage()),
      ('OrderSuccessPage', const OrderSuccessPage()),
      ('OrderFailedPage', const OrderFailedPage()),
    ];

    for (final (label, page) in pages) {
      for (final size in _sizes) {
        await pumpAtSize(tester, size, page, authRepository);
        expectNoOverflow(tester, label, size);
        await disposeTree(tester);
      }
    }
  });
}
