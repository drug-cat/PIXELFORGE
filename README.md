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

