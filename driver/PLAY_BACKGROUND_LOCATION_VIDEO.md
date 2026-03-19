# Play Console: Background Location Permission – Video Checklist

Google couldn’t verify your app’s **background location** feature. To pass the “Permissions and APIs that Access Sensitive Information” review, your **declaration video must show** all of the following.

---

## 1. Declared feature

- **Feature:** Background location for **live ride tracking** and **driver availability** (driver app only).
- The driver app shows the **permission screen** (with “Location Access for Drivers” and the **“Background location”** section) **before** any system permission dialog.

---

## 2. What the video must show (in order)

Record a single, continuous screen recording on a **real Android device** (no emulator). Show:

| Step | What to show | Why |
|------|---------------------|-----|
| **A** | Open the **driver app** and go through login until you reach the **permission screen**. | So reviewers see the in-app flow. |
| **B** | On the permission screen, **scroll so the full text is visible**, including the **“Background location”** heading and the sentence: *“Location may be collected when the app is in the background or not in use to support live ride tracking and service availability.”* | **Prominent disclosure** for background location (required by policy). |
| **C** | Tap **“I Agree & Continue”**. | This is how the user **triggers** the prominent disclosure and the runtime permission. |
| **D** | **First system dialog** (location permission): show the dialog and choose **“While using the app”** (or “Allow” depending on OS). | Device **runtime permission** with user consent. |
| **E** | **Second system dialog** (background location): show the **“Allow all the time?”** (or similar) dialog and choose **“Allow all the time”**. | Proves you request **background** location and that the user consents. |
| **F** | After permissions are granted, show the **feature in action**: e.g. driver **Home**, tap **Go online**, then either (1) **minimize the app** and show (e.g. from another device or customer app) that the driver’s location still updates, or (2) **navigate during a ride** so it’s clear location is used for live tracking. | Proves the app **uses location in the background** for the declared purpose. |

---

## 3. Tips

- **Length:** About 1–2 minutes is enough if all steps above are clear.
- **No cuts:** One continuous recording from permission screen → dialogs → feature in use.
- **Device:** Use a real phone; Android 10+ so the “Allow all the time” dialog appears.
- **Account:** Use a test driver account that can go online and be tracked.
- If the permission screen was already shown before (e.g. in a previous session), **clear app data** or use a fresh install so the permission screen appears again when you open the app.

---

## 4. After recording

1. **Play Console** → Your app → **Policy** → **App content** → **Permissions and APIs that access sensitive information**.
2. **Resubmit or update** the declaration form and **attach this video** where it asks for a demo of the background location feature.
3. In the form, describe the feature as: **“Live ride tracking and driver availability – location is used in the background so riders can see the driver’s position during a trip and the platform can match nearby drivers.”**

---

## 5. If you don’t use background location

If you decide **not** to use background location:

- **Driver app:** Remove `ACCESS_BACKGROUND_LOCATION` from `driver/android/app/src/main/AndroidManifest.xml` and remove any code that requests “Always” / background location (e.g. `Permission.locationAlways`, `enableBackgroundMode`). Driver location would then only update while the app is in the foreground.
- **Customer app:** Does not declare `ACCESS_BACKGROUND_LOCATION` in the source manifest; no change needed unless you add it later.

For a taxi driver app, keeping background location and submitting the video as above is usually the right approach.
