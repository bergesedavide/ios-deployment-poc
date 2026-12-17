# Persistenza SQLite e test di aggiornamento

Il contatore è salvato con `sqflite` in `counter.db`, nella directory database privata dell'app. Alla prima apertura viene creata la tabella `counter` e inserito il valore iniziale 0. Ogni tocco aggiorna SQLite prima di aggiornare l'interfaccia.

## Test richiesto su iPhone

Non ancora eseguito: richiede installazione riuscita su un iPhone fisico e due build firmate. Registrare data, modello/iOS, versioni app e valori osservati.

1. Installare la build 1 firmata via Impactor, aprire e incrementare fino a un valore riconoscibile (per esempio 7); chiudere e riaprire l'app, verificando che mostri lo stesso valore.
2. Incrementare il build number/versione in `pubspec.yaml`, produrre una nuova build Actions e scaricarla.
3. Firmare e installare la nuova versione sullo stesso dispositivo con lo stesso Apple Account e bundle identifier, usando l'aggiornamento dell'app esistente.
4. Aprire l'app e verificare che il valore sia ancora 7; poi annotare il risultato. Non considerare superato il test fino alla prova sul dispositivo.

Un aggiornamento installato sopra l'app mantiene normalmente il suo container e il database. La disinstallazione elimina il container dell'app e quindi questo database; reinstallando dopo la disinstallazione il contatore riparte da 0. Non esiste backup remoto in questa PoC.

## Test SQLite locale

Il test `test/counter_database_test.dart` è stato eseguito con `flutter test` su Ubuntu: crea il database, verifica il valore iniziale, esegue due incrementi, chiude e riapre il file SQLite, e verifica che il valore resti 2. Usa la stessa classe `CounterDatabase` dell'app con l'implementazione SQLite FFI. Conferma la logica/schema condivisa e la persistenza del file su Ubuntu; non sostituisce la verifica del plugin SQLite nativo iOS né il test aggiornamento/reinstallazione su iPhone.
