// =============================================================================
// PIXELFORGE 98 — Commercial Pixel Art & Spritesheet Studio (C++17 / SDL2)
// Native WSL Ubuntu (WSLg / Wayland / X11) & Cross-Platform Desktop Edition
// =============================================================================

#include <SDL2/SDL.h>
#include <iostream>
#include <vector>
#include <string>
#include <sstream>
#include <iomanip>
#include <fstream>
#include <cmath>
#include <algorithm>
#include "pxf_format.hpp"
#include "win98_theme.hpp"

using namespace pixelforge;
using namespace pixelforge::win98;

enum class Tool {
    Pencil = 0, Eraser, Picker, Fill,
    Line, Rectangle, Ellipse,
    Marquee, MagicWand, Move,
    Dither, Shading, Hand, Zoom
};

struct ToolInfo {
    Tool tool;
    const char* name;
    char key;
    IconId icon;
};

static const ToolInfo TOOLS[14] = {
    {Tool::Pencil,    "Pencil",       'B', IconId::Pencil},
    {Tool::Eraser,    "Eraser",       'E', IconId::Eraser},
    {Tool::Picker,    "Color Picker", 'I', IconId::Picker},
    {Tool::Fill,      "Paint Bucket", 'G', IconId::Fill},
    {Tool::Line,      "Line Tool",    'L', IconId::Line},
    {Tool::Rectangle, "Rectangle",    'U', IconId::Rect},
    {Tool::Ellipse,   "Ellipse",      'O', IconId::Ellipse},
    {Tool::Marquee,   "Rect Marquee", 'M', IconId::Marquee},
    {Tool::MagicWand, "Magic Wand",   'W', IconId::Wand},
    {Tool::Move,      "Move Cel",     'V', IconId::Move},
    {Tool::Dither,    "Bayer Dither", 'D', IconId::Dither},
    {Tool::Shading,   "Shade Brush",  'S', IconId::Shading},
    {Tool::Hand,      "Pan Hand",     'H', IconId::Hand},
    {Tool::Zoom,      "Zoom Tool",    'Z', IconId::Zoom}
};

static const RGBA WIN98_PALETTE[32] = {
    {0x00,0x00,0x00,255},{0x33,0x33,0x33,255},{0x66,0x66,0x66,255},{0x99,0x99,0x99,255},
    {0xCC,0xCC,0xCC,255},{0xFF,0xFF,0xFF,255},{0x7F,0x00,0x00,255},{0xFF,0x00,0x00,255},
    {0xFF,0x80,0x00,255},{0xFF,0xFF,0x00,255},{0x80,0xFF,0x00,255},{0x00,0xAA,0x00,255},
    {0x00,0x80,0x80,255},{0x00,0xFF,0xFF,255},{0x00,0x00,0xFF,255},{0x80,0x00,0xFF,255},
    {0xFF,0x00,0xFF,255},{0x80,0x40,0x00,255},{0xC0,0x80,0x40,255},{0xFF,0xCC,0x99,255},
    {0x7F,0x3F,0x00,255},{0x42,0x6B,0x35,255},{0xA0,0xC8,0x50,255},{0xE8,0xD0,0x80,255},
    {0x24,0x38,0x5B,255},{0x26,0x49,0xA1,255},{0x64,0x95,0xED,255},{0x9B,0xC5,0xE8,255},
    {0x5B,0x29,0x4F,255},{0xA5,0x4C,0x78,255},{0xD4,0x7F,0xA5,255},{0xEF,0xB7,0xD0,255}
};

enum class ModalType { None = 0, NewProject, SpritesheetExport, TaskDialog, Shortcuts, About };

struct StudioState {
    std::string projectName = "charanim.pxf";
    int canvasW = 32;
    int canvasH = 32;
    int zoom = 10;
    int panX = 0, panY = 0;
    bool showPixelGrid = true;
    bool showTileGrid = false;
    bool onionSkin = false;
    bool shapeFilled = false;
    bool shadeLighten = true;
    SymmetryMode symmetry = SymmetryMode::None;

    bool playing = false;
    int fps = 10;
    int brushSize = 1;
    int toolOpacity = 100;
    Tool activeTool = Tool::Pencil;
    RGBA fgColor = {0x26, 0x49, 0xA1, 0xFF};
    RGBA bgColor = {0xFF, 0xFF, 0xFF, 0xFF};

    int activeLayer = 0;
    int activeFrame = 0;
    int rightTab = 0; // 0=Layers, 1=Navigator, 2=Info
    int openMenu = -1; // -1=none, 0..7=File..Help
    ModalType activeModal = ModalType::None;
    int taskProgress = 0;

    SelectionRect selection;
    int hoverX = 0, hoverY = 0;
    std::string statusMsg = "PIXELFORGE 98 Ready — Commercial .PXF & C++17 Native WSL Ubuntu Studio";

    std::vector<LayerMeta> layers;
    std::vector<std::string> frameTags;
    // cels[layerIdx][frameIdx]
    std::vector<std::vector<PixelBuffer>> cels;
    std::vector<std::vector<std::vector<PixelBuffer>>> undoStack;
    std::vector<std::vector<std::vector<PixelBuffer>>> redoStack;

    void initStarterCyberKnight() {
        layers = {
            {"Line Art",   true, false, 100, BlendMode::Normal},
            {"Color",      true, false, 100, BlendMode::Normal},
            {"Sketch",     true, false, 75,  BlendMode::Multiply},
            {"Background", true, false, 100, BlendMode::Normal}
        };
        frameTags = {"Idle_1", "Idle_2", "Attack_1", "Attack_2", "Run_1", "Run_2"};
        cels.assign(layers.size(), std::vector<PixelBuffer>(frameTags.size(), PixelBuffer(canvasW, canvasH)));

        int cx = canvasW / 2, cy = canvasH / 2;
        for (size_t f = 0; f < frameTags.size(); ++f) {
            auto& lineBuf  = cels[0][f];
            auto& colorBuf = cels[1][f];
            auto& bgBuf    = cels[3][f];
            int bobY = (f % 2 == 1) ? 1 : 0;
            int swing = (f == 2) ? -3 : (f == 3 ? 3 : 0);

            bgBuf.drawEllipse(cx - 8, cy + 10, cx + 8, cy + 13, 1, {36, 56, 91, 160}, true);
            colorBuf.drawRect(cx - 5, cy - 9 + bobY, cx + 5, cy - 1 + bobY, 1, {0x41, 0x69, 0xA1, 255}, true);
            colorBuf.drawRect(cx - 3, cy - 6 + bobY, cx + 4, cy - 5 + bobY, 1, {0x00, 0xFF, 0xFF, 255}, true);
            colorBuf.drawRect(cx - 5, cy + bobY, cx + 5, cy + 6 + bobY, 1, {0x26, 0x49, 0xA1, 255}, true);
            colorBuf.drawRect(cx - 7, cy + bobY, cx - 5, cy + 8 + bobY, 1, {0xFF, 0x00, 0x00, 255}, true);
            colorBuf.drawLine(cx - 5, cy + 5 + bobY, cx + 5, cy + 5 + bobY, 1, {0xFF, 0xCC, 0x99, 255});

            int legOff = (f >= 4) ? ((f % 2 == 0) ? 2 : -2) : 0;
            colorBuf.drawRect(cx - 4 + legOff, cy + 7, cx - 2 + legOff, cy + 11, 1, {0x33, 0x33, 0x33, 255}, true);
            colorBuf.drawRect(cx + 2 - legOff, cy + 7, cx + 4 - legOff, cy + 11, 1, {0x33, 0x33, 0x33, 255}, true);
            colorBuf.drawLine(cx + 7, cy + 3 + bobY, cx + 11, cy - 7 + bobY + swing, 1, {0x80, 0xFF, 0x00, 255});

            PixelBuffer temp = colorBuf;
            temp.outline1px({0, 0, 0, 255});
            for (size_t i = 0; i < temp.data.size(); i += 4) {
                if (colorBuf.data[i + 3] == 0 && temp.data[i + 3] > 0) {
                    lineBuf.data[i] = temp.data[i];
                    lineBuf.data[i+1] = temp.data[i+1];
                    lineBuf.data[i+2] = temp.data[i+2];
                    lineBuf.data[i+3] = temp.data[i+3];
                }
            }
        }
    }

    void pushUndo() {
        undoStack.push_back(cels);
        if (undoStack.size() > 30) undoStack.erase(undoStack.begin());
        redoStack.clear();
    }

    void undo() {
        if (undoStack.empty()) return;
        redoStack.push_back(cels);
        cels = undoStack.back();
        undoStack.pop_back();
        statusMsg = "Undo applied.";
    }

    void redo() {
        if (redoStack.empty()) return;
        undoStack.push_back(cels);
        cels = redoStack.back();
        redoStack.pop_back();
        statusMsg = "Redo applied.";
    }

    PixelBuffer compositeFrame(int fIdx) const {
        PixelBuffer out(canvasW, canvasH);
        for (int l = static_cast<int>(layers.size()) - 1; l >= 0; --l) {
            if (!layers[l].visible || layers[l].opacity <= 0) continue;
            const auto& cel = cels[l][fIdx];
            float alphaScale = layers[l].opacity / 100.0f;
            for (size_t i = 0; i < out.data.size(); i += 4) {
                float srcA = (cel.data[i + 3] / 255.0f) * alphaScale;
                if (srcA <= 0.0f) continue;
                float dstA = out.data[i + 3] / 255.0f;
                uint8_t br = blendChannel(out.data[i],   cel.data[i],   layers[l].blendMode);
                uint8_t bg = blendChannel(out.data[i+1], cel.data[i+1], layers[l].blendMode);
                uint8_t bb = blendChannel(out.data[i+2], cel.data[i+2], layers[l].blendMode);
                float outA = srcA + dstA * (1.0f - srcA);
                if (outA > 0.0f) {
                    out.data[i]   = static_cast<uint8_t>((br * srcA + out.data[i]   * dstA * (1.0f - srcA)) / outA);
                    out.data[i+1] = static_cast<uint8_t>((bg * srcA + out.data[i+1] * dstA * (1.0f - srcA)) / outA);
                    out.data[i+2] = static_cast<uint8_t>((bb * srcA + out.data[i+2] * dstA * (1.0f - srcA)) / outA);
                    out.data[i+3] = static_cast<uint8_t>(outA * 255.0f);
                }
            }
        }
        return out;
    }

    bool exportSpritesheetPNG(const std::string& filename) const {
        int nFrames = static_cast<int>(frameTags.size());
        int cols = std::min(6, std::max(1, nFrames));
        int rows = (nFrames + cols - 1) / cols;
        PixelBuffer atlas(cols * canvasW, rows * canvasH);
        for (int f = 0; f < nFrames; ++f) {
            int col = f % cols, row = f / cols;
            PixelBuffer comp = compositeFrame(f);
            for (int y = 0; y < canvasH; ++y)
                for (int x = 0; x < canvasW; ++x)
                    atlas.setPixel(col * canvasW + x, row * canvasH + y, comp.getPixel(x, y));
        }
        return saveBufferAsPNG(filename, atlas);
    }

    bool savePxfFile(const std::string& filename) const {
        std::ofstream f(filename);
        if (!f) return false;
        f << "{\n  \"magic\": \"PXF2\",\n  \"version\": \"2.0.0\",\n";
        f << "  \"name\": \"" << projectName << "\",\n";
        f << "  \"width\": " << canvasW << ",\n  \"height\": " << canvasH << ",\n  \"fps\": " << fps << "\n}\n";
        return true;
    }
};

static std::string toHexStr(RGBA c) {
    std::ostringstream ss;
    ss << std::uppercase << std::hex << std::setfill('0')
       << std::setw(2) << static_cast<int>(c.r)
       << std::setw(2) << static_cast<int>(c.g)
       << std::setw(2) << static_cast<int>(c.b);
    return ss.str();
}

static const char* symName(SymmetryMode s) {
    switch (s) {
        case SymmetryMode::Horizontal: return "Horiz";
        case SymmetryMode::Vertical:   return "Vert";
        case SymmetryMode::Quad:       return "Quad";
        default: return "None";
    }
}

static const char* blendName(BlendMode b) {
    switch (b) {
        case BlendMode::Multiply: return "Multiply";
        case BlendMode::Screen:   return "Screen";
        case BlendMode::Overlay:  return "Overlay";
        case BlendMode::Add:      return "Linear Add";
        default: return "Normal";
    }
}

static const char* MENU_NAMES[8] = {"File", "Edit", "Sprite", "Layer", "Frame", "Select", "View", "Help"};

int main(int argc, char* argv[]) {
    (void)argc; (void)argv;
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_TIMER) != 0) {
        std::cerr << "SDL_Init Error: " << SDL_GetError() << "\n";
        return 1;
    }

    SDL_Window* win = SDL_CreateWindow(
        "PIXELFORGE 98 — Commercial Pixel Art & Spritesheet Studio [charanim.pxf]",
        SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED,
        1280, 820,
        SDL_WINDOW_SHOWN | SDL_WINDOW_RESIZABLE
    );

    SDL_Renderer* ren = SDL_CreateRenderer(win, -1, SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);
    if (!ren) ren = SDL_CreateRenderer(win, -1, SDL_RENDERER_SOFTWARE);
    SDL_SetRenderDrawBlendMode(ren, SDL_BLENDMODE_BLEND);

    StudioState app;
    app.initStarterCyberKnight();

    bool running = true;
    bool drawing = false;
    int dragStartX = 0, dragStartY = 0;
    int lastPx = 0, lastPy = 0;
    PixelBuffer strokeSnapshot(app.canvasW, app.canvasH);
    Uint32 lastAnimTick = SDL_GetTicks();
    Uint32 lastTaskTick = SDL_GetTicks();

    while (running) {
        int winW = 1280, winH = 820;
        SDL_GetWindowSize(win, &winW, &winH);

        // Core Layout Rectangles matching the Web Studio 1:1
        SDL_Rect rTitlebar    = {2, 2, winW - 4, 24};
        SDL_Rect rMenubar     = {2, 26, winW - 4, 24};
        SDL_Rect rToolbar     = {2, 50, winW - 4, 30};
        SDL_Rect rToolOpts    = {2, 80, winW - 4, 26};
        int mainTop = 106;
        int mainH = std::max(200, winH - mainTop - 200);
        SDL_Rect rToolStrip   = {2, mainTop, 46, mainH};
        SDL_Rect rColorDock   = {48, mainTop, 212, mainH};
        SDL_Rect rRightDock   = {winW - 237, mainTop, 235, mainH};
        SDL_Rect rCanvasPanel = {260, mainTop, winW - 260 - 237, mainH};
        SDL_Rect rCanvasHead  = {rCanvasPanel.x, rCanvasPanel.y, rCanvasPanel.w, 26};
        SDL_Rect rCanvasStage = {rCanvasPanel.x, rCanvasPanel.y + 26, rCanvasPanel.w, rCanvasPanel.h - 26};
        SDL_Rect rTimeline    = {2, mainTop + mainH, winW - 4, 174};
        SDL_Rect rStatusbar   = {2, winH - 26, winW - 4, 24};

        int spriteW = app.canvasW * app.zoom;
        int spriteH = app.canvasH * app.zoom;
        int originX = rCanvasStage.x + (rCanvasStage.w - spriteW) / 2 + app.panX;
        int originY = rCanvasStage.y + (rCanvasStage.h - spriteH) / 2 + app.panY;

        SDL_Event ev;
        while (SDL_PollEvent(&ev)) {
            if (ev.type == SDL_QUIT) {
                running = false;
            } else if (ev.type == SDL_KEYDOWN) {
                SDL_Keycode k = ev.key.keysym.sym;
                if (k == SDLK_ESCAPE) {
                    app.activeModal = ModalType::None;
                    app.openMenu = -1;
                    app.selection.active = false;
                } else if ((ev.key.keysym.mod & KMOD_CTRL) && k == SDLK_z) {
                    app.undo();
                } else if ((ev.key.keysym.mod & KMOD_CTRL) && k == SDLK_y) {
                    app.redo();
                } else if (k == SDLK_SPACE) {
                    app.playing = !app.playing;
                } else if (k == SDLK_x) {
                    std::swap(app.fgColor, app.bgColor);
                    app.statusMsg = "Swapped Foreground & Background colors.";
                } else if (k == SDLK_EQUALS || k == SDLK_PLUS) {
                    app.zoom = std::min(28, app.zoom + 2);
                } else if (k == SDLK_MINUS) {
                    app.zoom = std::max(2, app.zoom - 2);
                } else {
                    for (const auto& ti : TOOLS) {
                        if (k == SDL_GetKeyFromName(std::string(1, ti.key).c_str())) {
                            app.activeTool = ti.tool;
                            app.statusMsg = std::string(ti.name) + " tool selected (" + ti.key + ")";
                        }
                    }
                }
            } else if (ev.type == SDL_MOUSEBUTTONDOWN && ev.button.button == SDL_BUTTON_LEFT) {
                int mx = ev.button.x, my = ev.button.y;

                // 0. If a Modal is open, handle modal clicks first
                if (app.activeModal != ModalType::None) {
                    SDL_Rect mBox = {winW/2 - 210, winH/2 - 130, 420, 260};
                    SDL_Rect closeBtn = {mBox.x + mBox.w - 86, mBox.y + mBox.h - 34, 74, 24};
                    SDL_Rect titleClose = {mBox.x + mBox.w - 22, mBox.y + 6, 16, 16};
                    if (ptInRect(mx, my, closeBtn) || ptInRect(mx, my, titleClose)) {
                        app.activeModal = ModalType::None;
                    } else if (app.activeModal == ModalType::SpritesheetExport) {
                        SDL_Rect exportBtn = {mBox.x + 16, mBox.y + mBox.h - 34, 175, 24};
                        if (ptInRect(mx, my, exportBtn)) {
                            app.exportSpritesheetPNG("charanim_spritesheet.png");
                            app.statusMsg = "Saved charanim_spritesheet.png to current directory!";
                            app.activeModal = ModalType::None;
                        }
                    } else if (app.activeModal == ModalType::NewProject) {
                        SDL_Rect blankBtn = {mBox.x + 16, mBox.y + mBox.h - 34, 145, 24};
                        SDL_Rect demoBtn  = {mBox.x + 168, mBox.y + mBox.h - 34, 155, 24};
                        if (ptInRect(mx, my, blankBtn)) {
                            app.pushUndo();
                            for (auto& l : app.cels) for (auto& f : l) f.clear();
                            app.statusMsg = "Created new blank 32x32 project.";
                            app.activeModal = ModalType::None;
                        } else if (ptInRect(mx, my, demoBtn)) {
                            app.pushUndo();
                            app.initStarterCyberKnight();
                            app.statusMsg = "Loaded Animated Cyber-Knight Demo Sprite.";
                            app.activeModal = ModalType::None;
                        }
                    }
                    continue;
                }

                // 1. Check Open Dropdown Menu clicks
                if (app.openMenu >= 0) {
                    int menuX = 8 + app.openMenu * 48;
                    SDL_Rect dropRect = {menuX, 50, 195, 130};
                    if (ptInRect(mx, my, dropRect)) {
                        int itemIdx = (my - dropRect.y - 4) / 22;
                        if (app.openMenu == 0) { // File
                            if (itemIdx == 0) app.activeModal = ModalType::NewProject;
                            else if (itemIdx == 1) { app.savePxfFile(app.projectName); app.statusMsg = "Saved " + app.projectName + " to disk."; }
                            else if (itemIdx == 2) app.activeModal = ModalType::SpritesheetExport;
                            else if (itemIdx == 3) { app.initStarterCyberKnight(); app.statusMsg = "Reloaded Cyber-Knight Demo."; }
                            else if (itemIdx == 4) running = false;
                        } else if (app.openMenu == 1) { // Edit
                            if (itemIdx == 0) app.undo();
                            else if (itemIdx == 1) app.redo();
                            else if (itemIdx == 2) { app.pushUndo(); app.cels[app.activeLayer][app.activeFrame].clear(); app.statusMsg = "Cleared active cel."; }
                        } else if (app.openMenu == 2) { // Sprite
                            app.pushUndo();
                            auto& cel = app.cels[app.activeLayer][app.activeFrame];
                            if (itemIdx == 0) { cel.flipHorizontal(); app.statusMsg = "Flipped cel horizontally."; }
                            else if (itemIdx == 1) { cel.flipVertical(); app.statusMsg = "Flipped cel vertically."; }
                            else if (itemIdx == 2) { cel.rotate90CW(); app.statusMsg = "Rotated cel 90 CW."; }
                            else if (itemIdx == 3) { cel.outline1px(app.fgColor); app.statusMsg = "Applied 1px outline."; }
                        } else if (app.openMenu == 3) { // Layer
                            if (itemIdx == 0) {
                                app.pushUndo();
                                app.layers.insert(app.layers.begin(), {"Layer " + std::to_string(app.layers.size()+1), true, false, 100, BlendMode::Normal});
                                app.cels.insert(app.cels.begin(), std::vector<PixelBuffer>(app.frameTags.size(), PixelBuffer(app.canvasW, app.canvasH)));
                                app.activeLayer = 0;
                            } else if (itemIdx == 1 && app.layers.size() > 1) {
                                app.pushUndo();
                                app.layers.erase(app.layers.begin() + app.activeLayer);
                                app.cels.erase(app.cels.begin() + app.activeLayer);
                                app.activeLayer = std::max(0, app.activeLayer - 1);
                            }
                        } else if (app.openMenu == 4) { // Frame
                            if (itemIdx == 0) {
                                app.pushUndo();
                                int nf = app.activeFrame;
                                app.frameTags.push_back("Frame_" + std::to_string(app.frameTags.size()+1));
                                for (size_t l = 0; l < app.layers.size(); ++l)
                                    app.cels[l].push_back(app.cels[l][nf]);
                                app.activeFrame = static_cast<int>(app.frameTags.size()) - 1;
                            } else if (itemIdx == 1) {
                                app.playing = !app.playing;
                            }
                        } else if (app.openMenu == 5) { // Select
                            if (itemIdx == 0) { app.selection = {true, 0, 0, app.canvasW, app.canvasH}; app.statusMsg = "Selected all."; }
                            else if (itemIdx == 1) { app.selection.active = false; app.statusMsg = "Deselected."; }
                        } else if (app.openMenu == 6) { // View
                            if (itemIdx == 0) app.showPixelGrid = !app.showPixelGrid;
                            else if (itemIdx == 1) app.showTileGrid = !app.showTileGrid;
                            else if (itemIdx == 2) app.onionSkin = !app.onionSkin;
                            else if (itemIdx == 3) { app.zoom = 10; app.panX = app.panY = 0; }
                        } else if (app.openMenu == 7) { // Help
                            if (itemIdx == 0) app.activeModal = ModalType::Shortcuts;
                            else if (itemIdx == 1) app.activeModal = ModalType::About;
                        }
                        app.openMenu = -1;
                        continue;
                    }
                    app.openMenu = -1;
                }

                // 2. Check Menubar
                if (ptInRect(mx, my, rMenubar)) {
                    int mIdx = (mx - 8) / 48;
                    if (mIdx >= 0 && mIdx < 8) {
                        app.openMenu = (app.openMenu == mIdx) ? -1 : mIdx;
                    }
                    continue;
                }

                // 3. Check Primary Toolbar Buttons
                if (ptInRect(mx, my, rToolbar)) {
                    if (mx >= 6 && mx < 64) app.activeModal = ModalType::NewProject;
                    else if (mx >= 66 && mx < 128) { app.initStarterCyberKnight(); app.statusMsg = "Opened charanim.pxf project."; }
                    else if (mx >= 130 && mx < 212) { app.savePxfFile(app.projectName); app.statusMsg = "Saved " + app.projectName + " (PXF2 RLE)."; }
                    else if (mx >= 214 && mx < 322) app.activeModal = ModalType::SpritesheetExport;
                    else if (mx >= 332 && mx < 358) app.undo();
                    else if (mx >= 360 && mx < 386) app.redo();
                    else if (mx >= 396 && mx < 484) app.showPixelGrid = !app.showPixelGrid;
                    else if (mx >= 486 && mx < 566) app.showTileGrid = !app.showTileGrid;
                    else if (mx >= 568 && mx < 660) app.onionSkin = !app.onionSkin;
                    else if (mx >= 662 && mx < 782) {
                        app.symmetry = static_cast<SymmetryMode>((static_cast<int>(app.symmetry) + 1) % 4);
                        app.statusMsg = std::string("Mirror symmetry: ") + symName(app.symmetry);
                    }
                    else if (mx >= 792 && mx < 886) {
                        app.activeModal = ModalType::TaskDialog;
                        app.taskProgress = 0;
                    }
                    continue;
                }

                // 4. Check Contextual Tool Options Bar
                if (ptInRect(mx, my, rToolOpts)) {
                    if (mx >= 158 && mx < 176) app.brushSize = std::max(1, app.brushSize - 1);
                    else if (mx >= 204 && mx < 222) app.brushSize = std::min(16, app.brushSize + 1);
                    else if (mx >= 285 && mx < 365) {
                        app.toolOpacity = std::clamp(((mx - 285) * 100) / 80, 5, 100);
                    }
                    else if (mx >= 415 && mx < 545) app.showPixelGrid = !app.showPixelGrid;
                    else if (mx >= 555 && mx < 607) { app.pushUndo(); app.cels[app.activeLayer][app.activeFrame].flipHorizontal(); }
                    else if (mx >= 610 && mx < 662) { app.pushUndo(); app.cels[app.activeLayer][app.activeFrame].flipVertical(); }
                    else if (mx >= 665 && mx < 735) { app.pushUndo(); app.cels[app.activeLayer][app.activeFrame].rotate90CW(); }
                    else if (mx >= 738 && mx < 822) { app.pushUndo(); app.cels[app.activeLayer][app.activeFrame].outline1px(app.fgColor); }
                    else if (mx >= 830 && mx < 920) app.shapeFilled = !app.shapeFilled;
                    continue;
                }

                // 5. Check Left Tool Strip (14 Tools + Swap/Default Colors)
                if (ptInRect(mx, my, rToolStrip)) {
                    int curY = rToolStrip.y + 4;
                    for (int i = 0; i < 14; ++i) {
                        if (i == 4 || i == 7 || i == 10 || i == 12) curY += 6;
                        SDL_Rect tb = {rToolStrip.x + 6, curY, 34, 26};
                        if (ptInRect(mx, my, tb)) {
                            app.activeTool = TOOLS[i].tool;
                            app.statusMsg = std::string(TOOLS[i].name) + " tool selected (" + TOOLS[i].key + ")";
                            break;
                        }
                        curY += 28;
                    }
                    SDL_Rect swapBtn = {rToolStrip.x + 6, curY + 42, 16, 18};
                    SDL_Rect defBtn  = {rToolStrip.x + 24, curY + 42, 16, 18};
                    if (ptInRect(mx, my, swapBtn)) std::swap(app.fgColor, app.bgColor);
                    if (ptInRect(mx, my, defBtn)) { app.fgColor = {0,0,0,255}; app.bgColor = {255,255,255,255}; }
                    continue;
                }

                // 6. Check Color Palette & RGBA Selector Dock
                if (ptInRect(mx, my, rColorDock)) {
                    // 32 Swatches
                    for (int i = 0; i < 32; ++i) {
                        int col = i % 8, row = i / 8;
                        SDL_Rect sw = {rColorDock.x + 8 + col * 24, rColorDock.y + 30 + row * 22, 22, 19};
                        if (ptInRect(mx, my, sw)) {
                            app.fgColor = WIN98_PALETTE[i];
                            app.statusMsg = "Selected palette swatch #" + toHexStr(app.fgColor);
                        }
                    }
                    // 2D Spectrum box
                    SDL_Rect specBox = {rColorDock.x + 8, rColorDock.y + 148, 196, 86};
                    if (ptInRect(mx, my, specBox)) {
                        float nx = static_cast<float>(mx - specBox.x) / specBox.w;
                        float ny = static_cast<float>(my - specBox.y) / specBox.h;
                        app.fgColor.r = static_cast<uint8_t>((1.0f - ny) * (255.0f - nx * 180.0f));
                        app.fgColor.g = static_cast<uint8_t>((1.0f - ny) * (nx * 210.0f));
                        app.fgColor.b = static_cast<uint8_t>((1.0f - ny) * 235.0f);
                    }
                    // Rainbow Hue strip
                    SDL_Rect hueBox = {rColorDock.x + 8, rColorDock.y + 240, 196, 14};
                    if (ptInRect(mx, my, hueBox)) {
                        float h = ((mx - hueBox.x) / static_cast<float>(hueBox.w)) * 360.0f;
                        float c = 0.85f, x = c * (1.0f - std::fabs(std::fmod(h / 60.0f, 2.0f) - 1.0f)), m = 0.5f - c / 2.0f;
                        float r1=0, g1=0, b1=0;
                        if (h < 60) { r1=c; g1=x; } else if (h < 120) { r1=x; g1=c; }
                        else if (h < 180) { g1=c; b1=x; } else if (h < 240) { g1=x; b1=c; }
                        else if (h < 300) { r1=x; b1=c; } else { r1=c; b1=x; }
                        app.fgColor.r = static_cast<uint8_t>((r1 + m) * 255);
                        app.fgColor.g = static_cast<uint8_t>((g1 + m) * 255);
                        app.fgColor.b = static_cast<uint8_t>((b1 + m) * 255);
                    }
                    // R G B A Sliders
                    for (int ch = 0; ch < 4; ++ch) {
                        SDL_Rect sl = {rColorDock.x + 26, rColorDock.y + 292 + ch * 22, 140, 12};
                        if (ptInRect(mx, my, sl)) {
                            uint8_t val = static_cast<uint8_t>(std::clamp(((mx - sl.x) * 255) / sl.w, 0, 255));
                            if (ch == 0) app.fgColor.r = val;
                            else if (ch == 1) app.fgColor.g = val;
                            else if (ch == 2) app.fgColor.b = val;
                            else app.fgColor.a = val;
                        }
                    }
                    continue;
                }

                // 7. Check Canvas Header Zoom Controls
                if (ptInRect(mx, my, rCanvasHead)) {
                    int rightX = rCanvasHead.x + rCanvasHead.w;
                    if (mx >= rightX - 135 && mx < rightX - 113) app.zoom = std::max(2, app.zoom - 2);
                    else if (mx >= rightX - 60 && mx < rightX - 38) app.zoom = std::min(28, app.zoom + 2);
                    else if (mx >= rightX - 35 && mx < rightX - 6) { app.zoom = 10; app.panX = app.panY = 0; }
                    continue;
                }

                // 8. Check Right Layer & Inspector Dock
                if (ptInRect(mx, my, rRightDock)) {
                    // Tabs
                    int tabY = rRightDock.y + 132;
                    if (my >= tabY && my < tabY + 24) {
                        app.rightTab = std::clamp((mx - rRightDock.x) / (rRightDock.w / 3), 0, 2);
                        continue;
                    }
                    // Layer list rows
                    int listY = tabY + 48;
                    for (size_t i = 0; i < app.layers.size(); ++i) {
                        SDL_Rect row = {rRightDock.x + 6, listY + static_cast<int>(i) * 26, rRightDock.w - 12, 25};
                        if (ptInRect(mx, my, row)) {
                            if (mx < row.x + 22) app.layers[i].visible = !app.layers[i].visible;
                            else if (mx < row.x + 44) app.layers[i].locked = !app.layers[i].locked;
                            else app.activeLayer = static_cast<int>(i);
                        }
                    }
                    // Layer Action buttons (New, Copy, Merge, Del)
                    int actY = rRightDock.y + rRightDock.h - 102;
                    if (my >= actY && my < actY + 24) {
                        int btnIdx = (mx - (rRightDock.x + 6)) / 56;
                        if (btnIdx == 0) { // New
                            app.pushUndo();
                            app.layers.insert(app.layers.begin(), {"Layer " + std::to_string(app.layers.size()+1), true, false, 100, BlendMode::Normal});
                            app.cels.insert(app.cels.begin(), std::vector<PixelBuffer>(app.frameTags.size(), PixelBuffer(app.canvasW, app.canvasH)));
                            app.activeLayer = 0;
                        } else if (btnIdx == 1) { // Copy
                            app.pushUndo();
                            LayerMeta copyMeta = app.layers[app.activeLayer];
                            copyMeta.name += " Copy";
                            auto copyCels = app.cels[app.activeLayer];
                            app.layers.insert(app.layers.begin() + app.activeLayer, copyMeta);
                            app.cels.insert(app.cels.begin() + app.activeLayer, copyCels);
                        } else if (btnIdx == 2 && app.activeLayer + 1 < static_cast<int>(app.layers.size())) { // Merge
                            app.pushUndo();
                            int topL = app.activeLayer, botL = app.activeLayer + 1;
                            for (size_t f = 0; f < app.frameTags.size(); ++f) {
                                for (int y = 0; y < app.canvasH; ++y)
                                    for (int x = 0; x < app.canvasW; ++x) {
                                        RGBA tp = app.cels[topL][f].getPixel(x, y);
                                        if (tp.a > 0) app.cels[botL][f].setPixel(x, y, tp);
                                    }
                            }
                            app.layers.erase(app.layers.begin() + topL);
                            app.cels.erase(app.cels.begin() + topL);
                        } else if (btnIdx == 3 && app.layers.size() > 1) { // Del
                            app.pushUndo();
                            app.layers.erase(app.layers.begin() + app.activeLayer);
                            app.cels.erase(app.cels.begin() + app.activeLayer);
                            app.activeLayer = std::max(0, app.activeLayer - 1);
                        }
                    }
                    // Blend Mode Cycle Click
                    SDL_Rect blendBtn = {rRightDock.x + 95, rRightDock.y + rRightDock.h - 26, 130, 20};
                    if (ptInRect(mx, my, blendBtn)) {
                        int nextB = (static_cast<int>(app.layers[app.activeLayer].blendMode) + 1) % 5;
                        app.layers[app.activeLayer].blendMode = static_cast<BlendMode>(nextB);
                    }
                    continue;
                }

                // 9. Check Animation Timeline Panel
                if (ptInRect(mx, my, rTimeline)) {
                    if (my < rTimeline.y + 30) {
                        if (mx >= 68 && mx < 96) app.playing = !app.playing;
                        else if (mx >= 100 && mx < 128) { app.playing = false; app.activeFrame = 0; }
                        else if (mx >= 140 && mx < 226) { // Dup Frame
                            app.pushUndo();
                            int curF = app.activeFrame;
                            app.frameTags.push_back("Frame_" + std::to_string(app.frameTags.size()+1));
                            for (size_t l = 0; l < app.layers.size(); ++l)
                                app.cels[l].push_back(app.cels[l][curF]);
                            app.activeFrame = static_cast<int>(app.frameTags.size()) - 1;
                        } else if (mx >= 230 && mx < 322) { // Blank Frame
                            app.pushUndo();
                            app.frameTags.push_back("Frame_" + std::to_string(app.frameTags.size()+1));
                            for (size_t l = 0; l < app.layers.size(); ++l)
                                app.cels[l].emplace_back(app.canvasW, app.canvasH);
                            app.activeFrame = static_cast<int>(app.frameTags.size()) - 1;
                        } else if (mx >= 326 && mx < 424 && app.frameTags.size() > 1) { // Delete Frame
                            app.pushUndo();
                            app.frameTags.erase(app.frameTags.begin() + app.activeFrame);
                            for (size_t l = 0; l < app.layers.size(); ++l)
                                app.cels[l].erase(app.cels[l].begin() + app.activeFrame);
                            app.activeFrame = std::max(0, app.activeFrame - 1);
                        }
                    } else {
                        int gridY = rTimeline.y + 32;
                        int fCol = (mx - (rTimeline.x + 170)) / 32;
                        int lRow = (my - (gridY + 24)) / 24;
                        if (fCol >= 0 && fCol < static_cast<int>(app.frameTags.size())) {
                            app.activeFrame = fCol;
                            if (lRow >= 0 && lRow < static_cast<int>(app.layers.size())) {
                                app.activeLayer = lRow;
                            }
                        } else if (mx < rTimeline.x + 170 && lRow >= 0 && lRow < static_cast<int>(app.layers.size())) {
                            app.activeLayer = lRow;
                        }
                    }
                    continue;
                }

                // 10. Check Canvas Stage Painting
                if (ptInRect(mx, my, rCanvasStage)) {
                    if (app.activeTool == Tool::Zoom) {
                        app.zoom = std::min(28, app.zoom + 2);
                        continue;
                    }
                    int px = (mx - originX) / app.zoom;
                    int py = (my - originY) / app.zoom;
                    if (px >= 0 && py >= 0 && px < app.canvasW && py < app.canvasH) {
                        if (app.activeTool == Tool::Picker) {
                            PixelBuffer comp = app.compositeFrame(app.activeFrame);
                            RGBA p = comp.getPixel(px, py);
                            if (p.a > 0) {
                                app.fgColor = p;
                                app.statusMsg = "Picked color #" + toHexStr(p);
                            }
                            continue;
                        }
                        if (app.layers[app.activeLayer].locked) {
                            app.statusMsg = "Layer is locked! Unlock it to paint.";
                            continue;
                        }
                        if (app.activeTool == Tool::MagicWand) {
                            app.selection = app.cels[app.activeLayer][app.activeFrame].magicWand(px, py);
                            continue;
                        }

                        app.pushUndo();
                        drawing = true;
                        dragStartX = lastPx = px;
                        dragStartY = lastPy = py;
                        strokeSnapshot = app.cels[app.activeLayer][app.activeFrame];

                        RGBA paintCol = app.fgColor;
                        paintCol.a = static_cast<uint8_t>((app.fgColor.a * app.toolOpacity) / 100);
                        auto& cel = app.cels[app.activeLayer][app.activeFrame];

                        if (app.activeTool == Tool::Fill) {
                            cel.floodFill(px, py, paintCol, &app.selection);
                            drawing = false;
                        } else if (app.activeTool == Tool::Marquee) {
                            app.selection = {true, px, py, 1, 1};
                        } else if (app.activeTool == Tool::Pencil || app.activeTool == Tool::Eraser ||
                                   app.activeTool == Tool::Dither || app.activeTool == Tool::Shading) {
                            std::string mode = (app.activeTool == Tool::Eraser) ? "erase" :
                                               (app.activeTool == Tool::Dither) ? "dither" :
                                               (app.activeTool == Tool::Shading) ? (app.shadeLighten ? "lighten" : "darken") : "paint";
                            cel.stamp(px, py, app.brushSize, paintCol, mode, app.symmetry, &app.selection);
                        }
                    }
                }
            } else if (ev.type == SDL_MOUSEMOTION) {
                int mx = ev.motion.x, my = ev.motion.y;
                int px = std::clamp((mx - originX) / app.zoom, 0, app.canvasW - 1);
                int py = std::clamp((my - originY) / app.zoom, 0, app.canvasH - 1);
                if (ptInRect(mx, my, rCanvasStage)) {
                    app.hoverX = px;
                    app.hoverY = py;
                }
                if (drawing) {
                    RGBA paintCol = app.fgColor;
                    paintCol.a = static_cast<uint8_t>((app.fgColor.a * app.toolOpacity) / 100);
                    auto& cel = app.cels[app.activeLayer][app.activeFrame];

                    if (app.activeTool == Tool::Marquee) {
                        app.selection.x = std::min(dragStartX, px);
                        app.selection.y = std::min(dragStartY, py);
                        app.selection.w = std::abs(px - dragStartX) + 1;
                        app.selection.h = std::abs(py - dragStartY) + 1;
                    } else if (app.activeTool == Tool::Pencil || app.activeTool == Tool::Eraser ||
                               app.activeTool == Tool::Dither || app.activeTool == Tool::Shading) {
                        std::string mode = (app.activeTool == Tool::Eraser) ? "erase" :
                                           (app.activeTool == Tool::Dither) ? "dither" :
                                           (app.activeTool == Tool::Shading) ? (app.shadeLighten ? "lighten" : "darken") : "paint";
                        cel.drawLine(lastPx, lastPy, px, py, app.brushSize, paintCol, mode, app.symmetry, &app.selection);
                        lastPx = px; lastPy = py;
                    } else if (app.activeTool == Tool::Line) {
                        cel = strokeSnapshot;
                        cel.drawLine(dragStartX, dragStartY, px, py, app.brushSize, paintCol, "paint", app.symmetry, &app.selection);
                    } else if (app.activeTool == Tool::Rectangle) {
                        cel = strokeSnapshot;
                        cel.drawRect(dragStartX, dragStartY, px, py, app.brushSize, paintCol, app.shapeFilled, app.symmetry, &app.selection);
                    } else if (app.activeTool == Tool::Ellipse) {
                        cel = strokeSnapshot;
                        cel.drawEllipse(dragStartX, dragStartY, px, py, app.brushSize, paintCol, app.shapeFilled, app.symmetry, &app.selection);
                    } else if (app.activeTool == Tool::Move) {
                        cel = strokeSnapshot.shifted(px - dragStartX, py - dragStartY);
                    }
                }
            } else if (ev.type == SDL_MOUSEBUTTONUP) {
                drawing = false;
            }
        }

        // Animation Timer
        if (app.playing && SDL_GetTicks() - lastAnimTick >= static_cast<Uint32>(1000 / std::max(1, app.fps))) {
            app.activeFrame = (app.activeFrame + 1) % static_cast<int>(app.frameTags.size());
            lastAnimTick = SDL_GetTicks();
        }

        // Task Progress Timer
        if (app.activeModal == ModalType::TaskDialog && app.taskProgress < 100 && SDL_GetTicks() - lastTaskTick >= 80) {
            app.taskProgress = std::min(100, app.taskProgress + 10);
            lastTaskTick = SDL_GetTicks();
        }

        // =====================================================================
        // RENDER COMPLETE WINDOWS 98 STUDIO INTERFACE
        // =====================================================================
        setColor(ren, BG_FACE);
        SDL_RenderClear(ren);

        // 1. Titlebar
        drawTitlebarGradient(ren, rTitlebar);
        drawIcon16(ren, IconId::AppLogo, 6, 6);
        drawText(ren, 26, 9, "PIXELFORGE 98 - Commercial Pixel Art & Spritesheet Studio [" + app.projectName + "]", TEXT_WHITE, true);
        drawButton(ren, {winW - 64, 5, 18, 18}, "_");
        drawButton(ren, {winW - 44, 5, 18, 18}, "O");
        drawButton(ren, {winW - 24, 5, 18, 18}, "X");

        // 2. Menubar
        drawBevelOutset(ren, rMenubar);
        for (int i = 0; i < 8; ++i) {
            SDL_Rect mb = {8 + i * 48, rMenubar.y + 2, 46, 20};
            if (app.openMenu == i) {
                fillRect(ren, mb.x, mb.y, mb.w, mb.h, NAVY_ACTIVE);
                drawText(ren, mb.x + 6, mb.y + 6, MENU_NAMES[i], TEXT_WHITE, true);
            } else {
                drawText(ren, mb.x + 6, mb.y + 6, MENU_NAMES[i], TEXT_BLACK);
            }
        }
        drawText(ren, winW - 155, rMenubar.y + 8, std::string("Symmetry: ") + symName(app.symmetry), TEXT_BLACK);

        // 3. Primary Toolbar
        drawBevelOutset(ren, rToolbar);
        drawButton(ren, {6,   53, 56,  24}, "New",          false, true, IconId::NewFile);
        drawButton(ren, {66,  53, 60,  24}, "Open",         false, true, IconId::OpenFolder);
        drawButton(ren, {130, 53, 80,  24}, "Save .PXF",    false, true, IconId::SaveFloppy);
        drawButton(ren, {214, 53, 106, 24}, "Export Sheet", false, true, IconId::ExportSheet);
        drawSeparatorV(ren, 325, 54, 22);
        drawButton(ren, {332, 53, 26,  24}, "", false, true, IconId::Undo);
        drawButton(ren, {360, 53, 26,  24}, "", false, true, IconId::Redo);
        drawSeparatorV(ren, 390, 54, 22);
        drawButton(ren, {396, 53, 86,  24}, "Pixel Grid", app.showPixelGrid, true, IconId::Grid);
        drawButton(ren, {486, 53, 78,  24}, "8x8 Tile",   app.showTileGrid,  true, IconId::TileGrid);
        drawButton(ren, {568, 53, 90,  24}, "Onion Skin", app.onionSkin,     true, IconId::Onion);
        drawButton(ren, {662, 53, 118, 24}, std::string("Sym: ") + symName(app.symmetry), app.symmetry != SymmetryMode::None, true, IconId::Symmetry);
        drawSeparatorV(ren, 785, 54, 22);
        drawButton(ren, {792, 53, 94,  24}, "Run Task...", false, true, IconId::TaskGear);

        // 4. Contextual Tool Options Bar
        drawBevelOutset(ren, rToolOpts);
        const auto& curTi = TOOLS[static_cast<int>(app.activeTool)];
        drawIcon16(ren, curTi.icon, 8, rToolOpts.y + 5);
        drawText(ren, 28, rToolOpts.y + 9, curTi.name, TEXT_BLACK, true);
        drawSeparatorV(ren, 118, rToolOpts.y + 3, 20);
        drawText(ren, 125, rToolOpts.y + 9, "Size:");
        drawButton(ren, {158, rToolOpts.y + 3, 18, 20}, "-");
        drawBevelInset(ren, {178, rToolOpts.y + 3, 24, 20});
        drawText(ren, 184, rToolOpts.y + 9, std::to_string(app.brushSize));
        drawButton(ren, {204, rToolOpts.y + 3, 18, 20}, "+");

        drawText(ren, 232, rToolOpts.y + 9, "Opacity:");
        drawBevelInset(ren, {285, rToolOpts.y + 7, 80, 12});
        fillRect(ren, 287, rToolOpts.y + 9, (app.toolOpacity * 76) / 100, 8, NAVY_ACTIVE);
        drawText(ren, 370, rToolOpts.y + 9, std::to_string(app.toolOpacity) + "%");
        drawSeparatorV(ren, 406, rToolOpts.y + 3, 20);

        drawButton(ren, {415, rToolOpts.y + 3, 130, 20}, app.showPixelGrid ? "[x] Pixel Borders" : "[ ] Pixel Borders", app.showPixelGrid);
        drawButton(ren, {555, rToolOpts.y + 3, 52, 20}, "Flip H");
        drawButton(ren, {610, rToolOpts.y + 3, 52, 20}, "Flip V");
        drawButton(ren, {665, rToolOpts.y + 3, 70, 20}, "Rotate 90");
        drawButton(ren, {738, rToolOpts.y + 3, 84, 20}, "1px Outline");
        drawButton(ren, {830, rToolOpts.y + 3, 88, 20}, app.shapeFilled ? "Fill: ON" : "Fill: OFF", app.shapeFilled);

        // 5. Left Tool Strip
        drawBevelOutset(ren, rToolStrip);
        int curY = rToolStrip.y + 4;
        for (int i = 0; i < 14; ++i) {
            if (i == 4 || i == 7 || i == 10 || i == 12) {
                drawSeparatorH(ren, rToolStrip.x + 5, curY + 2, 36);
                curY += 6;
            }
            SDL_Rect tb = {rToolStrip.x + 6, curY, 34, 26};
            drawButton(ren, tb, "", app.activeTool == TOOLS[i].tool, true, TOOLS[i].icon);
            curY += 28;
        }
        // FG / BG Color Overlap Wells
        drawBevelInset(ren, {rToolStrip.x + 18, curY + 14, 20, 20}, {app.bgColor.r, app.bgColor.g, app.bgColor.b, 255});
        drawBevelInset(ren, {rToolStrip.x + 6,  curY + 4,  20, 20}, {app.fgColor.r, app.fgColor.g, app.fgColor.b, 255});
        drawButton(ren, {rToolStrip.x + 6,  curY + 42, 16, 18}, "", false, true, IconId::SwapColors);
        drawButton(ren, {rToolStrip.x + 24, curY + 42, 16, 18}, "", false, true, IconId::DefaultColors);

        // 6. Color Palette & RGBA Selector Dock
        drawBevelOutset(ren, rColorDock);
        drawText(ren, rColorDock.x + 8, rColorDock.y + 8, "Color Palette (Win98 32)", TEXT_BLACK, true);
        drawSeparatorH(ren, rColorDock.x + 4, rColorDock.y + 22, rColorDock.w - 8);
        for (int i = 0; i < 32; ++i) {
            int col = i % 8, row = i / 8;
            SDL_Rect sw = {rColorDock.x + 8 + col * 24, rColorDock.y + 30 + row * 22, 22, 19};
            RGBA c = WIN98_PALETTE[i];
            drawBevelInset(ren, sw, {c.r, c.g, c.b, 255});
            if (c.r == app.fgColor.r && c.g == app.fgColor.g && c.b == app.fgColor.b) {
                strokeRect(ren, sw.x - 1, sw.y - 1, sw.w + 2, sw.h + 2, {0,0,0,255});
            }
        }
        drawSeparatorH(ren, rColorDock.x + 4, rColorDock.y + 124, rColorDock.w - 8);
        drawText(ren, rColorDock.x + 8, rColorDock.y + 132, "Color Selector", TEXT_BLACK, true);

        // 2D Spectrum Gradient
        SDL_Rect specBox = {rColorDock.x + 8, rColorDock.y + 148, 196, 86};
        drawBevelInset(ren, specBox, {0,0,0,255});
        for (int sy = 2; sy < specBox.h - 2; sy += 2) {
            for (int sx = 2; sx < specBox.w - 2; sx += 4) {
                float nx = static_cast<float>(sx) / specBox.w;
                float ny = static_cast<float>(sy) / specBox.h;
                uint8_t r = static_cast<uint8_t>((1.0f - ny) * (255.0f - nx * (255 - app.fgColor.r)));
                uint8_t g = static_cast<uint8_t>((1.0f - ny) * (255.0f - nx * (255 - app.fgColor.g)));
                uint8_t b = static_cast<uint8_t>((1.0f - ny) * (255.0f - nx * (255 - app.fgColor.b)));
                fillRect(ren, specBox.x + sx, specBox.y + sy, 4, 2, {r, g, b, 255});
            }
        }
        // Rainbow Hue Strip
        SDL_Rect hueBox = {rColorDock.x + 8, rColorDock.y + 240, 196, 14};
        drawBevelInset(ren, hueBox);
        for (int hx = 2; hx < hueBox.w - 2; hx += 2) {
            float h = (static_cast<float>(hx) / hueBox.w) * 360.0f;
            float c = 0.9f, x = c * (1.0f - std::fabs(std::fmod(h / 60.0f, 2.0f) - 1.0f));
            float r1=0, g1=0, b1=0;
            if (h < 60) { r1=c; g1=x; } else if (h < 120) { r1=x; g1=c; }
            else if (h < 180) { g1=c; b1=x; } else if (h < 240) { g1=x; b1=c; }
            else if (h < 300) { r1=x; b1=c; } else { r1=c; b1=x; }
            fillRect(ren, hueBox.x + hx, hueBox.y + 2, 2, hueBox.h - 4,
                     {static_cast<uint8_t>(r1*255), static_cast<uint8_t>(g1*255), static_cast<uint8_t>(b1*255), 255});
        }

        // Hex & Preview Well
        drawText(ren, rColorDock.x + 8, rColorDock.y + 266, "#", TEXT_BLACK, true);
        drawBevelInset(ren, {rColorDock.x + 20, rColorDock.y + 260, 140, 22});
        drawText(ren, rColorDock.x + 26, rColorDock.y + 267, toHexStr(app.fgColor), TEXT_BLACK, true);
        drawBevelInset(ren, {rColorDock.x + 166, rColorDock.y + 260, 38, 22}, {app.fgColor.r, app.fgColor.g, app.fgColor.b, 255});

        // R, G, B, A Sliders
        const char* chNames[4] = {"R", "G", "B", "A"};
        uint8_t chVals[4] = {app.fgColor.r, app.fgColor.g, app.fgColor.b, app.fgColor.a};
        for (int ch = 0; ch < 4; ++ch) {
            int sy = rColorDock.y + 292 + ch * 22;
            drawText(ren, rColorDock.x + 8, sy + 2, chNames[ch], TEXT_BLACK, true);
            SDL_Rect sl = {rColorDock.x + 26, sy, 140, 12};
            drawBevelInset(ren, sl);
            int fillW = (chVals[ch] * (sl.w - 4)) / 255;
            fillRect(ren, sl.x + 2, sl.y + 2, fillW, sl.h - 4, NAVY_ACTIVE);
            drawText(ren, rColorDock.x + 172, sy + 2, std::to_string(chVals[ch]));
        }

        // 7. Center Canvas Workspace
        drawBevelOutset(ren, rCanvasHead);
        drawText(ren, rCanvasHead.x + 8, rCanvasHead.y + 9,
                 app.projectName + " (" + std::to_string(app.canvasW) + "x" + std::to_string(app.canvasH) + " px)  Layer: " + app.layers[app.activeLayer].name,
                 NAVY_ACTIVE, true);
        int rightX = rCanvasHead.x + rCanvasHead.w;
        drawButton(ren, {rightX - 135, rCanvasHead.y + 3, 22, 20}, "-");
        drawBevelInset(ren, {rightX - 111, rCanvasHead.y + 3, 49, 20});
        drawText(ren, rightX - 105, rCanvasHead.y + 9, std::to_string(app.zoom * 100) + "%");
        drawButton(ren, {rightX - 60, rCanvasHead.y + 3, 22, 20}, "+");
        drawButton(ren, {rightX - 35, rCanvasHead.y + 3, 29, 20}, "Fit");

        // Canvas Stage
        drawBevelInset(ren, rCanvasStage, BG_DARKWORKSPACE);
        SDL_Rect dropShadow = {originX + 4, originY + 4, spriteW, spriteH};
        fillRect(ren, dropShadow.x, dropShadow.y, dropShadow.w, dropShadow.h, {35, 35, 35, 255});

        PixelBuffer activeComp = app.compositeFrame(app.activeFrame);
        PixelBuffer prevComp(app.canvasW, app.canvasH);
        if (app.onionSkin && app.frameTags.size() > 1) {
            int pf = (app.activeFrame - 1 + static_cast<int>(app.frameTags.size())) % static_cast<int>(app.frameTags.size());
            prevComp = app.compositeFrame(pf);
        }

        for (int y = 0; y < app.canvasH; ++y) {
            for (int x = 0; x < app.canvasW; ++x) {
                SDL_Rect cell = {originX + x * app.zoom, originY + y * app.zoom, app.zoom, app.zoom};
                bool darkCheck = ((x + y) % 2) == 0;
                uint8_t cb = darkCheck ? 165 : 210;
                fillRect(ren, cell.x, cell.y, cell.w, cell.h, {cb, cb, cb, 255});

                if (app.onionSkin) {
                    RGBA op = prevComp.getPixel(x, y);
                    if (op.a > 0) fillRect(ren, cell.x, cell.y, cell.w, cell.h, {op.r, op.g, op.b, static_cast<uint8_t>(op.a / 3)});
                }
                RGBA p = activeComp.getPixel(x, y);
                if (p.a > 0) fillRect(ren, cell.x, cell.y, cell.w, cell.h, {p.r, p.g, p.b, p.a});
            }
        }

        // Pixel Grid & Tile Grid Overlays
        if (app.showPixelGrid && app.zoom >= 4) {
            setColor(ren, {0, 0, 0, 48});
            for (int x = 1; x < app.canvasW; ++x)
                SDL_RenderDrawLine(ren, originX + x * app.zoom, originY, originX + x * app.zoom, originY + spriteH);
            for (int y = 1; y < app.canvasH; ++y)
                SDL_RenderDrawLine(ren, originX, originY + y * app.zoom, originX + spriteW, originY + y * app.zoom);
        }
        if (app.showTileGrid) {
            setColor(ren, {0, 255, 255, 150});
            for (int x = 8; x < app.canvasW; x += 8)
                SDL_RenderDrawLine(ren, originX + x * app.zoom, originY, originX + x * app.zoom, originY + spriteH);
            for (int y = 8; y < app.canvasH; y += 8)
                SDL_RenderDrawLine(ren, originX, originY + y * app.zoom, originX + spriteW, originY + y * app.zoom);
        }
        if (app.symmetry == SymmetryMode::Horizontal || app.symmetry == SymmetryMode::Quad) {
            fillRect(ren, originX + spriteW / 2, originY, 1, spriteH, {255, 40, 40, 220});
        }
        if (app.symmetry == SymmetryMode::Vertical || app.symmetry == SymmetryMode::Quad) {
            fillRect(ren, originX, originY + spriteH / 2, spriteW, 1, {255, 40, 40, 220});
        }
        if (app.selection.active) {
            SDL_Rect sr = {originX + app.selection.x * app.zoom, originY + app.selection.y * app.zoom,
                           app.selection.w * app.zoom, app.selection.h * app.zoom};
            strokeRect(ren, sr.x, sr.y, sr.w, sr.h, {255, 255, 0, 255});
        }
        strokeRect(ren, originX - 1, originY - 1, spriteW + 2, spriteH + 2, {0, 0, 0, 255});

        // Coordinates HUD Badge
        SDL_Rect coordBox = {rCanvasStage.x + 8, rCanvasStage.y + rCanvasStage.h - 28, 134, 22};
        drawBevelOutset(ren, coordBox);
        drawText(ren, coordBox.x + 6, coordBox.y + 7,
                 "X: " + std::to_string(app.hoverX) + " Y: " + std::to_string(app.hoverY) + "  RGBA");

        // 8. Right Layer & Live Preview Dock
        drawBevelOutset(ren, rRightDock);
        drawText(ren, rRightDock.x + 8, rRightDock.y + 8, "Live Sprite Preview", TEXT_BLACK, true);
        SDL_Rect prevWell = {rRightDock.x + 8, rRightDock.y + 22, rRightDock.w - 16, 104};
        drawBevelInset(ren, prevWell, {140, 140, 140, 255});
        int prevScale = 3;
        int prevOx = prevWell.x + (prevWell.w - app.canvasW * prevScale) / 2;
        int prevOy = prevWell.y + (prevWell.h - app.canvasH * prevScale) / 2;
        for (int y = 0; y < app.canvasH; ++y) {
            for (int x = 0; x < app.canvasW; ++x) {
                uint8_t cb = ((x + y) % 2 == 0) ? 165 : 210;
                fillRect(ren, prevOx + x * prevScale, prevOy + y * prevScale, prevScale, prevScale, {cb, cb, cb, 255});
                RGBA p = activeComp.getPixel(x, y);
                if (p.a > 0) fillRect(ren, prevOx + x * prevScale, prevOy + y * prevScale, prevScale, prevScale, {p.r, p.g, p.b, p.a});
            }
        }

        // Right Dock Tabs
        int tabY = rRightDock.y + 132;
        int tw = (rRightDock.w - 8) / 3;
        drawButton(ren, {rRightDock.x + 4,          tabY, tw, 22}, "Layers",    app.rightTab == 0);
        drawButton(ren, {rRightDock.x + 4 + tw,     tabY, tw, 22}, "Navigator", app.rightTab == 1);
        drawButton(ren, {rRightDock.x + 4 + tw * 2, tabY, tw, 22}, "Info",      app.rightTab == 2);

        drawText(ren, rRightDock.x + 8, tabY + 30, "Layer Stack (" + std::to_string(app.layers.size()) + ")", TEXT_BLACK, true);
        int listY = tabY + 46;
        SDL_Rect layerWell = {rRightDock.x + 5, listY, rRightDock.w - 10, std::max(80, rRightDock.h - 255)};
        drawBevelInset(ren, layerWell, {255, 255, 255, 255});

        for (size_t i = 0; i < app.layers.size(); ++i) {
            SDL_Rect row = {layerWell.x + 2, layerWell.y + 2 + static_cast<int>(i) * 26, layerWell.w - 4, 24};
            bool isSel = (static_cast<int>(i) == app.activeLayer);
            if (isSel) fillRect(ren, row.x, row.y, row.w, row.h, NAVY_ACTIVE);
            drawButton(ren, {row.x + 2,  row.y + 2, 20, 20}, "", false, true, app.layers[i].visible ? IconId::EyeOpen : IconId::EyeClosed);
            drawButton(ren, {row.x + 24, row.y + 2, 20, 20}, "", false, true, app.layers[i].locked ? IconId::LockClosed : IconId::LockOpen);
            drawText(ren, row.x + 50, row.y + 8, app.layers[i].name, isSel ? TEXT_WHITE : TEXT_BLACK, isSel);
            drawText(ren, row.x + row.w - 32, row.y + 8, std::to_string(app.layers[i].opacity) + "%", isSel ? TEXT_WHITE : TEXT_MUTED);
        }

        // Layer Actions & Properties
        int actY = rRightDock.y + rRightDock.h - 102;
        drawButton(ren, {rRightDock.x + 6,   actY, 54, 22}, "New",   false, true, IconId::Add);
        drawButton(ren, {rRightDock.x + 62,  actY, 54, 22}, "Copy",  false, true, IconId::Copy);
        drawButton(ren, {rRightDock.x + 118, actY, 54, 22}, "Merge", false);
        drawButton(ren, {rRightDock.x + 174, actY, 54, 22}, "Del",   false, true, IconId::Trash);

        drawSeparatorH(ren, rRightDock.x + 4, actY + 26, rRightDock.w - 8);
        drawText(ren, rRightDock.x + 8, actY + 34, "Selected: " + app.layers[app.activeLayer].name, TEXT_BLACK, true);
        drawText(ren, rRightDock.x + 8, actY + 52, "Opacity: " + std::to_string(app.layers[app.activeLayer].opacity) + "%");
        drawText(ren, rRightDock.x + 8, actY + 78, "Blend Mode:");
        drawButton(ren, {rRightDock.x + 95, rRightDock.y + rRightDock.h - 28, 132, 20}, blendName(app.layers[app.activeLayer].blendMode));

        // 9. Multi-Layer Animation Timeline
        drawBevelOutset(ren, rTimeline);
        drawText(ren, rTimeline.x + 8, rTimeline.y + 10, "Timeline", TEXT_BLACK, true);
        drawButton(ren, {68,  rTimeline.y + 4, 26, 22}, "", app.playing, true, app.playing ? IconId::Pause : IconId::Play);
        drawButton(ren, {100, rTimeline.y + 4, 26, 22}, "", false,       true, IconId::Stop);
        drawSeparatorV(ren, 132, rTimeline.y + 4, 22);
        drawButton(ren, {140, rTimeline.y + 4, 86, 22}, "Dup Frame",    false, true, IconId::Add);
        drawButton(ren, {230, rTimeline.y + 4, 92, 22}, "Blank Frame",  false, true, IconId::NewFile);
        drawButton(ren, {326, rTimeline.y + 4, 96, 22}, "Delete Frame", false, true, IconId::Trash);
        drawSeparatorV(ren, 428, rTimeline.y + 4, 22);
        drawText(ren, 436, rTimeline.y + 10, "Frame Tag:");
        drawBevelInset(ren, {505, rTimeline.y + 4, 100, 22});
        drawText(ren, 511, rTimeline.y + 10, app.frameTags[app.activeFrame]);

        drawText(ren, winW - 92, rTimeline.y + 10, "FPS:");
        drawBevelInset(ren, {winW - 60, rTimeline.y + 4, 50, 22});
        drawText(ren, winW - 48, rTimeline.y + 10, std::to_string(app.fps));

        // Timeline Cel Grid
        SDL_Rect tGrid = {rTimeline.x + 4, rTimeline.y + 30, rTimeline.w - 8, rTimeline.h - 34};
        drawBevelInset(ren, tGrid, {212, 208, 200, 255});
        fillRect(ren, tGrid.x + 2, tGrid.y + 2, 166, 22, BG_FACE);
        drawText(ren, tGrid.x + 8, tGrid.y + 9, "Layer / Frame", TEXT_BLACK, true);

        for (size_t f = 0; f < app.frameTags.size(); ++f) {
            SDL_Rect fh = {tGrid.x + 170 + static_cast<int>(f) * 32, tGrid.y + 2, 31, 22};
            bool isCurF = (static_cast<int>(f) == app.activeFrame);
            fillRect(ren, fh.x, fh.y, fh.w, fh.h, isCurF ? NAVY_ACTIVE : BG_FACE);
            drawText(ren, fh.x + 11, fh.y + 7, std::to_string(f + 1), isCurF ? TEXT_WHITE : TEXT_BLACK, true);
        }

        for (size_t l = 0; l < app.layers.size(); ++l) {
            int ry = tGrid.y + 25 + static_cast<int>(l) * 24;
            bool isCurL = (static_cast<int>(l) == app.activeLayer);
            fillRect(ren, tGrid.x + 2, ry, 166, 23, isCurL ? NAVY_ACTIVE : BG_FACE);
            drawText(ren, tGrid.x + 8, ry + 7, (app.layers[l].visible ? "* " : "o ") + app.layers[l].name,
                     isCurL ? TEXT_WHITE : TEXT_BLACK, isCurL);

            for (size_t f = 0; f < app.frameTags.size(); ++f) {
                SDL_Rect cc = {tGrid.x + 170 + static_cast<int>(f) * 32, ry, 31, 23};
                bool isSelCel = isCurL && (static_cast<int>(f) == app.activeFrame);
                bool hasPix = app.cels[l][f].hasAnyPixels();
                Color cBg = isSelCel ? NAVY_ACTIVE : (static_cast<int>(f) == app.activeFrame ? Color{184, 200, 232, 255} : Color{215, 215, 215, 255});
                fillRect(ren, cc.x, cc.y, cc.w, cc.h, cBg);
                strokeRect(ren, cc.x, cc.y, cc.w, cc.h, {150, 150, 150, 255});
                if (hasPix) {
                    fillRect(ren, cc.x + 13, cc.y + 9, 5, 5, isSelCel ? TEXT_WHITE : TEXT_BLACK);
                } else {
                    fillRect(ren, cc.x + 15, cc.y + 11, 2, 2, isSelCel ? TEXT_WHITE : TEXT_MUTED);
                }
            }
        }

        // 10. Status Bar
        drawBevelOutset(ren, rStatusbar);
        drawBevelInset(ren, {rStatusbar.x + 4, rStatusbar.y + 3, rStatusbar.w - 390, 18}, BG_FACE);
        drawText(ren, rStatusbar.x + 10, rStatusbar.y + 8, app.statusMsg);

        drawBevelInset(ren, {winW - 380, rStatusbar.y + 3, 90, 18}, BG_FACE);
        drawText(ren, winW - 372, rStatusbar.y + 8, std::to_string(app.canvasW) + " x " + std::to_string(app.canvasH) + " px");

        drawBevelInset(ren, {winW - 286, rStatusbar.y + 3, 90, 18}, BG_FACE);
        drawText(ren, winW - 278, rStatusbar.y + 8, "Frame " + std::to_string(app.activeFrame + 1) + "/" + std::to_string(app.frameTags.size()));

        drawBevelInset(ren, {winW - 192, rStatusbar.y + 3, 95, 18}, BG_FACE);
        drawText(ren, winW - 184, rStatusbar.y + 8, "Zoom: " + std::to_string(app.zoom * 100) + "%");

        drawBevelInset(ren, {winW - 93, rStatusbar.y + 3, 87, 18}, BG_FACE);
        drawText(ren, winW - 85, rStatusbar.y + 8, "PXF2 * RGBA", NAVY_ACTIVE, true);

        // 11. Active Dropdown Menu Overlay
        if (app.openMenu >= 0) {
            static const std::vector<std::vector<std::string>> MENU_ITEMS = {
                {"New Project (.pxf)...", "Save .PXF Project", "Export Spritesheet PNG...", "Reload Cyber-Knight Demo", "Exit PIXELFORGE 98"},
                {"Undo (Ctrl+Z)", "Redo (Ctrl+Y)", "Clear Active Cel (Del)"},
                {"Flip Horizontal", "Flip Vertical", "Rotate 90 CW", "Auto-Outline Cel (1px)"},
                {"New Layer", "Delete Layer"},
                {"Duplicate Frame", "Play / Pause Animation"},
                {"Select All", "Deselect"},
                {"Toggle 1px Pixel Grid", "Toggle 8x8 Tile Grid", "Toggle Onion Skinning", "Reset Zoom (1000%)"},
                {"Keyboard Shortcuts...", "About PIXELFORGE 98..."}
            };
            const auto& items = MENU_ITEMS[app.openMenu];
            SDL_Rect dropRect = {8 + app.openMenu * 48, 50, 195, static_cast<int>(items.size()) * 22 + 8};
            drawBevelOutset(ren, dropRect);
            for (size_t i = 0; i < items.size(); ++i) {
                drawText(ren, dropRect.x + 12, dropRect.y + 10 + static_cast<int>(i) * 22, items[i]);
            }
        }

        // 12. Active Modal Dialog Overlay
        if (app.activeModal != ModalType::None) {
            fillRect(ren, 0, 0, winW, winH, {0, 0, 0, 110});
            SDL_Rect mBox = {winW/2 - 210, winH/2 - 130, 420, 260};
            drawBevelOutset(ren, mBox);
            drawTitlebarGradient(ren, {mBox.x + 4, mBox.y + 4, mBox.w - 8, 22});
            drawButton(ren, {mBox.x + mBox.w - 22, mBox.y + 6, 16, 16}, "X");

            if (app.activeModal == ModalType::SpritesheetExport) {
                drawText(ren, mBox.x + 10, mBox.y + 11, "Export Commercial Spritesheet Atlas (.PNG)", TEXT_WHITE, true);
                SDL_Rect well = {mBox.x + 16, mBox.y + 38, mBox.w - 32, 170};
                drawBevelInset(ren, well, {130, 130, 130, 255});
                int nF = static_cast<int>(app.frameTags.size());
                int scale = 2;
                int startX = well.x + (well.w - nF * app.canvasW * scale) / 2;
                int startY = well.y + (well.h - app.canvasH * scale) / 2;
                for (int f = 0; f < nF; ++f) {
                    PixelBuffer fc = app.compositeFrame(f);
                    for (int y = 0; y < app.canvasH; ++y)
                        for (int x = 0; x < app.canvasW; ++x) {
                            RGBA p = fc.getPixel(x, y);
                            if (p.a > 0)
                                fillRect(ren, startX + (f * app.canvasW + x) * scale, startY + y * scale, scale, scale, {p.r, p.g, p.b, p.a});
                        }
                }
                drawButton(ren, {mBox.x + 16, mBox.y + mBox.h - 34, 175, 24}, "Save PNG Atlas", false, true, IconId::ExportSheet);
                drawButton(ren, {mBox.x + mBox.w - 86, mBox.y + mBox.h - 34, 74, 24}, "Close");
            } else if (app.activeModal == ModalType::NewProject) {
                drawText(ren, mBox.x + 10, mBox.y + 11, "New .PXF Sprite Project", TEXT_WHITE, true);
                drawText(ren, mBox.x + 20, mBox.y + 50, "Project File: character_sheet.pxf", TEXT_BLACK, true);
                drawText(ren, mBox.x + 20, mBox.y + 78, "Dimensions: 32 x 32 px (RGBA8888, 4 Layers)");
                drawText(ren, mBox.x + 20, mBox.y + 106, "Choose a project template below to initialize:");
                drawButton(ren, {mBox.x + 16,  mBox.y + mBox.h - 34, 145, 24}, "Blank Canvas", false, true, IconId::NewFile);
                drawButton(ren, {mBox.x + 168, mBox.y + mBox.h - 34, 155, 24}, "Cyber-Knight Demo", false, true, IconId::AppLogo);
                drawButton(ren, {mBox.x + mBox.w - 86, mBox.y + mBox.h - 34, 74, 24}, "Cancel");
            } else if (app.activeModal == ModalType::TaskDialog) {
                drawText(ren, mBox.x + 10, mBox.y + 11, "PIXELFORGE 98 - Batch PXF Optimizer", TEXT_WHITE, true);
                drawIcon16(ren, IconId::TaskGear, mBox.x + 24, mBox.y + 54);
                drawText(ren, mBox.x + 50, mBox.y + 56, app.taskProgress < 100 ? "Compressing RLE Cels & Indexing Palette..." : "Workspace Optimization Complete!", TEXT_BLACK, true);
                SDL_Rect pBar = {mBox.x + 20, mBox.y + 110, mBox.w - 40, 24};
                drawBevelInset(ren, pBar);
                int fillW = ((mBox.w - 46) * app.taskProgress) / 100;
                for (int bx = 0; bx < fillW; bx += 12)
                    fillRect(ren, pBar.x + 3 + bx, pBar.y + 3, std::min(10, fillW - bx), pBar.h - 6, NAVY_ACTIVE);
                drawButton(ren, {mBox.x + mBox.w - 86, mBox.y + mBox.h - 34, 74, 24}, app.taskProgress >= 100 ? "Close" : "Cancel");
            } else if (app.activeModal == ModalType::Shortcuts) {
                drawText(ren, mBox.x + 10, mBox.y + 11, "Photoshop & Studio Keyboard Shortcuts", TEXT_WHITE, true);
                drawText(ren, mBox.x + 20, mBox.y + 45,  "B : Pencil Tool           E : Eraser Tool");
                drawText(ren, mBox.x + 20, mBox.y + 68,  "I : Color Picker          G : Paint Bucket Fill");
                drawText(ren, mBox.x + 20, mBox.y + 91,  "L : Line Tool             U : Rectangle Tool");
                drawText(ren, mBox.x + 20, mBox.y + 114, "O : Ellipse Tool          M : Marquee Select");
                drawText(ren, mBox.x + 20, mBox.y + 137, "W : Magic Wand            V : Move Cel Content");
                drawText(ren, mBox.x + 20, mBox.y + 160, "D : Bayer Dither Brush    S : Dodge/Burn Shade");
                drawText(ren, mBox.x + 20, mBox.y + 183, "Space : Play Animation    Ctrl+Z/Y : Undo/Redo");
                drawButton(ren, {mBox.x + mBox.w - 86, mBox.y + mBox.h - 34, 74, 24}, "OK");
            } else if (app.activeModal == ModalType::About) {
                drawText(ren, mBox.x + 10, mBox.y + 11, "About PIXELFORGE 98 Commercial Studio", TEXT_WHITE, true);
                drawIcon16(ren, IconId::AppLogo, mBox.x + 22, mBox.y + 48);
                drawText(ren, mBox.x + 48, mBox.y + 52, "PIXELFORGE 98 - v2.5.0 Native C++17 / SDL2", TEXT_BLACK, true);
                drawText(ren, mBox.x + 22, mBox.y + 85, "Classic Windows 98 / Photoshop Pixel Art &");
                drawText(ren, mBox.x + 22, mBox.y + 105, "Multi-Layer Spritesheet Animation Studio.");
                drawText(ren, mBox.x + 22, mBox.y + 135, "Native Format: .PXF (PixelForge Exchange Format)");
                drawText(ren, mBox.x + 22, mBox.y + 155, "Built for WSL Ubuntu (WSLg/X11/Wayland) & Linux.");
                drawButton(ren, {mBox.x + mBox.w - 86, mBox.y + mBox.h - 34, 74, 24}, "OK");
            }
        }

        SDL_RenderPresent(ren);
    }

    SDL_DestroyRenderer(ren);
    SDL_DestroyWindow(win);
    SDL_Quit();
    return 0;
}

