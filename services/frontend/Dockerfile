# syntax=docker/dockerfile:1
# Frontend draft: build the Flutter web app, serve it with nginx.
# NOTE: the build stage needs the Flutter SDK. The GitHub Pages deploy
# (pages.yml) is what serves the live site today; this image is for the
# containerised draft only.
FROM ghcr.io/cirruslabs/flutter:3.50.0 AS build
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .
RUN flutter build web --release --base-href /

FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
