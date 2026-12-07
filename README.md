# Free Booklet Maker

**Free, open-source booklet printing for macOS, straight from the Print dialog.**

[Italiano](README.it.md) · [Français](README.fr.md) · [Español](README.es.md)

<p align="center"><img src="docs/screenshot.png" width="460" alt="The Free Booklet Maker dialog"></p>

Free Booklet Maker turns any document into a saddle-stitched booklet: two pages on each sheet, in the right order to fold, nest and staple. It lives in the **PDF** menu of the macOS Print dialog, so it works from Preview, Pages, Word, your browser — any app that prints.

![How the pages are arranged on the sheets](docs/imposition.png)

## Features

- **Works from any app**: File → Print… → PDF → Free Booklet Maker.
- **Follows your paper**: choose A4 and you get an A5 booklet, US Letter gives a half-letter booklet, A3 gives an A4 booklet. Borderless paper works too.
- **Blank pages handled for you** when the page count isn't a multiple of 4. You choose where they go: split between start and end, before the back cover, right after the cover, or at the end.
- **Creep compensation**: the center pages are nudged toward the fold according to the paper weight, with a separate setting for a heavier cover.
- **Opens the result in Preview**, ready to print, and remembers your last settings.
- **16 languages**, following your macOS language.
- **Nothing to trust blindly**: a few hundred lines of Swift, compiled on your own Mac. No app, no account, no tracking.

## Install

Open Terminal and paste:

```bash
curl -fsSL https://raw.githubusercontent.com/GabMo777/free-booklet-maker/main/install.sh | bash
```

The first time, macOS may offer to install Apple's free Command Line Tools, which are needed to compile. Accept, wait for the installation to finish, then run the command again.

Prefer to read the code first? Clone the repository, look at `src/`, then run `./install.sh`.

## Use

1. Open your document and choose **File → Print…**
2. Pick the **paper** you will print on (for example A4, or A4 borderless if your printer supports it). It decides the booklet size and the margins.
3. Open the **PDF** menu at the bottom left and choose **Free Booklet Maker**.
4. Check the options and click **Create**. The booklet opens in Preview.
5. Print it **double-sided, flipping on the short edge**. Fold the sheets, nest them, staple on the fold.

## Options

| Option | What it does |
|---|---|
| Inside paper | Weight of the inside pages, used to estimate creep. |
| Cover paper | Weight of the cover sheet, if it's different. |
| Compensate for creep | Shifts the inner pages toward the fold (a fraction of a millimetre per sheet) so the margins stay even after trimming. |
| Blank pages | Where blank pages go when the page count isn't a multiple of 4. |

## Printing tips

- Print one copy on plain paper first: duplex settings vary between printers.
- **Cover on heavier paper**: the first two pages of the booklet PDF are the cover sheet. Print them on cover stock, then the rest on the inside paper.
- **No automatic duplex?** In the Print dialog open *Paper Handling*, print the odd pages only, put the stack back in the tray, then print the even pages only.
- Keep text at least 5–10 mm (¼ in) from the edges. With thick paper, trim the outer edge with a cutter after stapling.

## Languages

English, Italiano, Français, Español, Deutsch, Português, Nederlands, Svenska, Polski, Русский, Українська, Türkçe, 日本語, 简体中文, 繁體中文, 한국어.

The translations live in [`src/Translations.swift`](src/Translations.swift). Most of them were drafted with AI help, so corrections and new languages from native speakers are very welcome. The self-test fails if a string is missing.

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/GabMo777/free-booklet-maker/main/install.sh | bash -s -- --uninstall
```

or delete `~/Library/PDF Services/Free Booklet Maker`.

## How it works

macOS runs any program placed in `~/Library/PDF Services` when you pick it from the PDF menu of the Print dialog, and hands it the document as a PDF. Free Booklet Maker reads that PDF with Core Graphics, places the pages two by two on landscape sheets in saddle-stitch order and writes a new PDF, which opens in Preview.

The installer compiles the source with `swiftc` and runs the built-in self-test (`--self-test`) before installing anything. The test checks the page order for 1 to 64 pages, the paper detection and the translations.

You can also run it from Terminal:

```bash
~/Library/PDF\ Services/Free\ Booklet\ Maker document.pdf
```

## License

[MIT](LICENSE) © 2026 Gabriele Montaruli
