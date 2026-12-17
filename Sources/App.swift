import AppKit
import AVFoundation
import ServiceManagement
import UniformTypeIdentifiers

let videoFolder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    .appendingPathComponent("Loopwall")

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, ObservableObject {
    @Published var paused = false
    @Published var startAtLogin = false
    @Published var loginNote = ""
    @Published var videoName = UserDefaults.standard.string(forKey: "videoName")

    var wallpapers: [NSWindow] = []
    var players: [AVQueuePlayer] = []
    var loopers: [AVPlayerLooper] = []
    var controls: NSWindow?

    // Keep the original extension: AVFoundation picks the container format from it.
    var videoURL: URL {
        let ext = (videoName as NSString?)?.pathExtension ?? ""
        return videoFolder.appendingPathComponent("wallpaper." + (ext.isEmpty ? "mp4" : ext))
    }

    var hasVideo: Bool { videoName != nil && FileManager.default.fileExists(atPath: videoURL.path) }

    func applicationDidFinishLaunching(_ note: Notification) {
        let event = NSAppleEventManager.shared().currentAppleEvent
        let launchedAtLogin = event?.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue == keyAELaunchedAsLogInItem

        buildWallpapers()
        refreshLoginStatus()

        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in
            self?.buildWallpapers()
        }
        let ws = NSWorkspace.shared.notificationCenter
        ws.addObserver(forName: NSWorkspace.screensDidSleepNotification, object: nil, queue: .main) { [weak self] _ in
            self?.players.forEach { $0.pause() }
        }
        ws.addObserver(forName: NSWorkspace.screensDidWakeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self, !self.paused else { return }
            self.players.forEach { $0.play() }
        }

        if launchedAtLogin && hasVideo {
            NSApp.setActivationPolicy(.accessory)
        } else {
            showControls()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showControls()
        return false
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    // MARK: Wallpaper

    func tearDownWallpapers() {
        players.forEach { $0.pause() }
        wallpapers.forEach { $0.close() }
        wallpapers = []; players = []; loopers = []
    }

    func buildWallpapers() {
        tearDownWallpapers()
        guard hasVideo else { return }
        for screen in NSScreen.screens {
            let window = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false, screen: screen)
            window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)))
            window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
            window.ignoresMouseEvents = true
            window.isReleasedWhenClosed = false
            window.backgroundColor = .black
            window.setFrame(screen.frame, display: true)

            let player = AVQueuePlayer()
            player.isMuted = true
            player.preventsDisplaySleepDuringVideoPlayback = false
            let looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: videoURL))

            let view = NSView(frame: screen.frame)
            view.wantsLayer = true
            let layer = AVPlayerLayer(player: player)
            layer.videoGravity = .resizeAspectFill
            view.layer = layer
            window.contentView = view
            window.orderFront(nil)
            if !paused { player.play() }

            wallpapers.append(window); players.append(player); loopers.append(looper)
        }
    }

    func togglePause() {
        paused.toggle()
        players.forEach { paused ? $0.pause() : $0.play() }
    }

    func chooseVideo() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.movie]
        panel.message = "Choose a video to loop as your wallpaper"
        guard panel.runModal() == .OK, let source = panel.url else { return }
        tearDownWallpapers()
        let fm = FileManager.default
        try? fm.createDirectory(at: videoFolder, withIntermediateDirectories: true)
        try? fm.removeItem(at: videoURL)
        videoName = source.lastPathComponent
        do {
            try fm.copyItem(at: source, to: videoURL)
            UserDefaults.standard.set(videoName, forKey: "videoName")
        } catch {
            videoName = nil
            UserDefaults.standard.removeObject(forKey: "videoName")
            NSAlert(error: error).runModal()
        }
        buildWallpapers()
    }

    // MARK: Login

    func refreshLoginStatus() {
        let status = SMAppService.mainApp.status
        startAtLogin = status == .enabled || status == .requiresApproval
        loginNote = status == .requiresApproval ? "Allow it in System Settings > General > Login Items." : ""
    }

    func setStartAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            loginNote = error.localizedDescription
        }
        refreshLoginStatus()
    }

    // MARK: Controls window

    func showControls() {
        NSApp.setActivationPolicy(.regular)
        if controls == nil {
            let window = NSWindow(contentRect: .zero, styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
            window.title = "Loopwall"
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.contentView = ControlsView.hosting(app: self)
            window.setContentSize(window.contentView!.fittingSize)
            window.center()
            controls = window
        }
        refreshLoginStatus()
        controls?.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}
