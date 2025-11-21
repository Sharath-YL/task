# MagicSlides Topic → PPT

End‑to‑end Flutter MVVM application that handles authentication (Supabase), a configurable MagicSlides generator, PDF preview/download, dark/light mode, and persistent sessions.

## How to Run

1. Install Flutter 3.8+.
2. Fill `lib/core/constants/env.dart` with:
   - `supabaseUrl`
   - `supabaseAnonKey`
   - `magicSlidesEmail`
   - `magicSlidesAccessId`
3. Run `flutter pub get`.
4. Start the app: `flutter run` (or build an APK with `flutter build apk`).

## Database Used

- **Supabase Auth + Postgres** for email/password registration, login, and persistent sessions.
- Local `SharedPreferences` for theme preference + last topic persistence.

## Architecture

```
lib/
 ├─ core/        # constants, theme, routing, DI, storage
 ├─ data/        # repositories + DTOs (Supabase + MagicSlides API)
 ├─ presentation/
 │   ├─ viewmodels (MVVM via Provider)
 │   └─ views/widgets (Auth, Home, PDF preview)
 ├─ task_app.dart
 └─ main.dart    # bootstrap + Supabase init
```

State management uses `ChangeNotifier` + `Provider`. Services are resolved through `get_it`. Network layer uses `dio`; PDF preview uses `syncfusion_flutter_pdfviewer`.

## Known Issues / Notes

- MagicSlides endpoint must return a `pdfUrl`/`pptUrl`. If the API contract changes, update `MagicSlideResponse`.
- Download button saves to the app documents directory; expose via Files app for iOS.
- Ensure Supabase project has email/password auth enabled.
- For production, move secrets out of source control (e.g., `flutter_dotenv`).
