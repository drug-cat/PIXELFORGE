// =============================================================================
// PIXELFORGE 98 — Commercial Pixel Art & Spritesheet Studio (C++17 / SDL2)
// Native WSL Ubuntu & Cross-Platform Desktop Build
// Project: charanim.pxf (32x32 px, 6 frames, 4 layers)
// =============================================================================

#include <SDL2/SDL.h>
#include <iostream>
#include <vector>
#include <string>
#include <cmath>
#include "pxf_format.hpp"
#include "win98_theme.hpp"

using namespace pixelforge;

enum class Tool {
    Pencil, Eraser, Picker, Fill,
    Line, Rectangle, Ellipse,
    Marquee, Move, Dither, Shading, Hand, Zoom
};

struct AppState {
    int canvasW = 32;
    int canvasH = 32;
    int zoom = 10;
    bool showGrid = true;
    bool playing = false;
    int fps = 10;
    int brushSize = 1;
    Tool activeTool = Tool::Pencil;
    RGBA fgColor = {0x26, 0x49, 0xA1, 0xFF};
    RGBA bgColor = {0xFF, 0xFF, 0xFF, 0xFF};
    int activeLayer = 0;
    int activeFrame = 0;
    std::vector<PixelBuffer> frames;
    std::vector<PixelBuffer> undoStack;
    std::vector<PixelBuffer> redoStack;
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

int main(int argc, char* argv[]) {
    (void)argc; (void)argv;
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_TIMER) != 0) {
        std::cerr << "SDL_Init Error: " << SDL_GetError() << "\n";
        return 1;
    }

    SDL_Window* win = SDL_CreateWindow(
        "PIXELFORGE 98 — Pixel Art & Animation Studio [charanim.pxf]",
        SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED,
        1280, 820,
        SDL_WINDOW_SHOWN | SDL_WINDOW_RESIZABLE
    );

    SDL_Renderer* ren = SDL_CreateRenderer(win, -1, SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);

    AppState app;
    for (int i = 0; i < 6; ++i) {
        app.frames.emplace_back(app.canvasW, app.canvasH);
    }

    bool running = true;
    bool drawing = false;
    int lastPx = -1, lastPy = -1;
    Uint32 lastTick = SDL_GetTicks();

    while (running) {
        int winW = 1280, winH = 820;
        SDL_GetWindowSize(win, &winW, &winH);

        SDL_Rect canvasView = {240, 102, winW - 455, winH - 318};
        int spriteScreenW = app.canvasW * app.zoom;
        int spriteScreenH = app.canvasH * app.zoom;
        int originX = canvasView.x + (canvasView.w - spriteScreenW) / 2;
        int originY = canvasView.y + (canvasView.h - spriteScreenH) / 2;

        SDL_Event ev;
        while (SDL_PollEvent(&ev)) {
            if (ev.type == SDL_QUIT) running = false;
            else if (ev.type == SDL_KEYDOWN) {
                switch (ev.key.keysym.sym) {
                    case SDLK_b: app.activeTool = Tool::Pencil; break;
                    case SDLK_e: app.activeTool = Tool::Eraser; break;
                    case SDLK_g: app.activeTool = Tool::Fill; break;
                    case SDLK_i: app.activeTool = Tool::Picker; break;
                    case SDLK_SPACE: app.playing = !app.playing; break;
                    case SDLK_EQUALS: app.zoom = std::min(32, app.zoom + 1); break;
                    case SDLK_MINUS:  app.zoom = std::max(2, app.zoom - 1); break;
                    case SDLK_z:
                        if ((ev.key.keysym.mod & KMOD_CTRL) && !app.undoStack.empty()) {
                            app.redoStack.push_back(app.frames[app.activeFrame]);
                            app.frames[app.activeFrame] = app.undoStack.back();
                            app.undoStack.pop_back();
                        }
                        break;
                }
            } else if (ev.type == SDL_MOUSEBUTTONDOWN && ev.button.button == SDL_BUTTON_LEFT) {
                int mx = ev.button.x, my = ev.button.y;
                // Check palette swatches on left panel
                for (int i = 0; i < 32; ++i) {
                    int col = i % 8, row = i / 8;
                    SDL_Rect sw = {50 + col * 22, 134 + row * 22, 20, 20};
                    if (mx >= sw.x && mx < sw.x + sw.w && my >= sw.y && my < sw.y + sw.h) {
                        app.fgColor = WIN98_PALETTE[i];
                    }
                }
                // Check canvas painting
                int px = (mx - originX) / app.zoom;
                int py = (my - originY) / app.zoom;
                if (px >= 0 && py >= 0 && px < app.canvasW && py < app.canvasH) {
                    app.undoStack.push_back(app.frames[app.activeFrame]);
                    if (app.undoStack.size() > 40) app.undoStack.erase(app.undoStack.begin());
                    app.redoStack.clear();
                    drawing = true;
                    lastPx = px; lastPy = py;
                    if (app.activeTool == Tool::Fill) {
                        app.frames[app.activeFrame].floodFill(px, py, app.fgColor);
                    } else if (app.activeTool == Tool::Picker) {
                        app.fgColor = app.frames[app.activeFrame].getPixel(px, py);
                    } else {
                        RGBA col = (app.activeTool == Tool::Eraser) ? RGBA{0,0,0,0} : app.fgColor;
                        app.frames[app.activeFrame].stamp(px, py, app.brushSize, col);
                    }
                }
            } else if (ev.type == SDL_MOUSEMOTION && drawing) {
                int px = (ev.motion.x - originX) / app.zoom;
                int py = (ev.motion.y - originY) / app.zoom;
                if (px >= 0 && py >= 0 && px < app.canvasW && py < app.canvasH) {
                    RGBA col = (app.activeTool == Tool::Eraser) ? RGBA{0,0,0,0} : app.fgColor;
                    app.frames[app.activeFrame].drawLine(lastPx, lastPy, px, py, app.brushSize, col);
                    lastPx = px; lastPy = py;
                }
            } else if (ev.type == SDL_MOUSEBUTTONUP) {
                drawing = false;
            }
        }

        // Animation playback timer
        if (app.playing && SDL_GetTicks() - lastTick >= static_cast<Uint32>(1000 / std::max(1, app.fps))) {
            app.activeFrame = (app.activeFrame + 1) % static_cast<int>(app.frames.size());
            lastTick = SDL_GetTicks();
        }

        // Render Win98 Shell
        win98::setColor(ren, win98::BG_FACE);
        SDL_RenderClear(ren);

        // Titlebar
        win98::drawTitlebarGradient(ren, {2, 2, winW - 4, 24});
        // Menubar, Toolbar, Tool Options
        win98::drawBevelOutset(ren, {2, 26, winW - 4, 24});
        win98::drawBevelOutset(ren, {2, 50, winW - 4, 28});
        win98::drawBevelOutset(ren, {2, 78, winW - 4, 24});

        // Left Tool Strip & Color Panel
        win98::drawBevelOutset(ren, {2, 102, 42, winH - 318});
        win98::drawBevelOutset(ren, {44, 102, 196, winH - 318});

        // Palette Swatches
        for (int i = 0; i < 32; ++i) {
            int col = i % 8, row = i / 8;
            SDL_Rect sw = {50 + col * 22, 134 + row * 22, 20, 20};
            RGBA c = WIN98_PALETTE[i];
            win98::drawBevelInset(ren, sw, {c.r, c.g, c.b, 255});
        }

        // Center Canvas Area
        win98::drawBevelInset(ren, canvasView, win98::BG_DARKWORKSPACE);

        // Checkerboard & Pixels
        const auto& activeBuf = app.frames[app.activeFrame];
        for (int y = 0; y < app.canvasH; ++y) {
            for (int x = 0; x < app.canvasW; ++x) {
                SDL_Rect cell = {originX + x * app.zoom, originY + y * app.zoom, app.zoom, app.zoom};
                bool darkCheck = ((x / 2) + (y / 2)) % 2 == 0;
                SDL_SetRenderDrawColor(ren, darkCheck ? 153 : 204, darkCheck ? 153 : 204, darkCheck ? 153 : 204, 255);
                SDL_RenderFillRect(ren, &cell);

                RGBA p = activeBuf.getPixel(x, y);
                if (p.a > 0) {
                    SDL_SetRenderDrawColor(ren, p.r, p.g, p.b, p.a);
                    SDL_RenderFillRect(ren, &cell);
                }
            }
        }

        // Right Layer Dock, Bottom Timeline, Statusbar
        win98::drawBevelOutset(ren, {winW - 215, 102, 213, winH - 318});
        win98::drawBevelOutset(ren, {2, winH - 216, winW - 4, 190});
        win98::drawBevelOutset(ren, {2, winH - 26, winW - 4, 24});

        SDL_RenderPresent(ren);
    }

    SDL_DestroyRenderer(ren);
    SDL_DestroyWindow(win);
    SDL_Quit();
    return 0;
}
