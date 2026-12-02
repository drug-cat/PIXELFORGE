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

