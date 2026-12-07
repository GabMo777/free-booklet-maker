#!/bin/bash
# Free Booklet Maker — installer
#
#   Install:    curl -fsSL https://raw.githubusercontent.com/GabMo777/free-booklet-maker/main/install.sh | bash
#   Uninstall:  curl -fsSL https://raw.githubusercontent.com/GabMo777/free-booklet-maker/main/install.sh | bash -s -- --uninstall
#
# It compiles the source on your Mac with Apple's free Command Line Tools and puts the result in
# ~/Library/PDF Services, which adds "Free Booklet Maker" to the PDF menu of every Print dialog.

set -euo pipefail

NAME="Free Booklet Maker"
DEST="$HOME/Library/PDF Services"
RAW_URL="https://raw.githubusercontent.com/GabMo777/free-booklet-maker/main"
SOURCES=("src/main.swift" "src/Translations.swift")

# Messages in the user's macOS language (English when not available)
LANG_CODE="$(defaults read -g AppleLanguages 2>/dev/null | sed -n '2p' | tr -d ' ",' | cut -c1-2 || true)"
msg() {
  local key="$1"
  case "$LANG_CODE:$key" in
    it:removed)   echo "Free Booklet Maker è stato rimosso." ;;
    fr:removed)   echo "Free Booklet Maker a été supprimé." ;;
    es:removed)   echo "Free Booklet Maker se ha eliminado." ;;
    de:removed)   echo "Free Booklet Maker wurde entfernt." ;;
    pt:removed)   echo "O Free Booklet Maker foi removido." ;;
    ru:removed)   echo "Free Booklet Maker удалён." ;;
    *:removed)    echo "Free Booklet Maker has been removed." ;;

    it:tools)     echo "Per compilare servono gli Strumenti da riga di comando di Apple (gratuiti). Completa l'installazione che si apre, poi rilancia questo comando." ;;
    fr:tools)     echo "La compilation nécessite les outils de ligne de commande d'Apple (gratuits). Terminez l'installation qui s'ouvre, puis relancez cette commande." ;;
    es:tools)     echo "Para compilar se necesitan las herramientas de línea de comandos de Apple (gratuitas). Completa la instalación que se abre y vuelve a ejecutar este comando." ;;
    de:tools)     echo "Zum Kompilieren werden die kostenlosen Befehlszeilentools von Apple benötigt. Schließen Sie die Installation ab, die sich öffnet, und führen Sie diesen Befehl erneut aus." ;;
    pt:tools)     echo "Para compilar são necessárias as Ferramentas de Linha de Comando da Apple (gratuitas). Conclua a instalação que se abre e execute este comando novamente." ;;
    ru:tools)     echo "Для сборки нужны бесплатные инструменты командной строки Apple. Завершите открывшуюся установку и снова запустите эту команду." ;;
    *:tools)      echo "Compiling needs Apple's free Command Line Tools. Finish the installation that opens, then run this command again." ;;

    it:download)  echo "Scarico il codice sorgente…" ;;
    fr:download)  echo "Téléchargement du code source…" ;;
    es:download)  echo "Descargando el código fuente…" ;;
    de:download)  echo "Quellcode wird geladen …" ;;
    pt:download)  echo "Baixando o código-fonte…" ;;
    ru:download)  echo "Загрузка исходного кода…" ;;
    *:download)   echo "Downloading the source code…" ;;

    it:compile)   echo "Compilo…" ;;
    fr:compile)   echo "Compilation…" ;;
    es:compile)   echo "Compilando…" ;;
    de:compile)   echo "Kompilieren …" ;;
    pt:compile)   echo "Compilando…" ;;
    ru:compile)   echo "Сборка…" ;;
    *:compile)    echo "Compiling…" ;;

    it:testfail)  echo "L'autotest non è riuscito: non installo nulla. Apri una segnalazione su GitHub con il messaggio qui sopra." ;;
    fr:testfail)  echo "L'autotest a échoué : rien n'est installé. Ouvrez un ticket sur GitHub avec le message ci-dessus." ;;
    es:testfail)  echo "La autoprueba ha fallado: no se instala nada. Abre un issue en GitHub con el mensaje de arriba." ;;
    de:testfail)  echo "Der Selbsttest ist fehlgeschlagen: Es wird nichts installiert. Bitte melden Sie es auf GitHub mit der Meldung oben." ;;
    pt:testfail)  echo "O autoteste falhou: nada foi instalado. Abra um issue no GitHub com a mensagem acima." ;;
    ru:testfail)  echo "Самопроверка не пройдена, ничего не установлено. Сообщите об ошибке на GitHub, приложив сообщение выше." ;;
    *:testfail)   echo "The self-test failed, nothing was installed. Please open an issue on GitHub with the message above." ;;

    it:done)      echo "✅ Fatto. Apri un documento → File → Stampa… → menu PDF → Free Booklet Maker" ;;
    fr:done)      echo "✅ C'est fait. Ouvrez un document → Fichier → Imprimer… → menu PDF → Free Booklet Maker" ;;
    es:done)      echo "✅ Listo. Abre un documento → Archivo → Imprimir… → menú PDF → Free Booklet Maker" ;;
    de:done)      echo "✅ Fertig. Dokument öffnen → Ablage → Drucken … → Menü „PDF“ → Free Booklet Maker" ;;
    pt:done)      echo "✅ Pronto. Abra um documento → Arquivo → Imprimir… → menu PDF → Free Booklet Maker" ;;
    ru:done)      echo "✅ Готово. Откройте документ → Файл → Напечатать… → меню PDF → Free Booklet Maker" ;;
    *:done)       echo "✅ Done. Open a document → File → Print… → PDF menu → Free Booklet Maker" ;;
  esac
}

if [[ "${1:-}" == "--uninstall" ]]; then
  rm -f "$DEST/$NAME"
  msg removed
  exit 0
fi

if ! xcode-select -p >/dev/null 2>&1; then
  msg tools
  xcode-select --install >/dev/null 2>&1 || true
  exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/src"

# Use the local copy when run from a clone of the repository, otherwise download from GitHub.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || pwd)"
if [[ -f "$SCRIPT_DIR/src/main.swift" ]]; then
  for file in "${SOURCES[@]}"; do cp "$SCRIPT_DIR/$file" "$TMP/$file"; done
else
  msg download
  for file in "${SOURCES[@]}"; do curl -fsSL "$RAW_URL/$file" -o "$TMP/$file"; done
fi

msg compile
xcrun swiftc -O -swift-version 5 "$TMP/src/main.swift" "$TMP/src/Translations.swift" -o "$TMP/free-booklet-maker"

if ! "$TMP/free-booklet-maker" --self-test; then
  msg testfail
  exit 1
fi

mkdir -p "$DEST"
mv -f "$TMP/free-booklet-maker" "$DEST/$NAME"
chmod 755 "$DEST/$NAME"
echo ""
msg done
