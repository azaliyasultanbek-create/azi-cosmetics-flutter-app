# AZI Cosmetics - Flutter Capstone Project

Cosmetics shop app built for the **Mobile Development (RMPFlutter 3301)** final
exam at Narxoz University. It loads real products from a public REST API,
keeps a shopping cart and favorites in sync across screens, and restores
everything after the app is force-killed.

> Author: Azaliya Sultanbek - group CSS3006-ENG-1

## Screenshots

<table>
  <tr>
    <td align="center"><b>Home (feed)</b><br><img src="docs/screenshots/home.png" width="200" alt="Home (feed)"></td>
    <td align="center"><b>Product details</b><br><img src="docs/screenshots/details.png" width="200" alt="Product details"></td>
    <td align="center"><b>Cart</b><br><img src="docs/screenshots/cart.png" width="200" alt="Cart"></td>
  </tr>
  <tr>
    <td align="center"><b>Error + Retry</b><br><img src="docs/screenshots/error.png" width="200" alt="Error + Retry"></td>
    <td align="center"><b>Favorites</b><br><img src="docs/screenshots/favorites.png" width="200" alt="Favorites"></td>
    <td align="center"><b>Dark mode</b><br><img src="docs/screenshots/dark.png" width="200" alt="Dark mode"></td>
  </tr>
  <tr>
    <td align="center"><b>Light mode</b><br><img src="docs/screenshots/light.png" width="200" alt="Light mode"></td>
  </tr>
</table>

## Features

- **Catalog** from `https://dummyjson.com` (beauty, skin-care, fragrances) with
  3 UI states: *Loading spinner -> Success grid -> Error with Retry button*.
- **Pull-to-refresh**, category chips and **real-time search with 400 ms debounce**.
- **Product details** with a **Hero** animation and a **PageView photo carousel**.
- **Cart** with quantity stepper and total; **Favorites** (bookmarks).
- **Live badges** on the Home AppBar: add a product on the Details screen and the
  cart badge on Home changes immediately.
- **Dark / Light theme** saved to disk and applied before the first frame.
- **Offline persistence**: cart, favorites, theme and name survive a force-kill.
- **Encrypted storage** (`flutter_secure_storage`) for the loyalty member ID.
- **Deep link** `narxoz://store/product/<id>` opens a product directly.
- Responsive layout (2-6 grid columns, wide layout on tablets) and clamped text
  scale, so there is no RenderFlex overflow on small or large screens.
- Custom app icon and native splash screen.

## Architecture

```
lib/
├── main.dart                 # loads saved state BEFORE runApp, builds providers
├── app.dart                  # MaterialApp, themes, routing
├── models/                   # Product, CartItem (immutable, fromJson/toJson)
├── providers/                # ChangeNotifier state: Product, Cart, Favorites, Theme, Profile
├── services/                 # ApiService (http), StorageService (jsonEncode), SecureStorageService
├── screens/                  # Home, ProductDetail, Cart, Favorites, Settings, DeepLinkProduct
├── widgets/                  # ProductCard, ImageCarousel, CartItemTile, badge buttons, state views
├── routes/                   # route names + onGenerateRoute (Navigator)
├── theme/                    # AZI palette (light / dark)
└── utils/                    # deep link parser, formatters
```

State management: **Provider + ChangeNotifier**. Widgets use `context.watch`
inside `build()` and `context.read` inside event handlers
(`onPressed`, `onChanged`).

## Local storage

| Data | Where | How |
|---|---|---|
| Theme, user name | `shared_preferences` | read in `main()` before `runApp` |
| Cart, favorites | `shared_preferences` | `jsonEncode` / `jsonDecode`, saved on every change |
| Loyalty member ID | `flutter_secure_storage` | Keychain / KeyStore |

A corrupted cache never crashes startup: loaders catch errors and return an empty list.

## Run

```bash
flutter pub get
flutter run
```

Optional (regenerate the native splash after changing `assets/images/splash_logo.png`):

```bash
dart run flutter_native_splash:create
```

### Test the deep link

```bash
# Android emulator / device
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/3"

# iOS simulator
xcrun simctl openurl booted "narxoz://store/product/3"
```

### Tests

```bash
flutter test
```

Covers `Product.fromJson` (int price), deep link parser, cart persistence,
REST states (loading / error / retry), search debounce, badge sync and
overflow checks at 320x568, 768x1024 and 1280x800.

## "Kill App & Restart" check

1. Switch to dark mode, add products to the cart, tap a few hearts.
2. Force-quit the app (swipe it away from the recent apps list).
3. Open it again: dark theme, cart items, badge counts and favorites are restored.

## Rubric map

| Category | Where |
|---|---|
| Architecture | `lib/models`, `providers`, `screens`, `widgets`, `services` |
| UI / Flow | `routes/app_router.dart`, `screens/*`, Hero + PageView in `widgets/image_carousel.dart`, `RefreshIndicator` in `home_screen.dart` |
| State | `providers/*`, `widgets/badge_buttons.dart` (`context.watch`) |
| Networking | `services/api_service.dart`, `models/product.dart`, `screens/home_screen.dart` (3 states) |
| Persistence | `main.dart`, `services/storage_service.dart` |
| Bonus | `secure_storage_service.dart`, deep link (manifest / Info.plist / `deep_link_parser.dart`), debounce in `product_provider.dart`, icon + splash |
