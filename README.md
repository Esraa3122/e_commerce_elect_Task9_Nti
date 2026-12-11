# Circuit

A Flutter storefront for browsing electronics, clothing, jewelry and laptops.
Explore the catalog as a guest, search within a department and sort by price.
Sign in to save laptops to favorites, manage the shopping bag and view your account.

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

The four general departments use Fake Store API for browsing. The laptop
catalog, accounts, favorites and shopping bag use Elwekala. The bag subtotal
uses the line totals returned by that service.
