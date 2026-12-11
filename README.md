# Circuit

A Flutter electronics storefront with a photographic aurora backdrop, frosted panels and a matching Circuit launcher icon. The first launch introduces the catalog, favorites and bag. Returning shoppers go directly from the splash to the store.

<img src="docs/storefront.png" width="320" alt="Circuit storefront">

## Run

```sh
flutter pub get
flutter run -d chrome
```

For Android or iOS, select a connected device with `flutter devices` and run `flutter run`. Run the test suite with `flutter test`.

## Data

The catalog reads [Beeceptor products](https://fake-store-api.mock.beeceptor.com/api/products). The sample service returns illustrative image URLs; matching local product artwork ships with the app. If the service is unreachable, the store labels a bundled snapshot and offers a retry.

Favorites and bag quantities are saved with SharedPreferences on the current device or browser. Guests can shop immediately. Signed-in and guest lists are kept separately. Existing local account selections remain accessible; Beeceptor products use a separate ID namespace. Account sign-in, registration and profile use the existing Elwekala account service.
