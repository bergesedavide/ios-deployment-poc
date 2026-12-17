# Firma e rinnovo con Impactor

## Progetto/release verificati

Impactor dichiara che usa l'Apple Account per registrare il device, richiedere certificati e profili, impostare gli entitlement e rifirmare il pacchetto tramite `apple-codesign-rs`, quindi installarlo sul dispositivo tramite la libreria `idevice`. La guida d'uso descrive import/drag-and-drop IPA e installazione. Questo è il modello previsto per prendere un IPA unsigned e completare localmente signing + provisioning + USB install; non è stato verificato con questa app Flutter.

La release ufficiale Linux x86_64 più recente visibile è [v2.7.3](https://github.com/claration/impactor/releases/tag/v2.7.3), asset `Impactor-linux-x86_64.appimage`, SHA-256 `9c420954a5edb6cbd14ed389adf8665e1f84561e66c3eb0fe9eb6b8fcb6ad90f`. Il checksum è stato ricalcolato sul file scaricato e coincide con il valore pubblicato. Il report precedente conferma l'avvio dell'AppImage; l'utente riferisce che il dispositivo è visibile nella GUI. Il repository originale è archiviato dal 4 dicembre 2026 e read-only: non aspettarsi aggiornamenti, correzioni o risposta agli issue lì. La documentazione Linux avverte di bug e drag-and-drop incompleto su Wayland: preferire il selettore file.

Procedura autenticazione: soltanto la GUI locale dell'AppImage. Non passare password come argomenti CLI, variabili, script o workflow; non usare GitHub Actions per autenticarsi. Nessun login Apple è stato tentato. Trattare i file di chiave/certificato locali creati dal programma come segreti e conservarli solo sul PC protetto; la guida dice che la chiave è salvata localmente. Non condividere export P12 o log contenenti dati personali.

## Rinnovo

Il profilo Personal Team scade dopo 7 giorni. Il certificato locale dichiarato da Impactor può durare 365 giorni, ma non estende la validità del provisioning gratuito. Prima che scada: collegare lo stesso iPhone USB, aprire Impactor e ripetere install/refresh con lo stesso Apple Account e bundle identifier. L'auto-refresh è indicato come sperimentale; su Linux funziona in pratica solo quando il dispositivo è collegato USB. Non fare affidamento sull'aggiornamento automatico. Reinstallare sopra la stessa app e mantenere bundle/team identity dovrebbe aggiornare il container, ma SQLite va verificato con `database_persistence.md`.

## Stato della prova

Procedura di firma/installazione non eseguita e nessuna autenticazione effettuata. Diagnostica host USB del 17 dicembre 2026: il dispositivo è enumerato e `idevicepair validate` ha avuto successo; l'identificativo è omesso. Repository originale archiviato significa rischio crescente di incompatibilità con nuove versioni iOS/Apple auth e nessun aggiornamento dal progetto originale. È aperta una segnalazione di refresh fallito su iOS 27.2; rinnovo con Personal Team su 27.2.1 non confermato: [issue #311](https://github.com/claration/impactor/issues/311).

Apple limita Personal Team a 3 app installate per device, 3 device e 10 App ID; profili e registrazioni scadono dopo 7 giorni. Riferimento: [Apple Developer](https://developer.apple.com/help/account/basics/about-your-developer-account).

Fonti: [introduzione Impactor](https://impactor.claration.dev/docs/introduction/), [guida installazione](https://impactor.claration.dev/docs/getting-started/installing/), [release ufficiale v2.7.3](https://github.com/claration/impactor/releases/tag/v2.7.3).
