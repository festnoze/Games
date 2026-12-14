# Web games

Browser versions of two Unity games, published with GitHub Pages:

- `painter-io/`: Painter.io (territory game; keyboard and mouse on a computer, touch on a phone)
- `out-of-sight/`: Out of Sight (stealth game; keyboard and mouse on a computer, touch on a phone)

Each folder is a complete Unity Web (WebGL 2) build and plays on its own. The root `index.html` links to both.

## Updating one game

1. Build the web player in the game's project (`painter_io/Build_WEB.cmd`, or `out_of_sight/tools/build_web.ps1`).
2. Run `pwsh -NoProfile -File deploy.ps1 -Game painter` (or `-Game oos`, or `-Game both`).

The script copies that game's `Build/Web` into its folder, commits only that folder and pushes. The other game is
untouched. GitHub Pages republishes the site within a few minutes.

## Notes

- `.nojekyll` turns off Jekyll, so GitHub Pages serves every file as is.
- The builds use gzip with Unity's decompression fallback, so they work without special server headers.
- Phones load a second texture file (ASTC); computers load the DXT one. Both files sit in each game's `Build/` folder.
