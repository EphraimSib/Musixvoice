# Release signing (do this before publishing on the Play Store)

1. Create a release key once, on your computer or in Termux:
   keytool -genkey -v -keystore musixvoice-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias musixvoice
2. Keep musixvoice-release.jks and its passwords OUT of GitHub. Back them up in two safe places.
   If you lose this key you can never update your app.
3. In GitHub: Settings > Secrets and variables > Actions, add secrets for the key file (base64),
   the keystore password, the key password and the alias. The build reads them from there.
4. Never commit .jks, key.properties or passwords. The .gitignore additions in this update block them.
