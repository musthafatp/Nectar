import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nectar/core/config/selected_city.dart';
import 'package:nectar/core/constants/app_assets.dart';
import 'package:nectar/core/services/postal_code_service.dart';
import 'package:nectar/core/storage/local_user_store.dart';
import 'package:nectar/features/account/presentation/pages/my_profile_page.dart';
import 'package:nectar/features/auth/domain/entities/app_user.dart';
import 'package:nectar/features/auth/domain/repositories/auth_repository.dart';
import 'package:nectar/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nectar/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:nectar/features/auth/presentation/pages/select_location_page.dart';
import 'package:nectar/features/cart/domain/entities/cart_item.dart';
import 'package:nectar/features/cart/domain/repositories/order_repository.dart';
import 'package:nectar/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:nectar/features/catalog/data/catalog_seed.dart';
import 'package:nectar/features/catalog/domain/entities/product.dart';
import 'package:nectar/features/explore/data/category_data.dart';
import 'package:nectar/features/explore/presentation/pages/category_placeholder_page.dart';
import 'package:nectar/features/favourites/presentation/bloc/favourites_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _banana = Product(
  id: 'banana-1',
  name: 'Organic Bananas',
  price: 4.99,
  description: 'Sweet bananas',
  image: 'https://example.com/banana.png',
  rating: 4.8,
  reviewCount: 40,
  quantity: '7pcs',
);

const _apple = Product(
  id: 'apple-1',
  name: 'Red Apple',
  price: 3.49,
  description: 'Crisp red apples',
  image: 'https://example.com/apple.png',
  rating: 4.7,
  reviewCount: 25,
  quantity: '1kg',
);

class _FakeOrderRepository implements OrderRepository {
  @override
  Future<void> placeOrder(List<CartItem> items) async {}
}

class _StubAuthRepository implements AuthRepository {
  @override
  AppUser? get currentUser => null;

  @override
  Stream<AppUser?> authStateChanges() => const Stream.empty();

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
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<AppUser?> signInWithGoogle() async => null;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> resendEmailOtp({required String email}) async {}

  @override
  Future<void> requestLoginOtp({required String email}) async {}

  @override
  Future<AppUser> verifyEmailOtp({
    required String email,
    required String code,
    bool isLoginOtp = false,
  }) =>
      throw UnimplementedError();

  @override
  Future<AppUser> updateProfile({
    required String name,
    String? phone,
    String? photoUrl,
    bool clearPhoto = false,
  }) async =>
      AppUser(id: 'stub', name: name, phoneNumber: phone, photoUrl: photoUrl);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'CartBloc persists per user ID across reopen and starts empty for a new user',
    () async {
      final store = await LocalUserStore.init();
      final userASession = CartBloc(
        _FakeOrderRepository(),
        localStore: store,
        initialUserId: 'user-a',
      );

      userASession.add(const CartItemAdded(_banana, quantity: 3));
      userASession.add(const CartItemAdded(_apple, quantity: 1));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Switching to a brand-new user clears User A's items and starts empty.
      userASession.add(const CartUserChanged('user-b'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(userASession.state.items, isEmpty);

      // Adding items as User B keeps them isolated from User A.
      userASession.add(const CartItemAdded(_apple, quantity: 2));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await userASession.close();

      // Reopening the app as User A restores only User A's cart.
      final reopenedStore = await LocalUserStore.init();
      final reopenedUserA = CartBloc(
        _FakeOrderRepository(),
        localStore: reopenedStore,
        initialUserId: 'user-a',
      );
      addTearDown(reopenedUserA.close);

      expect(reopenedUserA.state.items.length, 2);
      expect(reopenedUserA.state.items[_banana.id]?.quantity, 3);
      expect(reopenedUserA.state.items[_apple.id]?.quantity, 1);

      // Reopening as a brand-new User C starts empty.
      final newUserC = CartBloc(
        _FakeOrderRepository(),
        localStore: reopenedStore,
        initialUserId: 'user-c',
      );
      addTearDown(newUserC.close);
      expect(newUserC.state.items, isEmpty);
    },
  );

  test(
    'FavouritesBloc persists per user ID across reopen and starts empty for a new user',
    () async {
      final store = await LocalUserStore.init();
      final session = FavouritesBloc(
        localStore: store,
        initialUserId: 'user-a',
      );

      session.add(const FavouriteToggled(_banana));
      session.add(const FavouriteToggled(_apple));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Switching to User B leaves Favourites empty for the new user.
      session.add(const FavouritesUserChanged('user-b'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(session.state.items, isEmpty);
      await session.close();

      // Reopening app as User A restores User A's saved favourites.
      final reopenedStore = await LocalUserStore.init();
      final reopenedA = FavouritesBloc(
        localStore: reopenedStore,
        initialUserId: 'user-a',
      );
      addTearDown(reopenedA.close);
      expect(reopenedA.state.items, [_banana, _apple]);
    },
  );

  test(
    'SelectedCityStore restores saved city, place, and postal code',
    () async {
      final store = await LocalUserStore.init();
      SelectedCityStore.attachStore(store);
      SelectedCityStore.update(
        city: 'Kochi',
        place: 'Fort Kochi',
        postalCode: '682001',
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final freshStore = await LocalUserStore.init();
      SelectedCityStore.resetForTest();
      SelectedCityStore.attachStore(freshStore);

      expect(SelectedCityStore.currentCity, 'Kochi');
      expect(SelectedCityStore.currentPlace, 'Fort Kochi');
      expect(SelectedCityStore.currentPostalCode, '682001');
      expect(SelectedCityStore.locationLabel.value, 'Fort Kochi, Kochi');

      SelectedCityStore.resetForTest();
    },
  );

  test(
    'PostalCodeService resolves India PIN via HTTP API and falls back to Nominatim',
    () async {
      final client = MockClient((request) async {
        if (request.url.host == 'api.postalpincode.in') {
          return http.Response(
            jsonEncode([
              {
                'Status': 'Success',
                'PostOffice': [
                  {
                    'Name': 'Edappally',
                    'Block': 'Kochi',
                    'District': 'Ernakulam',
                    'Division': 'Ernakulam',
                    'State': 'Kerala',
                  },
                ],
              },
            ]),
            200,
          );
        }
        return http.Response(
          jsonEncode([
            {
              'address': {
                'suburb': 'Downtown Dubai',
                'city': 'Dubai',
                'country': 'United Arab Emirates',
              },
            },
          ]),
          200,
        );
      });

      final service = PostalCodeService(client: client);
      final kerala = await service.lookup('682024');
      expect(kerala, isNotNull);
      expect(kerala!.place, 'Edappally');
      expect(kerala.city, 'Kochi');

      final dubai = await service.lookup('00000');
      expect(dubai, isNotNull);
      expect(dubai!.place, 'Downtown Dubai');
      expect(dubai.city, 'Dubai');
    },
  );

  testWidgets(
    'SelectLocationPage hides Zone/Area and auto-fills Place and City from postal code',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(SelectedCityStore.resetForTest);

      await tester.pumpWidget(
        BlocProvider(
          create: (_) => AuthBloc(_StubAuthRepository()),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (context, _) => const MaterialApp(
              home: SelectLocationPage(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Zone'), findsNothing);
      expect(find.text('Area'), findsNothing);
      expect(find.text('Postal Code / PIN Code'), findsOneWidget);

      final postalFinder = find.widgetWithText(
        TextField,
        'Postal Code / PIN Code',
      );
      await tester.ensureVisible(postalFinder);
      await tester.enterText(postalFinder, '682001');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Auto-detected: Fort Kochi, Kochi, Kerala'), findsOneWidget);
      final placeField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Place / Locality'),
      );
      expect(placeField.controller?.text, 'Fort Kochi');
      expect(find.text('Kochi'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test(
    'All 64 catalog products, 8 categories, and 5 banners use verified custom assets',
    () {
      expect(CatalogSeed.entries.length, 64);
      expect(CategoryData.all.length, 8);
      expect(AppAssets.banners.length, 5);

      for (final entry in CatalogSeed.entries) {
        expect(entry.product.image, startsWith('assets/images/products/'));
        expect(
          File(entry.product.image).existsSync(),
          isTrue,
          reason: 'Missing product asset: ${entry.product.image}',
        );
      }

      for (final category in CategoryData.all) {
        expect(category.image, startsWith('assets/images/categories/'));
        expect(
          File(category.image).existsSync(),
          isTrue,
          reason: 'Missing category asset: ${category.image}',
        );
      }

      for (final banner in AppAssets.banners) {
        expect(banner, startsWith('assets/images/banners/'));
        expect(
          File(banner).existsSync(),
          isTrue,
          reason: 'Missing banner asset: $banner',
        );
      }
    },
  );

  testWidgets(
    'CategoryPlaceholderPage renders curated products instead of blank text',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        BlocProvider(
          create: (_) => CartBloc(_FakeOrderRepository()),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (context, _) => const MaterialApp(
              home: CategoryPlaceholderPage(title: 'Dry Fruits\n& Honey'),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Dry Fruits & Honey'), findsOneWidget);
      expect(find.text('Wildflower Honey'), findsOneWidget);
      expect(find.text('Roasted Almonds'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'ForgotPasswordPage shows inbox/spam notice directly without leaving page',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        BlocProvider(
          create: (_) => AuthBloc(_StubAuthRepository()),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (context, _) => const MaterialApp(
              home: ForgotPasswordPage(),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(
        find.byType(TextFormField),
        'reset@example.com',
      );
      await tester.tap(find.text('Send Reset Link'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(ForgotPasswordPage), findsOneWidget);
      expect(find.text('Check your Inbox or Spam'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'MyProfilePage displays photo adding option and editable profile fields',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        BlocProvider(
          create: (_) => AuthBloc(_StubAuthRepository()),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (context, _) => const MaterialApp(
              home: MyProfilePage(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Add Profile Photo'), findsOneWidget);
      expect(find.text('Save Profile'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
