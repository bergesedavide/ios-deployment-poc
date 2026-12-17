# iOS Deployment Test

Proof of Concept Flutter per costruire un'app iOS da GitHub Actions su macOS e prepararla per la firma personale da Ubuntu.

La schermata mostra `iOS Deployment Test`, un contatore SQLite persistente e la versione/build dell'app. Il workflow produce un artefatto **unsigned**: non installarlo direttamente. Per la firma su Linux e i limiti Apple, consultare [fattibilità](documentation/feasibility.md), [build](documentation/build.md), [installazione](documentation/installation.md), [firma](documentation/signing.md) e [test SQLite](documentation/database_persistence.md).

## Stato

Flutter 3.50.0 stable e Dart 3.14.0 sono installati in `~/develop/flutter`. `flutter analyze` non segnala problemi; il test SQLite su Ubuntu verifica inizializzazione, incrementi e persistenza dopo riapertura del database. Il workflow macOS è preparato ma non è stato ancora eseguito: non è stato generato un IPA e l'app non è stata firmata o installata su iPhone. Il criterio di completamento end-to-end resta aperto fino alla prova fisica di installazione, persistenza e aggiornamento.
