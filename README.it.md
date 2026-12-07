# Free Booklet Maker

**Stampa di libretti gratuita e open source per macOS, direttamente dalla finestra di stampa.**

[English](README.md) · [Français](README.fr.md) · [Español](README.es.md)

<p align="center"><img src="docs/screenshot.png" width="460" alt="Il pannello di Free Booklet Maker"></p>

Free Booklet Maker trasforma qualsiasi documento in un libretto a punto metallico: due pagine per foglio, nell'ordine giusto per piegare, inserire i fogli uno nell'altro e graffettare. Si trova nel menu **PDF** della finestra di stampa di macOS, quindi funziona da Anteprima, Pages, Word, dal browser: da qualsiasi app che stampa.

![Come vengono disposte le pagine sui fogli](docs/imposition.png)

## Funzioni

- **Funziona da qualsiasi app**: File → Stampa… → PDF → Free Booklet Maker.
- **Segue la tua carta**: scegli A4 e ottieni un libretto A5, US Letter dà un libretto half-letter, A3 dà un libretto A4. Funziona anche con la carta senza bordi.
- **Pagine bianche gestite in automatico** quando le pagine non sono un multiplo di 4. Scegli tu dove vanno: divise tra inizio e fine, prima della quarta di copertina, subito dopo la copertina o in fondo.
- **Compensazione del creep**: le pagine centrali vengono spostate leggermente verso la piega in base al peso della carta, con un'impostazione a parte per una copertina più spessa.
- **Apre il risultato in Anteprima**, pronto da stampare, e ricorda le ultime impostazioni.
- **16 lingue**, scelte in base alla lingua del Mac.
- **Niente da prendere sulla fiducia**: qualche centinaio di righe di Swift, compilate sul tuo Mac. Nessuna app, nessun account, nessun tracciamento.

## Installazione

Apri Terminale e incolla:

```bash
curl -fsSL https://raw.githubusercontent.com/GabMo777/free-booklet-maker/main/install.sh | bash
```

La prima volta macOS può proporti di installare gli Strumenti da riga di comando di Apple, gratuiti, che servono per compilare. Accetta, aspetta che l'installazione finisca e rilancia il comando.

Preferisci leggere prima il codice? Clona il repository, guarda la cartella `src/` e poi lancia `./install.sh`.

## Uso

1. Apri il documento e scegli **File → Stampa…**
2. Scegli la **carta** su cui stamperai (per esempio A4, oppure A4 senza bordi se la stampante lo permette). È lei a decidere il formato del libretto e i margini.
3. Apri il menu **PDF** in basso a sinistra e scegli **Free Booklet Maker**.
4. Controlla le opzioni e clicca **Crea**. Il libretto si apre in Anteprima.
5. Stampalo **fronte-retro, con rilegatura sul lato corto**. Piega i fogli, inseriscili uno nell'altro e graffetta sulla piega.

## Opzioni

| Opzione | Cosa fa |
|---|---|
| Carta interno | Peso delle pagine interne, serve a stimare il creep. |
| Carta copertina | Peso del foglio della copertina, se è diverso. |
| Compensa lo scorrimento (creep) | Sposta le pagine interne verso la piega (una frazione di millimetro per foglio), così dopo la rifilatura i margini restano uguali. |
| Pagine bianche | Dove vanno le pagine bianche quando le pagine non sono un multiplo di 4. |

## Consigli di stampa

- Stampa prima una copia su carta normale: le impostazioni del fronte-retro cambiano da stampante a stampante.
- **Copertina su carta più spessa**: le prime due pagine del PDF del libretto sono il foglio della copertina. Stampale sulla carta della copertina e poi il resto sulla carta dell'interno.
- **La stampante non fa il fronte-retro da sola?** Nella finestra di stampa apri *Gestione carta*, stampa solo le pagine dispari, rimetti la pila nel vassoio e poi stampa solo le pari.
- Tieni i testi ad almeno 5–10 mm dai bordi. Con carta spessa, rifila il bordo esterno con un taglierino dopo aver graffettato.

## Lingue

English, Italiano, Français, Español, Deutsch, Português, Nederlands, Svenska, Polski, Русский, Українська, Türkçe, 日本語, 简体中文, 繁體中文, 한국어.

Le traduzioni sono in [`src/Translations.swift`](src/Translations.swift). La maggior parte è stata preparata con l'aiuto dell'IA, quindi correzioni e nuove lingue da parte di madrelingua sono benvenute. L'autotest fallisce se manca una stringa.

## Disinstallazione

```bash
curl -fsSL https://raw.githubusercontent.com/GabMo777/free-booklet-maker/main/install.sh | bash -s -- --uninstall
```

oppure cancella `~/Library/PDF Services/Free Booklet Maker`.

## Come funziona

macOS esegue qualsiasi programma messo in `~/Library/PDF Services` quando lo scegli dal menu PDF della finestra di stampa, e gli passa il documento come PDF. Free Booklet Maker legge quel PDF con Core Graphics, dispone le pagine a due a due su fogli orizzontali nell'ordine del punto metallico e scrive un nuovo PDF, che si apre in Anteprima.

L'installer compila il codice con `swiftc` e, prima di installare, esegue l'autotest integrato (`--self-test`), che controlla l'ordine delle pagine da 1 a 64 pagine, il riconoscimento della carta e le traduzioni.

Si può anche usare da Terminale:

```bash
~/Library/PDF\ Services/Free\ Booklet\ Maker documento.pdf
```

## Licenza

[MIT](LICENSE) © 2026 Gabriele Montaruli
