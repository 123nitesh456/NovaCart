# Novacart: Flutter Ecommerce Shopping App

DEVSOURCE / DEVCAMP 2.0, Week 4, Project 4

Novacart is a Material 3 shopping app built with Flutter. It loads real product
data from the DummyJSON REST API, manages shared state with Provider and keeps
the cart and favourites on the device with SharedPreferences.

## Features

| Area | What it does |
|---|---|
| Home | Branding, greeting, search bar, promo banner, categories, featured products, product grid |
| Product details | Image gallery, description, price, rating, category, availability, quantity, Add to Cart, favourite, reviews |
| Cart | Change quantities, remove (button or swipe) with Undo, subtotal, delivery, grand total |
| Checkout | Mock order summary and confirmation; no payment is taken |
| Favourites | Save, remove with Undo, open details, empty state |
| Search | Search by name, filter by category, sort by price or rating, clear filters |
| States | Loading skeleton, error with retry, empty states, pull to refresh |

Business rules:

- Adding a product that is already in the cart increases its quantity.
- Quantity is limited to available stock (maximum 99).
- Delivery costs $4.99 and is free for orders of $50.00 or more. This is an
  app rule for the demo checkout and does not come from the API.

## Technology stack

- Flutter 3.47 or newer, Dart 3.13 or newer
- Material 3 through the `material_ui` package. Flutter 3.50 deprecated
  `package:flutter/material.dart` in favour of this package.
- `provider` for state management
- `http` for REST requests
- `shared_preferences` for local persistence

## API used

[DummyJSON](https://dummyjson.com/docs/products) is a free test API. No API key
is needed.

| Request | Purpose |
|---|---|
| `GET https://dummyjson.com/products?limit=0` | All products |
| `GET https://dummyjson.com/products/categories` | Category names and slugs |

`ApiService` sends the requests with a 15 second timeout and converts the JSON
into `Product`, `Review` and `ProductCategory` objects. Server errors, timeouts,
connection failures and invalid data become an `ApiException` with a readable
message, which the UI shows with a **Try again** button. If only the categories
request fails, categories are derived from the product data.

The catalogue is downloaded once, so search, filtering and sorting run
instantly on the device.

## State management with Provider

Each provider extends `ChangeNotifier`. `MultiProvider` in `main.dart` makes
them available to every screen.

| Provider | Responsibility |
|---|---|
| `ProductProvider` | API data, loading status, errors, search, category and sort |
| `CartProvider` | Cart items, quantities, stock limits and totals |
| `FavouriteProvider` | Saved products |
| `NavigationProvider` | Selected bottom navigation tab |

Widgets use `context.watch` or `context.select` to rebuild when data changes and
`context.read` to call actions. Because all screens share one instance of each
provider, a change made on one screen appears everywhere.

Prices are converted to whole cents before any arithmetic, so totals have no
floating-point rounding errors.

## Local data persistence

The cart and favourites are stored with `SharedPreferencesAsync` as JSON strings:

| Key | Content |
|---|---|
| `cart_items_v1` | Product snapshot and quantity for each cart item |
| `favourite_products_v1` | Product snapshot for each favourite |

- Every change is saved immediately. Writes are queued so they stay in order.
- `main()` loads both lists before the first screen appears.
- Damaged entries are skipped instead of crashing the app.
- Full product snapshots are saved, so the cart and favourites still list their
  items offline. Images need a connection unless already in memory.
- Saved prices and stock are the values from when the product was added.

## Folder structure

```
lib/
  main.dart
  models/      product.dart, cart_item.dart, product_category.dart
  services/    api_service.dart, storage_service.dart
  providers/   product_provider.dart, cart_provider.dart,
               favourite_provider.dart, navigation_provider.dart
  screens/     main_shell.dart, home_screen.dart, search_screen.dart,
               product_details_screen.dart, cart_screen.dart,
               checkout_screen.dart, favourites_screen.dart
  widgets/     product_card.dart, product_grid.dart, category_list.dart,
               bottom_nav_bar.dart, loading_widget.dart, error_widget.dart,
               empty_state.dart and other reusable widgets
  utils/       app_theme.dart, constants.dart, formatters.dart,
               responsive.dart, shop_actions.dart
test/          unit tests and a widget test
```

## Installation and running

1. Install [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or newer
   and check the setup:

   ```bash
   flutter --version
   flutter doctor
   ```

   If your version is older, run `flutter upgrade`.

2. Open the `novacart` folder in a terminal (or in VS Code).

3. Generate the platform folders. This is needed only once and keeps the
   existing Dart code:

   ```bash
   flutter create --platforms=android,web .
   ```

4. Download the packages:

   ```bash
   flutter pub get
   ```

5. Start an Android emulator or connect a phone, then run:

   ```bash
   flutter run
   ```

   To run in Chrome, use a fixed port so saved data stays under the same
   address:

   ```bash
   flutter run -d chrome --web-port=5000
   ```

### Building a release APK

Release builds need the internet permission. Add this line to
`android/app/src/main/AndroidManifest.xml`, just above `<application`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Then run:

```bash
flutter build apk --release
```

The APK is created in `build/app/outputs/flutter-apk/`.

### Checks and tests

```bash
flutter analyze
flutter test
```

## Troubleshooting

| Problem | Fix |
|---|---|
| `version solving failed` mentioning the SDK | Run `flutter upgrade` |
| No devices found | Start an emulator, or use `-d chrome` |
| Products do not load in a release APK | Add the internet permission shown above |
| Changes to dependencies not picked up | Run `flutter clean`, then `flutter pub get` |

## Application screenshots

Save your screenshots in the `screenshots/` folder with these names, then
remove the backticks and use `![Home](screenshots/home.png)` to display each one.

| Screen | File |
|---|---|
| Home | `screenshots/home.png` |
| Product details | `screenshots/details.png` |
| Search and filters | `screenshots/search.png` |
| Cart | `screenshots/cart.png` |
| Checkout summary | `screenshots/checkout.png` |
| Favourites | `screenshots/favourites.png` |

## Demo video

**Demo video link:** _to be added after recording_

Suggested order: browse Home, search and filter, open a product, add it to the
cart, change quantities, save a favourite, check out, then fully close and
reopen the app to show that saved data returns.
