# Nectar — Online Groceries App (Flutter + BLoC + Supabase)

**Nectar** is a responsive Flutter grocery e-commerce mobile application built with clean feature-first **BLoC architecture**, **Supabase** backend services, smooth 3D/tactile motion UI, and per-user persistent local storage.

---

## App Description & Key Features

- **Onboarding & Smart Session Routing**: Branded splash animation (`SplashPage`) that automatically routes returning authenticated users straight into the storefront (`MainShellPage`) or first-time visitors to `OnboardingPage`.
- **Supabase Authentication (6-Digit Email OTP & Google OAuth)**:
  - **Sign Up + 6-Digit Email OTP**: Registers accounts with `supabase.auth.signUp()`, emails a 6-digit verification code (`{{ .Token }}`), enforces verification via `EmailOtpPage` (with a 5-minute expiry countdown, 1-tap **Paste** button, and 60-second resend timer), and blocks unverified email accounts from signing in.
  - **Login with 6-Digit Email OTP**: Existing verified users can log in passwordlessly via `signInWithOtp(shouldCreateUser: false)` from `LoginPage`; non-existent accounts are blocked with a direct **Sign Up** prompt instead of auto-creating users.
  - **Google Sign-In**: Native browser OAuth via `signInWithOAuth(OAuthProvider.google, redirectTo: 'nectar://google-auth')` returning directly to Home on success.
  - **Forgot & Reset Password**: Shows an inline *"Check your Inbox or Spam"* notice on `ForgotPasswordPage` without intermediate screens; clicking the email link (`nectar://reset-password`) deep-links straight into `ResetPasswordPage` to set a new password.
- **Postal Code Auto-Place Lookup & City Selector**:
  - `SelectLocationPage` automatically resolves Locality (`place`) and `city` from any entered Postal Code / PIN Code (`PostalCodeService` combining instant offline lookup, India Post PIN API, and OpenStreetMap Nominatim), removing manual zone/area dropdowns.
  - Interactive City Picker sheet (`HomePage`) supports quick city chips and custom city names.
- **Storefront, Carousel & 8 Live Browsable Categories**:
  - **5 Custom Hero Carousel Banners** (`assets/images/banners/banner_1.jpg`–`banner_5.jpg`) with promo badges and smooth center-enlarge parallax.
  - **64 Curated Products** (`CatalogSeed` + `supabase/schema.sql`) across `exclusive`, `bestselling`, `groceries`, and `beverages`, backed by 64 custom-optimized local images (`assets/images/products/*.jpg`) plus live Supabase Realtime streaming.
  - **8 Browsable Categories** (`CategoryData.all`) covering *Fresh Fruits & Vegetables*, *Cooking Oil & Spices*, *Meat & Seafood*, *Bakery & Snacks*, *Dairy & Eggs*, *Beverages & Juices*, *Grains, Rice & Pulses*, and *Dry Fruits & Honey* — every category opens a live searchable grid.
- **Per-User Persistent Cart, Favourites & Checkout**:
  - `LocalUserStore` (`SharedPreferences`) scopes saved Cart items (`CartBloc`), Favourites (`FavouritesBloc`), and Profile data cleanly by signed-in user ID (`user.id`), restoring items after app close/reopen while starting empty for new accounts.
  - Interactive `CheckoutBottomSheet` supports Delivery location, Payment method cycling, Promo codes (`FRESH10`, `NECTAR20`), and saving orders to Supabase PostgreSQL `orders`.
- **My Profile & Photo Upload**:
  - `AccountPage` links directly to `MyProfilePage`, enabling profile photo selection from Gallery or Camera (`image_picker` + `path_provider`), editable name & phone number, verified email badge, saved delivery city, and live `Order History` fetched from Supabase `orders`.

---

## Backend, Email & Auth Configuration

### What Backend & Email Services Are Used
- **Backend Platform**: **Supabase** (`supabase_flutter: ^2.18.5`)
  - Configured in `lib/core/config/env.dart` (`Env.supabaseUrl` & `Env.supabaseAnonKey`, overridable via `--dart-define`).
  - Default project endpoint: `https://kstoiaoxrzaouwexxblk.supabase.co`
- **Email Dispatch & Templates**:
  - Handled directly by **Supabase Auth** using custom **SMTP Settings** configured in **Supabase Dashboard → Authentication → SMTP Settings** (such as Gmail App Password SMTP, Brevo, SendGrid, or Resend—no separate Node.js/Nodemailer server is required).
  - **Confirm Signup Template**: Must contain **only `{{ .Token }}`** (6-digit OTP code) with no `{{ .ConfirmationURL }}` magic link.
  - **Magic Link Template (used by Email OTP Login)**: Must also contain **only `{{ .Token }}`** with no `{{ .ConfirmationURL }}` link so `signInWithOtp()` sends a 6-digit login code.
  - **Reset Password Flow**: Uses `resetPasswordForEmail(..., redirectTo: 'nectar://reset-password')` handled on Android via the `nectar` URI scheme in `android/app/src/main/AndroidManifest.xml`.
- **Required Supabase Dashboard URL Settings**:
  - **Authentication → URL Configuration → Redirect URLs**:
    - `nectar://google-auth`
    - `nectar://reset-password`
    - *(or wildcard `nectar://**`)*

### Database Schema (`supabase/schema.sql`)
Run `supabase/schema.sql` in **Supabase → SQL Editor** to create tables, Row-Level Security (RLS) policies, grants, Realtime publications, and all 64 seed products:
1. `public.products`: Product catalog (`id`, `name`, `price`, `description`, `image`, `rating`, `review_count`, `quantity`, `section`) — public read (`anon`, `authenticated`), Realtime enabled.
2. `public.user_profiles`: Per-user profile & delivery address (`id`, `display_name`, `email`, `photo_url`, `city`, `postal_code`, `place`, `address jsonb`) — protected by `auth.uid() = id` RLS.
3. `public.orders`: Order history (`id`, `user_id`, `items jsonb`, `total_amount`, `status`, `created_at`) — protected by `auth.uid() = user_id` RLS.

---

## Dependencies & Tech Stack

| Layer | Packages / Tools |
| :--- | :--- |
| **Framework & State** | `flutter`, `flutter_bloc` (`^9.1.1`), `equatable` (`^2.0.7`) |
| **Backend & HTTP** | `supabase_flutter` (`^2.18.5`), `http` (`^1.7.0`) |
| **Local Storage & Media** | `shared_preferences` (`^2.5.6`), `image_picker` (`^1.2.4`), `path_provider` (`^2.1.5`) |
| **UI & Layout** | `flutter_screenutil` (`^5.9.3`), `carousel_slider` (`^5.1.1`), `cached_network_image` (`^3.4.1`) |

---

## Project Structure

```text
lib/
├── app/                         # MyApp root listeners & named AppRoutes
├── core/
│   ├── config/                  # Env (Supabase keys), SelectedCityStore
│   ├── constants/               # AppAssets, SupabaseTables
│   ├── errors/                  # AppFailure error model
│   ├── services/                # PostalCodeService (PIN/postal lookup)
│   ├── storage/                 # LocalUserStore (per-user Cart/Favs/Profile)
│   ├── theme/                   # AppColors, system-font AppTheme
│   ├── utils/                   # Validators, AppSnackbar
│   └── widgets/                 # Motion widgets (3D press/float/stagger), ProductCard, etc.
└── features/
    ├── account/                 # AccountPage, MyProfilePage, Order History
    ├── auth/                    # AuthBloc, Supabase Auth DataSource, SignIn, Login, SignUp, OTP, Forgot/Reset Password, Location
    ├── cart/                    # CartBloc, OrderRepository, CartPage, CheckoutBottomSheet
    ├── catalog/                 # Product entity/model, CatalogSeed (64 products), ProductRepository
    ├── explore/                 # ExplorePage (8 categories), Category grid, Search, Filters, Beverages
    ├── favourites/              # FavouritesBloc, FavouritesPage
    ├── home/                    # HomeBloc, Carousel, Horizontal product sections
    ├── main_shell/              # NavigationCubit, bottom-nav MainShellPage
    ├── onboarding/              # SplashPage, OnboardingPage
    └── product_detail/          # ProductDetailPage
```

---

## Running, Analyzing & Testing

```bash
# Install packages
flutter pub get

# Run static analysis
flutter analyze

# Run all unit & widget tests
flutter test

# Build & run on connected device
flutter run
```

See also [FIREBASE_TO_SUPABASE_PROMPT.md](FIREBASE_TO_SUPABASE_PROMPT.md) for a reusable prompt to migrate any Firebase project to Supabase.

---

## License

MIT - see the `LICENSE` file. Third-party frameworks, templates and assets retain their own licenses.
