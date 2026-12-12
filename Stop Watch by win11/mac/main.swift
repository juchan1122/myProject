// DeskTimer for macOS - 화면 우측 하단(Dock 위) 스톱워치 위젯
// 하는 일마다 시간을 따로 누적하고 ~/Library/Application Support/DeskTimer/data.json 에 저장합니다.
// 데이터 형식은 윈도우 버전(desk_timer.ps1)과 같습니다.

import AppKit

// MARK: - 데이터

struct Store: Codable {
    var current: String = "자바 공부"
    var running: Bool = false
    var topmost: Bool = true
    var totals: [String: Double] = [:]
    var daily: [String: [String: Double]] = [:]
    var recent: [String] = []

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        // 빠진 값이 있어도 기본값으로 채워서 읽기
        current = (try? c.decodeIfPresent(String.self, forKey: .current)) ?? "자바 공부"
        running = (try? c.decodeIfPresent(Bool.self, forKey: .running)) ?? false
        topmost = (try? c.decodeIfPresent(Bool.self, forKey: .topmost)) ?? true
        totals = (try? c.decodeIfPresent([String: Double].self, forKey: .totals)) ?? [:]
        daily = (try? c.decodeIfPresent([String: [String: Double]].self, forKey: .daily)) ?? [:]
        recent = (try? c.decodeIfPresent([String].self, forKey: .recent)) ?? []
    }
}

let fm = FileManager.default
let supportDir = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    .appendingPathComponent("DeskTimer", isDirectory: true)
let dataURL = supportDir.appendingPathComponent("data.json")
let agentLabel = "com.desktimer.widget"
let agentURL = fm.homeDirectoryForCurrentUser
    .appendingPathComponent("Library/LaunchAgents/\(agentLabel).plist")

func formatTime(_ sec: Double) -> String {
    let n = Int(max(0, sec))
    return String(format: "%02d:%02d:%02d", n / 3600, (n % 3600) / 60, n % 60)
}

let dayFormatter: DateFormatter = {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd"
    return f
}()
func today() -> String { dayFormatter.string(from: Date()) }

// MARK: - 클릭을 받는 바탕 뷰

final class ClickView: NSView {
    var onClick: ((Int) -> Void)?
    var onMenu: ((NSEvent) -> Void)?

    // 글자 위가 아니어도 위젯 영역 전체에서 클릭을 받기
    override func hitTest(_ point: NSPoint) -> NSView? {
        let p = superview.map { convert(point, from: $0) } ?? point
        return bounds.contains(p) ? self : nil
    }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        if event.modifierFlags.contains(.control) { onMenu?(event) }   // Control+클릭 = 오른쪽 클릭
        else { onClick?(event.clickCount) }
    }
    override func rightMouseDown(with event: NSEvent) { onMenu?(event) }
}

// MARK: - 앱

final class AppDelegate: NSObject, NSApplicationDelegate {
    var store = Store()
    var window: NSWindow!
    let root = ClickView()
    let stack = NSStackView()
    let timeLabel = NSTextField(labelWithString: "00:00:00")
    let nameLabel = NSTextField(labelWithString: "")
    let dot = NSView()
    var timer: Timer?
    var last = Date()
    var sinceSave: Double = 0
    var lastSize = NSSize.zero

    let green = NSColor(srgbRed: 0x3D / 255.0, green: 0xDC / 255.0, blue: 0x84 / 255.0, alpha: 1)
    let grey = NSColor(white: 0.53, alpha: 1)

    func applicationDidFinishLaunching(_ notification: Notification) {
        load()
        buildWindow()
        render()
        place()
        window.orderFrontRegardless()

        let t = Timer(timeInterval: 0.25, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
        RunLoop.main.add(t, forMode: .common)   // 메뉴가 열려 있어도 계속 돌도록
        timer = t

        NotificationCenter.default.addObserver(
            self, selector: #selector(screenChanged),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
    }

    func applicationWillTerminate(_ notification: Notification) { save() }

    // MARK: 저장/불러오기

    func load() {
        try? fm.createDirectory(at: supportDir, withIntermediateDirectories: true)
        if var data = try? Data(contentsOf: dataURL) {
            if data.starts(with: [0xEF, 0xBB, 0xBF]) { data = data.dropFirst(3) }   // 윈도우에서 만든 BOM 제거
            if let s = try? JSONDecoder().decode(Store.self, from: data) {
                store = s
            } else {
                try? fm.removeItem(at: dataURL.appendingPathExtension("broken"))
                try? fm.copyItem(at: dataURL, to: dataURL.appendingPathExtension("broken"))
            }
        }
        if store.totals[store.current] == nil { store.totals[store.current] = 0 }
        if !store.recent.contains(store.current) { store.recent.insert(store.current, at: 0) }
    }

    func save() {
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? enc.encode(store) {
            try? data.write(to: dataURL, options: .atomic)
        }
    }

    // MARK: 화면

    func buildWindow() {
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 200, height: 80),
                          styleMask: [.borderless], backing: .buffered, defer: false)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.level = store.topmost ? .floating : .normal

        root.wantsLayer = true
        root.layer?.backgroundColor = NSColor(white: 0, alpha: 0.01).cgColor   // 투명해 보이지만 클릭은 받음

        timeLabel.font = .monospacedDigitSystemFont(ofSize: 34, weight: .light)
        timeLabel.textColor = .white
        nameLabel.font = .systemFont(ofSize: 15)
        nameLabel.textColor = .white

        dot.wantsLayer = true
        dot.layer?.cornerRadius = 4
        dot.translatesAutoresizingMaskIntoConstraints = false
        dot.widthAnchor.constraint(equalToConstant: 8).isActive = true
        dot.heightAnchor.constraint(equalToConstant: 8).isActive = true

        let row = NSStackView(views: [dot, nameLabel])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 7

        stack.orientation = .vertical
        stack.addArrangedSubview(timeLabel)
        stack.addArrangedSubview(row)
        stack.alignment = .trailing
        stack.spacing = 0
        stack.wantsLayer = true
        let shadow = NSShadow()
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.7)
        shadow.shadowBlurRadius = 4
        shadow.shadowOffset = NSSize(width: 0, height: -1)
        stack.shadow = shadow

        stack.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -12),
            stack.topAnchor.constraint(equalTo: root.topAnchor, constant: 6),
            stack.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -6),
        ])
        window.contentView = root

        root.onClick = { [weak self] count in
            guard let self = self else { return }
            if count == 1 { self.toggleRun() }
            else if count == 2 { self.toggleRun(); self.askName() }   // 첫 클릭 토글을 되돌리고 입력창
        }
        root.onMenu = { [weak self] event in self?.showMenu(event) }
    }

    func render() {
        timeLabel.stringValue = formatTime(store.totals[store.current] ?? 0)
        nameLabel.stringValue = store.current
        stack.alphaValue = store.running ? 1.0 : 0.5
        dot.layer?.backgroundColor = (store.running ? green : grey).cgColor
        root.layoutSubtreeIfNeeded()
        if root.fittingSize != lastSize { place() }
    }

    // Dock과 메뉴 막대를 뺀 영역의 오른쪽 아래에 붙이기
    func place() {
        guard let screen = NSScreen.screens.first else { return }
        root.layoutSubtreeIfNeeded()
        let size = root.fittingSize
        lastSize = size
        let vf = screen.visibleFrame
        window.setFrame(NSRect(x: vf.maxX - size.width - 6, y: vf.minY + 4,
                               width: size.width, height: size.height), display: true)
    }

    @objc func screenChanged() { place() }

    // MARK: 시간

    @objc func tick() {
        let now = Date()
        let dt = now.timeIntervalSince(last)
        last = now
        // 5초 넘게 비면 잠자기였다고 보고 그 시간은 빼기
        if store.running && dt > 0 && dt < 5 {
            let k = store.current
            store.totals[k, default: 0] += dt
            store.daily[today(), default: [:]][k, default: 0] += dt
            sinceSave += dt
        }
        if sinceSave >= 5 { sinceSave = 0; save() }
        render()
    }

    func toggleRun() {
        store.running.toggle()
        last = Date()
        save(); render()
    }

    func switchTo(_ raw: String) {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        store.current = name
        if store.totals[name] == nil { store.totals[name] = 0 }
        store.recent = Array(([name] + store.recent.filter { $0 != name }).prefix(8))
        store.running = true
        last = Date()
        save(); render()
    }

    // MARK: 입력창, 기록

    func askName() {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "지금 무엇을 하나요?"
        alert.informativeText = "이전에 한 일 이름을 쓰면 이어서 기록돼요."
        alert.addButton(withTitle: "시작")
        alert.addButton(withTitle: "취소")
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        field.placeholderString = "자바 공부"
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        if alert.runModal() == .alertFirstButtonReturn { switchTo(field.stringValue) }
    }

    func confirm(_ text: String) -> Bool {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "DeskTimer"
        alert.informativeText = text
        alert.addButton(withTitle: "확인")
        alert.addButton(withTitle: "취소")
        return alert.runModal() == .alertFirstButtonReturn
    }

    @objc func showRecords() {
        let day = today()
        var lines = ["오늘 (\(day))"]
        let todays = (store.daily[day] ?? [:]).sorted { $0.value > $1.value }
        if todays.isEmpty { lines.append("   아직 기록이 없어요") }
        for (k, v) in todays { lines.append("   \(formatTime(v))   \(k)") }
        lines.append("")
        lines.append("전체 누적")
        for (k, v) in store.totals.sorted(by: { $0.value > $1.value }) {
            lines.append("   \(formatTime(v))   \(k)")
        }
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "DeskTimer 기록"
        alert.informativeText = lines.joined(separator: "\n")
        alert.runModal()
    }

    // MARK: 오른쪽 클릭 메뉴

    func showMenu(_ event: NSEvent) {
        let menu = NSMenu()
        for name in store.recent {
            let item = NSMenuItem(title: "\(name)    \(formatTime(store.totals[name] ?? 0))",
                                  action: #selector(menuSwitch(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = name
            item.state = (name == store.current) ? .on : .off
            menu.addItem(item)
        }
        menu.addItem(.separator())
        addItem(menu, "새 작업 시작…", #selector(menuNew))
        addItem(menu, store.running ? "일시정지" : "시작", #selector(menuToggle))
        addItem(menu, "기록 보기", #selector(showRecords))
        addItem(menu, "현재 작업 시간 0으로", #selector(menuReset))
        addItem(menu, "목록에서 이 작업 지우기", #selector(menuDelete))
        menu.addItem(.separator())
        addItem(menu, "항상 위에 표시", #selector(menuTopmost)).state = store.topmost ? .on : .off
        addItem(menu, "로그인 시 자동 실행", #selector(menuLogin)).state = fm.fileExists(atPath: agentURL.path) ? .on : .off
        addItem(menu, "종료", #selector(menuQuit))
        NSMenu.popUpContextMenu(menu, with: event, for: root)
    }

    @discardableResult
    func addItem(_ menu: NSMenu, _ title: String, _ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        menu.addItem(item)
        return item
    }

    @objc func menuSwitch(_ sender: NSMenuItem) {
        if let name = sender.representedObject as? String { switchTo(name) }
    }
    @objc func menuNew() { askName() }
    @objc func menuToggle() { toggleRun() }

    @objc func menuReset() {
        guard confirm("'\(store.current)'의 누적 시간을 0으로 만들까요?\n오늘 기록도 함께 지워집니다.") else { return }
        store.totals[store.current] = 0
        store.daily[today()]?[store.current] = nil
        save(); render()
    }

    @objc func menuDelete() {
        guard store.recent.count > 1 else { return }
        guard confirm("'\(store.current)'을(를) 목록과 기록에서 지울까요?") else { return }
        let old = store.current
        store.totals[old] = nil
        for d in store.daily.keys { store.daily[d]?[old] = nil }
        store.recent.removeAll { $0 == old }
        store.current = store.recent[0]
        store.running = false
        save(); render()
    }

    @objc func menuTopmost() {
        store.topmost.toggle()
        window.level = store.topmost ? .floating : .normal
        save()
    }

    // ~/Library/LaunchAgents 에 등록하면 다음 로그인부터 자동 실행
    @objc func menuLogin() {
        if fm.fileExists(atPath: agentURL.path) {
            try? fm.removeItem(at: agentURL)
            return
        }
        guard let exe = Bundle.main.executablePath else { return }
        let plist: [String: Any] = ["Label": agentLabel, "ProgramArguments": [exe], "RunAtLoad": true]
        do {
            try fm.createDirectory(at: agentURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
            try data.write(to: agentURL, options: .atomic)
        } catch {
            _ = confirm("자동 실행 등록에 실패했어요: \(error.localizedDescription)")
        }
    }

    @objc func menuQuit() { NSApp.terminate(nil) }
}

// MARK: - 시작

// 한 번에 하나만 실행
try? fm.createDirectory(at: supportDir, withIntermediateDirectories: true)
let lockFD = open(supportDir.appendingPathComponent("lock").path, O_CREAT | O_RDWR, 0o644)
if lockFD < 0 || flock(lockFD, LOCK_EX | LOCK_NB) != 0 { exit(0) }

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)   // Dock에 아이콘 없이 실행
app.run()
