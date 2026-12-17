# Installazione con Ubuntu e Impactor

La diagnostica USB è stata completata; installazione e lancio dell'app no. Nessun account Apple è stato usato. Flutter e il prerequisito GLU sono presenti in directory utente; non sono stati installati pacchetti/app di sistema o applicazioni iOS.

## Componenti locali rilevati

- Ubuntu 26.04 LTS x86_64.
- `usbmuxd` presente (pacchetto 1.1.1-7).
- `libimobiledevice-utils` 1.4.0-1build1 e librerie presenti; `idevice_id`, `idevicepair` e `ideviceinfo` eseguibili.
- `ideviceinstaller` assente. Non è richiesto per Impactor: il sideloader documenta installazione via la propria libreria `idevice` dopo la firma.
- Nella sessione con accesso host: `systemctl status usbmuxd` = active/running; `idevice_id -l` enumera un device; `lsusb` mostra un dispositivo USB Apple (ID prodotto `05ac:12a8`); `idevicepair validate` = `SUCCESS`. Nessun UDID è riportato. Dentro la sandbox gli stessi controlli erano bloccati da systemd bus/libusb; non era un difetto dell'host.
- Flutter 3.50.0/Dart 3.14.0 installati in `~/develop/flutter`; GLU estratto in `~/develop/flutter-deps`. Docker non è necessario per installare una app già costruita.

Non manca alcuna dipendenza USB rilevata per Impactor. `ideviceinstaller` è assente, ma opzionale e non necessario al flusso integrato.

## Procedura esatta proposta

1. In GitHub Actions eseguire il workflow iOS e scaricare l'artefatto `ios_deployment_test-unsigned`. Il workflow crea un archivio con `Payload/Runner.app`; Flutter `--no-codesign` non produce da solo un IPA. La run non è ancora stata eseguita e quindi la struttura non è ancora confermata da un artefatto reale.
2. Scaricare esclusivamente la release ufficiale [Impactor v2.7.3 x86_64 AppImage](https://github.com/claration/impactor/releases/download/v2.7.3/Impactor-linux-x86_64.appimage) dal [rilascio GitHub](https://github.com/claration/impactor/releases/tag/v2.7.3). SHA-256 locale verificato: `9c420954a5edb6cbd14ed389adf8665e1f84561e66c3eb0fe9eb6b8fcb6ad90f`, corrispondente a quello pubblicato. File in `/tmp/Impactor-linux-x86_64-v2.7.3.appimage`. In questo host `/dev/fuse` manca; `--appimage-extract-and-run` ha avviato l'app senza montare FUSE e senza installare un pacchetto di sistema. Il processo GUI è rimasto attivo senza errori fatali; la vista del device selector non è stata verificabile con gli strumenti di ispezione disponibili. Il repository originale è archiviato.
3. Collegare iPhone sbloccato con cavo dati, scegliere “Trust/Autorizza” sul telefono e attendere la comparsa in Impactor. Il collegamento USB e pairing risultano validati dai comandi `systemctl status usbmuxd`, `idevice_id -l`, `lsusb` e `idevicepair validate`. L'utente riferisce che l'iPhone è visibile nella GUI Impactor. Non riportare UDID.
4. In Impactor selezionare/importare il file `.ipa` tramite file picker (drag-and-drop può non funzionare su Wayland). In UI locale seguire sign-in/2FA, selezionare device e richiesta di installazione. L'applicazione deve applicare Personal Team provisioning e firma prima di installarla via USB. Password mai in shell, CLI, script o repository. Questo passaggio non è stato ancora provato con l'IPA Flutter PoC.
5. Se necessario, abilitare Developer Mode in Impostazioni > Privacy e sicurezza > Modalità sviluppatore e confermare il trust dello sviluppatore da Impostazioni > Generali > VPN e gestione dispositivo.
6. Aprire l'app, annotare versione e valore iniziale, incrementare e riaprire per verificare SQLite. Per il rinnovo, ripetere via USB con lo stesso account e bundle ID entro 7 giorni; seguire il test di aggiornamento in `database_persistence.md`.

## Blocchi e costi

Blocco attuale: nessun IPA prodotto da una run Actions e nessuna app installata. L'utente riferisce che Impactor mostra il dispositivo. Una segnalazione aperta descrive refresh fallito con Impactor su iOS 27.2; la release 2.7.3 non documenta una correzione esplicita. Il rinnovo su 27.2.1 è quindi un rischio concreto. La conclusione di compatibilità resta provvisoria finché firma, installazione, avvio e refresh non sono provati sull'iPhone 13. Impactor originale è archiviato dal 4 dicembre 2026.

Costo software e firma Personal Team: 0 €. Il repository scelto è privato. GitHub applica quote mensili incluse per i runner hosted nei repository privati; l'uso macOS oltre quota può essere fatturato. Prima di avviare Actions impostare il budget di spesa con arresto a zero spesa aggiuntiva e verificare che la quota del piano non sia esaurita. [Uso e fatturazione Actions](https://docs.github.com/en/actions/concepts/billing-and-usage), [quote incluse](https://docs.github.com/en/billing/reference/product-usage-included).
