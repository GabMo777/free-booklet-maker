// Free Booklet Maker
// Free, open-source booklet imposition for macOS, right from the PDF menu of the Print dialog.
// MIT License — see LICENSE.
//
// macOS runs it as a PDF Service with:  argv[1] = title, argv[2] = print options, argv[3] = PDF path.
// From Terminal:  "Free Booklet Maker" document.pdf   |   --self-test   |   --version

import AppKit

let appName = "Free Booklet Maker"
let appVersion = "1.0.1"
let mmToPt: CGFloat = 72.0 / 25.4

// MARK: - Settings

/// Paper weights offered in the dialog, with an estimated thickness in mm (used for creep).
let paperStocks: [(grams: String, caliper: CGFloat, isOffice: Bool)] = [
    ("80–90 g/m²", 0.10, true),
    ("100–120 g/m²", 0.13, false),
    ("160 g/m²", 0.18, false),
    ("200 g/m²", 0.22, false),
    ("250 g/m²", 0.28, false),
    ("300 g/m²", 0.34, false),
]

func paperStockTitle(_ stock: (grams: String, caliper: CGFloat, isOffice: Bool)) -> String {
    stock.isOffice ? "\(stock.grams) (\(L(.officePaper)))" : stock.grams
}

/// Where blank pages go when the page count is not a multiple of 4.
enum BlankPlacement: Int, CaseIterable {
    case split = 0        // half right after the cover, the rest before the back cover
    case beforeLast = 1   // all before the back cover
    case afterCover = 2   // all right after the cover
    case atEnd = 3        // after the last page (the back of the booklet stays blank)

    var title: String {
        switch self {
        case .split: return L(.blanksSplit)
        case .beforeLast: return L(.blanksBeforeLast)
        case .afterCover: return L(.blanksAfterCover)
        case .atEnd: return L(.blanksAtEnd)
        }
    }
}

struct Settings {
    var innerCaliperMM: CGFloat
    var coverCaliperMM: CGFloat
    var compensateCreep: Bool
    var blankPlacement: BlankPlacement
}

// MARK: - Paper sizes

struct PaperSize {
    let name: String
    let short: CGFloat   // points
    let long: CGFloat
}

let knownPaperSizes: [PaperSize] = [
    PaperSize(name: "A3", short: 841.89, long: 1190.55),
    PaperSize(name: "A4", short: 595.28, long: 841.89),
    PaperSize(name: "A5", short: 419.53, long: 595.28),
    PaperSize(name: "A6", short: 297.64, long: 419.53),
    PaperSize(name: "US Letter", short: 612, long: 792),
    PaperSize(name: "US Legal", short: 612, long: 1008),
    PaperSize(name: "Tabloid", short: 792, long: 1224),
    PaperSize(name: "Half Letter", short: 396, long: 612),
]

let a4Landscape = CGSize(width: 841.89, height: 595.28)
let letterLandscape = CGSize(width: 792, height: 612)

func matchPaper(_ size: CGSize) -> PaperSize? {
    let s = min(size.width, size.height), l = max(size.width, size.height)
    return knownPaperSizes.first { abs($0.short - s) <= 6 && abs($0.long - l) <= 6 }
}

func paperName(_ size: CGSize) -> String {
    if let paper = matchPaper(size) { return paper.name }
    let s = min(size.width, size.height) / mmToPt, l = max(size.width, size.height) / mmToPt
    return String(format: "%.0f × %.0f mm", s, l)
}

/// The sheet the booklet is printed on, in landscape.
/// - A5 / Half Letter pages → A4 / US Letter sheets.
/// - Pages of about A4 size or larger are the paper chosen in the print dialog → that paper is the sheet.
/// - Anything smaller → A4, or US Letter where the system uses non-metric units.
func sheetSize(forPage page: CGSize) -> CGSize {
    let s = min(page.width, page.height), l = max(page.width, page.height)
    if let paper = matchPaper(page) {
        if paper.name == "A5" { return a4Landscape }
        if paper.name == "Half Letter" { return letterLandscape }
    }
    if s >= 500 { return CGSize(width: l, height: s) }
    return Locale.current.usesMetricSystem ? a4Landscape : letterLandscape
}

/// Crop box, normalised rotation and displayed size of a page.
func geometry(of page: CGPDFPage) -> (box: CGRect, rotation: Int, size: CGSize) {
    let box = page.getBoxRect(.cropBox)
    let rotation = ((Int(page.rotationAngle) % 360) + 360) % 360
    let sideways = rotation == 90 || rotation == 270
    return (box, rotation, sideways ? CGSize(width: box.height, height: box.width) : box.size)
}

// MARK: - Imposition

/// Reading order of the booklet: indexes of the original pages (0-based), nil = blank page.
func readingSequence(pageCount n: Int, placement: BlankPlacement) -> [Int?] {
    let padded = ((n + 3) / 4) * 4
    let blanks = padded - n
    var afterCover = 0
    var beforeLast = 0
    var trailing = 0
    switch placement {
    case .split:      afterCover = blanks / 2; beforeLast = blanks - afterCover
    case .beforeLast: beforeLast = blanks
    case .afterCover: afterCover = blanks
    case .atEnd:      trailing = blanks
    }
    if n < 2 {   // a single page has no separate back cover
        trailing += afterCover + beforeLast
        afterCover = 0
        beforeLast = 0
    }
    var sequence: [Int?] = []
    for i in 0..<n {
        if i == n - 1 { sequence.append(contentsOf: [Int?](repeating: nil, count: beforeLast)) }
        sequence.append(i)
        if i == 0 { sequence.append(contentsOf: [Int?](repeating: nil, count: afterCover)) }
    }
    sequence.append(contentsOf: [Int?](repeating: nil, count: trailing))
    return sequence
}

/// Positions in the reading order printed on sheet k (0 = outermost) of a booklet with p pages.
struct SheetSlots {
    let frontLeft: Int
    let frontRight: Int
    let backLeft: Int
    let backRight: Int
}

func slots(sheet k: Int, padded p: Int) -> SheetSlots {
    SheetSlots(frontLeft: p - 1 - 2 * k, frontRight: 2 * k, backLeft: 2 * k + 1, backRight: p - 2 - 2 * k)
}

/// Shift toward the fold for sheet k (0 = outermost), in points.
func creepShift(sheet k: Int, settings: Settings) -> CGFloat {
    guard settings.compensateCreep, k > 0 else { return 0 }
    return (settings.coverCaliperMM + CGFloat(k - 1) * settings.innerCaliperMM) * mmToPt
}

/// Draws one original page into one half of the sheet, fitted and centred.
/// With creep compensation the page grows just enough (< 1 mm) to cover the shift,
/// so no white sliver appears on the outer edge.
func draw(_ page: CGPDFPage, in ctx: CGContext, cell: CGRect, shiftTowardSpine dx: CGFloat, isLeft: Bool) {
    let (box, rotation, size) = geometry(of: page)
    guard size.width > 0, size.height > 0 else { return }

    let scale = min(cell.width / size.width, cell.height / size.height) * (cell.width + 2 * dx) / cell.width
    ctx.saveGState()
    ctx.clip(to: cell)
    ctx.translateBy(x: cell.midX + (isLeft ? dx : -dx), y: cell.midY)
    ctx.scaleBy(x: scale, y: scale)
    ctx.rotate(by: -CGFloat(rotation) * .pi / 180)   // /Rotate in PDF is clockwise
    ctx.translateBy(x: -box.midX, y: -box.midY)
    ctx.clip(to: box)
    ctx.drawPDFPage(page)
    ctx.restoreGState()
}

func makeBooklet(from doc: CGPDFDocument, to url: URL, title: String, sheet: CGSize, settings: Settings) -> Bool {
    let sequence = readingSequence(pageCount: doc.numberOfPages, placement: settings.blankPlacement)
    let padded = sequence.count

    var mediaBox = CGRect(origin: .zero, size: sheet)
    let info: [String: Any] = [
        kCGPDFContextTitle as String: "\(title) – \(L(.fileSuffix))",
        kCGPDFContextCreator as String: "\(appName) \(appVersion)",
    ]
    guard let ctx = CGContext(url as CFURL, mediaBox: &mediaBox, info as CFDictionary) else { return false }

    let leftCell = CGRect(x: 0, y: 0, width: sheet.width / 2, height: sheet.height)
    let rightCell = CGRect(x: sheet.width / 2, y: 0, width: sheet.width / 2, height: sheet.height)

    func place(_ slot: Int, cell: CGRect, dx: CGFloat, isLeft: Bool) {
        guard let index = sequence[slot], let page = doc.page(at: index + 1) else { return }  // page(at:) is 1-based
        draw(page, in: ctx, cell: cell, shiftTowardSpine: dx, isLeft: isLeft)
    }

    for k in 0..<(padded / 4) {
        let dx = creepShift(sheet: k, settings: settings)
        let s = slots(sheet: k, padded: padded)
        for (left, right) in [(s.frontLeft, s.frontRight), (s.backLeft, s.backRight)] {
            ctx.beginPDFPage(nil)
            place(left, cell: leftCell, dx: dx, isLeft: true)
            place(right, cell: rightCell, dx: dx, isLeft: false)
            ctx.endPDFPage()
        }
    }
    ctx.closePDF()
    return true
}

// MARK: - Self-test (run by the installer)

func selfTest() -> Bool {
    var failures = 0

    for placement in BlankPlacement.allCases {
        for n in 1...64 {
            let sequence = readingSequence(pageCount: n, placement: placement)
            let padded = ((n + 3) / 4) * 4
            var ok = sequence.count == padded && sequence.compactMap({ $0 }) == Array(0..<n)
            if n >= 2 && placement != .atEnd {
                ok = ok && sequence.first! == 0 && sequence.last! == n - 1   // covers stay in place
            }
            if !ok {
                failures += 1
                print("FAIL sequence: placement \(placement), \(n) pages → \(sequence)")
            }
        }
    }

    // Folding simulation: reading the folded sheets must give 0, 1, 2, … in order.
    for sheets in 1...16 {
        let padded = sheets * 4
        var reading: [Int] = []
        for k in 0..<sheets {
            let s = slots(sheet: k, padded: padded)
            reading += [s.frontRight, s.backLeft]
        }
        for k in (0..<sheets).reversed() {
            let s = slots(sheet: k, padded: padded)
            reading += [s.backRight, s.frontLeft]
        }
        if reading != Array(0..<padded) {
            failures += 1
            print("FAIL folding: \(sheets) sheets → \(reading)")
        }
    }

    let paperChecks: [(page: CGSize, sheet: CGSize)] = [
        (CGSize(width: 595.28, height: 841.89), a4Landscape),      // A4 → A4
        (CGSize(width: 841.89, height: 595.28), a4Landscape),      // A4 landscape → A4
        (CGSize(width: 419.53, height: 595.28), a4Landscape),      // A5 → A4
        (CGSize(width: 612, height: 792), letterLandscape),        // Letter → Letter
        (CGSize(width: 396, height: 612), letterLandscape),        // Half Letter → Letter
        (CGSize(width: 841.89, height: 1190.55), CGSize(width: 1190.55, height: 841.89)),  // A3 → A3
    ]
    for check in paperChecks where sheetSize(forPage: check.page) != check.sheet {
        failures += 1
        print("FAIL paper: \(check.page) → \(sheetSize(forPage: check.page)), expected \(check.sheet)")
    }

    for language in supportedLanguages {
        for key in StringKey.allCases where translations[language]?[key] == nil {
            failures += 1
            print("FAIL translation missing: \(language) / \(key)")
        }
    }

    print(failures == 0 ? "\(appName) \(appVersion): self-test OK" : "\(appName): \(failures) test(s) failed")
    return failures == 0
}

// MARK: - User interface

@MainActor
func prepareApp() {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    if #available(macOS 14.0, *) {
        app.activate()
    } else {
        app.activate(ignoringOtherApps: true)
    }
}

/// Book icon for the dialogs (SF Symbol in the accent colour); nil on systems older than macOS 12.
@MainActor
func bookIcon() -> NSImage? {
    guard #available(macOS 12.0, *),
          let symbol = NSImage(systemSymbolName: "book.fill", accessibilityDescription: appName) else { return nil }
    let config = NSImage.SymbolConfiguration(pointSize: 64, weight: .regular)
        .applying(NSImage.SymbolConfiguration(paletteColors: [.controlAccentColor]))
    return symbol.withSymbolConfiguration(config)
}

@MainActor
func showError(_ message: String) -> Never {
    prepareApp()
    let alert = NSAlert()
    alert.alertStyle = .warning
    if let icon = bookIcon() { alert.icon = icon }
    alert.messageText = appName
    alert.informativeText = message
    alert.addButton(withTitle: L(.ok))
    alert.runModal()
    exit(1)
}

@MainActor
func askSettings(pageCount: Int, paddedCount: Int, sheet: CGSize) -> Settings? {
    prepareApp()
    let defaults = UserDefaults(suiteName: "io.github.free-booklet-maker") ?? .standard
    let sheets = paddedCount / 4
    let blanks = paddedCount - pageCount
    let cell = CGSize(width: sheet.width / 2, height: sheet.height)

    var lines: [String] = []
    lines.append("\(L(.infoPages)) \(pageCount)" + (blanks > 0 ? " → \(paddedCount)" : ""))
    if blanks > 0 { lines.append("\(L(.infoBlanks)) \(blanks)") }
    lines.append("\(L(.infoSheets)) \(sheets) × \(paperName(sheet)), \(L(.doubleSided))")
    lines.append("\(L(.infoBooklet)) \(paperName(cell))")

    let alert = NSAlert()
    if let icon = bookIcon() { alert.icon = icon }
    alert.messageText = appName
    alert.informativeText = lines.joined(separator: "\n") + "\n\n" + L(.hintPaper) + "\n" + L(.hintPrint)
    alert.addButton(withTitle: L(.create))
    alert.addButton(withTitle: L(.cancel))

    // Options panel (frames measured from the bottom)
    let width: CGFloat = 480
    let labelWidth: CGFloat = 160
    let panel = NSView(frame: NSRect(x: 0, y: 0, width: width, height: 132))

    let innerLabel = NSTextField(labelWithString: L(.insidePaper))
    innerLabel.frame = NSRect(x: 0, y: 106, width: labelWidth, height: 20)
    let innerPopup = NSPopUpButton(frame: NSRect(x: labelWidth + 2, y: 102, width: 300, height: 26), pullsDown: false)
    innerPopup.addItems(withTitles: paperStocks.map(paperStockTitle))
    let savedInner = defaults.object(forKey: "inner") as? Int ?? 2
    innerPopup.selectItem(at: min(max(savedInner, 0), paperStocks.count - 1))

    let coverLabel = NSTextField(labelWithString: L(.coverPaper))
    coverLabel.frame = NSRect(x: 0, y: 74, width: labelWidth, height: 20)
    let coverPopup = NSPopUpButton(frame: NSRect(x: labelWidth + 2, y: 70, width: 300, height: 26), pullsDown: false)
    coverPopup.addItem(withTitle: L(.sameAsInside))
    coverPopup.addItems(withTitles: paperStocks.map(paperStockTitle))
    let savedCover = defaults.object(forKey: "cover") as? Int ?? 0
    coverPopup.selectItem(at: min(max(savedCover, 0), paperStocks.count))
    coverPopup.isEnabled = sheets > 1

    let creepCheck = NSButton(checkboxWithTitle: L(.creep), target: nil, action: nil)
    creepCheck.frame = NSRect(x: 0, y: 40, width: width, height: 20)
    creepCheck.state = (defaults.object(forKey: "creep") as? Bool ?? true) ? .on : .off
    creepCheck.isEnabled = sheets > 1

    let blanksLabel = NSTextField(labelWithString: L(.blankPages))
    blanksLabel.frame = NSRect(x: 0, y: 10, width: labelWidth, height: 20)
    let blanksPopup = NSPopUpButton(frame: NSRect(x: labelWidth + 2, y: 6, width: 300, height: 26), pullsDown: false)
    blanksPopup.addItems(withTitles: BlankPlacement.allCases.map { $0.title })
    let savedBlanks = defaults.object(forKey: "blankPlacement") as? Int ?? BlankPlacement.split.rawValue
    blanksPopup.selectItem(at: min(max(savedBlanks, 0), BlankPlacement.allCases.count - 1))
    let blanksChoiceMatters = blanks > 0 && pageCount >= 2   // with one page the blanks always go at the end
    blanksPopup.isEnabled = blanksChoiceMatters
    blanksLabel.textColor = blanksChoiceMatters ? .labelColor : .disabledControlTextColor

    for view in [innerLabel, innerPopup, coverLabel, coverPopup, creepCheck, blanksLabel, blanksPopup] as [NSView] {
        panel.addSubview(view)
    }
    alert.accessoryView = panel
    alert.window.level = .floating

    guard alert.runModal() == .alertFirstButtonReturn else { return nil }

    let innerIndex = innerPopup.indexOfSelectedItem
    let coverIndex = coverPopup.indexOfSelectedItem
    defaults.set(innerIndex, forKey: "inner")
    defaults.set(coverIndex, forKey: "cover")
    defaults.set(creepCheck.state == .on, forKey: "creep")
    defaults.set(blanksPopup.indexOfSelectedItem, forKey: "blankPlacement")

    let inner = paperStocks[innerIndex].caliper
    let cover = coverIndex == 0 ? inner : paperStocks[coverIndex - 1].caliper
    return Settings(innerCaliperMM: inner,
                    coverCaliperMM: cover,
                    compensateCreep: creepCheck.state == .on,
                    blankPlacement: BlankPlacement(rawValue: blanksPopup.indexOfSelectedItem) ?? .split)
}

// MARK: - Main

@MainActor
func runMain() {
    let fm = FileManager.default
    let args = Array(CommandLine.arguments.dropFirst())

    if args.first == "--self-test" { exit(selfTest() ? 0 : 1) }
    if args.first == "--version" { print("\(appName) \(appVersion)"); exit(0) }

    guard let inputPath = args.last(where: { fm.fileExists(atPath: $0) }) else {
        showError(L(.errNoPDF))
    }

    let inputURL = URL(fileURLWithPath: inputPath)
    var title = args.count >= 3 ? args[0] : inputURL.deletingPathExtension().lastPathComponent
    title = title.replacingOccurrences(of: "/", with: "-")
        .replacingOccurrences(of: ":", with: "-")
        .trimmingCharacters(in: .whitespacesAndNewlines)
    if title.isEmpty { title = appName }

    guard let doc = CGPDFDocument(inputURL as CFURL) else {
        showError(L(.errOpen))
    }
    if doc.isEncrypted && !doc.isUnlocked {
        _ = doc.unlockWithPassword("")
    }
    guard doc.isUnlocked, doc.numberOfPages > 0, let firstPage = doc.page(at: 1) else {
        showError(L(.errLocked))
    }

    let sheet = sheetSize(forPage: geometry(of: firstPage).size)
    let pageCount = doc.numberOfPages
    let padded = ((pageCount + 3) / 4) * 4

    guard let settings = askSettings(pageCount: pageCount, paddedCount: padded, sheet: sheet) else { exit(0) }

    let outDir = fm.temporaryDirectory.appendingPathComponent("FreeBookletMaker", isDirectory: true)
    try? fm.createDirectory(at: outDir, withIntermediateDirectories: true)
    let outURL = outDir.appendingPathComponent("\(title) - \(L(.fileSuffix)).pdf")
    try? fm.removeItem(at: outURL)

    guard makeBooklet(from: doc, to: outURL, title: title, sheet: sheet, settings: settings) else {
        showError(L(.errCreate))
    }

    let opener = Process()
    opener.executableURL = URL(fileURLWithPath: "/usr/bin/open")
    opener.arguments = ["-a", "Preview", outURL.path]
    do {
        try opener.run()
        opener.waitUntilExit()
    } catch {
        showError(L(.errPreview) + "\n" + outURL.path)
    }
    exit(0)
}

MainActor.assumeIsolated { runMain() }
