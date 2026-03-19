# Android App Bundle – Wrong signing key

Play Console expects your bundle to be signed with the **original upload key**. If you see:

- **Expected SHA1:** `77:A8:4C:B5:B1:22:73:6D:F1:2C:7E:09:C5:E9:0E:01:45:BF:5F:89`
- **Uploaded SHA1:** `84:BA:A8:04:C0:1E:16:D7:6E:54:80:F2:18:B6:38:57:5F:97:8C:DD`

then the bundle you uploaded was signed with a **different key** (e.g. debug or a new keystore). You must sign with the key that has the **expected** fingerprint.

---

## 1. Use the correct keystore for release

Release builds now use `android/key.properties` and the keystore path inside it:

- **Customer:** `customer/android/key.properties` → `storeFile=upload-keystore.jks` (file: `customer/android/app/upload-keystore.jks`)
- **Driver:** `driver/android/key.properties` → `storeFile=upload-keystore.jks` (file: `driver/android/app/upload-keystore.jks`)

If `key.properties` is missing, the build falls back to the **debug** key (wrong for Play).

---

## 2. Check which key you have

**From the `customer` folder** (so the path to the keystore is `android/app/upload-keystore.jks`):

```bash
cd customer
keytool -list -v -keystore android/app/upload-keystore.jks -alias upload
```

**From the `driver` folder:**

```bash
cd driver
keytool -list -v -keystore android/app/upload-keystore.jks -alias upload
```

Use the store password from `key.properties` (e.g. `@dMin786`) when prompted.

In the output, find **SHA1**. It must be:

`77:A8:4C:B5:B1:22:73:6D:F1:2C:7E:09:C5:E9:0E:01:45:BF:5F:89`

- If it **matches** → use this keystore, ensure `key.properties` points to it and has the correct alias/passwords, then rebuild and upload.
- If it **does not match** → this keystore is not the one Play expects. Use the keystore that was used for the **first** upload of this app (backup, old machine, or Play App Signing).

---

## 3. Use the original upload keystore

- **If you have the original keystore file** (e.g. `original-upload.jks`):
  - Copy it to `customer/android/app/upload-keystore.jks` (or `driver/...` for the driver app).
  - Set `key.properties` so `storeFile` points to that file and alias/passwords match.
  - Rebuild: `flutter build appbundle` in the app directory (`customer` or `driver`).
- **If you no longer have that keystore:** Google cannot accept a different key for an existing app. Options:
  - Use [Play App Signing key recovery](https://support.google.com/googleplay/android-developer/answer/9842756) if you enrolled and lost the upload key.
  - Otherwise you may need to contact [Play support](https://support.google.com/googleplay/android-developer/answer/7218994).

---

## 4. Rebuild and upload

From the **customer** or **driver** folder:

```bash
flutter clean
flutter build appbundle
```

Upload the generated `.aab` from `build/app/outputs/bundle/release/`. Its certificate SHA1 must be `77:A8:4C:B5:B1:22:73:6D:F1:2C:7E:09:C5:E9:0E:01:45:BF:5F:89`.
