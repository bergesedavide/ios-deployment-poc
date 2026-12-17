# Build iOS

## Stato verificato

Al 17 dicembre 2026 Flutter 3.50.0 stable (Dart 3.14.0) è installato in `~/develop/flutter`. L'archivio ufficiale Linux x64 è stato verificato con SHA-256 `6ea2d806fd57269ae783e6788e2a81fc26eaad782f1e0d0ff38623bb765ff9f5`. Git, curl, unzip, xz e zip sono disponibili. L'installazione di sistema di `libglu1-mesa` è stata bloccata dal flag `no new privileges`; il pacchetto ufficiale APT è stato estratto in `~/develop/flutter-deps` e usato tramite `LD_LIBRARY_PATH`, senza modificare Ubuntu. Non sono stati installati Android SDK, Chrome o toolchain Linux desktop. `flutter doctor -v` segnala queste componenti mancanti, non necessarie per le verifiche Dart/SQLite locali o per compilare iOS su GitHub macOS.

Il workflow `.github/workflows/ios-build.yml` usa `macos-15`, installa Flutter stable, crea il progetto Xcode host temporaneo in `ios-host/`, copia `pubspec.yaml` e `lib/`, recupera le dipendenze, esegue `flutter analyze` e `flutter test`, quindi lancia `flutter build ios --release --no-codesign`. Il bundle viene archiviato in `Payload/Runner.app` e caricato come artefatto Actions per 14 giorni. Durante il packaging il workflow controlla l'integrità ZIP, i percorsi `Info.plist` e `Runner`, il bit eseguibile, `CFBundleExecutable` e il Bundle Identifier atteso `com.example.iosDeploymentTest`.

Il sorgente e il workflow sono stati controllati; il workflow non è ancora stato eseguito. Il template Flutter è stato generato in `/tmp` con gli stessi argomenti del workflow: il progetto Xcode imposta `PRODUCT_BUNDLE_IDENTIFIER = com.example.iosDeploymentTest` e `Info.plist` lo legge da `PRODUCT_BUNDLE_IDENTIFIER`. Non esiste ancora un IPA né una build macOS riuscita; struttura e plist dell'artefatto restano da verificare in Actions. L'IPA sarà unsigned, non installabile direttamente su iPhone.

## Installazione locale effettuata

Flutter serve per analisi e sviluppo Dart su Ubuntu; la compilazione iOS resta su macOS con Xcode. La procedura ufficiale indica `curl`, `git`, `unzip`, `xz-utils`, `zip` e `libglu1-mesa`. L'SDK è stato installato nella directory utente; i prerequisiti generali erano già presenti. Per GLU, `sudo apt install` è stato bloccato dall'ambiente e il pacchetto APT è stato estratto localmente, così da evitare modifiche di sistema.

Per riutilizzare l'installazione corrente in una shell:

   ```bash
   export PATH="$HOME/develop/flutter/bin:$PATH"
   export LD_LIBRARY_PATH="$HOME/develop/flutter-deps/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
   flutter --version
   dart --version
   flutter doctor -v
   ```

Il download ufficiale era `flutter_linux_3.50.0-stable.tar.xz`; il checksum è riportato sopra. Il pacchetto `libglu1-mesa` è stato estratto dal repository APT Ubuntu in `~/develop/flutter-deps`. Entrambe le directory possono essere rimosse senza disinstallare componenti di sistema. Non serve Docker.

Fonti: [installazione manuale Flutter per Linux](https://docs.flutter.dev/install/manual), [archivio SDK](https://docs.flutter.dev/install/archive).

## Avviare la build e scaricare l'artefatto

Prima il progetto deve essere caricato in un repository GitHub che contenga il workflow. Per questo progetto il repository richiesto è privato; i runner macOS dei repository privati consumano la quota mensile inclusa e possono generare addebiti una volta superata. Prima del primo run, impostare un budget che arresti l'utilizzo prima di qualsiasi spesa aggiuntiva. Se la quota gratuita termina, non rilanciare il job. Dal repository GitHub:

1. Aprire **Actions** e selezionare **iOS unsigned build**.
2. Avviare **Run workflow** per il branch desiderato, oppure generare un evento push/ pull request previsto dal file YAML.
3. Attendere che il job `build` termini con esito verde. Se fallisce, aprire il job e leggere il primo step fallito: non esiste un artefatto valido finché il job non termina con successo.
4. Dalla pagina del run, sezione **Artifacts**, scaricare `ios_deployment_test-unsigned`. GitHub scarica un contenitore dell'artefatto; al suo interno si trova `ios_deployment_test-unsigned.ipa`. L'artefatto scade dopo 14 giorni.
5. Su Ubuntu, verificare localmente l'archivio scaricato:

   ```bash
   unzip -t ios_deployment_test-unsigned.ipa
   unzip -Z1 ios_deployment_test-unsigned.ipa | grep -Fx 'Payload/Runner.app/Info.plist'
   unzip -Z1 ios_deployment_test-unsigned.ipa | grep -Fx 'Payload/Runner.app/Runner'
   ```

Il workflow controlla inoltre su macOS che `CFBundleIdentifier` sia `com.example.iosDeploymentTest`, che `CFBundleExecutable` sia `Runner` e che `Runner` sia eseguibile. Un Personal Team potrebbe richiedere un Bundle ID univoco sotto il team Apple in fase di firma; non cambiare identificatore prima di aver definito il percorso Impactor.

L'app usa `sqflite`: da codice apre `counter.db`, lo crea con schema versione 1 e inserisce la riga iniziale solo tramite `onCreate`; l'incremento SQLite avviene in transazione prima dell'aggiornamento dell'interfaccia. `flutter test` ha eseguito un test con `sqflite_common_ffi`: ha letto il valore iniziale 0, incrementato fino a 2, chiuso e riaperto il file, poi ha ritrovato 2. Il test copre schema e persistenza SQLite su Ubuntu, non il plugin iOS. La prova di build, firma, installazione e aggiornamento su iPhone resta da eseguire.
