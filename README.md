# Emotional Desk MVP Scaffold

This repo now includes a **mobile-sized Web MVP** for快速验证你定义的产品路径。

## Web MVP (recommended)

Path: `web/`

### Included pages/panels
- Landing / Onboarding
- Chat
- Emotional Desk
- Memory / Archive
- Settings / Relationship
- Object Detail overlay

### Run locally

```bash
python3 -m http.server 4173
# then open http://localhost:4173/web/
```

### Why web-first here
- You requested an interactive interface, but sized like mobile.
- The app is built in a fixed phone shell (`390x844` max) to simulate iPhone viewport behavior.
- Core flows are fully clickable:
  - Chat -> Keep/Fold -> Desk
  - Desk -> Archive/Release
  - Memory -> Send back to desk/Delete
  - Settings -> Tone/Memory mode toggles affecting behavior

## Existing SwiftUI scaffold

The previous SwiftUI iOS scaffold remains under `EmotionCompanion/` as a parallel reference structure.
