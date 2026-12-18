---
name: flusso-agenti
description: Decides how many agents a code change needs by size - none (the main agent does it with regole-codice and test-mirati), one a-dev per vertical slice, several a-dev in parallel for independent features - followed by one a-review, and how context passes between them through a single handoff file. Covers when to resume an agent with SendMessage versus starting a new one, and the token/duration report after each agent. Use it before delegating any code change, bug fix or feature to the a-* agents.
---

# Flusso agenti

Ogni subagent parte a freddo: sa solo quello che c'è nel prompt. Un agente in più costa un avvio
senza cache, un passaggio di consegne e latenza. Va speso solo quando porta almeno una di queste
cose: **parallelismo**, un **contesto pesante da tenere fuori dal main**, un **modello più
economico** per il lavoro di volume, uno **sguardo indipendente** (review).

**Niente catene**: solo il main lancia agenti. Un agente non ne invoca mai un altro e non gli passa
lavoro.

Le competenze stanno nelle skill (`regole-codice`, `test-mirati`), non negli agenti: le carica chi
lavora, main compreso. Non si divide il lavoro per layer (backend/frontend) né per fase (lettura,
test): si divide per **feature**.

Il main (opus) tiene il controllo: misura il lavoro, legge, decide, rivede, fa la build finale.

## 1. Misura il lavoro

| Taglia | Segnali | Flusso |
| --- | --- | --- |
| **Piccola** | 1-3 file, nessun contratto pubblico, nessuna logica critica | Il main da solo: legge, modifica con `regole-codice`, builda e lancia `test-mirati`. |
| **Media** | una feature, anche su più layer, contratti invariati o poco cambiati | Il main da solo, come sopra. Rivede il proprio diff prima di chiudere. |
| **Grande, una feature** | molti file, contratto nuovo/cambiato, logica critica (calcoli, paghe, permessi), migrazioni | Il main scrive il pacchetto -> **un a-dev** -> **a-review** (modo 1) -> correzioni all'a-dev. |
| **Grande, più feature indipendenti** | due o più fette che non condividono file | Il main scrive il pacchetto con una sezione per fetta -> **un a-dev per fetta, in parallelo, senza build** -> build del main -> **una sola a-review** -> correzioni agli autori. |

- Nel dubbio fra due taglie scegli la più piccola e sali se emerge complessità.
- Dichiara all'utente la taglia in una riga, prima di partire.
- Se l'utente chiede esplicitamente un agente o un flusso, fai come chiede.

**Esplorazione**: se l'area è ampia o sconosciuta e serve solo la sintesi, usa l'agente built-in
`Explore`. **a-reader** si usa solo in `crea-issue`. **a-doc** quando serve documentazione esterna.

**Modello di a-dev**: opus di default. Per una fetta meccanica e voluminosa (rinomine, mappature,
tanti file uguali) passa `model: sonnet` al lancio.

## 2. Il pacchetto di passaggio

- Percorso: `<scratchpad>/handoff-<issue o slug>.md` (mai dentro il repo).
- Lo scrive il main. Contiene: la richiesta dell'utente **alla lettera**, le decisioni già prese, regole del progetto che si applicano **citate per intero** con la
  fonte, comandi di build/test, file da toccare con estratti `path:riga-riga`, esempio da imitare,
  test esistenti, rischi e punti aperti. Con più fette: una sezione per fetta con i **suoi** file, e
  i contratti condivisi fissati in testa.
- Agli agenti si passa **il percorso**, non il contenuto incollato. Non rileggono `CLAUDE.md` né le
  regole: è già tutto lì. Aprono solo le righe indicate dei file che modificano.
- Chi implementa **aggiunge in fondo** la propria sezione (`## a-dev <fetta>`): file toccati, scelte,
  comportamenti coperti dai test, esito build/test.
- Se a un agente manca qualcosa, lo legge nel codice e lo aggiunge al pacchetto. Se succede spesso,
  il pacchetto del main era scarso: annotalo.

## 3. Parallelo

- Più a-dev insieme solo se le fette non condividono file e i contratti fra loro sono nel pacchetto.
- In parallelo **non buildano**: due build sullo stesso progetto si bloccano a vicenda sugli output e le cache
  di build. Il main builda quando hanno finito tutti e manda gli errori all'autore giusto.
- Mai due agenti che toccano gli stessi file.

## 4. Review e correzioni

- **a-review modo 1** (lavoro in corso) dopo ogni taglia grande, una sola istanza anche con più fette.
- **Resta indipendente**: nel prompt solo il diff da guardare, la richiesta e il percorso del
  pacchetto, mai il resoconto di a-dev. Le decisioni dell'utente prese in corsa vanno scritte **in testa**
  al pacchetto, perché a-review salta le sezioni `## a-dev`.
- **a-review modo 2** (PR o modifiche finali) solo se l'utente lo chiede.
- Le correzioni tornano **all'autore senza chiedere all'utente**, tranne quelle marcate **decisione
  utente** (comportamento, regole di prodotto, design). Il main scarta prima le proposte sbagliate o
  fuori scope, e riporta le altre all'utente col loro peso reale, senza gonfiarle.

### Riprendere o ripartire

- **Riprendi la stessa istanza** con `SendMessage` se ha usato meno di ~200k token ed è ferma da meno
  di un'ora: ha ancora file e ragionamento in cache.
- **Istanza nuova** (`Agent`) se ha superato ~200k token o è ferma da più di un'ora: la cache è
  scaduta e riprenderla costa quasi quanto rileggere, con un contesto vecchio.
- Prima di ritirare un'istanza grande, falle scrivere nel pacchetto ciò che serve a chi la sostituisce
  (stato, scelte fatte, cosa resta). La nuova istanza riceve il percorso del pacchetto più le
  correzioni.

## 5. Build e test

- Chi lavora da solo (main o a-dev unico) builda in silenzio e lancia i test senza ribuildare (skill
  `test-mirati`).
- Il main fa la **build finale** dopo l'ultimo agente.
- La suite completa resta all'utente.

## 6. Report dopo ogni agente

Dopo ogni agente il main scrive all'utente una riga: `agente — token — durata — esito`, prendendo
token e durata dal risultato dell'agente. A fine lavoro, il totale. Servono a misurare se il flusso
conviene. Segnala ogni passo sopra ~200k token o ~20 minuti.

I resoconti degli agenti l'utente non li vede: riportagli ciò che conta, cioè decisioni aperte, test
non eseguiti e cose non verificate.

## 7. Modelli

Main, a-dev e a-review: opus (a-dev su sonnet solo per fette meccaniche, vedi sopra). a-doc,
a-reader, a-story: sonnet. Tutti a effort medium.
