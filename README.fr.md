# Free Booklet Maker

**Impression de livrets gratuite et open source pour macOS, directement depuis la fenêtre d'impression.**

[English](README.md) · [Italiano](README.it.md) · [Español](README.es.md)

<p align="center"><img src="docs/screenshot.png" width="460" alt="La fenêtre de Free Booklet Maker"></p>

Free Booklet Maker transforme n'importe quel document en livret piqué à cheval : deux pages par feuille, dans le bon ordre pour plier, emboîter les feuilles et agrafer. Il se trouve dans le menu **PDF** de la fenêtre d'impression de macOS, donc il fonctionne depuis Aperçu, Pages, Word, le navigateur : depuis toute app qui imprime.

![Disposition des pages sur les feuilles](docs/imposition.png)

## Fonctions

- **Fonctionne depuis toutes les apps** : Fichier → Imprimer… → PDF → Free Booklet Maker.
- **Suit votre papier** : choisissez A4 et vous obtenez un livret A5, US Letter donne un livret half-letter, A3 donne un livret A4. Le papier sans marges fonctionne aussi.
- **Pages blanches gérées automatiquement** quand le nombre de pages n'est pas un multiple de 4. Vous choisissez où elles vont : réparties entre début et fin, avant la 4e de couverture, juste après la couverture ou à la fin.
- **Compensation de la chasse** : les pages centrales sont légèrement décalées vers le pli selon le grammage, avec un réglage à part pour une couverture plus épaisse.
- **Ouvre le résultat dans Aperçu**, prêt à imprimer, et retient vos derniers réglages.
- **16 langues**, selon la langue de votre Mac.
- **Rien à croire sur parole** : quelques centaines de lignes de Swift, compilées sur votre Mac. Pas d'app, pas de compte, pas de pistage.

## Installation

Ouvrez Terminal et collez :

```bash
curl -fsSL https://raw.githubusercontent.com/GabMo777/free-booklet-maker/main/install.sh | bash
```

La première fois, macOS peut proposer d'installer les outils de ligne de commande d'Apple, gratuits, nécessaires à la compilation. Acceptez, attendez la fin de l'installation, puis relancez la commande.

Vous préférez lire le code d'abord ? Clonez le dépôt, regardez le dossier `src/`, puis lancez `./install.sh`.

## Utilisation

1. Ouvrez le document et choisissez **Fichier → Imprimer…**
2. Choisissez le **papier** sur lequel vous imprimerez (par exemple A4, ou A4 sans marges si l'imprimante le permet). C'est lui qui détermine le format du livret et les marges.
3. Ouvrez le menu **PDF** en bas à gauche et choisissez **Free Booklet Maker**.
4. Vérifiez les options et cliquez sur **Créer**. Le livret s'ouvre dans Aperçu.
5. Imprimez-le **en recto verso, reliure bord court**. Pliez les feuilles, emboîtez-les et agrafez sur le pli.

## Options

| Option | Rôle |
|---|---|
| Papier intérieur | Grammage des pages intérieures, sert à estimer la chasse. |
| Papier couverture | Grammage de la feuille de couverture, s'il est différent. |
| Compenser la chasse | Décale les pages intérieures vers le pli (une fraction de millimètre par feuille) pour que les marges restent égales après massicotage. |
| Pages blanches | Où placer les pages blanches quand le nombre de pages n'est pas un multiple de 4. |

## Conseils d'impression

- Imprimez d'abord un exemplaire sur papier ordinaire : les réglages recto verso varient d'une imprimante à l'autre.
- **Couverture sur papier plus épais** : les deux premières pages du PDF du livret forment la feuille de couverture. Imprimez-les sur le papier de couverture, puis le reste sur le papier intérieur.
- **Pas de recto verso automatique ?** Dans la fenêtre d'impression, ouvrez *Gestion du papier*, imprimez seulement les pages impaires, remettez la pile dans le bac, puis imprimez seulement les paires.
- Gardez le texte à au moins 5–10 mm des bords. Avec du papier épais, recoupez le bord extérieur au cutter après l'agrafage.

## Langues

English, Italiano, Français, Español, Deutsch, Português, Nederlands, Svenska, Polski, Русский, Українська, Türkçe, 日本語, 简体中文, 繁體中文, 한국어.

Les traductions se trouvent dans [`src/Translations.swift`](src/Translations.swift). La plupart ont été préparées avec l'aide de l'IA : corrections et nouvelles langues par des locuteurs natifs sont les bienvenues. L'autotest échoue s'il manque une chaîne.

## Désinstallation

```bash
curl -fsSL https://raw.githubusercontent.com/GabMo777/free-booklet-maker/main/install.sh | bash -s -- --uninstall
```

ou supprimez `~/Library/PDF Services/Free Booklet Maker`.

## Fonctionnement

macOS exécute tout programme placé dans `~/Library/PDF Services` quand on le choisit dans le menu PDF de la fenêtre d'impression, et lui transmet le document en PDF. Free Booklet Maker lit ce PDF avec Core Graphics, place les pages deux par deux sur des feuilles à l'italienne dans l'ordre de la piqûre à cheval et écrit un nouveau PDF, qui s'ouvre dans Aperçu.

L'installeur compile le code avec `swiftc` et, avant d'installer quoi que ce soit, lance l'autotest intégré (`--self-test`), qui vérifie l'ordre des pages de 1 à 64 pages, la détection du papier et les traductions.

On peut aussi l'utiliser depuis Terminal :

```bash
~/Library/PDF\ Services/Free\ Booklet\ Maker document.pdf
```

## Licence

[MIT](LICENSE) © 2026 Gabriele Montaruli
