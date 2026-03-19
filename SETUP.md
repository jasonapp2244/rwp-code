# MyTaxi – Setup Checklist

This checklist follows the official **mytaxi-documention**. Some steps are already done in the project; others you must run locally (Firebase login, Flutter/Node installs, deploy).

---

## 1. Environment (you do this)

- [ ] **Flutter:** Install Flutter SDK, add `flutter\bin` to PATH, run `flutter doctor`.
- [ ] **Android Studio:** Install Flutter & Dart plugins; create an AVD if you need an emulator.
- [ ] **Node.js:** Install LTS from [nodejs.org](https://nodejs.org) for Firestore import and Cloud Functions.

---

## 2. Firebase Console (you do this)

- [ ] Create a Firebase project (or use existing).
- [ ] **Authentication:** Enable **Phone**, **Google**, and **Apple** in Authentication → Sign-in method.
- [ ] **Blaze plan:** Required for Cloud Functions and some features; upgrade in Firebase Console if needed.

---

## 3. Firestore database import

- [ ] In Firebase Console: **Project Settings → Service accounts** → Generate new private key (Node.js). Save as JSON.
- [ ] Copy that JSON into `Database\Database\config.json` (replace existing).
- [ ] Open terminal in `Database\Database` and run:
  ```bash
  npm install
  node import
  ```
  (Imports `database.json` into your Firestore.)

---

## 4. Firestore indexes

- [ ] Open terminal in `firestore_index\firestore_index` (or where your `firestore.indexes.json` lives).
- [ ] If not done: `firebase init` → choose **Firestore** → link your project.
- [ ] Deploy indexes:
  ```bash
  firebase deploy --only firestore:indexes
  ```

---

## 5. Firebase Cloud Functions

- [ ] Install Firebase CLI: `npm install -g firebase-tools`
- [ ] Login: `firebase login`
- [ ] In project root, go to **function** folder. From `function`:
  ```bash
  cd function
  cd functions
  npm install
  firebase deploy --only functions
  ```
  (Or from repo root: `cd function\functions` then the same commands.)

---

## 6. Admin panel

- [ ] **Firebase (Flutter):** From **admin** folder:
  ```bash
  cd admin
  dart pub global activate flutterfire_cli
  flutterfire configure --project=YOUR_PROJECT_ID
  ```
  When asked, select **web** only.

- [ ] **Google Maps (web):**  
  - Get an API key (Cloud Console → APIs: Maps JavaScript API, etc.).  
  - In **admin\web\index.html** replace `AIzaSyBYDKJ5fDp5uvzG7K9pqhtqP7DRoUmnOv8` in the script tag with your key.  
  - Also add the same key in Firestore **settings → constant** (e.g. `googleMapKey`) so the admin app can load it at runtime.

- [ ] **CORS (if admin uses Storage):** In Google Cloud Shell:
  ```bash
  echo '[{ "origin": ["*"], "method": ["GET"], "maxAgeSeconds": 3600, "responseHeader": ["Content-Type"] }]' > cors-config.json
  gsutil cors set cors-config.json gs://YOUR_BUCKET_NAME
  ```

- [ ] **Build & deploy**
  - **To your own server:**
    ```bash
    cd admin
    flutter clean && flutter pub get
    flutter build web --release
    ```
    Upload contents of `admin\build\web` to your server.

  - **To Firebase Hosting:**
    ```bash
    cd admin
    firebase init
    ```
    Choose Hosting, set public directory to `build/web`. Then:
    ```bash
    flutter build web --release
    firebase deploy
    ```

---

## 7. Customer & Driver apps

- [ ] **Firebase:** From **customer** and **driver** folders:
  ```bash
  cd customer   # then repeat for driver
  dart pub global activate flutterfire_cli
  flutterfire configure --project=YOUR_PROJECT_ID
  ```
  Select **Android** and **iOS** (not web).

- [ ] **Google Maps:** Already set in:
  - `customer\android\app\src\main\AndroidManifest.xml`
  - `driver\android\app\src\main\AndroidManifest.xml`  
  Replace the existing `com.google.android.geo.API_KEY` value with your key.

- [ ] **Package name:** To change app id, edit:
  - Android: `android/app/build.gradle` / `build.gradle.kts` → `applicationId`, and rename dirs under `android/app/src/main/java/` and all `AndroidManifest.xml` package.
  - iOS: Xcode → Runner → Build Settings → **PRODUCT_BUNDLE_IDENTIFIER**; and `ios/Runner/Info.plist` if needed.

- [ ] **SHA-1 / SHA-256:** For Android, run (Windows):
  ```bash
  keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
  ```
  Add SHA-1 and SHA-256 in Firebase Console → Project Settings → Your apps → Android → Add fingerprint.

- [ ] **Build**
  - APK: `flutter clean && flutter pub get && flutter build apk --release`
  - AAB: `flutter build appbundle --release`

---

## 8. Notifications (Admin panel)

- [ ] In Firebase Console → Project Settings get **Sender ID** and (from Service accounts) the **service account JSON**.
- [ ] Add both in the Admin panel (see doc: “How to Get Notification SenderId and Json File to Add in Admin Panel”).

---

## 9. Landing page (if used)

- [ ] Open the landing page `index.html`, replace the Firebase config object with your project’s Web app config from Firebase Console → Project Settings → Your apps → Web.

---

## Quick automated setup (script)

Run from repo root to install dependencies and get packages:

- **Windows (PowerShell):** `.\scripts\setup.ps1`
- Or run the same commands from `scripts/setup.ps1` manually.

This does **not** run Firebase login, deploy, or Flutter/Firebase configuration; those remain manual as above.

### Deploy Cloud Functions only

After `firebase login`, from repo root:

- **Windows (PowerShell):** `.\scripts\deploy-functions.ps1`

Or manually: `cd function` then `firebase deploy --only functions`.
