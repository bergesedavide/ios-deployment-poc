# Fattibilità tecnica

Aggiornato al 17 dicembre 2026. Il flusso Ubuntu → GitHub Actions macOS → IPA unsigned → firma e installazione USB da Ubuntu è **tecnicamente plausibile**, ma non dimostrato end-to-end. Nessuna credenziale Apple è stata usata o aggiunta al progetto. Il solo pacchetto di sistema previsto è stato estratto in spazio utente perché l'installazione con sudo è bloccata dall'ambiente.

## Esito per fase

| Passo | Esito | Note |
|---|---|---|
| Codice Flutter su Ubuntu | Sì | Flutter 3.50.0/Dart 3.14.0 installati in `~/develop/flutter`; analisi e test SQLite passati. |
| Compilazione iOS | Sì, su macOS hosted | GitHub Actions fornisce runner macOS; la build unsigned non contiene un certificato personale. |
| Firma gratuita su Ubuntu | Dichiarata, non verificata | Impactor documenta l'uso di Apple Account per richiedere certificato/profilo e firmare localmente; il repository originale è ora archiviato. |
| Installazione USB | Supportata dal progetto, non verificata qui | Impactor usa la libreria `idevice` per installare dopo la firma. `ideviceinstaller` non è necessario al percorso integrato. |
| Rinnovo | Possibile manualmente, con riserve | Il profilo Personal Team dura 7 giorni. Impactor dichiara auto-refresh in test e Linux refresh su USB con limitazioni. |
| Trasporto USB e pairing | Verificati | Diagnostica host del 17 dicembre 2026: usbmuxd attivo, dispositivo Apple enumerato, pairing validato. |
| Prova installazione/rinnovo | Non verificata | Nessuna IPA installata o app avviata su iPhone. |

## Prima build Flutter della PoC (17 dicembre 2026)

- Flutter 3.50.0 stable e Dart 3.14.0 sono installati in `~/develop/flutter`; SHA-256 dell'archivio verificato: `6ea2d806fd57269ae783e6788e2a81fc26eaad782f1e0d0ff38623bb765ff9f5`. `libglu1-mesa` non è stato installato a livello sistema: `sudo` fallisce per `no new privileges`; pacchetto APT estratto localmente in `~/develop/flutter-deps`. Gli avvisi Android, Chrome e toolchain Linux desktop di `flutter doctor` non bloccano questo progetto.
- `flutter pub get` completato; `flutter analyze` → `No issues found`; `flutter test` → 1 test superato, che verifica creazione, incremento e persistenza dopo chiusura/riapertura SQLite via FFI. Questo non testa ancora il plugin nativo iOS.
- È stato inizializzato Git localmente; il commit è in preparazione e verrà controllato prima di creare il repository remoto. Il nome scelto non compare tra i repository visibili dell'account GitHub collegato al momento del controllo.
- Il workflow usa runner macOS, installa Flutter stable, esegue analyze/test e crea un archivio release unsigned. Template iOS Flutter generato localmente con gli stessi parametri conferma `com.example.iosDeploymentTest`; `Info.plist` usa la build setting Xcode. Struttura IPA e Bundle ID nell'app compilata restano da verificare nel run Actions reale.
- `flutter build ios --release --no-codesign` non produce da solo un IPA esportabile; il workflow impacchetta `Runner.app` in una cartella `Payload/` dentro lo ZIP `.ipa`. La firma/installazione non fa parte di questa build.

## Strumenti Linux

- **Impactor** ([documentazione](https://impactor.claration.dev/docs/introduction/), [repository](https://github.com/claration/impactor), [release v2.7.3](https://github.com/claration/impactor/releases/tag/v2.7.3)) dichiara supporto Linux, Apple Account signing, richiesta di certificato e provisioning, firma con `apple-codesign-rs` e installazione USB via `idevice`. La release include `Impactor-linux-x86_64.appimage` con SHA-256 `9c420954a5edb6cbd14ed389adf8665e1f84561e66c3eb0fe9eb6b8fcb6ad90f`. Il report precedente riferisce avvio dell'AppImage su Ubuntu 26.04; lo stato attuale fornito dall'utente è che l'iPhone appare nella GUI. Il repository originale è archiviato dal 4 dicembre 2026 (sola lettura), quindi non sono attesi fix o release future. La documentazione Linux segnala che drag-and-drop può non funzionare su Wayland: usare il selettore file.
- **usbmuxd / libimobiledevice**: presenti (pacchetti `usbmuxd`, `libimobiledevice-utils`, libreria `libimobiledevice-1.0-6` e glue). Diagnostica host non privilegiata del 17 dicembre 2026: servizio systemd `usbmuxd` active/running; `idevice_id -l` ha elencato un dispositivo; `lsusb` ha mostrato Apple USB vendor/device ID `05ac:12a8`; `idevicepair validate` ha restituito `SUCCESS`. Gli identificativi sono omessi. La precedente esecuzione dentro la sandbox falliva (`idevice_id` lista non disponibile, libusb `-99`, systemd bus non accessibile): era un limite del contesto, non prova di un guasto USB host. Il daemon ha anche registrato un tentativo di lettura di un record in `/var/lib/lockdown` non trovato durante l'avvio; la validazione pairing successiva ha avuto successo, quindi questo log non è stato trattato come blocco.
- **ideviceinstaller**: comando non presente. Non è una dipendenza del flusso integrato di Impactor, che documenta l'installazione attraverso la propria libreria `idevice`. Serve solo se si vuole provare separatamente il trasporto di un IPA già firmato compatibile; non può firmare né generare provisioning.
- **AltServer-Linux** ([sorgente](https://github.com/NyaMisty/AltServer-Linux), [release](https://github.com/NyaMisty/AltServer-Linux/releases)) ha una release stabile visibile v0.0.5 e prerelease per Wi-Fi refresh; richiede dipendenze/servizio Anisette e ha segnalazioni di accesso Apple/compatibilità recenti. Una guida aggiornata riporta problemi di firma su iOS 26 con binari che non avviano, perciò non lo adottiamo come percorso primario. Non lo consideriamo equivalentemente mantenuto/affidabile rispetto a un flusso verificato sul dispositivo.

Nessuna credenziale è stata inserita. Per la prova futura, autenticarsi solo nella UI dell'AppImage ufficiale e non in script, argomenti CLI, workflow, repository o log. Usare l'interfaccia per gestire eventuale 2FA; chiudere/rimuovere log diagnostici se contengono dati account.

## Limiti Apple Personal Team

La documentazione Apple dichiara per Personal Team: massimo 10 App ID, 3 dispositivi e 3 app installate per dispositivo; profili di provisioning validi 7 giorni. Dopo la scadenza serve rifirmare e reinstallare/refreshare l'app. Il README di Impactor dice che il certificato creato dura 365 giorni: la scadenza pratica dell'app gratuita resta comunque quella più breve del provisioning. È adatto a test personali, non a distribuzione App Store. [Apple Developer: account e Personal Team](https://developer.apple.com/help/account/basics/about-your-developer-account)

## Build unsigned e firma successiva

`flutter build ios --release --no-codesign` produce il bundle `.app` (non esporta automaticamente un IPA). Il workflow impacchetta quel bundle in una struttura `Payload/Runner.app` in un archivio ZIP con estensione `.ipa`. L'azione Flutter non è ancora stata eseguita, quindi il contenuto è definito dal workflow ma non verificato da artefatto. Impactor dichiara di firmare app e installarle con certificato/profilo richiesti ad Apple, quindi l'IPA unsigned è coerente con il suo flusso previsto; la compatibilità concreta del bundle Flutter unsigned resta da provare. Non installare il file unsigned con `ideviceinstaller`.

L'app non usa capability Apple speciali e contiene un solo target, riducendo le incompatibilità; tuttavia il risultato effettivo della firma deve essere validato su iOS/iPhone specifici. Il bundle ID generato dal template è `com.example.iosDeploymentTest` salvo rinomina da parte dell'utente o del tool di firma; lo strumento può doverlo rendere univoco.

## Ambiente osservato

Su Ubuntu 26.04 x86_64: `usbmuxd` 1.1.1 e libimobiledevice 1.4.0 presenti; `idevice_id`, `idevicepair`, `ideviceinfo` presenti; `ideviceinstaller` assente ma non necessario al sideload integrato. La diagnostica con accesso host ha rilevato il dispositivo USB e validato il pairing. Nella sandbox, systemd/libusb restano non accessibili. Flutter 3.50.0/Dart 3.14.0 sono installati nell'home; GLU è estratto in spazio utente, senza modifiche di sistema. Docker non serve.

## Stato Impactor al 17 dicembre 2026

L'AppImage ufficiale x86_64 v2.7.3 è stata verificata tramite il suo SHA-256. Il report precedente riferisce l'avvio senza FUSE e senza errori fatali, con avvisi grafici non bloccanti. L'utente riferisce che la GUI è aperta e mostra l'iPhone 13; questa fase non ha ripetuto l'ispezione visiva. Il repository è archiviato. Resta una segnalazione non risolta di refresh su iOS 27.2: il rinnovo su iOS 27.2.1 non va dato per certo.

## Verifica riconoscimento Impactor (17 dicembre 2026)

- Il processo GUI `AppRun` resta attivo con l'utente normale (UID 1000); Impactor non è stato lanciato con `sudo`.
- Output di Impactor: nessun log applicativo persistente trovato; stdout vuoto e stderr contiene solo gli avvisi grafici sopra descritti. Il file di configurazione temporaneo contiene il solo socket locale di relaunch, non log di device. Nessun errore di accesso USB compare nell'output di Impactor.
- USB host durante Impactor: `idevice_id -l` continua a enumerare un dispositivo e `idevicepair validate` restituisce `SUCCESS`. Il socket `/run/usbmuxd` è accessibile (mode `0666`); i comandi sono riusciti senza sudo. Nessuna modifica a pairing o configurazione.
- Il journal di usbmuxd mostra che il daemon ha rilevato un device USB Apple; durante l'avvio compaiono anche tentativi di lettura di un record `/var/lib/lockdown` non trovato. Poiché pairing validation continua a riuscire, non è un blocco dimostrato del trasporto; non abbiamo corretto né cancellato record.
- L'ispezione dei socket del processo non ha permesso di attribuire una connessione direttamente a usbmuxd. Senza log di discovery leggibili o lettura visiva della GUI, il riconoscimento **dentro il selettore Impactor non è confermato**. La verifica manuale della GUI resta il passaggio corrente; non è stata iniziata alcuna firma o installazione.

## Costi

Impactor v2.7.3 AppImage, Flutter, SQLite e Personal Team non hanno costi di licenza. Il repository richiesto è privato: GitHub include compute mensile in base al piano, ma l'uso macOS di un repository privato può eccedere l'inclusione ed essere fatturato. Per mantenere il budget a zero, prima di eseguire Actions impostare un budget con arresto dell'utilizzo a zero spesa aggiuntiva e verificare il limite del piano; se l'inclusione termina, i job devono fermarsi. Non avviare run finché il controllo di spesa non è impostato. [GitHub: uso e fatturazione Actions](https://docs.github.com/en/actions/concepts/billing-and-usage), [quote incluse](https://docs.github.com/en/billing/reference/product-usage-included)

## Fonti

- [Apple: Developer account / Personal Team](https://developer.apple.com/help/account/basics/about-your-developer-account)
- [Apple: provisioning profiles e code signing](https://developer.apple.com/documentation/technotes/tn3125-inside-code-signing-provisioning-profiles)
- [Flutter: comportamento `--no-codesign`](https://github.com/flutter/flutter/blob/master/packages/flutter_tools/lib/src/commands/build_ios.dart)
- [Impactor: introduzione e flusso firma](https://impactor.claration.dev/docs/introduction/)
- [Impactor: installazione app](https://impactor.claration.dev/docs/getting-started/installing/)
- [Impactor: repository archiviato](https://github.com/claration/impactor)
- [Impactor: release Linux v2.7.3 e checksum](https://github.com/claration/impactor/releases/tag/v2.7.3)
- [Impactor: issue refresh su iOS 27.2](https://github.com/claration/impactor/issues/311)
- [GitHub Actions: uso e fatturazione](https://docs.github.com/en/actions/concepts/billing-and-usage)
- [GitHub: quote incluse](https://docs.github.com/en/billing/reference/product-usage-included)
- [AltServer-Linux: sorgente](https://github.com/NyaMisty/AltServer-Linux)
- [AltServer-Linux: release](https://github.com/NyaMisty/AltServer-Linux/releases)
- [ideviceinstaller](https://github.com/libimobiledevice/ideviceinstaller)
