# Local Image Assets

Place your local image files in this directory (`assets/images/`).

For example:
- `hero_bg.jpg` (Hero background)
- `espn_bg.jpg` (ESPN section background)
- `show1.jpg` (Top 1: The Punisher)
- `show2.jpg` (Top 2: Send Help)
- `show3.jpg` (Top 3: Daredevil or another movie)
- ...

## How to use them:

1. **Register assets in `pubspec.yaml`**:
   Make sure the assets section is enabled in your `pubspec.yaml` under `flutter:`:
   ```yaml
   flutter:
     assets:
       - assets/images/
   ```

2. **Toggle local assets in code**:
   In `lib/main.dart`, we have configured a flag at the top of the file:
   ```dart
   const bool useLocalAssets = false; // Change to true to load images from this folder
   ```
   When set to `true`, the application will use the local images instead of network URL fallbacks.
