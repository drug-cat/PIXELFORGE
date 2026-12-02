#!/usr/bin/env bash
# PIXELFORGE v3.0.0 — GitHub Repository Setup + Custom HTML/CSS README + Release Notes (by DRUG_CAT)
set -e
cat << 'EOF_README_MD' > README.md
<div align="center">

<!-- PIXELFORGE CUSTOM HTML/CSS REPOSITORY HEADER BY DRUG_CAT -->
<picture>
  <img alt="PIXELFORGE Banner" src="assets/pixelforge_banner.svg" width="100%" />
</picture>

<br/>

<div style="background: #c0c0c0; border-top: 2px solid #ffffff; border-left: 2px solid #ffffff; border-right: 2px solid #404040; border-bottom: 2px solid #404040; padding: 14px; font-family: 'Tahoma', 'Courier New', monospace; color: #000000; text-align: left;">
  <div style="background: linear-gradient(90deg, #000080 0%, #1084d0 100%); color: #ffffff; font-weight: bold; padding: 5px 10px; font-size: 15px; letter-spacing: 0.5px;">
    [DRUG_CAT] PIXELFORGE v3.0.0 — COMMERCIAL PIXEL ART &amp; SPRITESHEET PRODUCTION SUITE
  </div>
  <div style="padding: 12px 10px; background: #dfdfdf; border: 1px inset #808080; margin-top: 8px;">
    <p style="margin: 0 0 8px 0;">
      <strong>PIXELFORGE</strong> is an ultra-responsive, commercial-grade <strong>Pixel Art, Animation &amp; Spritesheet Editor</strong> engineered by <strong>DRUG_CAT</strong>. Built with a zero-bloat native <strong>C++17 + SDL2</strong> desktop engine and an instant Web Studio companion, it delivers deterministic pixel precision, tactile 3D beveled workstation controls, and full cross-platform portability across <strong>Linux (Ubuntu / WSLg / Debian / Arch)</strong> and <strong>Windows x64 Portable</strong>.
    </p>
  </div>
</div>

<br/>

<p align="center">
  <a href="#-portable-releases-linux--windows"><img src="https://img.shields.io/badge/RELEASE-v3.0.0_PORTABLE-000080?style=for-the-badge&logoColor=white" alt="Release v3.0.0" /></a>
  <a href="#-24-precision-pixel-tools"><img src="https://img.shields.io/badge/TOOLS-24_PRO_INSTRUMENTS-1084d0?style=for-the-badge" alt="24 Tools" /></a>
  <a href="#-building-from-source-linux--windows"><img src="https://img.shields.io/badge/ENGINE-C%2B%2B17_%2B_SDL2-008080?style=for-the-badge" alt="C++17 SDL2" /></a>
  <a href="#-native-pxf-v30-binary--json-format"><img src="https://img.shields.io/badge/AUTHOR-DRUG__CAT-800000?style=for-the-badge" alt="Author DRUG_CAT" /></a>
</p>

</div>

---

## ⚡ Why PIXELFORGE by DRUG_CAT?

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>🎨 24 Hardware-Accelerated Pixel Tools</h3>
      <p>From <strong>Pixel-Perfect Freehand (F)</strong> and <strong>Quadratic Bezier Curve (Q)</strong> to <strong>Bayer 4×4 Dither (D)</strong>, <strong>Jumble (J)</strong>, <strong>Noise (N)</strong>, <strong>Smudge (T)</strong>, <strong>Light/Dark Shading (S)</strong>, and <strong>1px Contour Outline (C)</strong> — every stroke is cycle-accurate with configurable <em>Square</em>, <em>Circle</em>, or <em>Diamond</em> brush tips and <strong>Alpha Lock</strong>.</p>
    </td>
    <td width="50%" valign="top">
      <h3>🎞️ Full Matrix Timeline &amp; Cel Visibility</h3>
      <p>Multi-layer × multi-frame animation matrix with <strong>per-frame visibility mute switches</strong>, <strong>per-cel visibility toggles</strong>, double-click frame renaming, adjustable millisecond durations, Onion Skinning, and a dedicated <strong>3D Horizontal Scrollbar</strong> for long sequences.</p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🎨 Custom Color Patterns &amp; Swatch Engine</h3>
      <p>Create, rename, and switch between <strong>Per-Design Color Patterns</strong> alongside the master palette. Pin your most frequently used ramp colors per character or tileset and serialize them directly inside the native <code>.PXF</code> project container.</p>
    </td>
    <td width="50%" valign="top">
      <h3>📂 Integrated File &amp; Folder Browser</h3>
      <p>Built-in cross-platform directory browser powered by <code>std::filesystem</code>. Browse folders visually, create new directories on the fly, open existing <code>.PXF</code> files, and export production <code>.PNG</code> spritesheets + <code>.JSON</code> frame metadata.</p>
    </td>
  </tr>
</table>

---

## 📦 Portable Releases (Linux & Windows)

PIXELFORGE ships with **100% self-contained Portable Releases** requiring zero registry modifications or system pollution. All user projects and palettes stay inside the portable `./projects` and `./exports` directories (or any custom folder you choose via **Browse...**).

| Platform | Package Format | Architecture | Contents |
| :--- | :--- | :--- | :--- |
| **Linux Portable** | `PixelForge-v3.0.0-Linux-x86_64-Portable.tar.gz` | `x86_64` (Ubuntu / WSL2 / Debian / Fedora) | `pixelforge` ELF binary, `Launch_PixelForge_Portable.sh`, sample `.pxf` projects, docs |
| **Windows Portable** | `PixelForge-v3.0.0-Windows-x64-Portable.zip` | `x64` (Windows 10 / 11) | `PixelForge.exe`, bundled `SDL2.dll`, `Launch_PixelForge_Portable.bat`, sample `.pxf` projects |

### Quick Launch (Portable Mode)
```bash
# Build both Linux (.tar.gz) and Windows (.zip) Portable Releases automatically:
chmod +x build_portable_releases.sh
./build_portable_releases.sh
```

---

## 🛠️ 24 Precision Pixel Tools

| Key | Tool Name | Function |
| :-: | :--- | :--- |
| <kbd>B</kbd> | **Pencil** | Standard Bresenham continuous pixel stroke with Square/Circle/Diamond brush tips |
| <kbd>F</kbd> | **Pixel-Perfect** | Automatic L-corner filtering for crisp 1px line art without jagged doubles |
| <kbd>E</kbd> | **Eraser** | Clears pixels to transparent `rgba(0,0,0,0)` respecting brush size & shape |
| <kbd>I</kbd> | **Eyedropper** | Samples exact RGBA color from the active composite canvas |
| <kbd>G</kbd> | **Paint Bucket** | Contiguous queue-based flood fill with adjustable color tolerance |
| <kbd>L</kbd> | **Line** | Live-preview Bresenham straight line with pixel-length readout |
| <kbd>Q</kbd> | **Curve** | Quadratic Bezier pixel curve with automatic arch control point |
| <kbd>U</kbd> | **Rectangle** | Outlined or solid filled pixel rectangle |
| <kbd>O</kbd> | **Ellipse** | Midpoint pixel-accurate circle & ellipse generator |
| <kbd>P</kbd> | **Diamond** | Isometric diamond / rhombus shape generator (Outlined or Filled) |
| <kbd>K</kbd> | **Gradient** | Linear foreground-to-secondary gradient with 4×4 Bayer dithering |
| <kbd>A</kbd> | **Spray** | Classic randomized pixel airbrush with configurable radius & density |
| <kbd>R</kbd> | **Color Replacer** | Globally swaps the sampled target color with the active foreground color |
| <kbd>C</kbd> | **1px Contour** | Wraps all opaque sprite islands on the active cel with a 1px outline |
| <kbd>J</kbd> | **Jumble** | Randomly swaps neighboring pixels inside the brush radius for organic texture |
| <kbd>N</kbd> | **Noise** | Applies procedural luminance grain/noise to existing or new pixels |
| <kbd>T</kbd> | **Smudge** | Blends and drags underlying pixel colors along your stroke direction |
| <kbd>M</kbd> | **Marquee Select** | Rectangular pixel region selection for Cut, Copy, Paste, Stroke, Fill, or Shift |
| <kbd>W</kbd> | **Magic Wand** | Contiguous color-island selection tool |
| <kbd>V</kbd> | **Move Cel** | Non-destructive X/Y pixel translation across the active cel |
| <kbd>D</kbd> | **Dither Brush** | Paints with selectable patterns: `Bayer 4×4`, `Checker 2×2`, `Vertical`, `Horizontal`, `Diagonal` |
| <kbd>S</kbd> | **Shading** | Lightens (`LMB`) or darkens (`RMB` / toggle) existing opaque pixels without bleeding |
| <kbd>H</kbd> | **Hand Pan** | Click-and-drag viewport panning (also accessible anytime via Middle Mouse) |
| <kbd>Z</kbd> | **Zoom** | Interactive viewport magnification from `1×` up to `48×` |

---

## ⌨️ Pro Edit & Color Grading Operations

- **Clipboard & Selection**: `Cut (Ctrl+X)`, `Copy (Ctrl+C)`, `Paste (Ctrl+V)`, `Clear Cel (Del)`, `Select All (Ctrl+A)`, `Invert Selection (Ctrl+Shift+I)`, `Stroke Selection (1px)`, `Fill Selection`.
- **Transforms**: `Flip Horizontal`, `Flip Vertical`, `Rotate 90° CW`, `Wrap-Shift Cel (+1px X / +1px Y)` for seamless tileable textures.
- **Color Filters**: `Invert Colors`, `Desaturate (Grayscale)`, `Posterize (4-Bit Retro)`, `1px Drop Shadow`, `1px Contour Outline`.
- **Window Management**: Functional `Minimize (_)`, `Maximize / Restore (□)`, and `Close (X)` titlebar controls.

---

## 💾 Native `.PXF` v3.0 Project Format

PIXELFORGE stores projects in its open, human-inspectable and binary-safe **`.PXF` v3.0** specification:
- Preserves full **Canvas Width, Height, FPS, Background Mode, Layer Stack (Opacity, Blend Mode, Lock, Visibility), Frame Array (Name, Duration, Frame Visibility, Per-Cel Visibility)**, **Master Swatches**, and **Custom Color Patterns**.
- **Spritesheet Exporter**: Packs all visible frames into a custom grid (`Columns`, `Padding`, `Pixel Scale 1×–16×`) and writes both a crisp 32-bit RGBA `.PNG` and a game-engine-ready `.JSON` descriptor.

---

## 🔧 Building from Source (Linux / WSL & Windows)

### 1. Ubuntu / WSL2 Linux Build
```bash
chmod +x build_wsl.sh
./build_wsl.sh
./build/pixelforge
```

### 2. Cross-Compile Portable Releases (Linux `.tar.gz` + Windows `.zip`)
```bash
chmod +x build_portable_releases.sh
./build_portable_releases.sh
```

---

<div align="center">
  <b>Engineered with precision by DRUG_CAT</b><br/>
  <sub>Commercial Pixel Art &amp; Spritesheet Workstation — All Rights Reserved.</sub>
</div>

EOF_README_MD
cat << 'EOF_RELEASE_NOTES_MD' > RELEASE_NOTES.md
# PIXELFORGE v3.0.0 — Official Release Notes
**Author:** DRUG_CAT  
**Release Date:** 2026  
**Edition:** Commercial Cross-Platform Portable Suite (Linux x86_64 & Windows x64)

---

## 🌟 Highlights in v3.0.0

### 1. Real File System Engine & Interactive File / Folder Browser
- **Open Project (`Ctrl+O`) & Browse Folders**: Added an interactive directory and file browser powered by `std::filesystem`. Users can navigate parent/child directories, create new folders on the fly, pick custom destination directories, and open any saved `.PXF` project file.
- **Reliable Path Expansion & Auto-Directory Creation**: Fixed home path expansion (`~` automatically resolves to `$HOME` on Linux/WSL and `%USERPROFILE%` on Windows) and automatic directory creation prior to writing `.PXF`, `.PNG`, and `.JSON` files.
- **Portable Storage Mode**: When launched via the Portable wrappers, PIXELFORGE defaults to storing projects in `./projects` and spritesheets in `./exports` inside the portable folder.

### 2. Expanded 24-Tool Professional Arsenal & Advanced Edit Menu
- Added 6 brand-new pixel instruments (bringing the total to **24 tools**):
  - **Pixel-Perfect Freehand (`F`)**: Strips accidental 90-degree L-corners while drawing 1px lines.
  - **Quadratic Curve (`Q`)**: Draws smooth pixel-art arches and curves.
  - **Isometric Diamond (`P`)**: Outlined or filled rhombus shapes.
  - **Jumble Brush (`J`)**: Organic pixel cluster shuffler.
  - **Noise Brush (`N`)**: Procedural luminance grain painter.
  - **Smudge Brush (`T`)**: Directional color blending brush.
- **Rich Edit Menu & Tool Options**:
  - Brush Tip Shapes (`Square`, `Circle`, `Diamond`).
  - **Alpha Lock** mode (locks transparency so strokes only affect existing opaque pixels).
  - Selectable Dither Patterns (`Bayer 4×4`, `Checker 2×2`, `Vertical`, `Horizontal`, `Diagonal`).
  - New Edit filters: **Stroke Selection (1px)**, **Fill Selection**, **Desaturate (Grayscale)**, **Posterize (4-Bit)**, **1px Drop Shadow**, and **Seamless Tile Wrap-Shift (+1px X/Y)**.

### 3. Per-Frame & Per-Cel Visibility Toggles + Horizontal Timeline Scrollbar
- Every frame column header in the Timeline now features an interactive **Visibility Toggle (`👁`)** to include or mute individual frames during animation playback and spritesheet export.
- Individual cels (Layer × Frame intersections) can also be toggled visible/hidden.
- Added a classic 3D beveled **Horizontal Scrollbar** directly beneath the timeline frames with `◄` / `►` step buttons and a draggable thumb track for smooth navigation across animations with 20+ frames.

### 4. 100% User-Controlled New File Dialog
- Removed hardcoded resolution preset buttons from the **New Project** dialog.
- Users now have complete manual control over **File Name**, **Save Directory (with Browse button)**, **Custom Width (1–2048 px)**, **Custom Height (1–2048 px)**, **Target FPS (1–120)**, **Initial Frame Count**, **Initial Layer Count**, and **Canvas Background Mode / Color**.

### 5. Functional Window Titlebar Controls (`_`, `□`, `X`)
- **Minimize (`_`)**: Minimizes the native desktop window (`SDL_MinimizeWindow`) or docks the Web Studio into the bottom system tray bar.
- **Maximize / Restore (`□`)**: Toggles maximized / restored window state (`SDL_MaximizeWindow` / `SDL_RestoreWindow`).
- **Close (`X`)**: Gracefully closes the application with an option to save unsaved changes.

### 6. `+ Add Swatch` & Custom Per-Design Color Patterns
- **`+ Add Swatch`** button adds the active foreground color directly to the master palette.
- **Custom Color Patterns**: Users can create multiple named **Color Patterns** per project (e.g., *Hero Armor*, *Fire VFX*, *Forest Tiles*), pin their most frequently used colors to each pattern, and switch patterns with a single click.

---

## 📦 Portable Package Checksums & Instructions

### Linux Portable (`PixelForge-v3.0.0-Linux-x86_64-Portable.tar.gz`)
1. Extract the archive:
   ```bash
   tar -xzvf PixelForge-v3.0.0-Linux-x86_64-Portable.tar.gz
   cd PixelForge-v3.0.0-Linux-x86_64-Portable
   ```
2. Run the portable launcher:
   ```bash
   ./Launch_PixelForge_Portable.sh
   ```

### Windows Portable (`PixelForge-v3.0.0-Windows-x64-Portable.zip`)
1. Extract `PixelForge-v3.0.0-Windows-x64-Portable.zip` to any folder or USB drive.
2. Double-click `Launch_PixelForge_Portable.bat` or `PixelForge.exe`.

EOF_RELEASE_NOTES_MD
#!/usr/bin/env bash
# =============================================================================
# PIXELFORGE v3.0.0 — GitHub Repository & Release Automation Script
# Engineered by DRUG_CAT
# =============================================================================
set -e

echo "=================================================================="
echo "  Preparing PIXELFORGE GitHub Repository (by DRUG_CAT)"
echo "=================================================================="

mkdir -p assets .github/workflows

# 1. Generate Custom Retro Beveled SVG Header Banner for GitHub README
cat << 'EOF' > assets/pixelforge_banner.svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 220" width="100%" height="220">
  <defs>
    <linearGradient id="titleGrad" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="#000080" />
      <stop offset="100%" stop-color="#1084d0" />
    </linearGradient>
    <pattern id="checker" width="16" height="16" patternUnits="userSpaceOnUse">
      <rect width="8" height="8" fill="#686868"/>
      <rect x="8" width="8" height="8" fill="#585858"/>
      <rect y="8" width="8" height="8" fill="#585858"/>
      <rect x="8" y="8" width="8" height="8" fill="#686868"/>
    </pattern>
  </defs>
  <!-- Outer 3D Beveled Workstation Frame -->
  <rect width="960" height="220" fill="#c0c0c0"/>
  <path d="M0 0 H960 V3 H3 V220 H0 Z" fill="#ffffff"/>
  <path d="M960 220 H0 V217 H957 V0 H960 Z" fill="#404040"/>
  <!-- Titlebar -->
  <rect x="6" y="6" width="948" height="28" fill="url(#titleGrad)"/>
  <text x="16" y="25" fill="#ffffff" font-family="Tahoma, monospace" font-size="15" font-weight="bold" letter-spacing="1">
    PIXELFORGE v3.0.0 — COMMERCIAL PIXEL ART &amp; SPRITESHEET STUDIO [by DRUG_CAT]
  </text>
  <!-- Titlebar Buttons -->
  <g transform="translate(888, 10)">
    <rect x="0" y="0" width="18" height="18" fill="#c0c0c0" stroke="#404040"/>
    <rect x="4" y="13" width="10" height="2" fill="#000000"/>
    <rect x="21" y="0" width="18" height="18" fill="#c0c0c0" stroke="#404040"/>
    <rect x="24" y="3" width="12" height="11" fill="none" stroke="#000000" stroke-width="2"/>
    <rect x="42" y="0" width="18" height="18" fill="#c0c0c0" stroke="#404040"/>
    <path d="M46 4 L56 14 M56 4 L46 14" stroke="#000000" stroke-width="2"/>
  </g>
  <!-- Inner Sunken Viewport -->
  <rect x="12" y="42" width="936" height="166" fill="url(#checker)" stroke="#808080" stroke-width="2"/>
  <!-- Pixel Cat Emblem -->
  <g transform="translate(45, 62) scale(4)">
    <rect x="2" y="0" width="4" height="4" fill="#ff0055"/>
    <rect x="18" y="0" width="4" height="4" fill="#ff0055"/>
    <rect x="2" y="4" width="20" height="16" fill="#1084d0"/>
    <rect x="6" y="8" width="3" height="3" fill="#ffff00"/>
    <rect x="15" y="8" width="3" height="3" fill="#ffff00"/>
    <rect x="10" y="13" width="4" height="2" fill="#ff80a0"/>
    <rect x="6" y="17" width="12" height="2" fill="#ffffff"/>
  </g>
  <!-- Main Typography -->
  <text x="175" y="102" fill="#ffffff" font-family="Courier New, monospace" font-size="44" font-weight="bold" letter-spacing="3">
    PIXELFORGE v3.0
  </text>
  <text x="177" y="135" fill="#00ffff" font-family="Tahoma, monospace" font-size="17" font-weight="bold">
    24 PRO PIXEL TOOLS • MATRIX TIMELINE • CUSTOM COLOR PATTERNS • NATIVE C++17 / SDL2
  </text>
  <rect x="177" y="152" width="560" height="34" fill="#000080" stroke="#ffffff" stroke-width="1"/>
  <text x="192" y="174" fill="#ffff00" font-family="Courier New, monospace" font-size="14" font-weight="bold">
    ENGINEERED BY DRUG_CAT  |  LINUX &amp; WINDOWS PORTABLE RELEASES
  </text>
</svg>
EOF

# 2. Generate .gitignore
cat << 'EOF' > .gitignore
build/
dist/
*.o
*.exe
*.out
.DS_Store
Thumbs.db
EOF

# 3. Generate GitHub Actions Workflow for Automated Linux & Windows Portable Releases
cat << 'EOF' > .github/workflows/release.yml
name: Build Portable Releases (Linux & Windows)

on:
  push:
    tags:
      - 'v*'
  workflow_dispatch:

jobs:
  linux-portable:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install SDL2 & Compiler
        run: sudo apt-get update && sudo apt-get install -y build-essential cmake pkg-config libsdl2-dev
      - name: Package Linux x86_64 Portable Release
        run: |
          chmod +x build_portable_releases.sh
          ./build_portable_releases.sh
      - name: Upload Linux Portable Artifact
        uses: actions/upload-artifact@v4
        with:
          name: PixelForge-Linux-x86_64-Portable
          path: dist/PixelForge-*-Linux-x86_64-Portable.tar.gz

  windows-portable:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install SDL2 via MSYS2 MinGW64
        uses: msys2/setup-msys2@v2
        with:
          msystem: MINGW64
          install: mingw-w64-x86_64-gcc mingw-w64-x86_64-SDL2 zip
      - name: Compile Windows x64 Portable Release
        shell: msys2 {0}
        run: |
          mkdir -p dist/PixelForge-v3.0.0-Windows-x64-Portable/projects
          mkdir -p dist/PixelForge-v3.0.0-Windows-x64-Portable/exports
          g++ -std=c++17 -O3 src/main.cpp -o dist/PixelForge-v3.0.0-Windows-x64-Portable/PixelForge.exe -lmingw32 -lSDL2main -lSDL2 -mwindows
          cp /mingw64/bin/SDL2.dll dist/PixelForge-v3.0.0-Windows-x64-Portable/
          cp /mingw64/bin/libstdc++-6.dll dist/PixelForge-v3.0.0-Windows-x64-Portable/ || true
          cp /mingw64/bin/libgcc_s_seh-1.dll dist/PixelForge-v3.0.0-Windows-x64-Portable/ || true
          cp /mingw64/bin/libwinpthread-1.dll dist/PixelForge-v3.0.0-Windows-x64-Portable/ || true
          cp README.md RELEASE_NOTES.md dist/PixelForge-v3.0.0-Windows-x64-Portable/ || true
          cd dist && zip -r PixelForge-v3.0.0-Windows-x64-Portable.zip PixelForge-v3.0.0-Windows-x64-Portable
      - name: Upload Windows Portable Artifact
        uses: actions/upload-artifact@v4
        with:
          name: PixelForge-Windows-x64-Portable
          path: dist/PixelForge-v3.0.0-Windows-x64-Portable.zip
EOF

# 4. Initialize Git Repository if not already initialized
if [ ! -d ".git" ]; then
    git init
    git branch -M main
fi

git add .
echo "=================================================================="
echo "  GitHub Repository Ready! Run the following commands to publish:"
echo "  git commit -m 'Release PIXELFORGE v3.0.0 by DRUG_CAT'"
echo "  git remote add origin https://github.com/DRUG_CAT/pixelforge.git"
echo "  git push -u origin main"
echo "=================================================================="
