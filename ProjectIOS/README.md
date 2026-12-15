# Maison Margiela Store

A Flutter shoe store inspired by Maison Margiela, built as the final project for the
mobile development course. The catalog (TABI, REPLICA and FUTURE collections) is loaded
over HTTP. The cart, favorites, orders and theme are
saved on the device and are still there after the app is closed and reopened.

Author: Nurdaulet Orazgeldy

## Features

- **Registration**: form validation. The profile is saved, so the form only appears on
  the first launch.
- **Feed**: the catalog is loaded from a cloud REST API (mockapi.io) over HTTPS. Category chips
  (TABI / REPLICA / FUTURE) and pull-to-refresh.
- **Three loading states**: a spinner while loading, then a product grid, or an error
  screen with a **Retry** button.
- **Product details**: a Hero animation from the card, size selection and Add to Cart.
- **Cart**: the badge in the AppBar updates from any screen. Quantity controls and a
  progress bar towards free delivery.
- **Checkout**: courier, express or pickup. The address form is validated, and saved
  details are filled in next time.
- **Orders and tracking**: order history and a status timeline that moves forward every
  15 seconds in demo mode.
- **Loyalty program**: 5% of each order comes back as points. Levels are Bronze,
  Silver and Gold.
- **Dark / light theme**: switch it in the AppBar or in Profile. The choice is saved.

## Architecture

```
lib/
├── main.dart              loads SharedPreferences, then runApp()
├── app.dart               MultiProvider (global store) + MaterialApp
├── models/                Product (fromJson/toJson), CartItem, Order, DeliveryMethod
├── providers/             ChangeNotifier stores
│   ├── products_provider    API data + LoadStatus (loading / success / error)
│   ├── cart_provider        cart, saved to disk as JSON
│   ├── favorites_provider   favorites, saved to disk as JSON
│   ├── orders_provider      order history + loyalty points
│   ├── settings_provider    dark mode, notifications
│   └── user_provider        profile and saved delivery details
├── services/              ProductService: http call to the catalog API
├── screens/               all screens (Root, Feed, Detail, Cart, Checkout, ...)
├── widgets/               reusable UI: ProductCard, ProductGrid, ProductImage
├── theme/                 buildTheme(light / dark)
└── utils/                 price and date formatting
```

### State management (Provider)

- All stores are created once in `app.dart` with `MultiProvider`.
- In `build()`, screens use `context.watch<T>()`, so they rebuild when the data changes.
- In button callbacks, screens use `context.read<T>()`, so they call a method without
  subscribing to changes.
- Example of multi-screen sync: adding a product on the Detail screen updates the cart
  badge (`CartButton` in `root_screen.dart`).

### Networking

- The catalog is served by a cloud REST API on mockapi.io:
  `GET https://6b214efb8adfc6ddf4fca451.mockapi.io/products` (list) and
  `GET .../products/:id` (one product). `ProductService` calls it with `http`,
  with a 10-second timeout and handling for 404 and 5xx responses.
- [`api/products.json`](api/products.json) is the seed data for the API and is
  also used by the tests (no network in tests).
- The API returns only the image file name. The photos are bundled in `assets/images/`,
  so they also show without internet.
- `Product.fromJson` reads prices safely: `(json['price'] as num).toDouble()`.
- `ProductsProvider` turns any exception into the error state, which shows the Retry
  button.

### Offline persistence

- `SharedPreferences` is loaded in `main()` before `runApp()`, so the theme and all
  saved data are ready on the first frame.
- The cart and favorites are stored with `jsonEncode`, orders and loyalty points as
  JSON, and the theme as a bool.

## Run

```bash
flutter pub get
flutter run            # iOS Simulator or a connected device
flutter run -d chrome  # web
```

## Tests

```bash
flutter test
```

The widget tests replace the network with a fake `http.Client`. They check:

- the full flow: feed → detail → cart → checkout;
- the error state with the Retry button;
- "kill & restart": the cart, favorites and dark mode are still there after the app is
  restarted;
- no RenderFlex overflow on 320×568, 393×852, landscape 568×320 and iPad.
