# SemakSedia

Clickable Flutter prototype of a UNITEN club equipment rental app, with renter, club representative and admin roles. All data is mock data. See [PRODUCT.md](PRODUCT.md) for what the product is meant to do.

## Setup

1. Install [Flutter](https://docs.flutter.dev/get-started/install) (built with Flutter 3.50.3 / Dart 3.14.3) and [Git](https://git-scm.com/downloads).
2. Get the code:
   ```
   git clone https://github.com/akmlhrzz-blip/semaksedia.git
   cd semaksedia
   ```
3. Add the fonts. They are not in this repository because Apple's licence does not allow sharing the files. Download SF Pro from [Apple's fonts page](https://developer.apple.com/fonts/), create the folder `assets/fonts`, and copy in these six files:
   - `SF-Pro-Text-Regular.otf`
   - `SF-Pro-Text-Medium.otf`
   - `SF-Pro-Text-Semibold.otf`
   - `SF-Pro-Text-Bold.otf`
   - `SF-Pro-Display-Semibold.otf`
   - `SF-Pro-Display-Bold.otf`

   The app will not build without them.
4. Run it:
   ```
   flutter pub get
   flutter run -d chrome
   ```

## Sharing changes

Get the latest version before you start editing:

```
git pull
```

When you are done:

```
git add .
git commit -m "Describe what you changed"
git push
```

## Where things are

| Path | Contents |
| --- | --- |
| `lib/main.dart` | App start, iPhone frame, tabs for each role |
| `lib/screens/` | The screens |
| `lib/ui.dart` | Shared glass components |
| `lib/theme.dart` | Colours and text styles |
| `lib/data.dart` | Mock data and rental rules |
| `assets/` | Images and 3D models |
