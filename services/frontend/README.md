# Frontend — the Flutter web app

This is the existing Flutter app (`homestay_app`, v0.2.0) — the guest
portal, finance calculators, document studio and hidden admin — built
for the web and served as static files.

Local run (no Docker needed):

```sh
flutter pub get
flutter run -d chrome
# or: flutter build web --release --base-href /homion-app/
```

Docker (draft): the `Dockerfile` here is a two-stage build — Flutter
builds the web app, then nginx serves `build/web` on port 80. It expects
the Flutter SDK image for the build stage; the compose file builds it
as the `frontend` service on `http://localhost:8080`.

Live today: the site is **not** served from here. It is the static
Flutter web build deployed by GitHub Actions to GitHub Pages at
https://ultronnisith.github.io/homion-app/ — see `.github/workflows/pages.yml`.
The Docker frontend is a draft for later, when the API is real.
