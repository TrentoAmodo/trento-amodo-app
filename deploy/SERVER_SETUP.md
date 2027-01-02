# Staging setup (one-time)

`.github/workflows/deploy-staging.yml` runs on every push to `main`. After
`flutter analyze` and `flutter test` pass, it:

- builds the web app and deploys it to the staging server;
- builds a signed Android APK and publishes it as a GitHub pre-release
  (`v<version>-staging.<run number>`).

The web app is served by the same server as the backend. This guide assumes the
server was already prepared with the backend's `deploy/SERVER_SETUP.md` (deploy
user, firewall, nginx and certbot).

There is no iOS package: installing an app on an iPhone requires signing it with
an Apple Developer account.

## 1. DNS

Add a record for `trento-amodo.briansivieri.com` pointing to the staging
server, with the same settings as `trento-amodo-api.briansivieri.com`
(proxied through Cloudflare).

## 2. Deploy directory

On the server, as root:

```sh
mkdir -p /var/www/trento-amodo-app/releases
chown -R tam-deploy:tam-deploy /var/www/trento-amodo-app
```

## 3. nginx and TLS

Copy `deploy/nginx/trento-amodo-app.conf` from this repository to
`/etc/nginx/sites-available/` on the server, then as root:

```sh
ln -s /etc/nginx/sites-available/trento-amodo-app.conf /etc/nginx/sites-enabled/
nginx -t && systemctl reload nginx
certbot --nginx -d trento-amodo.briansivieri.com
```

HTTPS is required: browsers only share the user's location with secure pages.
The site answers 404 until the first deploy creates the `current` symlink.

## 4. CORS on the backend

The browser calls the API from another origin, which the backend must allow. Add
this line to `/etc/trento-amodo-api/environment` (if `Cors__AllowedOrigins__0` is
already used, take the next free number):

```sh
Cors__AllowedOrigins__0=https://trento-amodo.briansivieri.com
```

Then restart the API:

```sh
systemctl restart trento-amodo-api
```

## 5. Android signing key

Create the key once and **keep a backup of the file and its password**. Every
release must use the same key: if it is lost, users have to uninstall the app
before installing a new version.

`keytool` comes with the JDK (and with Android Studio, in `jbr/bin`). Run it
outside the repository; it asks for the password:

```sh
keytool -genkeypair -v -keystore trento-amodo-upload.jks -storetype PKCS12 -alias upload -keyalg RSA -keysize 2048 -validity 10000
```

To print the file as Base64, for the secret below:

```sh
base64 -w0 trento-amodo-upload.jks
```

Builds without `android/key.properties`, such as local ones, still use the debug
key. An APK signed with one key cannot replace one signed with the other.

## 6. GitHub secrets

Organization secrets, shared with the backend. This repository must be allowed to
use them (organization Settings → Secrets and variables → Actions → secret →
Repository access):

- `T55_STAGING_DEPLOY_HOST`
- `T55_STAGING_DEPLOY_KEY`

Secrets of the `staging` environment of this repository (Settings → Environments →
staging → Environment secrets), which the `web` and `android` jobs run in:

- `ANDROID_KEYSTORE_BASE64`: the key file from step 5, as Base64
- `ANDROID_KEYSTORE_PASSWORD`: its password
- `MAPTILER_API_KEY` (optional): without it, the map uses the OpenStreetMap tiles

The MapTiler key ends up inside the published app and can be extracted from it:
restrict it to the staging domain in the MapTiler dashboard, and consider a
separate key for mobile.

## Rolling back the web app

The server keeps the last five releases. As `tam-deploy`:

```sh
ls -1t /var/www/trento-amodo-app/releases
ln -sfn /var/www/trento-amodo-app/releases/<version> /var/www/trento-amodo-app/current
```
