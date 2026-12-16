import 'dart:async';

import 'package:nectar/app/routes.dart';
import 'package:nectar/core/config/selected_city.dart';
import 'package:nectar/core/errors/app_failure.dart';
import 'package:nectar/core/widgets/app_search_bar.dart';
import 'package:nectar/features/auth/domain/entities/app_user.dart';
import 'package:nectar/features/auth/domain/repositories/auth_repository.dart';
import 'package:nectar/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nectar/features/auth/presentation/pages/email_otp_page.dart';
import 'package:nectar/features/auth/presentation/pages/login_page.dart';
import 'package:nectar/features/auth/presentation/pages/select_location_page.dart';
import 'package:nectar/features/auth/presentation/pages/sign_in_page.dart';
import 'package:nectar/features/auth/presentation/pages/sign_up_page.dart';
import 'package:nectar/features/cart/domain/entities/cart_item.dart';
import 'package:nectar/features/cart/domain/repositories/order_repository.dart';
import 'package:nectar/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:nectar/features/catalog/domain/entities/product.dart';
import 'package:nectar/features/catalog/domain/repositories/product_repository.dart';
import 'package:nectar/features/explore/presentation/pages/filters_page.dart';
import 'package:nectar/features/explore/presentation/pages/search_page.dart';
import 'package:nectar/features/favourites/presentation/bloc/favourites_bloc.dart';
import 'package:nectar/features/main_shell/presentation/cubit/navigation_cubit.dart';
import 'package:nectar/features/main_shell/presentation/pages/main_shell_page.dart';
import 'package:nectar/features/onboarding/presentation/pages/splash_page.dart';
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

  AppUser? initialUser;

  @override
  AppUser? get currentUser => initialUser;

  @override
  Stream<AppUser?> authStateChanges() => controller.stream;

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (blockUnverifiedLogin) {
      throw const AppFailure(
        'Your email is not verified. Enter the 6-digit OTP sent to your email before logging in.',
        code: 'email_not_confirmed',
      );
    }
    return _testUser;
  }

  @override
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {}

  bool failGoogleSignIn = false;
  bool blockUnverifiedLogin = false;
  Completer<AppUser?>? pendingGoogleSignIn;

  @override
  Future<AppUser?> signInWithGoogle() async {
    if (pendingGoogleSignIn != null) {
      return pendingGoogleSignIn!.future;
    }
    if (failGoogleSignIn) {
      throw const AppFailure('Unable to connect to Google sign-in right now.');
    }
    return _testUser;
  }

  @override
  Future<void> resendEmailOtp({required String email}) async {}

  @override
  Future<void> requestLoginOtp({required String email}) async {
    if (email == 'missing@example.com') {
      throw const AppFailure(
        "You don't have an account with this email. Please sign up first.",
        code: 'account_not_found',
      );
    }
  }

  @override
  Future<AppUser> verifyEmailOtp({
    required String email,
    required String code,
    bool isLoginOtp = false,
  }) async {
    if (code != '123456') {
      throw const AppFailure(
        'Invalid 6-digit OTP code. Please check and try again.',
        code: 'invalid_otp',
      );
    }
    return _testUser;
  }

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

/// Mirrors the providers created in `main.dart`.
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
        // Mirrors main.dart: NavigationCubit lives at the root so
        // pushed routes (product detail) can switch tabs.
        BlocProvider(create: (_) => NavigationCubit()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        // The flutter_test "Ahem" font makes every glyph 1em wide,
        // which would overflow rows that fit fine with a real font.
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

void main() {
  Future<void> pumpApp(
    WidgetTester tester,
    Widget home,
    FakeAuthRepository authRepository,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildApp(home: home, authRepository: authRepository),
    );
    authRepository.controller.add(null);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('main shell renders tabs and home products', (tester) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);

    await pumpApp(tester, const MainShellPage(), authRepository);

    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Exclusive Offer'), findsOneWidget);
    expect(find.text('Apple'), findsWidgets);

    // Dispose the tree so carousel timers do not leak into other tests.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'product detail View Cart action switches to the cart tab',
    (tester) async {
      final authRepository = FakeAuthRepository();
      addTearDown(authRepository.controller.close);

      await pumpApp(tester, const MainShellPage(), authRepository);
      expect(find.text('Apple'), findsWidgets);

      await tester.tap(find.text('Apple').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Add To Basket'), findsOneWidget);

      await tester.tap(find.text('Add To Basket'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('View Cart'), findsOneWidget);

      await tester.tap(find.text('View Cart'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);
      expect(find.text('My Cart'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('splash routes a signed-in user straight to the main shell', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildApp(home: const SplashPage(), authRepository: authRepository),
    );
    authRepository.controller.add(_testUser);
    await tester.pump();
    await tester.pump();
    // Let the 2-second fade animation finish, then the route change.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.byType(MainShellPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('email login navigates to the main shell', (tester) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);

    await pumpApp(tester, const SignInPage(), authRepository);

    await tester.ensureVisible(find.text('Continue with Email'));
    await tester.pump();
    await tester.tap(find.text('Continue with Email'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Scope to the login route: the sign-in page underneath also
    // contains a (phone) TextFormField.
    final loginFields = find.descendant(
      of: find.byType(LoginPage),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(loginFields.at(0), 'user@example.com');
    await tester.enterText(loginFields.at(1), 'secret1');
    await tester.tap(find.text('Log In'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.byType(MainShellPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('sign-in page has only Google and Email options and Google redirects home', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);

    await pumpApp(tester, const SignInPage(), authRepository);

    expect(find.text('+880'), findsNothing);
    expect(find.text('Login with Email Code'), findsNothing);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Email'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.pump();
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.byType(MainShellPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('failed Google sign-in stays on SignInPage and shows error message', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository()..failGoogleSignIn = true;
    addTearDown(authRepository.controller.close);

    await pumpApp(tester, const SignInPage(), authRepository);

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.pump();
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.byType(MainShellPage), findsNothing);
    expect(
      find.text('Unable to connect to Google sign-in right now.'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('tapping Continue with Google only spins Google button, not Email button', (
    tester,
  ) async {
    final completer = Completer<AppUser?>();
    final authRepository = FakeAuthRepository()..pendingGoogleSignIn = completer;
    addTearDown(authRepository.controller.close);

    await pumpApp(tester, const SignInPage(), authRepository);

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.pump();
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Continue with Email'), findsOneWidget);
    expect(find.text('Continue with Google'), findsNothing);

    completer.complete(_testUser);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(MainShellPage), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('returning logged-in user skips Get Started after splash animation', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository()..initialUser = _testUser;
    addTearDown(authRepository.controller.close);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildApp(home: const SplashPage(), authRepository: authRepository),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.byType(MainShellPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('address details panel supports adding address and skipping to home', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);

    await pumpApp(tester, const SelectLocationPage(), authRepository);

    expect(find.text('Address Details'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Skip for now'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.byType(MainShellPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('checkout sheet places order and shows accepted screen', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);

    await pumpApp(tester, const MainShellPage(), authRepository);
    expect(find.text('Apple'), findsWidgets);

    // Add the first product to the cart (card "+" button).
    await tester.tap(find.widgetWithIcon(GestureDetector, Icons.add).first);
    await tester.pump();
    // Let the "added to basket" snackbar dismiss in steps (a single
    // 5s jump does not finish its exit animation, and it would
    // cover the checkout button below).
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 1));
    }

    // Cart tab -> Go to Checkout -> sheet.
    await tester.tap(find.text('Cart'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Go to Checkout'), findsOneWidget);

    await tester.tap(find.text('Go to Checkout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Place Order'), findsOneWidget);
    expect(find.text('Total Cost'), findsOneWidget);

    // Place order -> Figma "accepted" screen.
    await tester.tap(find.text('Place Order'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Your Order has been accepted'), findsOneWidget);

    // Back to home returns to the shell.
    await tester.tap(find.text('Back to home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Exclusive Offer'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('home search opens SearchPage and tune opens FiltersPage', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);

    await pumpApp(tester, const MainShellPage(), authRepository);

    await tester.tap(find.byType(AppSearchBar).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(SearchPage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SearchPage),
        matching: find.text('Apple'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(FiltersPage), findsOneWidget);
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Apply Filter'), findsOneWidget);

    await tester.tap(find.text('Apply Filter'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(FiltersPage), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('register sends OTP, shows 6-digit screen with timers, and verifies', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);

    await pumpApp(tester, const SignUpPage(), authRepository);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Test User');
    await tester.enterText(fields.at(1), 'new@example.com');
    await tester.enterText(fields.at(2), 'secret1');
    await tester.enterText(fields.at(3), 'secret1');

    final signUpButton = find.widgetWithText(ElevatedButton, 'Sign Up');
    await tester.ensureVisible(signUpButton);
    await tester.tap(signUpButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(EmailOtpPage), findsOneWidget);
    expect(find.text('Verify Your Email'), findsOneWidget);
    expect(find.textContaining('05:00'), findsOneWidget);
    expect(find.textContaining('Resend OTP in 60s'), findsOneWidget);

    // 6 individual OTP digit boxes
    final digitFields = find.descendant(
      of: find.byType(EmailOtpPage),
      matching: find.byType(TextField),
    );
    expect(digitFields, findsNWidgets(6));

    // Wrong OTP shows error and stays on OTP screen
    const wrongOtp = '999999';
    for (var i = 0; i < 6; i++) {
      await tester.enterText(digitFields.at(i), wrongOtp[i]);
    }
    await tester.ensureVisible(find.text('Verify OTP'));
    await tester.tap(find.text('Verify OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(EmailOtpPage), findsOneWidget);
    expect(find.byType(MainShellPage), findsNothing);
    expect(find.textContaining('Invalid 6-digit OTP'), findsWidgets);

    // Correct OTP verifies and leaves OTP screen
    const validOtp = '123456';
    for (var i = 0; i < 6; i++) {
      await tester.enterText(digitFields.at(i), validOtp[i]);
    }
    await tester.ensureVisible(find.text('Verify OTP'));
    await tester.tap(find.text('Verify OTP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(MainShellPage), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('unverified user login is blocked and offers Verify OTP shortcut', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository()..blockUnverifiedLogin = true;
    addTearDown(authRepository.controller.close);

    await pumpApp(tester, const LoginPage(), authRepository);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'unverified@example.com');
    await tester.enterText(fields.at(1), 'secret1');
    await tester.tap(find.text('Log In'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(MainShellPage), findsNothing);
    expect(find.text('Verify email with 6-digit OTP'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('logout navigates to LoginPage and city picker updates Home header', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    addTearDown(authRepository.controller.close);
    addTearDown(
      () => SelectedCityStore.update(city: 'Dhaka'),
    );

    await pumpApp(tester, const MainShellPage(), authRepository);
    authRepository.controller.add(_testUser);
    await tester.pump();

    expect(find.text('Dhaka'), findsOneWidget);
    await tester.tap(find.text('Dhaka'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Select Delivery City'), findsOneWidget);

    await tester.tap(find.text('Mumbai'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Mumbai'), findsOneWidget);

    // Reopen picker and enter a custom city name to verify controller safety.
    await tester.tap(find.text('Mumbai'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(
      find.widgetWithText(TextField, 'Or type another city…'),
      'Calicut',
    );
    await tester.tap(find.text('Apply'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Calicut'), findsOneWidget);

    await tester.tap(find.text('Account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(find.text('Log Out'));
    await tester.tap(find.text('Log Out'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(LoginPage), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'LoginPage OTP login blocks non-existent accounts and logs in existing users',
    (tester) async {
      final authRepository = FakeAuthRepository();
      addTearDown(authRepository.controller.close);

      await pumpApp(tester, const LoginPage(), authRepository);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'missing@example.com');
      await tester.ensureVisible(find.text('Log In with 6-Digit Email OTP'));
      await tester.tap(find.text('Log In with 6-Digit Email OTP'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(EmailOtpPage), findsNothing);
      expect(
        find.text('No account found for missing@example.com.'),
        findsOneWidget,
      );

      // Existing account succeeds into EmailOtpPage -> Verify -> Home.
      await tester.enterText(fields.at(0), 'user@example.com');
      await tester.ensureVisible(find.text('Log In with 6-Digit Email OTP'));
      await tester.tap(find.text('Log In with 6-Digit Email OTP'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(EmailOtpPage), findsOneWidget);
      expect(find.text('Login with Email OTP'), findsOneWidget);

      final otpBoxes = find.descendant(
        of: find.byType(EmailOtpPage),
        matching: find.byType(TextField),
      );
      const digits = ['1', '2', '3', '4', '5', '6'];
      for (var i = 0; i < 6; i++) {
        await tester.enterText(otpBoxes.at(i), digits[i]);
        await tester.pump();
      }
      await tester.ensureVisible(find.text('Verify OTP'));
      await tester.tap(find.text('Verify OTP'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(MainShellPage), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
