# Maison Margiela Store

A Flutter shoe store inspired by **Maison Margiela**: the TABI, REPLICA and FUTURE
collections, a cart, checkout with delivery options, order tracking and a loyalty
program. Final project for the Mobile Development course at Narxoz University.

**Author:** Nurdaulet Orazgeldy

| | |
|---|---|
| **Platform** | iOS (tested on iPhone 17 Pro simulator), also runs on Android and web |
| **Flutter / Dart** | Flutter 3.x, Dart 3 |
| **State management** | Provider (`ChangeNotifier` + `MultiProvider`) |
| **Backend** | Cloud REST API on [mockapi.io](https://mockapi.io) |
| **Storage** | SharedPreferences + flutter_secure_storage (Keychain) |
| **Tests** | 23 widget and unit tests, no network needed |

---

## Screenshots

<table>
  <tr>
    <td align="center"><img src="screenshots/01_registration.png" width="200"><br><b>Registration</b></td>
    <td align="center"><img src="screenshots/02_feed_tabi.png" width="200"><br><b>Feed · TABI</b></td>
    <td align="center"><img src="screenshots/03_feed_replica.png" width="200"><br><b>Feed · REPLICA</b></td>
    <td align="center"><img src="screenshots/04_feed_future.png" width="200"><br><b>Feed · FUTURE</b></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/05_favorites.png" width="200"><br><b>Favorites</b></td>
    <td align="center"><img src="screenshots/06_cart.png" width="200"><br><b>Cart</b></td>
    <td align="center"><img src="screenshots/07_checkout.png" width="200"><br><b>Checkout</b></td>
    <td align="center"><img src="screenshots/08_order_success.png" width="200"><br><b>Order placed</b></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/09_tracking.png" width="200"><br><b>Order tracking</b></td>
    <td align="center"><img src="screenshots/10_profile_light.png" width="200"><br><b>Profile · light</b></td>
    <td align="center"><img src="screenshots/11_profile_dark.png" width="200"><br><b>Profile · dark</b></td>
    <td></td>
  </tr>
</table>

---

## Features

| Feature | What it does |
|---|---|
| **Registration & login** | Validated form (email format, password ≥ 6, passwords match, terms checkbox). Log out from Profile, log in again with email and password. |
| **Catalog from REST API** | 12 products in 3 collections loaded over HTTPS. Category chips and pull-to-refresh. |
| **Search** | Search field on the feed. Waits 400 ms after the last key press (debounce), then filters by name. |
| **Deep link** | `narxoz://store/product/5` opens product 5, both when the app is open and when it is closed. |
| **App icon & splash** | Black icon with a white serif "M"; black launch screen with the same logo. |
| **3 UI states** | Spinner while loading → product grid, or an error screen with a **Retry** button. |
| **Product details** | Hero animation from the card, rating, tags, size selection, Add to Cart. |
| **Favorites** | Bookmark button on every card. Saved on the device. |
| **Cart** | Live badge in the AppBar, quantity +/−, progress bar to free delivery (from $2000). |
| **Checkout** | Courier, Express or Pickup. Address and phone are validated and remembered for next time. |
| **Orders & tracking** | Order history and a status timeline (demo: the status moves every 15 seconds). |
| **Loyalty program** | 5% of each order comes back as points (1 point = $1). Levels: Bronze → Silver → Gold. |
| **Dark / light theme** | Toggle in the AppBar or in Profile. The choice survives a restart. |
| **Responsive layout** | 2 columns on phones, 3 on tablets. No overflow on small and landscape screens. |

---

## Dependencies

| Package | Version | Why it is used |
|---|---|---|
| [`provider`](https://pub.dev/packages/provider) | ^6.1.5 | App-wide state: cart, favorites, orders, user, settings, products |
| [`http`](https://pub.dev/packages/http) | ^1.2.0 | `GET` requests to the catalog REST API |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | ^2.5.6 | Saves the cart, favorites, orders, theme and profile on the device |
| [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) | ^11.2.0 | Keeps the password encrypted in the iOS Keychain / Android Keystore |
| [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) | ^1.0.8 | iOS-style icons |
| `flutter_test` (dev) | SDK | Widget and unit tests |
| `flutter_lints` (dev) | ^6.0.0 | Recommended lint rules |
| [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) (dev) | ^0.14.4 | Makes all iOS icon sizes from `assets/icon/app_icon.png` |
| [`flutter_native_splash`](https://pub.dev/packages/flutter_native_splash) (dev) | ^2.4.8 | Makes the iOS launch screen from `assets/icon/splash_logo.png` |

---

## Architecture

```
lib/
├── main.dart              loads SharedPreferences, then runApp()
├── app.dart               MultiProvider + MaterialApp, start screen, deep link routes
├── models/                Product, CartItem, Order, DeliveryMethod (fromJson / toJson)
├── services/
│   └── product_service    HTTP call to the API, turns every error into ApiException
├── providers/             ChangeNotifier stores
│   ├── products_provider    catalog + LoadStatus (loading / success / error)
│   ├── cart_provider        cart, saved as JSON
│   ├── favorites_provider   favorites, saved as JSON
│   ├── orders_provider      order history + loyalty points
│   ├── settings_provider    dark mode, notifications
│   └── user_provider        profile, login / logout, password in secure storage
├── screens/               Registration, Login, Root (tabs), Feed, Detail, Cart,
│                          Checkout, Order success, Orders, Tracking, Profile, Favorites,
│                          Product link (deep link)
├── widgets/               ProductCard, ProductGrid, ProductImage
├── theme/                 buildTheme(light / dark): black-and-white Margiela style
└── utils/                 price and date formatting
```

### State management (Provider)

- All stores are created once in `app.dart` with `MultiProvider`.
- In `build()` screens use `context.watch<T>()`: the widget rebuilds when the data changes.
- In button callbacks they use `context.read<T>()`: call a method without subscribing.
- **Immutable updates.** A provider never changes a list in place. Every change builds
  a **new** list (`[...items, newItem]`, `copyWith`) and then calls `notifyListeners()`.
  The lists are wrapped in `List.unmodifiable`, so a screen cannot change them by mistake.

### Networking and error handling

- Catalog API: `GET https://6b214efb8adfc6ddf4fca451.mockapi.io/products`
  (and `/products/:id` for one product).
- `Product.fromJson` reads numbers safely: `(json['price'] as num).toDouble()`.
- `ProductService` catches every problem and turns it into one `ApiException`
  with a clear message:

| Problem | Caught as | Message on screen |
|---|---|---|
| No internet, DNS error | `SocketException`, `http.ClientException` | No internet connection |
| Server too slow (> 10 s) | `TimeoutException` | Connection timed out |
| Not found | status code 404 | Error 404: catalog not found |
| Server error | status code 5xx | Error 500: server problem |
| Broken or unexpected JSON | `FormatException`, `TypeError` | Invalid server response |

- `ProductsProvider` catches `ApiException` and switches to the error state with Retry.
  The app never crashes because of the network.
- The API sends only the image file name. The photos are bundled in `assets/images/`.

### Storage

| Data | Where | Why |
|---|---|---|
| Cart, favorites, orders | SharedPreferences (`jsonEncode`) | Survive "kill & restart" |
| Dark mode, notifications | SharedPreferences (bool) | Loaded before `runApp()`, so there is no theme flash |
| Profile (name, email, role), login flag | SharedPreferences | Picks the start screen |
| **Password** | **flutter_secure_storage** | Encrypted by the OS (Keychain). SharedPreferences is plain text. |

Login is local (there is no auth server): the entered email and password are compared
with the saved account.

---

## How to run

```bash
cd ProjectIOS
flutter pub get
flutter run              # iOS Simulator or a connected device
flutter run -d chrome    # web
```

Try the deep link on the simulator (tap **Open** in the iOS prompt):

```bash
xcrun simctl openurl booted narxoz://store/product/5
```

Icon and splash are generated files. After changing the images run:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

> **Note.** Do not keep the project in an iCloud-synced folder (Desktop / Documents).
> iCloud adds file attributes that break iOS code signing. Use e.g. `~/Developer`.

---

## Tests

```bash
flutter test
```

The tests replace the network with a fake `http.Client` that serves
[`api/products.json`](api/products.json), and use in-memory SharedPreferences and
secure storage.

| Area | Tests |
|---|---|
| User flows | feed → detail → cart → checkout · place order → success → tracking |
| Auth | registration (terms required) · log out → restart → wrong password → log in |
| Search | results appear only after the user stops typing (debounce) |
| Deep link | opens the product while the app is open · starts the app on the product · unknown id shows a message |
| API states | error screen with Retry · no internet · socket error · timeout · 404 · broken JSON · wrong JSON shape |
| Persistence | kill & restart keeps cart and favorites · dark mode survives restart |
| State | cart never mutates the old list |
| Layout | no overflow on iPhone SE, iPhone 15, landscape and iPad · registration fits iPhone SE |
