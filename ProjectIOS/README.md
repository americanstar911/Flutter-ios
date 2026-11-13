# Footwear

Flutter coursework app inspired by Maison Margiela.
LAB 5, LAB 6, LAB 7, LW8, LW9 and LW10 are implemented in the same project.

Author: Nurdaulet Orazgeldy
Project folder: ProjectIOS

## LAB 5 — Catalog and Product Details

- Three categories: TABI, REPLICA and FUTURE.
- Nine products with local images.
- Product details: name, price, rating, description and tags.
- Bookmark buttons for favourites.
- Responsive layout and scrollable screens.

## LAB 6 — Registration and Form Validation

- Full Name, Email, Password, Confirm Password, Terms checkbox and Role.
- GlobalKey<FormState> validation on submit and while typing.
- Successful registration saves name, email and role with shared_preferences.
- First launch opens registration, later launches open the app directly.
- Passwords are not saved or printed.

## LAB 7 — Multi-Screen App with Navigation and Tabs

- Root screen with BottomNavigationBar: Feed, Favorites and Profile.
- Tabs are kept in an IndexedStack, so state is preserved when switching.
- Tapping a product calls Navigator.push and passes the whole Product object
  through RouteSettings.arguments.
- Detail screen has an AppBar back icon and a "Back to list" button, both
  calling Navigator.pop.
- Favorites are stored in a shared ChangeNotifier and synchronized between
  Feed, Favorites and the detail screen.

## Extra Features

- **Size selection:** sizes 36-44; Add to Cart is disabled until a size is
  selected.
- **Shopping cart:** AppBar icon with a badge, quantity controls, removal,
  subtotal and a progress bar to free courier delivery.
- **Delivery:** courier, express and pickup with estimated dates. Courier is
  free for orders over $2000. Address, pickup point and contact validation;
  saved details are reused next time.
- **Order tracking:** timeline from "Order placed" to "Delivered". In demo
  mode the status changes every 15 seconds.
- **Loyalty program:** 5% of each order is returned as points, 1 point = $1
  discount, levels Bronze / Silver / Gold with a progress bar in Profile.
- **Order history:** orders and points are saved locally and shown in Profile.
- **Notifications setting:** the switch in Profile enables or disables
  pop-up messages (added to cart, order status). The choice is saved.

## LW8 — Dynamic Lists, Grids and Scrollable Touch Interactions

Screen: Smart Catalog (grid icon in the AppBar of the root screen).

- **Dual view:** ListView.separated (avatar, title, category tag, rating,
  price, thin dividers) and a 2-column GridView.builder with
  childAspectRatio 0.72. An AppBar button toggles between them.
- **Pull-to-Refresh:** RefreshIndicator simulates a 1.5 second request with
  Future.delayed and inserts a new item at index 0 using setState.
- **Swipe-to-Delete:** every item is wrapped in Dismissible with
  ValueKey(product.id). Swiping right-to-left shows a red background with
  Icons.delete.
- **Undo:** a floating SnackBar with an UNDO action puts the item back at its
  original index.
- **Empty state:** when all items are removed, the screen shows an icon,
  "Catalog is Empty" and a "Reset Catalog" button that restores the seed data.

In Chrome the mouse is enabled as a drag device so pull-to-refresh works
without a touch screen.

## LW9 — Global Cart with Provider

Entry point: lib/lab9/main_lab9.dart

    flutter run -d chrome -t lib/lab9/main_lab9.dart

- **CartProvider** (ChangeNotifier) stores the cart, item count and total price.
- **ChangeNotifierProvider** wraps MaterialApp so every screen shares one cart.
- **Catalog screen:** 6 products with Add to Cart / Remove toggles and a live
  AppBar badge (Consumer).
- **Cart screen:** selected products, individual remove buttons, total price
  and a Clear All button.
- Changes on the cart screen update the catalog immediately: button states and
  the badge are rebuilt with context.watch.

## LW10 — Cloud Product Explorer and Detail Carousel

Entry point: lib/lab10/main_lab10.dart

    flutter run -d chrome -t lib/lab10/main_lab10.dart

Data comes from https://fakestoreapi.com/products.

- **Model:** Product.fromJson converts the price with
  (json['price'] as num).toDouble() and uses null-safe fallbacks. The nested
  rating object is parsed into rating and reviewCount.
- **Network:** http.get with a 10 second timeout and try-catch. Status 200 is
  parsed, 404 and 5xx show a clear error message.
- **Three UI states:** loading spinner, product list (ListView.separated with
  image thumbnails, titles, ratings and RefreshIndicator) and an error screen
  with a Retry Connection button that reloads without restarting the app.
- **Detail screen:** Hero transition (product_image_{id}), PageView.builder
  carousel with a page counter (1 / 3) and animated dots, category badge,
  description and a sticky Add to Cart button.
- **Share:** a bottom sheet with the deep link narxoz://store/product/{id} and
  a copy button.

## Project Structure

    lib/
      main.dart
      data/products.dart
      models/
        product.dart
        cart_item.dart
        order.dart
        delivery.dart
      state/
        favorites_model.dart
        cart_model.dart
        orders_model.dart
        app_settings.dart
      screens/
        registration_screen.dart
        root_screen.dart
        feed_tab.dart
        favorites_tab.dart
        profile_tab.dart
        detail_screen.dart
        cart_screen.dart
        checkout_screen.dart
        order_success_screen.dart
        orders_screen.dart
        tracking_screen.dart
        smart_catalog_screen.dart
      widgets/
        product_cover.dart
        product_info.dart
        product_grid.dart
        cart_action_bar.dart
      lab9/
        main_lab9.dart
        cart_provider.dart
        catalog_screen.dart
        cart_view_screen.dart
      lab10/
        main_lab10.dart
        product.dart
        product_service.dart
        product_image.dart
        product_list_screen.dart
        product_detail_screen.dart
        share_sheet.dart

## Run

From the repository root:

    cd ProjectIOS
    flutter pub get
    flutter run -d chrome

Other entry points:

    flutter run -d chrome -t lib/lab9/main_lab9.dart
    flutter run -d chrome -t lib/lab10/main_lab10.dart

For Xcode, open ProjectIOS/ios/Runner.xcworkspace.

## Checks

Inside ProjectIOS:

    dart format lib
    flutter analyze

## Limitations

- Registration is local; there is no server account or sign-in.
- The Profile screen only displays saved data; it cannot be edited.
- Favorites reset after a full restart.
- Order tracking is a demo timer, not a real delivery service.
- Changes in Smart Catalog are not saved; Reset Catalog restores the seed data.
- The LW9 cart is separate from the main app cart and is kept in memory only.
- The LW10 API gives one image per product, so the carousel repeats it 3 times.
- The LW10 deep link is shown as text; it is not registered in the system.
- Prices and ratings in the main app are demo data.

## Credits

Product images and design inspiration: https://www.maisonmargiela.com/
Fonts: Cormorant Garamond and Roboto Mono.
LW10 data: https://fakestoreapi.com/

Educational project.