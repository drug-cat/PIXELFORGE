// =============================================================================
// classic_theme.hpp — Classic 3D Bevel GUI Engine, Embedded 95-Char ASCII Bitmap Font,
// Hardware Clipping Helpers & 32 Crisp 16x16 Pixel-Art Icons by DRUG_CAT
// =============================================================================
#pragma once

#include <SDL2/SDL.h>
#include <cstdint>
#include <string>
#include <vector>
#include <cmath>
#include <algorithm>

namespace pixelforge::gui {

struct Color {
    uint8_t r, g, b, a;
};

constexpr Color BG_DESKTOP       = {0x00, 0x80, 0x80, 0xFF};
constexpr Color BG_FACE          = {0xC0, 0xC0, 0xC0, 0xFF};
constexpr Color BG_ACTIVE_BTN    = {0xD8, 0xD8, 0xD8, 0xFF};
constexpr Color BG_DARKWORKSPACE = {0x6E, 0x6E, 0x6E, 0xFF};
constexpr Color BORDER_LIGHT     = {0xFF, 0xFF, 0xFF, 0xFF};
constexpr Color BORDER_HIGHLIGHT = {0xDF, 0xDF, 0xDF, 0xFF};
constexpr Color BORDER_SHADOW    = {0x80, 0x80, 0x80, 0xFF};
constexpr Color BORDER_DARK      = {0x00, 0x00, 0x00, 0xFF};
constexpr Color NAVY_ACTIVE      = {0x00, 0x00, 0x80, 0xFF};
constexpr Color BLUE_GRADIENT    = {0x10, 0x84, 0xD0, 0xFF};
constexpr Color TEXT_BLACK       = {0x00, 0x00, 0x00, 0xFF};
constexpr Color TEXT_WHITE       = {0xFF, 0xFF, 0xFF, 0xFF};
constexpr Color TEXT_MUTED       = {0x55, 0x55, 0x55, 0xFF};

inline void setColor(SDL_Renderer* ren, Color c) {
    SDL_SetRenderDrawColor(ren, c.r, c.g, c.b, c.a);
}

inline bool ptInRect(int x, int y, const SDL_Rect& r) {
    return x >= r.x && x < r.x + r.w && y >= r.y && y < r.y + r.h;
}

// =============================================================================
// EMBEDDED 5x7 CRISP BITMAP FONT (ASCII 32 .. 126)
// =============================================================================
static const uint8_t FONT_5X7[95][5] = {
    {0x00,0x00,0x00,0x00,0x00}, // ' '
    {0x00,0x00,0x5F,0x00,0x00}, // '!'
    {0x00,0x07,0x00,0x07,0x00}, // '"'
    {0x14,0x7F,0x14,0x7F,0x14}, // '#'
    {0x24,0x2A,0x7F,0x2A,0x12}, // '$'
    {0x23,0x13,0x08,0x64,0x62}, // '%'
    {0x36,0x49,0x55,0x22,0x50}, // '&'
    {0x00,0x05,0x03,0x00,0x00}, // '''
    {0x00,0x1C,0x22,0x41,0x00}, // '('
    {0x00,0x41,0x22,0x1C,0x00}, // ')'
    {0x14,0x08,0x3E,0x08,0x14}, // '*'
    {0x08,0x08,0x3E,0x08,0x08}, // '+'
    {0x00,0x50,0x30,0x00,0x00}, // ','
    {0x08,0x08,0x08,0x08,0x08}, // '-'
    {0x00,0x60,0x60,0x00,0x00}, // '.'
    {0x20,0x10,0x08,0x04,0x02}, // '/'
    {0x3E,0x51,0x49,0x45,0x3E}, // '0'
    {0x00,0x42,0x7F,0x40,0x00}, // '1'
    {0x42,0x61,0x51,0x49,0x46}, // '2'
    {0x21,0x41,0x45,0x4B,0x31}, // '3'
    {0x18,0x14,0x12,0x7F,0x10}, // '4'
    {0x27,0x45,0x45,0x45,0x39}, // '5'
    {0x3C,0x4A,0x49,0x49,0x30}, // '6'
    {0x01,0x71,0x09,0x05,0x03}, // '7'
    {0x36,0x49,0x49,0x49,0x36}, // '8'
    {0x06,0x49,0x49,0x29,0x1E}, // '9'
    {0x00,0x36,0x36,0x00,0x00}, // ':'
    {0x00,0x56,0x36,0x00,0x00}, // ';'
    {0x08,0x14,0x22,0x41,0x00}, // '<'
    {0x14,0x14,0x14,0x14,0x14}, // '='
    {0x00,0x41,0x22,0x14,0x08}, // '>'
    {0x02,0x01,0x51,0x09,0x06}, // '?'
    {0x32,0x49,0x79,0x41,0x3E}, // '@'
    {0x7E,0x11,0x11,0x11,0x7E}, // 'A'
    {0x7F,0x49,0x49,0x49,0x36}, // 'B'
    {0x3E,0x41,0x41,0x41,0x22}, // 'C'
    {0x7F,0x41,0x41,0x22,0x1C}, // 'D'
    {0x7F,0x49,0x49,0x49,0x41}, // 'E'
    {0x7F,0x09,0x09,0x09,0x01}, // 'F'
    {0x3E,0x41,0x49,0x49,0x7A}, // 'G'
    {0x7F,0x08,0x08,0x08,0x7F}, // 'H'
    {0x00,0x41,0x7F,0x41,0x00}, // 'I'
    {0x20,0x40,0x41,0x3F,0x01}, // 'J'
    {0x7F,0x08,0x14,0x22,0x41}, // 'K'
    {0x7F,0x40,0x40,0x40,0x40}, // 'L'
    {0x7F,0x02,0x0C,0x02,0x7F}, // 'M'
    {0x7F,0x04,0x08,0x10,0x7F}, // 'N'
    {0x3E,0x41,0x41,0x41,0x3E}, // 'O'
    {0x7F,0x09,0x09,0x09,0x06}, // 'P'
    {0x3E,0x41,0x51,0x21,0x5E}, // 'Q'
    {0x7F,0x09,0x19,0x29,0x46}, // 'R'
    {0x46,0x49,0x49,0x49,0x31}, // 'S'
    {0x01,0x01,0x7F,0x01,0x01}, // 'T'
    {0x3F,0x40,0x40,0x40,0x3F}, // 'U'
    {0x1F,0x20,0x40,0x20,0x1F}, // 'V'
    {0x3F,0x40,0x38,0x40,0x3F}, // 'W'
    {0x63,0x14,0x08,0x14,0x63}, // 'X'
    {0x07,0x08,0x70,0x08,0x07}, // 'Y'
    {0x61,0x51,0x49,0x45,0x43}, // 'Z'
    {0x00,0x7F,0x41,0x41,0x00}, // '['
    {0x02,0x04,0x08,0x10,0x20}, // backslash
    {0x00,0x41,0x41,0x7F,0x00}, // ']'
    {0x04,0x02,0x01,0x02,0x04}, // '^'
    {0x40,0x40,0x40,0x40,0x40}, // '_'
    {0x00,0x01,0x02,0x04,0x00}, // backtick
    {0x20,0x54,0x54,0x54,0x78}, // 'a'
    {0x7F,0x48,0x44,0x44,0x38}, // 'b'
    {0x38,0x44,0x44,0x44,0x20}, // 'c'
    {0x38,0x44,0x44,0x48,0x7F}, // 'd'
    {0x38,0x54,0x54,0x54,0x18}, // 'e'
    {0x08,0x7E,0x09,0x01,0x02}, // 'f'
    {0x0C,0x52,0x52,0x52,0x3E}, // 'g'
    {0x7F,0x08,0x04,0x04,0x78}, // 'h'
    {0x00,0x44,0x7D,0x40,0x00}, // 'i'
    {0x20,0x40,0x44,0x3D,0x00}, // 'j'
    {0x7F,0x10,0x28,0x44,0x00}, // 'k'
    {0x00,0x41,0x7F,0x40,0x00}, // 'l'
    {0x7C,0x04,0x18,0x04,0x78}, // 'm'
    {0x7C,0x08,0x04,0x04,0x78}, // 'n'
    {0x38,0x44,0x44,0x44,0x38}, // 'o'
    {0x7C,0x14,0x14,0x14,0x08}, // 'p'
    {0x08,0x14,0x14,0x18,0x7C}, // 'q'
    {0x7C,0x08,0x04,0x04,0x08}, // 'r'
    {0x48,0x54,0x54,0x54,0x20}, // 's'
    {0x04,0x3F,0x44,0x40,0x20}, // 't'
    {0x3C,0x40,0x40,0x20,0x7C}, // 'u'
    {0x1C,0x20,0x40,0x20,0x1C}, // 'v'
    {0x3C,0x40,0x30,0x40,0x3C}, // 'w'
    {0x44,0x28,0x10,0x28,0x44}, // 'x'
    {0x0C,0x50,0x50,0x50,0x3C}, // 'y'
    {0x44,0x64,0x54,0x4C,0x44}, // 'z'
    {0x00,0x08,0x36,0x41,0x00}, // '{'
    {0x00,0x00,0x7F,0x00,0x00}, // '|'
    {0x00,0x41,0x36,0x08,0x00}, // '}'
    {0x10,0x08,0x08,0x10,0x08}  // '~'
};

inline void drawChar(SDL_Renderer* ren, int x, int y, char c, Color col, bool bold = false, int scale = 1) {
    int idx = static_cast<unsigned char>(c) - 32;
    if (idx < 0 || idx >= 95) idx = 0;
    setColor(ren, col);
    const uint8_t* glyph = FONT_5X7[idx];
    for (int gx = 0; gx < 5; ++gx) {
        uint8_t colMask = glyph[gx];
        for (int gy = 0; gy < 7; ++gy) {
            if (colMask & (1 << gy)) {
                SDL_Rect px = {x + gx * scale, y + gy * scale, scale + (bold ? 1 : 0), scale};
                SDL_RenderFillRect(ren, &px);
            }
        }
    }
}

inline int textWidth(const std::string& text, bool bold = false, int scale = 1) {
    int step = 6 * scale + (bold ? 1 : 0);
    return static_cast<int>(text.size()) * step;
}

inline void drawText(SDL_Renderer* ren, int x, int y, const std::string& text, Color col = TEXT_BLACK, bool bold = false, int scale = 1) {
    int curX = x;
    int step = 6 * scale + (bold ? 1 : 0);
    for (char c : text) {
        drawChar(ren, curX, y, c, col, bold, scale);
        curX += step;
    }
}

// Clipped text renderer so long labels NEVER collide or overflow their container!
inline void drawTextClipped(SDL_Renderer* ren, int x, int y, int maxW, const std::string& text, Color col = TEXT_BLACK, bool bold = false) {
    if (maxW <= 6) return;
    int step = 6 + (bold ? 1 : 0);
    int maxChars = maxW / step;
    if (static_cast<int>(text.size()) <= maxChars) {
        drawText(ren, x, y, text, col, bold, 1);
    } else if (maxChars > 2) {
        drawText(ren, x, y, text.substr(0, maxChars - 2) + "..", col, bold, 1);
    }
}

// =============================================================================
// 3D BEVEL PANELS, SUNKEN WELLS & BUTTONS
// =============================================================================
inline void drawBevelOutset(SDL_Renderer* ren, SDL_Rect r, bool pressed = false, Color bg = BG_FACE) {
    setColor(ren, pressed ? BG_ACTIVE_BTN : bg);
    SDL_RenderFillRect(ren, &r);

    Color tlOuter = pressed ? BORDER_DARK : BORDER_LIGHT;
    Color tlInner = pressed ? BORDER_SHADOW : BORDER_HIGHLIGHT;
    Color brOuter = pressed ? BORDER_LIGHT : BORDER_DARK;
    Color brInner = pressed ? BORDER_HIGHLIGHT : BORDER_SHADOW;

    setColor(ren, tlOuter);
    SDL_RenderDrawLine(ren, r.x, r.y, r.x + r.w - 1, r.y);
    SDL_RenderDrawLine(ren, r.x, r.y, r.x, r.y + r.h - 1);

    setColor(ren, tlInner);
    SDL_RenderDrawLine(ren, r.x + 1, r.y + 1, r.x + r.w - 2, r.y + 1);
    SDL_RenderDrawLine(ren, r.x + 1, r.y + 1, r.x + 1, r.y + r.h - 2);

    setColor(ren, brOuter);
    SDL_RenderDrawLine(ren, r.x, r.y + r.h - 1, r.x + r.w - 1, r.y + r.h - 1);
    SDL_RenderDrawLine(ren, r.x + r.w - 1, r.y, r.x + r.w - 1, r.y + r.h - 1);

    setColor(ren, brInner);
    SDL_RenderDrawLine(ren, r.x + 1, r.y + r.h - 2, r.x + r.w - 2, r.y + r.h - 2);
    SDL_RenderDrawLine(ren, r.x + r.w - 2, r.y + 1, r.x + r.w - 2, r.y + r.h - 2);
}

inline void drawBevelInset(SDL_Renderer* ren, SDL_Rect r, Color fill = {0xFF, 0xFF, 0xFF, 0xFF}) {
    setColor(ren, fill);
    SDL_RenderFillRect(ren, &r);

    setColor(ren, BORDER_SHADOW);
    SDL_RenderDrawLine(ren, r.x, r.y, r.x + r.w - 1, r.y);
    SDL_RenderDrawLine(ren, r.x, r.y, r.x, r.y + r.h - 1);

    setColor(ren, BORDER_DARK);
    SDL_RenderDrawLine(ren, r.x + 1, r.y + 1, r.x + r.w - 2, r.y + 1);
    SDL_RenderDrawLine(ren, r.x + 1, r.y + 1, r.x + 1, r.y + r.h - 2);

    setColor(ren, BORDER_LIGHT);
    SDL_RenderDrawLine(ren, r.x, r.y + r.h - 1, r.x + r.w - 1, r.y + r.h - 1);
    SDL_RenderDrawLine(ren, r.x + r.w - 1, r.y, r.x + r.w - 1, r.y + r.h - 1);

    setColor(ren, BORDER_HIGHLIGHT);
    SDL_RenderDrawLine(ren, r.x + 1, r.y + r.h - 2, r.x + r.w - 2, r.y + r.h - 2);
    SDL_RenderDrawLine(ren, r.x + r.w - 2, r.y + 1, r.x + r.w - 2, r.y + r.h - 2);
}

inline void drawSeparatorV(SDL_Renderer* ren, int x, int y, int h) {
    setColor(ren, BORDER_SHADOW);
    SDL_RenderDrawLine(ren, x, y, x, y + h);
    setColor(ren, BORDER_LIGHT);
    SDL_RenderDrawLine(ren, x + 1, y, x + 1, y + h);
}

inline void drawSeparatorH(SDL_Renderer* ren, int x, int y, int w) {
    setColor(ren, BORDER_SHADOW);
    SDL_RenderDrawLine(ren, x, y, x + w, y);
    setColor(ren, BORDER_LIGHT);
    SDL_RenderDrawLine(ren, x, y + 1, x + w, y + 1);
}

inline void drawTitlebarGradient(SDL_Renderer* ren, SDL_Rect r) {
    for (int x = 0; x < r.w; ++x) {
        float t = static_cast<float>(x) / static_cast<float>(r.w > 0 ? r.w : 1);
        uint8_t red   = static_cast<uint8_t>(NAVY_ACTIVE.r + t * (BLUE_GRADIENT.r - NAVY_ACTIVE.r));
        uint8_t green = static_cast<uint8_t>(NAVY_ACTIVE.g + t * (BLUE_GRADIENT.g - NAVY_ACTIVE.g));
        uint8_t blue  = static_cast<uint8_t>(NAVY_ACTIVE.b + t * (BLUE_GRADIENT.b - NAVY_ACTIVE.b));
        SDL_SetRenderDrawColor(ren, red, green, blue, 255);
        SDL_RenderDrawLine(ren, r.x + x, r.y, r.x + x, r.y + r.h - 1);
    }
}

// =============================================================================
// 16x16 PIXEL ART ICON RENDERER (Including DRUG_CAT Cyber-Cat Mascot Emblem!)
// =============================================================================
enum class IconId {
    AppLogo, NewFile, OpenFolder, SaveFloppy, ExportSheet,
    Undo, Redo, Grid, TileGrid, Onion, Symmetry, TaskGear,
    Pencil, Eraser, Picker, Fill, Line, Rect, Ellipse,
    Gradient, Spray, ReplaceColor, Contour,
    Marquee, Wand, Move, Dither, Shading, Hand, Zoom,
    SwapColors, DefaultColors, EyeOpen, EyeClosed, LockClosed, LockOpen,
    Play, Pause, Stop, Add, Copy, Trash
};

inline void fillRect(SDL_Renderer* ren, int x, int y, int w, int h, Color c) {
    setColor(ren, c);
    SDL_Rect r = {x, y, w, h};
    SDL_RenderFillRect(ren, &r);
}

inline void strokeRect(SDL_Renderer* ren, int x, int y, int w, int h, Color c) {
    setColor(ren, c);
    SDL_Rect r = {x, y, w, h};
    SDL_RenderDrawRect(ren, &r);
}

inline void drawIcon16(SDL_Renderer* ren, IconId id, int x, int y) {
    switch (id) {
        case IconId::AppLogo:
            // DRUG_CAT Cyber-Cat Mascot Bitmap Icon
            fillRect(ren, x, y, 16, 16, {0,0,128,255});
            fillRect(ren, x+1, y+1, 14, 14, {24,16,48,255});
            // Pink Neon Cat Ears
            fillRect(ren, x+2, y+2, 3, 3, {255,0,127,255});
            fillRect(ren, x+11, y+2, 3, 3, {255,0,127,255});
            fillRect(ren, x+3, y+3, 1, 2, {0,255,255,255});
            fillRect(ren, x+12, y+3, 1, 2, {0,255,255,255});
            // Head
            fillRect(ren, x+2, y+5, 12, 8, {42,36,78,255});
            // Cyber Visor
            fillRect(ren, x+3, y+7, 10, 3, {0,0,0,255});
            fillRect(ren, x+4, y+8, 3, 1, {0,255,255,255});
            fillRect(ren, x+9, y+8, 3, 1, {0,255,102,255});
            // Nose & Whiskers
            fillRect(ren, x+7, y+11, 2, 1, {255,102,178,255});
            fillRect(ren, x+1, y+10, 2, 1, {255,255,255,255});
            fillRect(ren, x+13, y+10, 2, 1, {255,255,255,255});
            break;
        case IconId::NewFile:
            fillRect(ren, x+3, y+1, 10, 14, {255,255,255,255});
            strokeRect(ren, x+3, y+1, 10, 14, {0,0,0,255});
            fillRect(ren, x+5, y+5, 6, 1, {128,128,128,255});
            fillRect(ren, x+5, y+8, 6, 1, {128,128,128,255});
            fillRect(ren, x+5, y+11, 4, 1, {128,128,128,255});
            break;
        case IconId::OpenFolder:
            fillRect(ren, x+1, y+3, 6, 2, {255,204,0,255});
            fillRect(ren, x+1, y+5, 14, 9, {255,230,100,255});
            strokeRect(ren, x+1, y+5, 14, 9, {0,0,0,255});
            fillRect(ren, x+2, y+8, 12, 5, {255,204,0,255});
            break;
        case IconId::SaveFloppy:
            fillRect(ren, x+2, y+1, 12, 14, {0,0,128,255});
            strokeRect(ren, x+2, y+1, 12, 14, {0,0,0,255});
            fillRect(ren, x+4, y+2, 7, 5, {192,192,192,255});
            fillRect(ren, x+8, y+2, 2, 4, {0,0,0,255});
            fillRect(ren, x+4, y+9, 8, 5, {255,255,255,255});
            break;
        case IconId::ExportSheet:
            fillRect(ren, x+1, y+2, 14, 12, {255,255,255,255});
            strokeRect(ren, x+1, y+2, 14, 12, {0,0,0,255});
            fillRect(ren, x+2, y+3, 5, 4, {255,0,0,255});
            fillRect(ren, x+9, y+3, 5, 4, {0,170,0,255});
            fillRect(ren, x+2, y+9, 5, 4, {0,0,255,255});
            fillRect(ren, x+9, y+9, 5, 4, {255,128,0,255});
            break;
        case IconId::Undo:
            fillRect(ren, x+4, y+6, 9, 2, {0,0,128,255});
            fillRect(ren, x+11, y+6, 2, 6, {0,0,128,255});
            fillRect(ren, x+3, y+5, 3, 4, {0,0,128,255});
            fillRect(ren, x+5, y+3, 2, 8, {0,0,128,255});
            break;
        case IconId::Redo:
            fillRect(ren, x+3, y+6, 9, 2, {0,0,128,255});
            fillRect(ren, x+3, y+6, 2, 6, {0,0,128,255});
            fillRect(ren, x+10, y+5, 3, 4, {0,0,128,255});
            fillRect(ren, x+9, y+3, 2, 8, {0,0,128,255});
            break;
        case IconId::Grid:
        case IconId::TileGrid:
            strokeRect(ren, x+1, y+1, 14, 14, {0,0,0,255});
            fillRect(ren, x+6, y+1, 1, 14, {0,0,128,255});
            fillRect(ren, x+11, y+1, 1, 14, {0,0,128,255});
            fillRect(ren, x+1, y+6, 14, 1, {0,0,128,255});
            fillRect(ren, x+1, y+11, 14, 1, {0,0,128,255});
            break;
        case IconId::Onion:
            strokeRect(ren, x+2, y+4, 8, 8, {128,128,128,255});
            fillRect(ren, x+6, y+3, 8, 8, {0,200,255,255});
            strokeRect(ren, x+6, y+3, 8, 8, {0,0,128,255});
            break;
        case IconId::Symmetry:
            fillRect(ren, x+7, y+1, 2, 14, {255,0,0,255});
            fillRect(ren, x+2, y+5, 4, 6, {0,0,128,255});
            fillRect(ren, x+10, y+5, 4, 6, {16,132,208,255});
            break;
        case IconId::TaskGear:
            fillRect(ren, x+6, y+2, 4, 12, {64,64,64,255});
            fillRect(ren, x+2, y+6, 12, 4, {64,64,64,255});
            fillRect(ren, x+4, y+4, 8, 8, {128,128,128,255});
            fillRect(ren, x+6, y+6, 4, 4, {192,192,192,255});
            break;
        case IconId::Pencil:
            setColor(ren, {255,204,0,255});
            for (int i=0; i<9; ++i) {
                SDL_Rect r = {x+3+i, y+11-i, 3, 3};
                SDL_RenderFillRect(ren, &r);
            }
            fillRect(ren, x+11, y+2, 3, 3, {255,102,153,255});
            fillRect(ren, x+2, y+12, 2, 2, {0,0,0,255});
            break;
        case IconId::Eraser:
            fillRect(ren, x+3, y+5, 10, 5, {255,153,204,255});
            strokeRect(ren, x+3, y+5, 10, 5, {0,0,0,255});
            fillRect(ren, x+2, y+10, 8, 3, {255,255,255,255});
            strokeRect(ren, x+2, y+10, 8, 3, {0,0,0,255});
            break;
        case IconId::Picker:
            fillRect(ren, x+10, y+2, 4, 4, {0,0,128,255});
            for (int i=0; i<7; ++i) fillRect(ren, x+4+i, y+10-i, 2, 2, {255,255,255,255});
            fillRect(ren, x+2, y+12, 2, 2, {0,255,255,255});
            break;
        case IconId::Fill:
            fillRect(ren, x+4, y+4, 7, 7, {128,128,128,255});
            strokeRect(ren, x+4, y+4, 7, 7, {0,0,0,255});
            fillRect(ren, x+11, y+7, 3, 6, {0,255,255,255});
            break;
        case IconId::Line:
            setColor(ren, {0,0,0,255});
            SDL_RenderDrawLine(ren, x+2, y+13, x+13, y+2);
            SDL_RenderDrawLine(ren, x+3, y+13, x+13, y+3);
            fillRect(ren, x+1, y+12, 3, 3, {0,0,128,255});
            fillRect(ren, x+12, y+1, 3, 3, {0,0,128,255});
            break;
        case IconId::Rect:
            fillRect(ren, x+2, y+3, 12, 10, {100,149,237,255});
            strokeRect(ren, x+2, y+3, 12, 10, {0,0,0,255});
            break;
        case IconId::Ellipse:
            fillRect(ren, x+4, y+3, 8, 10, {255,204,0,255});
            fillRect(ren, x+2, y+5, 12, 6, {255,204,0,255});
            strokeRect(ren, x+3, y+4, 10, 8, {0,0,0,255});
            break;
        case IconId::Gradient:
            strokeRect(ren, x+2, y+2, 12, 12, {0,0,0,255});
            fillRect(ren, x+3, y+3, 3, 10, {0,0,128,255});
            fillRect(ren, x+6, y+3, 3, 10, {65,105,161,255});
            fillRect(ren, x+9, y+3, 2, 10, {155,197,232,255});
            fillRect(ren, x+11, y+3, 2, 10, {255,255,255,255});
            break;
        case IconId::Spray:
            fillRect(ren, x+7, y+7, 6, 7, {0,128,128,255});
            strokeRect(ren, x+7, y+7, 6, 7, {0,0,0,255});
            fillRect(ren, x+9, y+5, 3, 2, {192,192,192,255});
            fillRect(ren, x+2, y+3, 1, 1, {0,0,128,255});
            fillRect(ren, x+4, y+4, 1, 1, {0,0,128,255});
            fillRect(ren, x+2, y+6, 1, 1, {0,0,128,255});
            fillRect(ren, x+5, y+6, 1, 1, {0,0,128,255});
            break;
        case IconId::ReplaceColor:
            fillRect(ren, x+2, y+2, 5, 5, {255,0,0,255});
            strokeRect(ren, x+2, y+2, 5, 5, {0,0,0,255});
            fillRect(ren, x+9, y+9, 5, 5, {0,200,0,255});
            strokeRect(ren, x+9, y+9, 5, 5, {0,0,0,255});
            break;
        case IconId::Contour:
            fillRect(ren, x+3, y+5, 10, 7, {255,128,0,255});
            strokeRect(ren, x+3, y+5, 10, 7, {0,0,0,255});
            break;
        case IconId::Marquee:
            for (int i=2; i<14; i+=3) {
                fillRect(ren, x+i, y+3, 2, 1, {0,0,0,255});
                fillRect(ren, x+i, y+12, 2, 1, {0,0,0,255});
            }
            for (int j=3; j<13; j+=3) {
                fillRect(ren, x+2, y+j, 1, 2, {0,0,0,255});
                fillRect(ren, x+13, y+j, 1, 2, {0,0,0,255});
            }
            break;
        case IconId::Wand:
            setColor(ren, {0,0,0,255});
            SDL_RenderDrawLine(ren, x+3, y+13, x+11, y+5);
            fillRect(ren, x+10, y+3, 4, 4, {255,255,0,255});
            fillRect(ren, x+11, y+1, 1, 2, {255,128,0,255});
            fillRect(ren, x+14, y+4, 2, 1, {255,128,0,255});
            break;
        case IconId::Move:
            fillRect(ren, x+7, y+2, 2, 12, {0,0,0,255});
            fillRect(ren, x+2, y+7, 12, 2, {0,0,0,255});
            break;
        case IconId::Dither:
            for (int dy=2; dy<14; dy+=3)
                for (int dx=2; dx<14; dx+=3)
                    if (((dx+dy)/3)%2 == 0)
                        fillRect(ren, x+dx, y+dy, 2, 2, {0,0,0,255});
            break;
        case IconId::Shading:
            fillRect(ren, x+3, y+3, 5, 10, {64,64,64,255});
            fillRect(ren, x+8, y+3, 5, 10, {255,255,255,255});
            strokeRect(ren, x+3, y+3, 10, 10, {0,0,0,255});
            break;
        case IconId::Hand:
            fillRect(ren, x+5, y+6, 7, 7, {255,204,153,255});
            strokeRect(ren, x+5, y+6, 7, 7, {0,0,0,255});
            fillRect(ren, x+5, y+2, 2, 5, {255,204,153,255});
            fillRect(ren, x+8, y+1, 2, 6, {255,204,153,255});
            fillRect(ren, x+3, y+7, 3, 4, {255,204,153,255});
            break;
        case IconId::Zoom:
            fillRect(ren, x+3, y+3, 7, 7, {224,255,255,255});
            strokeRect(ren, x+3, y+3, 7, 7, {0,0,0,255});
            setColor(ren, {0,0,0,255});
            SDL_RenderDrawLine(ren, x+9, y+9, x+14, y+14);
            SDL_RenderDrawLine(ren, x+10, y+9, x+14, y+13);
            break;
        case IconId::SwapColors:
            fillRect(ren, x+2, y+3, 7, 2, {0,0,0,255});
            fillRect(ren, x+2, y+3, 2, 7, {0,0,0,255});
            break;
        case IconId::DefaultColors:
            fillRect(ren, x+5, y+5, 8, 8, {255,255,255,255});
            strokeRect(ren, x+5, y+5, 8, 8, {0,0,0,255});
            fillRect(ren, x+2, y+2, 8, 8, {0,0,0,255});
            break;
        case IconId::EyeOpen:
            fillRect(ren, x+2, y+5, 12, 6, {255,255,255,255});
            strokeRect(ren, x+2, y+5, 12, 6, {0,0,0,255});
            fillRect(ren, x+6, y+6, 4, 4, {0,0,128,255});
            break;
        case IconId::EyeClosed:
            fillRect(ren, x+2, y+7, 12, 2, {128,128,128,255});
            setColor(ren, {255,0,0,255});
            SDL_RenderDrawLine(ren, x+3, y+12, x+13, y+4);
            break;
        case IconId::LockClosed:
            fillRect(ren, x+3, y+7, 10, 7, {255,204,0,255});
            strokeRect(ren, x+3, y+7, 10, 7, {0,0,0,255});
            strokeRect(ren, x+5, y+3, 6, 5, {0,0,0,255});
            break;
        case IconId::LockOpen:
            fillRect(ren, x+3, y+8, 10, 6, {192,192,192,255});
            strokeRect(ren, x+3, y+8, 10, 6, {100,100,100,255});
            fillRect(ren, x+5, y+4, 2, 4, {100,100,100,255});
            break;
        case IconId::Play:
            for (int i=0; i<6; ++i)
                fillRect(ren, x+4+i, y+3+i, 2, 10-i*2, {0,140,0,255});
            break;
        case IconId::Pause:
            fillRect(ren, x+3, y+3, 4, 10, {0,0,128,255});
            fillRect(ren, x+9, y+3, 4, 10, {0,0,128,255});
            break;
        case IconId::Stop:
            fillRect(ren, x+3, y+3, 10, 10, {150,0,0,255});
            break;
        case IconId::Add:
            fillRect(ren, x+7, y+3, 2, 10, {0,0,0,255});
            fillRect(ren, x+3, y+7, 10, 2, {0,0,0,255});
            break;
        case IconId::Copy:
            fillRect(ren, x+2, y+2, 7, 9, {255,255,255,255});
            strokeRect(ren, x+2, y+2, 7, 9, {0,0,0,255});
            fillRect(ren, x+6, y+5, 7, 9, {255,255,190,255});
            strokeRect(ren, x+6, y+5, 7, 9, {0,0,0,255});
            break;
        case IconId::Trash:
            fillRect(ren, x+4, y+4, 8, 10, {160,160,160,255});
            strokeRect(ren, x+4, y+4, 8, 10, {0,0,0,255});
            fillRect(ren, x+3, y+2, 10, 2, {100,100,100,255});
            break;
    }
}

inline void drawButton(SDL_Renderer* ren, SDL_Rect r, const std::string& label, bool active = false, bool hasIcon = false, IconId icon = IconId::AppLogo) {
    drawBevelOutset(ren, r, active);
    int contentX = r.x + 5;
    if (hasIcon) {
        int iconY = r.y + (r.h - 16) / 2;
        if (label.empty()) {
            contentX = r.x + (r.w - 16) / 2;
        }
        drawIcon16(ren, icon, contentX + (active ? 1 : 0), iconY + (active ? 1 : 0));
        contentX += 19;
    }
    if (!label.empty()) {
        int textY = r.y + (r.h - 7) / 2;
        if (!hasIcon) {
            int tw = textWidth(label);
            contentX = r.x + std::max(4, (r.w - tw) / 2);
        }
        drawTextClipped(ren, contentX + (active ? 1 : 0), textY + (active ? 1 : 0), r.x + r.w - contentX - 3, label, TEXT_BLACK, active);
    }
}

} // namespace pixelforge::gui

