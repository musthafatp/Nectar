# eCommerce with Firebase (Flutter)

E-commerce app built with Flutter and Firebase.

## Tech stack

- Flutter / Dart
- Firebase Core, Cloud Firestore, Firebase Auth and Firebase Storage
- Google Sign-In and Facebook Auth
- flutter_screenutil, carousel_slider, google_fonts, intl_phone_field, location, permission_handler

## Project structure

- `lib/main.dart` - app entry point
- `lib/Authentication/`, `lib/welcome/`, `lib/ui/`, `lib/widgets/`, `lib/utils/` - app code
- `lib/firebase_options.dart` and `firebase.json` - Firebase configuration
- `android/`, `ios/`, `web/`, `linux/`, `macos/`, `windows/` - platform projects

## Getting started

Prerequisites: the Flutter SDK and a Firebase project.

```bash
git clone https://github.com/musthafatp/eCommerce_with_Firebase_Flutter.git
cd eCommerce_with_Firebase_Flutter
flutter pub get
# Configure Firebase for your own project (see firebase.json / firebase_options.dart)
flutter run
```

## License

MIT - see the LICENSE file. Third-party frameworks, templates and assets retain their own licenses.
