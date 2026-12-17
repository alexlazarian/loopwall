<p align="center"><img src="docs/icon.png" width="128" alt="Loopwall icon"></p>

<h1 align="center">Loopwall</h1>

<p align="center"><strong>Free, open-source live video wallpaper for Mac.</strong><br>
Set any MP4 or MOV as your macOS desktop wallpaper, on a seamless loop.<br>
No menu bar icon, no account, no ads.</p>

<p align="center"><a href="https://alexlazarian.github.io/loopwall/">Website</a> &middot; <a href="https://github.com/alexlazarian/loopwall/releases/latest/download/Loopwall.zip">Download</a></p>

<p align="center"><img src="docs/controls-light.png" width="360" alt="The Loopwall window: Playing, Pause, Replace Video, Start at login, Turn Off"></p>

## What it does

macOS has no built-in way to set your own video as a wallpaper. It only animates Apple's own Aerial wallpapers, and they stop once you reach the desktop. Loopwall is a lightweight animated wallpaper app for macOS: it plays a video of your choice behind your desktop icons, on a seamless loop, forever.

- Plays on every display and every Space, muted, with clicks passing through to the desktop
- Pauses while your display sleeps, so it costs nothing when you are away
- Starts at login if you want it to, quietly, with no window
- About 2% CPU on an Apple Silicon Mac with a 4K video
- About 220 lines of Swift, with no dependencies

## Install

1. Download [Loopwall.zip](https://github.com/alexlazarian/loopwall/releases/latest/download/Loopwall.zip), unzip it, and drag **Loopwall** into Applications.
2. Open it. Loopwall is not notarized by Apple, so macOS blocks the first launch. Go to **System Settings > Privacy & Security**, scroll down, and click **Open Anyway**.
   Or run this once in Terminal: `xattr -dr com.apple.quarantine /Applications/Loopwall.app`
3. Click **Choose Video...** and pick any `.mp4` or `.mov`.

Requires macOS 14 Sonoma or later. Works on Apple Silicon and Intel.

## Using it

Open Loopwall from Spotlight, Launchpad or Applications to bring up its window:

| Control | What it does |
| --- | --- |
| **Pause / Play** | Freezes or resumes the video |
| **Replace Video...** | Picks a new video. Loopwall keeps its own copy, so you can move or delete the original |
| **Start at login** | Starts Loopwall when you log in. Also listed in System Settings > General > Login Items |
| **Turn Off** | Stops the wallpaper and quits. Cmd+Q does the same |

Closing the window keeps the wallpaper playing. The Dock icon only shows while the window is open.

## Tips

- Short clips that end where they start loop best. Loopwall uses `AVPlayerLooper`, so there is no gap between loops.
- Match the video to your screen. A 4K video on a 1080p display only costs battery.
- Set a still frame from your video as your normal wallpaper too. macOS shows it briefly when you swipe between Spaces.

## Build from source

You need the Xcode Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/alexlazarian/loopwall.git
cd loopwall
./build.sh install   # builds a universal app and copies it to /Applications
```

`./build.sh` alone builds `build/Loopwall.app`. `./build.sh zip` also makes `build/Loopwall.zip` for a release.

## How it works

For each screen, Loopwall opens a borderless window at the desktop window level, joins it to all Spaces, and makes it ignore the mouse. An `AVPlayerLayer` fills the window, and an `AVQueuePlayer` with an `AVPlayerLooper` plays the video on repeat. Start at login uses `SMAppService`.

The code lives in `Sources/`: `App.swift` (wallpaper windows, video, login item), `ControlsView.swift` (the SwiftUI window) and `main.swift` (startup).

## Uninstall

Untick **Start at login**, click **Turn Off**, then delete `/Applications/Loopwall.app` and `~/Library/Application Support/Loopwall`.

## License

[MIT](LICENSE)
