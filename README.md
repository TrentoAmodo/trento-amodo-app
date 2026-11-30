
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

## Project status

The frontend is currently under development.

