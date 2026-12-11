# Circuit

A Flutter storefront for browsing electronics, clothing, jewelry and laptops.
Explore the catalog as a guest, search within a department and sort by price.
Sign in to save products from any department to favorites, manage the shopping bag and view your account.

<img src="docs/storefront.png" width="320" alt="Circuit home screen with the laptop collection and four departments">

## Run locally

```sh
flutter pub get
flutter run
```

## Tests

```sh
flutter test
```

Laptop selections sync through Elwekala. For the other four departments,
Circuit stores bag quantities and favorites on this device for the signed-in
shopper. They persist across app restarts and signing out. A mixed bag shows
a USD catalog subtotal alongside the laptop subtotal in the supplier’s units.
