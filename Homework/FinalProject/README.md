# Final Project: Sandplay Sound

Wanlin Huang · MTEC-498 · December 2, 2026

**Slides:** [WanlinHuang_MTEC-498_FinalProject](ADD_GOOGLE_DRIVE_LINK_HERE)

Copies in this folder:
- `WanlinHuang_MTEC-498_FinalProject.pdf`
- `WanlinHuang_MTEC-498_FinalProject.pptx` (each slide is an image, speaker notes included)

## Overview

Sandplay Sound is an installation where you put miniature figures on a glass table. An iPhone camera under the glass reads the figures. Each figure plays its own sound in Max, some pairs of figures play extra sounds, and person figures play AI music from Lyria RealTime.

It is inspired by sandplay from psychology, and it is framed as an art piece, not therapy. My last Lyria project needed typed prompts, and that was hard for many people. This time I wanted people to use their hands, with the tech hidden under the table.

## Physical setup

![Table setup](media/table-setup-photo.jpg)

- **Table:** square glass-top side table with chrome legs, 23 × 23 in, 14 in high
- **Light:** LED strip along the edge of the glass. Right now it has separate dots of light. Next I'll use a continuous light strip, so the light is more even.
- **Camera:** iPhone on the floor under the glass, looking up, so it is 14 in from the glass (the table height). It connects to the laptop with Continuity Camera.
- **Figures:** 14 miniature figures from a sandplay therapy set. 9 types are taught: person, tree, house, well, bridge, duck, polar bear, leopard, elephant.
- **Computer and sound:** laptop running Python, Max and the web app, plus speakers

## How it works

```
Glass table (figures on top)
  → iPhone camera under the glass (Continuity Camera)
  → Python + OpenCV (week11/opencv.py)
  → OSC
      → Max (sandplay-sounds/sandplay-sounds.maxpat): a sample for each figure + pair sounds
      → Node.js server + web app → Lyria RealTime: up to 4 person tracks, random prompts
  → speakers
```

- OpenCV takes a picture of the empty table, compares every frame with it, and matches each new outline to the figures I taught it (34 examples, 9 figure types, saved in `week11/objects.json`).
- A figure only counts after 5 stable frames, so the sound doesn't flicker.
- Two figures of the same kind close together send a "together" message (two trees = forest).
- Anything it doesn't know becomes a "thing".

## Max patch

A copy is in [`max/sandplay-sounds.maxpat`](max/sandplay-sounds.maxpat). To run it, open `sandplay-sounds/sandplay-sounds.maxpat` at the top of the repo, because the sound files have to be in the same folder as the patch. It gets OSC on port 7400 (`udpreceive 7400`). Person figures are not in this patch; they go to Lyria.

| Figure on the table | Sound |
| --- | --- |
| tree | leaves |
| two trees close together | forest wind |
| house | rain on a tin roof |
| bridge | running water |
| well | water drops (again every 2–7 s) |
| duck | pond frogs (placeholder) |
| polar bear (`animal`) | wind chimes (placeholder) |
| leopard (`animal2`) | night insects (placeholder) |
| elephant (`animal3`) | low thunder far away (placeholder) |
| something it doesn't know (`thing`) | owl |
| well + bridge | light rain |
| house + person | evening insects (someone is home) |
| two or more kinds of animals | a dog barking far away |

## Setup

1. Open `sandplay-sounds/sandplay-sounds.maxpat` in Max. It listens for OSC on port 7400.
2. Start the Lyria web app (`Project/server.js` + `public/`). It needs a Gemini API key in `.env` (not in this repo).
3. Find the camera number: `python3 week11/opencv.py --list`
4. Run: `python3 week11/opencv.py --camera <number> --web-port <web app OSC port>`
5. Clear the table, keep hands away, and press `b` in the preview window to take the background.
6. To teach a figure: put one figure on the table and press `t` (or type `t person` + Enter in the terminal). `u` undoes the last one.

If the room light changes and recognition gets weird, clear the table and press `b` again.

## Portfolio materials

**Screenshots**
- [Table setup photo](media/table-setup-photo.jpg)
- [Camera view from under the glass](media/camera-view-screenshot.jpg)
- [Figures on the table](media/table-screenshot.jpg)

**Demo videos**
- [Phone demo, about 2 min, with sound](media/demo-phone.mp4)
- [Table video, 25 s](media/demo-table.mp4)
- [Camera view screen recording, 1 min](media/demo-camera-view.mp4)

**Project summary (one page):** to add

**Technical brief:** to add
