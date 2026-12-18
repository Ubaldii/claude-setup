# CLAUDE.md — istruzioni personali (Windows 11)

## Creazione di nuovi progetti

- Ogni progetto va in una **cartella dedicata** sotto
  `<cartella progetti>\<NomeProgetto>\`
  (nome in PascalCase, niente spazi).
- In ogni progetto crea sempre:
  - `README.md` — panoramica e istruzioni d'uso in italiano;
  - `CLAUDE.md` — stack, mappa file, convenzioni e trappole specifiche;
  - `.gitignore` adeguato (anche se il repo non viene inizializzato subito).
- Preferisci la soluzione **senza build e senza dipendenze** quando il progetto
  non richiede davvero un framework (es. PWA in HTML/CSS/JS vanilla + IndexedDB).
  Prima di installare toolchain pesanti (Node, Flutter, SDK vari) **chiedi**.

## Commit e PR

- A fine lavoro **non proporre il testo del commit**: ricordami `/create-pr` in una
  riga. Lo lancio io: fa commit, push e apre la PR in **draft**, poi si ferma.
- Il commit porta **solo il titolo**; la descrizione con le righe `- [ ]` va nella PR.
- Niente commit, push o PR se non lo chiedo.

## Stato di questa macchina (verificato 2026-08-31)

- **Non installati:** Node.js / npm / npx, Flutter / Dart, Python reale
  (`python.exe` è solo lo stub del Microsoft Store: non eseguirlo).
- **Disponibili:** Git, VS Code, Microsoft Edge
  (`C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe`).
- Shell primaria: **Windows PowerShell 5.1**. È anche disponibile un tool Bash
  (Git Bash) con sintassi POSIX separata.

## Trappole PowerShell 5.1

- Legge i file `.ps1` UTF-8 **senza BOM come CP1252**: trattini lunghi (—),
  virgolette tipografiche e lettere accentate possono diventare caratteri che
  il parser tratta da delimitatori di stringa. **Tieni gli script `.ps1`,
  `.cmd`, `.bat` in ASCII puro** (o salvali con BOM).
- Niente `&&` / `||` / operatore ternario. Concatenazione: `A; if ($?) { B }`.
- `New-Item -Force` su un file esistente lo **tronca**: non usarlo per un
  "touch".

## Anteprima locale senza toolchain

Non essendoci Node né Python, per servire file statici (necessario per service
worker / IndexedDB, che da `file://` non funzionano) usa un piccolo server
`serve.ps1` basato su `System.Net.HttpListener` — vedi il progetto
`MenuSettimanale` per un modello riutilizzabile (`http://localhost:<porta>/`,
funziona senza privilegi di amministratore).

## Smoke test senza browser interattivo

Edge headless:

```
"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" ^
  --headless=new --disable-gpu --no-sandbox ^
  --user-data-dir="<cartella temporanea>" ^
  --virtual-time-budget=15000 --dump-dom  http://localhost:<porta>/
```

Aggiungi `--screenshot="<path assoluto .png>"` per un'immagine (usa un path
**assoluto**, altrimenti "Accesso negato"). Nota: sotto
`--virtual-time-budget` le callback IndexedDB non scattano — codice che dipende
da IndexedDB dovrebbe avere un fallback/timeout per restare testabile.
