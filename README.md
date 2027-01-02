
# TrentoAModo-app
*(Work in progress – this README will be updated as the project develops.)*
Flutter frontend for TrentoAModo, a walking route application that helps pedestrians explore Trento based on their personal preferences.

## Tech stack

- Flutter
- Dart
- REST API (.NET backend)

## Requirements

Before running the project, make sure you have:

- Git
- Flutter SDK (currently developed with Flutter 3.50.1)
- VS Code or Android Studio
- Google Chrome for web testing
- Android SDK and emulator for Android testing

You can check your Flutter installation with:

```bash
flutter doctor
```

## Getting started

Clone the repository:

```bash
git clone https://github.com/TrentoAmodo/trento-amodo-app.git
cd trento-amodo-app
git switch dev
```

Install the project dependencies:

```bash
flutter pub get
```

## Running the application

### Web

```bash
flutter run -d chrome
```

### Android

Start an Android emulator or connect an Android device.

```bash
flutter devices
flutter run
```


## Testing

Run the automated tests:

```bash
flutter test
```

Check the code for issues:

```bash
flutter analyze
```

## Project structure

```text
lib/
  components/    Reusable UI components
  screens/       Application screens
  theme/         Colors, typography and spacing
  main.dart      Application entry point

test/            Automated tests
```

The project structure will be extended as new features are implemented.

## Development workflow

- Use `dev` as the development branch.
- Create a separate branch for new features.
- Follow the specifications and tasks documented in Jira.
- Run tests before creating a pull request.
- Request a peer review before merging completed features.

To test a feature that has not been merged yet, switch to its corresponding feature branch and run `flutter pub get` again.

## Staging releases

Merging `dev` into `main` deploys the web app to https://trento-amodo.briansivieri.com and publishes an Android APK in the [GitHub releases](https://github.com/TrentoAmodo/trento-amodo-app/releases). Both use the staging API.

To install the app, open the latest release on an Android phone, download the `.apk` file and allow the installation from your browser when asked.

See [deploy/SERVER_SETUP.md](deploy/SERVER_SETUP.md) for the one-time server and secrets setup.

## Project status

The frontend is currently under development.



## Address autocomplete and current location

The Flutter frontend uses the backend geocoding endpoints directly:

- `GET /addresses/search?q=<text>&limit=5` powers the address suggestions. Suggestions are requested after 3 characters with a 300 ms debounce.
- A route endpoint is enabled only after both origin and destination have been selected from the returned suggestions. Their WGS84 coordinates are retained in `RouteConfiguration`.
- The location icon in the starting-point field requests the device position through `geolocator`, then calls `GET /addresses/reverse?lat=<lat>&lon=<lon>` to show a readable address. If reverse geocoding has no match, the coordinates are still retained under the label “Posizione attuale”.

Configure the API URL at build/run time:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:5121
```

For Android Emulator use `http://10.0.2.2:5121`; for a physical device use the development machine's LAN IP and make sure the API listens on an address reachable from the device. Flutter Web geolocation requires HTTPS (or localhost), and the API must allow the frontend origin through CORS.

The client accepts search results as a JSON array or as an object containing `candidates`, `results`, `items`, `addresses`, or `matches`. Each candidate must expose `label` and WGS84 coordinates (`latitude`/`longitude` or `lat`/`lon`). Reverse lookup reads `label`/`displayName`, or composes a label from the street, house number and postal code fields.
