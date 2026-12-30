# App 3D video: Claude Code skills

Two Claude Code skills that make a 20-second vertical promo video for an iOS or Android app: a 3D phone in a bright, warm
scene, a little mascot that hops around and presses the app's UI, headlines timed to the beat, and an original
music track. Everything renders on your Mac with Swift (SceneKit, CoreGraphics, AVFoundation), so you don't need a
video editor or ffmpeg.

Sample render (the bundled example, 20 s): [app-3d-video-sample.mp4](https://github.com/huypham85/app-3d-video-skill/releases/download/v1.0/app-3d-video-sample.mp4)

## What's inside

- `app-3d-video/`: the skill Claude follows, plus `template/`, a complete example project (a medication-reminder
  app called "MyApp") you can render as is.
- `motion-video/`: the render and music engine that `app-3d-video` builds on. Install both.

## Requirements

- A Mac (Apple silicon recommended; a full 20 s render takes about 5 minutes on an M-series chip)
- Xcode command line tools: `xcode-select --install`
- Python 3 with `numpy` and `Pillow` (the scripts use them to measure audio levels and make contact sheets)
- Claude Code

## Install

Clone the repo and copy both folders into your personal skills folder:

```bash
git clone https://github.com/huypham85/app-3d-video-skill.git
mkdir -p ~/.claude/skills
cp -R app-3d-video-skill/app-3d-video app-3d-video-skill/motion-video ~/.claude/skills/
```

Restart Claude Code. Both skills should now show up in its skill list.

## Use

Open Claude Code in your app's repository and ask for a video, for example:

> Make a 3D teaser video for the new widgets in version 2.1

Claude reads your code for the real UI, strings and colours, asks what it can't find there, writes a beat-by-beat
plan, composes the music, shows you still frames for review, then renders the MP4 to `~/Downloads`.

To try the example by hand first:

```bash
cp -R ~/.claude/skills/app-3d-video/template ~/Movies/MotionVideo/test
cd ~/Movies/MotionVideo/test
bash mv3d.sh audio
bash mv3d.sh video
```

`out.mp4` lands in the same folder. For an Android phone, put `PLATFORM=android` in front of the last command, or set
it in `project.env`.

## Make it yours

- Name, version, end-card text and mascot colours: the `BRAND` block at the top of `template/scenes.swift`.
- The story and on-screen copy: `plan.md` and the `headline(...)` calls in `render()`.
- The music: `score.swift`. You can drop your app's own notification sound into `assets/` and use it as the closing
  chime (instructions at the bottom of `score.swift`).

The example's Lock Screen card, widget and pill-box wallpaper belong to the sample app. When you ask Claude for a
video, it swaps them for your app's UI.

## License

MIT. The Android fonts in `app-3d-video/template/android/` keep their own licences, in the `licenses` folder there:
Google Sans Flex (SIL Open Font License 1.1) and Material Symbols (Apache License 2.0). Both are cut-down copies.
