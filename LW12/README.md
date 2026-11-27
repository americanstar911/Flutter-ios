# LW12 — Auth & Shopping Cart with BLoC

Laboratory Work 12, Cross-Platform Mobile Application Development (Flutter & Dart).
Narxoz University, School of Digital Technologies.

A small 3-screen app that uses `flutter_bloc` and `equatable`:
login with `AuthCubit`, a product catalog and a cart with `CartBloc`.

## Test account

- Email: `student@narxoz.kz`
- Password: `123456`

Any other data shows a red SnackBar with an error.

## Screens

1. **Login** — email and password fields. `BlocConsumer<AuthCubit, AuthState>`:
   - `listener`: red floating SnackBar on `AuthError`, opens the catalog on `AuthSuccess`.
   - `builder`: shows `CircularProgressIndicator` instead of the button while `AuthLoading`.
2. **Catalog** — list of products with an "Add" button (sends `AddProductEvent`).
   The cart icon in the AppBar has a live badge with the number of items
   (`BlocBuilder<CartBloc, CartState>`).
3. **Cart** — selected items, delete button for each item (`RemoveProductEvent`),
   total price and "Clear All" button (`ClearCartEvent`).

## State management

**AuthCubit** — states: `AuthInitial`, `AuthLoading`, `AuthSuccess(username, email)`,
`AuthError(message)`. Method `login(email, password)` emits `AuthLoading`,
waits 2 seconds (fake server), then emits `AuthSuccess` or `AuthError`.

**CartBloc** — events: `AddProductEvent(product)`, `RemoveProductEvent(productId)`,
`ClearCartEvent()`. State: `CartState(items)` with `count` and `totalPrice`.

All states, events and the `Product` model extend `Equatable`.

## Project structure

    lib/
      main.dart
      models/product.dart
      data/products.dart
      cubit/auth_state.dart
      cubit/auth_cubit.dart
      bloc/cart_event.dart
      bloc/cart_state.dart
      bloc/cart_bloc.dart
      screens/login_screen.dart
      screens/catalog_screen.dart
      screens/cart_screen.dart
    test/widget_test.dart

## Run

    cd LW12
    flutter pub get
    flutter run

Dependencies in `pubspec.yaml`:

    flutter_bloc: ^8.1.3
    equatable: ^2.0.5

Tests:

    flutter test

## Defense notes

- **BlocBuilder vs BlocListener**: `BlocBuilder` rebuilds widgets when the state
  changes (button -> loader, cart badge). `BlocListener` runs one-time actions
  (SnackBar, navigation) and does not build anything. `BlocConsumer` is both together.
- **Role of Equatable**: it compares objects by their `props`, not by memory address.
  Bloc skips a new state that is equal to the old one, so the UI is not rebuilt
  for nothing. Without it, two `CartState` with the same items would be different objects.

## Author

Nurdaulet Orazgeldy
