# Installer et tester

Commandes à lancer dans PowerShell, depuis le dossier qui contient
`pubspec.yaml`.

## Sur le PC

```powershell
flutter pub get
flutter analyze
flutter test
flutter test --update-goldens tool/screenshots_test.dart
```

La dernière commande régénère les captures de `docs/images`. Elle est à lancer
après chaque changement d'interface, et les captures sont à relire.

## Sur un téléphone Android

1. Toucher 7 fois « Numéro de build » dans « À propos du téléphone ».
2. Activer « Débogage USB », brancher le téléphone et accepter l'autorisation.
3. Lancer `flutter run`.

Pour une version rapide, sans outils de développement :

```powershell
flutter build apk --release --target-platform android-arm64
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r `
  build\app\outputs\flutter-apk\app-release.apk
```

`install -r` garde la progression des enfants. Ne pas utiliser
`flutter install` : il désinstalle d'abord l'ancienne version et efface tout.

Sans `android/key.properties`, l'APK est signé avec la clé de debug du PC. Il
sert aux essais : passer ensuite à la clé définitive oblige à désinstaller
l'application, ce qui efface la progression. Avant, la sauvegarder depuis
Espace parents, Réglages, puis la restaurer à la première ouverture.

## Réglages pour un PC de 8 Go

`android/gradle.properties` limite la mémoire de Gradle à 2 Go et le nombre de
tâches à 2. La compilation Kotlin incrémentale est coupée, car elle échoue quand
le projet et le cache Dart sont sur deux lecteurs.
