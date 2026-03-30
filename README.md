# GuardianPulse 🛡️

> *"When you can't call for help — your phone calls for you."*

**GuardianPulse** is a 100% offline passive safety system for Android. It silently monitors sensors, detects emergencies, and sends SMS alerts to trusted contacts — no internet required.

Developed by **Akanksha**

---

## Features

| Module | Description |
|---|---|
| **Pulse** | Accelerometer, gyroscope and microphone continuously monitor for falls, struggles and screams |
| **SilentShield** | Covert mode activates silently via triple power press, safe word or manual trigger |
| **WitnessNet** | Broadcasts a BLE emergency signal to nearby devices for evidence collection |
| **Alert Engine** | Sends GPS-tagged SMS alerts to all trusted contacts — offline, no internet needed |
| **Decoy Calculator** | App disguises itself as a calculator. Enter PIN `1108` to trigger SilentShield |

---

## How It Works

GuardianPulse runs silently in the background as a foreground service. The moment an anomaly is detected — a hard fall, sudden struggle, or loud scream — it automatically records audio, captures GPS location, broadcasts a BLE emergency signal and sends SMS alerts to every trusted contact. No button press required.

---

## Setup

**Requirements**
- Flutter 3.19+ (stable channel)
- Android device running Android 8.0 (API 26) or higher
- USB debugging enabled on device

**Steps**

```bash
cd guardian_pulse_flutter
flutter pub get
flutter run
```

To build a release APK:

```bash
flutter build apk --release
```

---

## Project Structure

```
lib/
├── main.dart                            Entry point, routing, bottom nav
├── data/
│   ├── db/guardian_database.dart        SQLite — contacts and incidents
│   └── prefs/guardian_prefs.dart        SharedPreferences — settings
├── sensor/
│   └── anomaly_engine.dart              Fall, struggle and scream detection
├── alert/
│   └── alert_engine.dart                Offline SMS + incident logging
├── witness/
│   └── witness_net.dart                 BLE emergency broadcast
├── service/
│   ├── guardian_service.dart            Background service coordinator
│   └── covert_recorder.dart             Silent audio recording
└── ui/
    ├── theme/theme.dart                 Dark theme
    ├── viewmodel/guardian_viewmodel.dart  State management
    └── screens/
        ├── dashboard_screen.dart        Main screen with SOS button
        ├── contacts_screen.dart         Trusted contacts management
        ├── incident_log_screen.dart     Alert history
        ├── settings_screen.dart         Safe word configuration
        ├── permission_screen.dart       First-launch permissions
        └── decoy_calculator_screen.dart SilentShield disguise
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| UI | Flutter + Material 3 |
| State | Provider + ChangeNotifier |
| Database | SQLite via sqflite |
| Sensors | sensors_plus, noise_meter |
| Audio | record package |
| SMS | telephony |
| Location | geolocator |
| Bluetooth | flutter_blue_plus |
| Preferences | shared_preferences |

---

## Permissions

| Permission | Purpose |
|---|---|
| `SEND_SMS` | Send emergency alerts to trusted contacts |
| `ACCESS_FINE_LOCATION` | Attach GPS coordinates to alerts |
| `RECORD_AUDIO` | Detect screams and record evidence |
| `BLUETOOTH_ADVERTISE` | BLE broadcast via WitnessNet |

---

## Demo

1. Open app and grant all permissions
2. Add a trusted contact
3. Tap **ACTIVATE** on the dashboard
4. Shake phone hard → automatic SMS alert fires
5. Tap *Trigger SilentShield manually* → covert mode activates
6. Open decoy calculator → type `1108` → SilentShield triggers silently
7. Check Incident Log → timestamped entries with GPS coordinates

---

*Built with Flutter · Designed for safety · Works completely offline*

**Developed by Akanksha**