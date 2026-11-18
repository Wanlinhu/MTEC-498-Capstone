# Progress Update: Nov 18, 2026

**Project:** Sandplay-inspired sand tray that controls AI music (Lyria RealTime)
**Course:** MTEC-498 Capstone

## Current system

Sand and figures sit on a transparent surface → a camera reads them from below → cv.jit in Max → OSC → Node web app → Lyria RealTime

The full chain has worked since Oct 28 (demo video recorded). The current work is about making the tray bigger.

## What I did

### 1. Tested a MUJI plastic container as the sand surface

- **Goal:** find a cheap transparent surface for a larger version of the tray.
- **Result:** it did not work. Through the plastic, the camera image was too noisy for cv.jit to read the sand clearly.
- **Likely reason (not confirmed):** the plastic is not fully clear, so it scatters light before the light reaches the camera.

### 2. Bought a glass table

- Glass should give a much cleaner image than plastic.
- Arrives Nov 19.
- It replaces the earlier plan to put a plastic sheet on top of a used table.

### 3. Ordered a set of figures

- Soulchen Sand Tray Therapy Kit: 123 miniatures (people, animals, nature, religious and fantasy items).
- These will be the figures for the tray. Each figure will get a color-coded base so the camera can tell them apart.

### 4. Built an Environmental Soundboard patch in Max

- 16 sample players: 4 looping "bed" sounds, 4 looping "layer" sounds, 8 one-shot "event" sounds.
- Right now it plays on a fixed 32-bar timeline (about 2 minutes, then it loops). It does not listen to the camera yet.
- Idea to test: use these sounds to represent the figures (one sound family per figure category), together with Lyria. Lyria would keep the overall mood.

### 5. Reading: image sonification and mapping

- Read several papers on image sonification.
- Key paper: Hunt, Wanderley & Paradis, "The Importance of Parameter Mapping in Electronic Instrument Design" (NIME 2002).
- Main idea: if the interface and the sound engine stay the same and only the mapping changes, the whole instrument feels different.
- What this means for my project:
  - One-to-one mapping (one figure = one sound) is easy to understand. But in their study, people with a simple one-to-one mapping lost interest within about two minutes.
  - When sound needed constant movement ("energy"), people found it much more engaging. So I should map how the sand is **moving**, not only where it is.
  - Mapping in two layers (camera → in-between parameters → sound) would let me switch between Lyria and the soundboard without changing the camera side.

## Next steps

- [ ] Set up the glass table with the camera under it (Nov 19)
- [ ] Lock the iPhone's exposure and focus so the image does not flicker
- [ ] Block reflections under the glass (black cloth or card around the camera, light from the side)
- [ ] Reduce noise in Max: smoothing with `jit.slide` and background subtraction
- [ ] Compare the glass image to the MUJI test
- [ ] Choose 10–15 figures, add color bases, and test color detection before doing the full set
- [ ] Measure sand movement (difference between frames) and test it as an "energy" control
- [ ] Define in-between parameters (for example: energy, number of figures, how spread out they are) that both Lyria and the soundboard can use
- [ ] Connect the soundboard to cv.jit and compare three versions: soundboard only, Lyria only, both together