# PulseSense

PulseSense is a Flutter prototype for caregiver monitoring of sample wearable
vital-sign readings. It includes local demo authentication, a four-tab dashboard,
patient detail views, alert acknowledgment, and caregiver action logs.

## Run locally

```shell
flutter pub get
flutter run
```

Demo sign-in:

- Username: `nurse`
- Password: `pulse123`

Care logs and alert status are stored locally with `shared_preferences`. Patient
measurements are fixed sample data for demonstration only; they are not live
sensor readings. Replace the sample patient source and local authentication
service with a backend / Firebase integration when connecting real devices.
