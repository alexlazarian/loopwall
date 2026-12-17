import AppKit
import SwiftUI

struct ControlsView: View {
    @ObservedObject var app: AppDelegate

    static func hosting(app: AppDelegate) -> NSView { NSHostingView(rootView: ControlsView(app: app)) }

    var status: (String, Color) {
        if !app.hasVideo { return ("No video yet", .secondary) }
        return app.paused ? ("Paused", .orange) : ("Playing", .green)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Circle().fill(status.1).frame(width: 8, height: 8)
                Text(status.0).font(.headline)
                Spacer()
            }
            Text(app.videoName ?? "Choose a video to loop behind your desktop icons.")
                .foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
            HStack {
                Button(app.paused ? "Play" : "Pause") { app.togglePause() }.disabled(!app.hasVideo)
                Button(app.hasVideo ? "Replace Video..." : "Choose Video...") { app.chooseVideo() }
            }
            Toggle("Start at login", isOn: Binding(get: { app.startAtLogin }, set: { app.setStartAtLogin($0) }))
            if !app.loginNote.isEmpty {
                Text(app.loginNote).font(.caption).foregroundStyle(.secondary)
            }
            Divider()
            HStack {
                Text("Closing this window keeps the wallpaper playing.")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button("Turn Off") { NSApp.terminate(nil) }
            }
        }
        .padding(18)
        .frame(width: 360)
    }
}
