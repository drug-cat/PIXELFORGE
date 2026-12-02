#!/usr/bin/env bash
# =============================================================================
# PIXELFORGE v3.0.0 — Linux x86_64 Portable Release Package (by DRUG_CAT)
# =============================================================================
set -e
PORTABLE_ROOT="PixelForge-v3.0.0-Linux-x86_64-Portable"
mkdir -p "${PORTABLE_ROOT}/src" "${PORTABLE_ROOT}/assets" "${PORTABLE_ROOT}/projects" "${PORTABLE_ROOT}/exports" "${PORTABLE_ROOT}/.github/workflows"
cd "${PORTABLE_ROOT}"
cat << 'EOF_PIXELFORGE_PORTABLE' > CMakeLists.txt
cmake_minimum_required(VERSION 3.16)
project(PixelForgeStudio VERSION 3.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(PkgConfig REQUIRED)
pkg_check_modules(SDL2 REQUIRED sdl2)

include_directories(${SDL2_INCLUDE_DIRS} src)
link_directories(${SDL2_LIBRARY_DIRS})

add_executable(pixelforge
    src/main.cpp
)

target_link_libraries(pixelforge PRIVATE ${SDL2_LIBRARIES})
target_compile_options(pixelforge PRIVATE -Wall -Wextra -O2 ${SDL2_CFLAGS_OTHER})

install(TARGETS pixelforge DESTINATION bin)

EOF_PIXELFORGE_PORTABLE
cat << 'EOF_PIXELFORGE_PORTABLE' > build_wsl.sh
#!/usr/bin/env bash
# =============================================================================
# PIXELFORGE v3.0.0 — Automated Native C++17 / SDL2 Builder for Ubuntu & WSL2
# Engineered by DRUG_CAT
# =============================================================================
set -e

echo "=================================================================="
echo "  PIXELFORGE — Commercial Pixel Art & Spritesheet Studio"
echo "  Author: DRUG_CAT | Target: Native C++17 + SDL2"
echo "=================================================================="

if ! dpkg -s libsdl2-dev >/dev/null 2>&1; then
    echo "[1/3] Installing SDL2 & C++17 build dependencies..."
    sudo apt-get update
    sudo apt-get install -y build-essential cmake pkg-config libsdl2-dev
else
    echo "[1/3] SDL2 development libraries verified."
fi

echo "[2/3] Configuring & compiling with CMake..."
mkdir -p build
cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j"$(nproc)"

echo "[3/3] Build succeeded! Binary created at: ./build/pixelforge"
echo "Run './build/pixelforge' to launch the native desktop application."

EOF_PIXELFORGE_PORTABLE
cat << 'EOF_PIXELFORGE_PORTABLE' > src/classic_theme.hpp
#pragma once
// ============================================================================
// src/classic_theme.hpp
// Classic 3D Beveled UI Primitives, 5x7 Bitmap Font & 16x16 Vector Icons
// Engineered by DRUG_CAT
// ============================================================================

#include <SDL2/SDL.h>
#include <string>
#include <cstring>
#include <cctype>
#include <cmath>
#include <algorithm>

namespace ClassicUI {

struct Color {
    uint8_t r, g, b, a;
};

static constexpr Color BG_FACE        = {192, 192, 192, 255};
static constexpr Color BG_LIGHT       = {223, 223, 223, 255};
static constexpr Color BORDER_HILIGHT = {255, 255, 255, 255};
static constexpr Color BORDER_SHADOW  = {128, 128, 128, 255};
static constexpr Color BORDER_DKSHAD  = {64,  64,  64,  255};
static constexpr Color TITLE_NAVY     = {0,   0,   128, 255};
static constexpr Color TITLE_CYAN     = {16,  132, 208, 255};
static constexpr Color WORKSPACE_DARK = {112, 112, 112, 255};
static constexpr Color TEXT_BLACK     = {0,   0,   0,   255};
static constexpr Color TEXT_WHITE     = {255, 255, 255, 255};
static constexpr Color ACCENT_TEAL    = {0,   128, 128, 255};

inline void setColor(SDL_Renderer* ren, Color c) {
    SDL_SetRenderDrawColor(ren, c.r, c.g, c.b, c.a);
}

inline void fillRect(SDL_Renderer* ren, int x, int y, int w, int h, Color c) {
    setColor(ren, c);
    SDL_Rect rc = {x, y, w, h};
    SDL_RenderFillRect(ren, &rc);
}

inline void drawRaisedPanel(SDL_Renderer* ren, int x, int y, int w, int h, Color bg = BG_FACE) {
    fillRect(ren, x, y, w, h, bg);
    setColor(ren, BORDER_HILIGHT);
    SDL_RenderDrawLine(ren, x, y, x + w - 2, y);
    SDL_RenderDrawLine(ren, x, y, x, y + h - 2);
    setColor(ren, BORDER_DKSHAD);
    SDL_RenderDrawLine(ren, x, y + h - 1, x + w - 1, y + h - 1);
    SDL_RenderDrawLine(ren, x + w - 1, y, x + w - 1, y + h - 1);
    setColor(ren, BORDER_SHADOW);
    SDL_RenderDrawLine(ren, x + 1, y + h - 2, x + w - 2, y + h - 2);
    SDL_RenderDrawLine(ren, x + w - 2, y + 1, x + w - 2, y + h - 2);
}

inline void drawSunkenPanel(SDL_Renderer* ren, int x, int y, int w, int h, Color bg) {
    fillRect(ren, x, y, w, h, bg);
    setColor(ren, BORDER_SHADOW);
    SDL_RenderDrawLine(ren, x, y, x + w - 2, y);
    SDL_RenderDrawLine(ren, x, y, x, y + h - 2);
    setColor(ren, BORDER_DKSHAD);
    SDL_RenderDrawLine(ren, x + 1, y + 1, x + w - 3, y + 1);
    SDL_RenderDrawLine(ren, x + 1, y + 1, x + 1, y + h - 3);
    setColor(ren, BORDER_HILIGHT);
    SDL_RenderDrawLine(ren, x, y + h - 1, x + w - 1, y + h - 1);
    SDL_RenderDrawLine(ren, x + w - 1, y, x + w - 1, y + h - 1);
}

inline void drawTitleBarGradient(SDL_Renderer* ren, int x, int y, int w, int h) {
    for (int i = 0; i < w; ++i) {
        float t = static_cast<float>(i) / static_cast<float>(w > 1 ? w - 1 : 1);
        uint8_t r = static_cast<uint8_t>(TITLE_NAVY.r + t * (TITLE_CYAN.r - TITLE_NAVY.r));
        uint8_t g = static_cast<uint8_t>(TITLE_NAVY.g + t * (TITLE_CYAN.g - TITLE_NAVY.g));
        uint8_t b = static_cast<uint8_t>(TITLE_NAVY.b + t * (TITLE_CYAN.b - TITLE_NAVY.b));
        SDL_SetRenderDrawColor(ren, r, g, b, 255);
        SDL_RenderDrawLine(ren, x + i, y, x + i, y + h - 1);
    }
}

inline const uint8_t* glyph5x7(char c) {
    static const uint8_t SPACE[7] = {0,0,0,0,0,0,0};
    static const uint8_t A[7] = {0x0E,0x11,0x11,0x1F,0x11,0x11,0x11};
    static const uint8_t B[7] = {0x1E,0x11,0x11,0x1E,0x11,0x11,0x1E};
    static const uint8_t C[7] = {0x0E,0x11,0x10,0x10,0x10,0x11,0x0E};
    static const uint8_t D[7] = {0x1C,0x12,0x11,0x11,0x11,0x12,0x1C};
    static const uint8_t E[7] = {0x1F,0x10,0x10,0x1E,0x10,0x10,0x1F};
    static const uint8_t F[7] = {0x1F,0x10,0x10,0x1E,0x10,0x10,0x10};
    static const uint8_t G[7] = {0x0E,0x11,0x10,0x17,0x11,0x11,0x0F};
    static const uint8_t H[7] = {0x11,0x11,0x11,0x1F,0x11,0x11,0x11};
    static const uint8_t I[7] = {0x0E,0x04,0x04,0x04,0x04,0x04,0x0E};
    static const uint8_t J[7] = {0x07,0x02,0x02,0x02,0x02,0x12,0x0C};
    static const uint8_t K[7] = {0x11,0x12,0x14,0x18,0x14,0x12,0x11};
    static const uint8_t L[7] = {0x10,0x10,0x10,0x10,0x10,0x10,0x1F};
    static const uint8_t M[7] = {0x11,0x1B,0x15,0x15,0x11,0x11,0x11};
    static const uint8_t N[7] = {0x11,0x19,0x15,0x13,0x11,0x11,0x11};
    static const uint8_t O[7] = {0x0E,0x11,0x11,0x11,0x11,0x11,0x0E};
    static const uint8_t P[7] = {0x1E,0x11,0x11,0x1E,0x10,0x10,0x10};
    static const uint8_t Q[7] = {0x0E,0x11,0x11,0x11,0x15,0x12,0x0D};
    static const uint8_t R[7] = {0x1E,0x11,0x11,0x1E,0x14,0x12,0x11};
    static const uint8_t S[7] = {0x0F,0x10,0x10,0x0E,0x01,0x01,0x1E};
    static const uint8_t T[7] = {0x1F,0x04,0x04,0x04,0x04,0x04,0x04};
    static const uint8_t U[7] = {0x11,0x11,0x11,0x11,0x11,0x11,0x0E};
    static const uint8_t V[7] = {0x11,0x11,0x11,0x11,0x11,0x0A,0x04};
    static const uint8_t W[7] = {0x11,0x11,0x11,0x15,0x15,0x1B,0x11};
    static const uint8_t X[7] = {0x11,0x11,0x0A,0x04,0x0A,0x11,0x11};
    static const uint8_t Y[7] = {0x11,0x11,0x0A,0x04,0x04,0x04,0x04};
    static const uint8_t Z[7] = {0x1F,0x01,0x02,0x04,0x08,0x10,0x1F};
    static const uint8_t D0[7]= {0x0E,0x11,0x13,0x15,0x19,0x11,0x0E};
    static const uint8_t D1[7]= {0x04,0x0C,0x04,0x04,0x04,0x04,0x0E};
    static const uint8_t D2[7]= {0x0E,0x11,0x01,0x06,0x08,0x10,0x1F};
    static const uint8_t D3[7]= {0x1F,0x02,0x04,0x06,0x01,0x11,0x0E};
    static const uint8_t D4[7]= {0x02,0x06,0x0A,0x12,0x1F,0x02,0x02};
    static const uint8_t D5[7]= {0x1F,0x10,0x1E,0x01,0x01,0x11,0x0E};
    static const uint8_t D6[7]= {0x06,0x08,0x10,0x1E,0x11,0x11,0x0E};
    static const uint8_t D7[7]= {0x1F,0x01,0x02,0x04,0x08,0x08,0x08};
    static const uint8_t D8[7]= {0x0E,0x11,0x11,0x0E,0x11,0x11,0x0E};
    static const uint8_t D9[7]= {0x0E,0x11,0x11,0x0F,0x01,0x02,0x0C};
    static const uint8_t COLON[7]={0x00,0x04,0x04,0x00,0x04,0x04,0x00};
    static const uint8_t DASH[7] ={0x00,0x00,0x00,0x1F,0x00,0x00,0x00};
    static const uint8_t PLUS[7] ={0x00,0x04,0x04,0x1F,0x04,0x04,0x00};
    static const uint8_t DOT[7]  ={0x00,0x00,0x00,0x00,0x00,0x0C,0x0C};
    static const uint8_t SLASH[7]={0x01,0x02,0x02,0x04,0x08,0x08,0x10};
    static const uint8_t UNDER[7]={0x00,0x00,0x00,0x00,0x00,0x00,0x1F};
    static const uint8_t LBRK[7] ={0x0E,0x08,0x08,0x08,0x08,0x08,0x0E};
    static const uint8_t RBRK[7] ={0x0E,0x02,0x02,0x02,0x02,0x02,0x0E};
    static const uint8_t PCT[7]  ={0x19,0x19,0x02,0x04,0x08,0x13,0x13};
    static const uint8_t HASH[7] ={0x0A,0x0A,0x1F,0x0A,0x1F,0x0A,0x0A};
    static const uint8_t TILDE[7]={0x00,0x00,0x08,0x15,0x02,0x00,0x00};

    char u = static_cast<char>(std::toupper(static_cast<unsigned char>(c)));
    switch (u) {
        case 'A': return A; case 'B': return B; case 'C': return C; case 'D': return D;
        case 'E': return E; case 'F': return F; case 'G': return G; case 'H': return H;
        case 'I': return I; case 'J': return J; case 'K': return K; case 'L': return L;
        case 'M': return M; case 'N': return N; case 'O': return O; case 'P': return P;
        case 'Q': return Q; case 'R': return R; case 'S': return S; case 'T': return T;
        case 'U': return U; case 'V': return V; case 'W': return W; case 'X': return X;
        case 'Y': return Y; case 'Z': return Z;
        case '0': return D0; case '1': return D1; case '2': return D2; case '3': return D3;
        case '4': return D4; case '5': return D5; case '6': return D6; case '7': return D7;
        case '8': return D8; case '9': return D9;
        case ':': return COLON; case '-': return DASH; case '+': return PLUS;
        case '.': return DOT; case '/': return SLASH; case '_': return UNDER;
        case '[': case '(': return LBRK; case ']': case ')': return RBRK;
        case '%': return PCT; case '#': return HASH; case '~': return TILDE;
        default: return SPACE;
    }
}

inline void drawText(SDL_Renderer* ren, int x, int y, const std::string& text, Color col = TEXT_BLACK, int scale = 1) {
    setColor(ren, col);
    int cx = x;
    for (char c : text) {
        const uint8_t* rows = glyph5x7(c);
        for (int r = 0; r < 7; ++r) {
            for (int bit = 0; bit < 5; ++bit) {
                if (rows[r] & (1 << (4 - bit))) {
                    SDL_Rect px = {cx + bit * scale, y + r * scale, scale, scale};
                    SDL_RenderFillRect(ren, &px);
                }
            }
        }
        cx += 6 * scale;
    }
}

inline void drawButton(SDL_Renderer* ren, const SDL_Rect& rc, const std::string& label, bool active = false) {
    if (active) {
        drawSunkenPanel(ren, rc.x, rc.y, rc.w, rc.h, BG_LIGHT);
    } else {
        drawRaisedPanel(ren, rc.x, rc.y, rc.w, rc.h, BG_FACE);
    }
    int textW = static_cast<int>(label.size()) * 6;
    int tx = rc.x + std::max(3, (rc.w - textW) / 2) + (active ? 1 : 0);
    int ty = rc.y + (rc.h - 7) / 2 + (active ? 1 : 0);
    drawText(ren, tx, ty, label, TEXT_BLACK, 1);
}

inline void drawToolIcon(SDL_Renderer* ren, int x, int y, int toolId) {
    switch (toolId) {
        case 0: // Pencil
            fillRect(ren, x + 10, y + 3, 3, 3, {212, 160, 23, 255});
            fillRect(ren, x + 7, y + 6, 3, 3, {212, 160, 23, 255});
            fillRect(ren, x + 4, y + 9, 3, 3, {212, 160, 23, 255});
            fillRect(ren, x + 2, y + 12, 2, 2, TEXT_BLACK);
            break;
        case 1: // Pixel-Perfect
            fillRect(ren, x + 3, y + 11, 2, 2, TITLE_NAVY);
            fillRect(ren, x + 5, y + 9, 2, 2, TITLE_NAVY);
            fillRect(ren, x + 7, y + 7, 2, 2, TITLE_NAVY);
            fillRect(ren, x + 10, y + 3, 3, 3, {0, 180, 180, 255});
            break;
        case 2: // Eraser
            fillRect(ren, x + 3, y + 6, 10, 6, {255, 160, 180, 255});
            setColor(ren, TEXT_BLACK);
            { SDL_Rect r = {x + 3, y + 6, 10, 6}; SDL_RenderDrawRect(ren, &r); }
            break;
        case 3: // Picker
            fillRect(ren, x + 9, y + 2, 5, 5, TITLE_NAVY);
            fillRect(ren, x + 5, y + 7, 4, 4, ACCENT_TEAL);
            fillRect(ren, x + 2, y + 11, 3, 3, TEXT_BLACK);
            break;
        case 4: // Fill Bucket
            fillRect(ren, x + 3, y + 5, 7, 7, BORDER_SHADOW);
            fillRect(ren, x + 10, y + 8, 4, 5, {0, 168, 255, 255});
            break;
        case 5: // Line
            setColor(ren, TITLE_NAVY);
            SDL_RenderDrawLine(ren, x + 2, y + 13, x + 13, y + 2);
            fillRect(ren, x + 2, y + 12, 2, 2, {255, 0, 0, 255});
            fillRect(ren, x + 12, y + 2, 2, 2, {255, 0, 0, 255});
            break;
        case 6: // Curve
            setColor(ren, TITLE_NAVY);
            SDL_RenderDrawLine(ren, x + 2, y + 12, x + 7, y + 3);
            SDL_RenderDrawLine(ren, x + 7, y + 3, x + 13, y + 12);
            fillRect(ren, x + 7, y + 3, 2, 2, {255, 0, 0, 255});
            break;
        case 7: // Rect
            setColor(ren, TITLE_NAVY);
            { SDL_Rect r = {x + 2, y + 4, 12, 8}; SDL_RenderDrawRect(ren, &r); }
            break;
        case 8: // Ellipse
            setColor(ren, TITLE_NAVY);
            { SDL_Rect r = {x + 3, y + 4, 10, 8}; SDL_RenderDrawRect(ren, &r); }
            break;
        case 9: // Diamond
            setColor(ren, TITLE_NAVY);
            SDL_RenderDrawLine(ren, x + 8, y + 2, x + 14, y + 8);
            SDL_RenderDrawLine(ren, x + 14, y + 8, x + 8, y + 14);
            SDL_RenderDrawLine(ren, x + 8, y + 14, x + 2, y + 8);
            SDL_RenderDrawLine(ren, x + 2, y + 8, x + 8, y + 2);
            break;
        case 10: // Gradient
            fillRect(ren, x + 2, y + 3, 4, 10, TITLE_NAVY);
            fillRect(ren, x + 6, y + 3, 4, 10, TITLE_CYAN);
            fillRect(ren, x + 10, y + 3, 4, 10, BORDER_HILIGHT);
            break;
        case 11: // Spray
            fillRect(ren, x + 8, y + 6, 5, 8, ACCENT_TEAL);
            fillRect(ren, x + 2, y + 3, 2, 2, TEXT_BLACK);
            fillRect(ren, x + 5, y + 5, 2, 2, TEXT_BLACK);
            fillRect(ren, x + 3, y + 8, 2, 2, TEXT_BLACK);
            break;
        case 12: // Replace Color
            fillRect(ren, x + 2, y + 3, 5, 5, {255, 0, 85, 255});
            fillRect(ren, x + 9, y + 8, 5, 5, {0, 200, 120, 255});
            break;
        case 13: // Contour
            setColor(ren, TEXT_BLACK);
            { SDL_Rect r = {x + 3, y + 3, 10, 10}; SDL_RenderDrawRect(ren, &r); }
            fillRect(ren, x + 5, y + 5, 6, 6, {255, 204, 0, 255});
            break;
        case 14: // Jumble
            fillRect(ren, x + 3, y + 3, 4, 4, {255, 0, 85, 255});
            fillRect(ren, x + 9, y + 3, 4, 4, {0, 180, 255, 255});
            fillRect(ren, x + 3, y + 9, 4, 4, {255, 200, 0, 255});
            fillRect(ren, x + 9, y + 9, 4, 4, {0, 200, 80, 255});
            break;
        case 15: // Noise
            for (int i = 0; i < 9; ++i) {
                fillRect(ren, x + 3 + (i % 3) * 4, y + 3 + (i / 3) * 4, 2, 2, (i % 2 == 0) ? TITLE_NAVY : BORDER_SHADOW);
            }
            break;
        case 16: // Smudge
            fillRect(ren, x + 3, y + 5, 4, 6, TITLE_NAVY);
            fillRect(ren, x + 7, y + 5, 3, 6, TITLE_CYAN);
            fillRect(ren, x + 10, y + 5, 3, 6, BG_LIGHT);
            break;
        case 17: // Marquee
            setColor(ren, TEXT_BLACK);
            { SDL_Rect r = {x + 2, y + 3, 12, 10}; SDL_RenderDrawRect(ren, &r); }
            break;
        case 18: // Magic Wand
            setColor(ren, TEXT_BLACK);
            SDL_RenderDrawLine(ren, x + 3, y + 13, x + 11, y + 5);
            fillRect(ren, x + 10, y + 2, 4, 4, {255, 215, 0, 255});
            break;
        case 19: // Move
            setColor(ren, TEXT_BLACK);
            SDL_RenderDrawLine(ren, x + 8, y + 2, x + 8, y + 14);
            SDL_RenderDrawLine(ren, x + 2, y + 8, x + 14, y + 8);
            break;
        case 20: // Dither
            for (int r = 0; r < 4; ++r)
                for (int c = 0; c < 4; ++c)
                    if ((r + c) % 2 == 0) fillRect(ren, x + 2 + c * 3, y + 2 + r * 3, 2, 2, TITLE_NAVY);
            break;
        case 21: // Shading
            fillRect(ren, x + 3, y + 3, 5, 10, BORDER_DKSHAD);
            fillRect(ren, x + 8, y + 3, 5, 10, BORDER_HILIGHT);
            break;
        case 22: // Hand
            fillRect(ren, x + 4, y + 5, 8, 8, {255, 204, 153, 255});
            setColor(ren, TEXT_BLACK);
            { SDL_Rect r = {x + 4, y + 5, 8, 8}; SDL_RenderDrawRect(ren, &r); }
            break;
        default: // Zoom
            setColor(ren, TEXT_BLACK);
            { SDL_Rect r = {x + 3, y + 3, 7, 7}; SDL_RenderDrawRect(ren, &r); }
            SDL_RenderDrawLine(ren, x + 10, y + 10, x + 14, y + 14);
            break;
    }
}

} // namespace ClassicUI

EOF_PIXELFORGE_PORTABLE
cat << 'EOF_PIXELFORGE_PORTABLE' > src/pxf_format.hpp
#pragma once
// ============================================================================
// src/pxf_format.hpp
// Native .PXF Project Container Serializer/Loader + Spritesheet PNG & JSON
// Includes std::filesystem Home Path Expansion & Directory Creation
// Engineered by DRUG_CAT
// ============================================================================

#include <cstdint>
#include <string>
#include <vector>
#include <fstream>
#include <sstream>
#include <iostream>
#include <cstdlib>
#include <filesystem>

namespace PxfFormat {

struct LayerData {
    std::string name;
    bool visible = true;
    uint8_t opacity = 255;
};

struct FrameData {
    std::string name;
    int durationMs = 100;
    bool visible = true;
    std::vector<std::vector<uint32_t>> layerCels;
};

struct ColorPattern {
    std::string name;
    std::vector<uint32_t> colors;
};

inline std::string expandHomePath(const std::string& rawPath) {
    if (rawPath.empty()) return ".";
    if (rawPath[0] == '~') {
        const char* home = std::getenv("HOME");
        if (!home) home = std::getenv("USERPROFILE");
        if (home) {
            return std::string(home) + rawPath.substr(1);
        }
    }
    return rawPath;
}

inline bool ensureParentDirectory(const std::string& filePath) {
    try {
        std::filesystem::path p(filePath);
        if (p.has_parent_path() && !p.parent_path().empty()) {
            std::filesystem::create_directories(p.parent_path());
        }
        return true;
    } catch (...) {
        return false;
    }
}

inline void crc32Update(uint32_t& crc, const uint8_t* data, size_t len) {
    for (size_t i = 0; i < len; ++i) {
        crc ^= data[i];
        for (int b = 0; b < 8; ++b) {
            crc = (crc & 1) ? ((crc >> 1) ^ 0xEDB88320u) : (crc >> 1);
        }
    }
}

inline void appendBE32(std::vector<uint8_t>& buf, uint32_t v) {
    buf.push_back(static_cast<uint8_t>((v >> 24) & 0xFF));
    buf.push_back(static_cast<uint8_t>((v >> 16) & 0xFF));
    buf.push_back(static_cast<uint8_t>((v >> 8) & 0xFF));
    buf.push_back(static_cast<uint8_t>(v & 0xFF));
}

inline void writeChunk(std::vector<uint8_t>& out, const char type[4], const std::vector<uint8_t>& data) {
    appendBE32(out, static_cast<uint32_t>(data.size()));
    size_t typeOffset = out.size();
    for (int i = 0; i < 4; ++i) out.push_back(static_cast<uint8_t>(type[i]));
    out.insert(out.end(), data.begin(), data.end());
    uint32_t crc = 0xFFFFFFFFu;
    crc32Update(crc, out.data() + typeOffset, 4 + data.size());
    appendBE32(out, crc ^ 0xFFFFFFFFu);
}

inline bool writeRgbaPng(const std::string& rawPath, int w, int h, const std::vector<uint32_t>& pixels) {
    std::string path = expandHomePath(rawPath);
    ensureParentDirectory(path);

    std::vector<uint8_t> png = {137, 80, 78, 71, 13, 10, 26, 10};
    std::vector<uint8_t> ihdr;
    appendBE32(ihdr, static_cast<uint32_t>(w));
    appendBE32(ihdr, static_cast<uint32_t>(h));
    ihdr.push_back(8); ihdr.push_back(6); ihdr.push_back(0); ihdr.push_back(0); ihdr.push_back(0);
    writeChunk(png, "IHDR", ihdr);

    std::vector<uint8_t> raw;
    raw.reserve(static_cast<size_t>(h) * (static_cast<size_t>(w) * 4 + 1));
    for (int y = 0; y < h; ++y) {
        raw.push_back(0);
        for (int x = 0; x < w; ++x) {
            uint32_t px = pixels[static_cast<size_t>(y * w + x)];
            raw.push_back(static_cast<uint8_t>((px >> 24) & 0xFF));
            raw.push_back(static_cast<uint8_t>((px >> 16) & 0xFF));
            raw.push_back(static_cast<uint8_t>((px >> 8) & 0xFF));
            raw.push_back(static_cast<uint8_t>(px & 0xFF));
        }
    }

    std::vector<uint8_t> zdata;
    zdata.push_back(0x78); zdata.push_back(0x01);
    size_t pos = 0;
    uint32_t s1 = 1, s2 = 0;
    while (pos < raw.size()) {
        size_t chunk = std::min<size_t>(65535, raw.size() - pos);
        bool finalBlock = (pos + chunk == raw.size());
        zdata.push_back(finalBlock ? 0x01 : 0x00);
        uint16_t len = static_cast<uint16_t>(chunk);
        uint16_t nlen = ~len;
        zdata.push_back(static_cast<uint8_t>(len & 0xFF));
        zdata.push_back(static_cast<uint8_t>((len >> 8) & 0xFF));
        zdata.push_back(static_cast<uint8_t>(nlen & 0xFF));
        zdata.push_back(static_cast<uint8_t>((nlen >> 8) & 0xFF));
        for (size_t i = 0; i < chunk; ++i) {
            uint8_t b = raw[pos + i];
            zdata.push_back(b);
            s1 = (s1 + b) % 65521;
            s2 = (s2 + s1) % 65521;
        }
        pos += chunk;
    }
    appendBE32(zdata, (s2 << 16) | s1);
    writeChunk(png, "IDAT", zdata);
    writeChunk(png, "IEND", {});

    std::ofstream out(path, std::ios::binary);
    if (!out) return false;
    out.write(reinterpret_cast<const char*>(png.data()), static_cast<std::streamsize>(png.size()));
    return out.good();
}

inline bool savePxfProject(
    const std::string& rawPath,
    const std::string& projectName,
    int width,
    int height,
    int fps,
    const std::vector<LayerData>& layers,
    const std::vector<FrameData>& frames,
    const std::vector<uint32_t>& swatches,
    const std::vector<ColorPattern>& patterns
) {
    std::string path = expandHomePath(rawPath);
    ensureParentDirectory(path);

    std::ofstream out(path);
    if (!out) return false;
    out << "PXF_NATIVE_V3\n";
    out << "AUTHOR DRUG_CAT\n";
    out << "NAME " << projectName << "\n";
    out << "DIM " << width << " " << height << " " << fps << "\n";
    out << "SWATCHES " << swatches.size();
    for (uint32_t sw : swatches) out << " " << sw;
    out << "\n";
    out << "PATTERNS " << patterns.size() << "\n";
    for (const auto& pat : patterns) {
        out << "PATTERN " << pat.name << " " << pat.colors.size();
        for (uint32_t c : pat.colors) out << " " << c;
        out << "\n";
    }
    out << "LAYERS " << layers.size() << "\n";
    for (const auto& l : layers) {
        out << "LAYER " << l.name << " " << (l.visible ? 1 : 0) << " " << static_cast<int>(l.opacity) << "\n";
    }
    out << "FRAMES " << frames.size() << "\n";
    for (const auto& f : frames) {
        out << "FRAME " << f.name << " " << f.durationMs << " " << (f.visible ? 1 : 0) << "\n";
        for (size_t li = 0; li < f.layerCels.size(); ++li) {
            out << "CEL " << li;
            for (uint32_t px : f.layerCels[li]) out << " " << px;
            out << "\n";
        }
    }
    return out.good();
}

inline bool loadPxfProject(
    const std::string& rawPath,
    std::string& projectName,
    int& width,
    int& height,
    int& fps,
    std::vector<LayerData>& layers,
    std::vector<FrameData>& frames,
    std::vector<uint32_t>& swatches,
    std::vector<ColorPattern>& patterns
) {
    std::string path = expandHomePath(rawPath);
    std::ifstream in(path);
    if (!in) return false;

    std::string magic;
    std::getline(in, magic);
    if (magic.find("PXF_NATIVE") == std::string::npos) return false;

    std::vector<LayerData> newLayers;
    std::vector<FrameData> newFrames;
    std::vector<uint32_t> newSwatches;
    std::vector<ColorPattern> newPatterns;
    int w = 32, h = 32, f = 10;
    std::string name = "loaded.pxf";

    std::string line;
    while (std::getline(in, line)) {
        if (line.empty()) continue;
        std::istringstream iss(line);
        std::string tag;
        iss >> tag;
        if (tag == "NAME") {
            iss >> name;
        } else if (tag == "DIM") {
            iss >> w >> h >> f;
        } else if (tag == "SWATCHES") {
            size_t cnt = 0; iss >> cnt;
            for (size_t i = 0; i < cnt; ++i) {
                uint32_t c = 0; iss >> c;
                newSwatches.push_back(c);
            }
        } else if (tag == "PATTERN") {
            ColorPattern pat;
            size_t cnt = 0;
            iss >> pat.name >> cnt;
            for (size_t i = 0; i < cnt; ++i) {
                uint32_t c = 0; iss >> c;
                pat.colors.push_back(c);
            }
            newPatterns.push_back(pat);
        } else if (tag == "LAYER") {
            LayerData ld;
            int vis = 1, op = 255;
            iss >> ld.name >> vis >> op;
            ld.visible = (vis != 0);
            ld.opacity = static_cast<uint8_t>(op);
            newLayers.push_back(ld);
        } else if (tag == "FRAME") {
            FrameData fd;
            int vis = 1;
            iss >> fd.name >> fd.durationMs >> vis;
            fd.visible = (vis != 0);
            fd.layerCels.resize(std::max<size_t>(1, newLayers.size()),
                std::vector<uint32_t>(static_cast<size_t>(w * h), 0));
            newFrames.push_back(fd);
        } else if (tag == "CEL" && !newFrames.empty()) {
            size_t li = 0;
            iss >> li;
            if (li < newFrames.back().layerCels.size()) {
                for (int idx = 0; idx < w * h; ++idx) {
                    uint32_t px = 0;
                    if (iss >> px) newFrames.back().layerCels[li][static_cast<size_t>(idx)] = px;
                }
            }
        }
    }

    if (w <= 0 || h <= 0 || newLayers.empty() || newFrames.empty()) return false;
    projectName = name;
    width = w;
    height = h;
    fps = f;
    layers = newLayers;
    frames = newFrames;
    if (!newSwatches.empty()) swatches = newSwatches;
    if (!newPatterns.empty()) patterns = newPatterns;
    return true;
}

inline bool exportSpritesheetAndMeta(
    const std::string& pngPath,
    const std::string& jsonPath,
    int canvasW,
    int canvasH,
    int cols,
    int padding,
    const std::vector<LayerData>& layers,
    const std::vector<FrameData>& frames
) {
    std::vector<size_t> visibleIndices;
    for (size_t i = 0; i < frames.size(); ++i) {
        if (frames[i].visible) visibleIndices.push_back(i);
    }
    if (visibleIndices.empty()) visibleIndices.push_back(0);

    int fCount = static_cast<int>(visibleIndices.size());
    int safeCols = std::max(1, std::min(cols, fCount));
    int rows = (fCount + safeCols - 1) / safeCols;
    int sheetW = safeCols * canvasW + std::max(0, safeCols - 1) * padding;
    int sheetH = rows * canvasH + std::max(0, rows - 1) * padding;

    std::vector<uint32_t> sheet(static_cast<size_t>(sheetW * sheetH), 0);

    for (int vi = 0; vi < fCount; ++vi) {
        size_t fi = visibleIndices[static_cast<size_t>(vi)];
        int col = vi % safeCols;
        int row = vi / safeCols;
        int ox = col * (canvasW + padding);
        int oy = row * (canvasH + padding);

        for (size_t li = 0; li < layers.size(); ++li) {
            if (!layers[li].visible) continue;
            const auto& cel = frames[fi].layerCels[li];
            for (int y = 0; y < canvasH; ++y) {
                for (int x = 0; x < canvasW; ++x) {
                    uint32_t src = cel[static_cast<size_t>(y * canvasW + x)];
                    if ((src & 0xFF) == 0) continue;
                    sheet[static_cast<size_t>((oy + y) * sheetW + (ox + x))] = src;
                }
            }
        }
    }

    if (!writeRgbaPng(pngPath, sheetW, sheetH, sheet)) return false;

    std::string fullJsonPath = expandHomePath(jsonPath);
    ensureParentDirectory(fullJsonPath);
    std::ofstream jout(fullJsonPath);
    if (!jout) return false;
    jout << "{\n  \"generator\": \"PIXELFORGE by DRUG_CAT\",\n";
    jout << "  \"sheetWidth\": " << sheetW << ",\n";
    jout << "  \"sheetHeight\": " << sheetH << ",\n";
    jout << "  \"frames\": [\n";
    for (int vi = 0; vi < fCount; ++vi) {
        size_t fi = visibleIndices[static_cast<size_t>(vi)];
        int col = vi % safeCols;
        int row = vi / safeCols;
        int ox = col * (canvasW + padding);
        int oy = row * (canvasH + padding);
        jout << "    {\"name\": \"" << frames[fi].name << "\", \"x\": " << ox
             << ", \"y\": " << oy << ", \"w\": " << canvasW << ", \"h\": " << canvasH
             << ", \"duration\": " << frames[fi].durationMs << "}"
             << (vi + 1 < fCount ? "," : "") << "\n";
    }
    jout << "  ]\n}\n";
    return true;
}

} // namespace PxfFormat

EOF_PIXELFORGE_PORTABLE
cat << 'EOF_PIXELFORGE_PORTABLE' > src/main.cpp
// ============================================================================
// PIXELFORGE v3.0.0 — Commercial Pixel Art & Spritesheet Studio
// Engineered by DRUG_CAT | Native Cross-Platform C++17 + SDL2 Desktop Engine
// ============================================================================
// Features:
//  - 24 Pixel Art Tools (Pencil, Pixel-Perfect, Eraser, Picker, Fill, Line,
//    Curve, Rect, Ellipse, Diamond, Gradient, Spray, Replace, Contour, Jumble,
//    Noise, Smudge, Marquee, Wand, Move, Dither, Shading, Hand, Zoom)
//  - Real Open File & Browse Save Folder Dialog via std::filesystem
//  - Functional Window Controls: Minimize (_), Maximize/Restore (□), Close (X)
//  - 100% User-Controlled New File Dialog (Custom Width, Height, FPS, Frames,
//    Layers, File Name & Save Directory with Browse button)
//  - Per-Frame Visibility Toggle + Draggable Timeline Horizontal Scrollbar
//  - + Add Swatch & Custom Per-Design Color Patterns
// ============================================================================

#include <SDL2/SDL.h>
#include <iostream>
#include <vector>
#include <string>
#include <queue>
#include <cmath>
#include <algorithm>
#include <filesystem>

#include "classic_theme.hpp"
#include "pxf_format.hpp"

using namespace ClassicUI;

enum class Tool : int {
    Pencil = 0,
    PixelPerfect = 1,
    Eraser = 2,
    Picker = 3,
    Bucket = 4,
    Line = 5,
    Curve = 6,
    Rect = 7,
    Ellipse = 8,
    Diamond = 9,
    Gradient = 10,
    Spray = 11,
    Replace = 12,
    Contour = 13,
    Jumble = 14,
    Noise = 15,
    Smudge = 16,
    Marquee = 17,
    MagicWand = 18,
    Move = 19,
    Dither = 20,
    Shading = 21,
    Hand = 22,
    Zoom = 23
};

static const char* TOOL_NAMES[24] = {
    "PENCIL", "PIXEL-PERFECT", "ERASER", "EYEDROPPER",
    "BUCKET", "LINE", "CURVE", "RECTANGLE",
    "ELLIPSE", "DIAMOND", "GRADIENT", "SPRAY",
    "REPLACER", "1PX CONTOUR", "JUMBLE", "NOISE",
    "SMUDGE", "MARQUEE", "MAGIC WAND", "MOVE CEL",
    "DITHER", "SHADING", "HAND PAN", "ZOOM"
};

enum class ModalType : int {
    None = 0,
    NewProject = 1,
    SaveExport = 2,
    FileBrowser = 3,
    RenameItem = 4,
    About = 5
};

enum class ActiveInput : int {
    None = 0,
    ProjectName = 1,
    SaveDir = 2,
    RenameText = 3,
    NewWidth = 4,
    NewHeight = 5,
    NewFps = 6
};

struct HistoryEntry {
    std::string label;
    int frameIdx;
    int layerIdx;
    std::vector<uint32_t> celBackup;
};

struct BrowserItem {
    std::string name;
    std::string fullPath;
    bool isDirectory;
};

struct StudioState {
    std::string projectName = "charanim.pxf.pxf";
    std::string saveDirectory = PxfFormat::expandHomePath("~/pixelforge_projects");
    int canvasW = 32;
    int canvasH = 32;
    int fps = 10;
    int zoom = 12;
    int panX = 0;
    int panY = 0;
    bool showGrid = true;
    bool pixelGrid = true;
    bool onionSkin = false;
    bool shapeFill = false;
    bool alphaLock = false;
    bool mirrorX = false;
    bool mirrorY = false;
    bool isPlaying = false;
    bool isWindowMaximized = false;
    int brushSize = 1;
    int brushShape = 0; // 0=Square, 1=Circle, 2=Diamond
    int ditherPattern = 0; // 0=Bayer4x4, 1=Checker2x2, 2=Vert, 3=Horiz
    uint32_t lastTick = 0;

    Tool activeTool = Tool::Pencil;
    uint32_t primaryColor = 0x000080FFu;
    uint32_t secondaryColor = 0xFFFFFFFFu;

    int activeLayer = 0;
    int activeFrame = 0;
    int timelineScrollX = 0;
    bool draggingTimelineScroll = false;

    std::vector<PxfFormat::LayerData> layers;
    std::vector<PxfFormat::FrameData> frames;
    std::vector<HistoryEntry> history;
    int historyIndex = -1;

    std::vector<uint32_t> clipboard;
    int clipW = 0;
    int clipH = 0;

    int openMenuId = -1;
    ModalType activeModal = ModalType::None;
    ActiveInput activeInput = ActiveInput::None;

    // 100% User-Controlled New Project Dialog parameters
    int newW = 32;
    int newH = 32;
    int newFps = 12;
    int newFramesCount = 4;
    int newLayersCount = 3;

    // Export modal parameters
    int exportCols = 4;
    int exportPadding = 2;

    // Rename modal parameters
    bool renamingFrame = true;
    int renameTargetIdx = 0;
    std::string renameBuffer = "";

    // File & Folder Browser modal state
    bool browserPickFileMode = true; // true = Open .pxf file, false = Browse Save Folder
    std::string browserCurrentDir = PxfFormat::expandHomePath("~/pixelforge_projects");
    std::vector<BrowserItem> browserEntries;
    int browserScroll = 0;

    // Drag / interaction state
    bool isDrawing = false;
    bool isPanning = false;
    int dragStartX = 0;
    int dragStartY = 0;
    int panStartX = 0;
    int panStartY = 0;
    int hoverCanvasX = -1;
    int hoverCanvasY = -1;
    uint32_t smudgeCarry = 0;
    std::vector<uint32_t> strokeSnapshot;

    // Selection rectangle
    bool hasSelection = false;
    SDL_Rect selectionRect = {0, 0, 0, 0};

    std::string statusMsg = "READY — PIXELFORGE v3.0 BY DRUG_CAT";

    std::vector<uint32_t> palette = {
        0x000000FF, 0x1D2B53FF, 0x7E2553FF, 0x008751FF,
        0xAB5236FF, 0x5F574FFF, 0xC2C3C7FF, 0xFFF1E8FF,
        0xFF004DFF, 0xFFA300FF, 0xFFEC27FF, 0x00E436FF,
        0x29ADFFFF, 0x83769CFF, 0xFF77A8FF, 0xFFCCAAFF,
        0x291814FF, 0x111D35FF, 0x422136FF, 0x125359FF,
        0x742F29FF, 0x49333BFF, 0xA28879FF, 0xF3EF7DFF,
        0xBE1250FF, 0xFF6C24FF, 0xA8E72EFF, 0x00B543FF,
        0x065AB5FF, 0x754665FF, 0xFF6E59FF, 0xFF9D81FF
    };

    std::vector<PxfFormat::ColorPattern> colorPatterns = {
        {"HERO_ARMOR", {0x1D2B53FF, 0x065AB5FF, 0x29ADFFFF, 0xFFF1E8FF, 0xFF004DFF, 0xFFA300FF}},
        {"CYBER_NEON", {0x111D35FF, 0x7E2553FF, 0xFF004DFF, 0xFF77A8FF, 0x29ADFFFF, 0xFFEC27FF}},
        {"FOREST_TILE", {0x291814FF, 0xAB5236FF, 0x008751FF, 0x00B543FF, 0xA8E72EFF, 0xF3EF7DFF}}
    };
    int activePatternIdx = 0;

    void refreshBrowserEntries() {
        browserEntries.clear();
        PxfFormat::ensureParentDirectory(browserCurrentDir + "/dummy");
        try {
            std::filesystem::path cur(browserCurrentDir);
            if (cur.has_parent_path() && cur.parent_path() != cur) {
                browserEntries.push_back({".. [PARENT DIRECTORY]", cur.parent_path().string(), true});
            }
            for (const auto& entry : std::filesystem::directory_iterator(cur)) {
                std::string fname = entry.path().filename().string();
                if (fname.empty() || fname[0] == '.') continue;
                if (entry.is_directory()) {
                    browserEntries.push_back({"[DIR] " + fname, entry.path().string(), true});
                } else if (browserPickFileMode) {
                    if (fname.size() >= 4 && fname.substr(fname.size() - 4) == ".pxf") {
                        browserEntries.push_back({fname, entry.path().string(), false});
                    }
                }
            }
        } catch (...) {}
    }

    void initProject(int w, int h, int targetFps, int numFrames, int numLayers) {
        canvasW = std::clamp(w, 1, 1024);
        canvasH = std::clamp(h, 1, 1024);
        fps = std::clamp(targetFps, 1, 120);
        layers.clear();
        for (int li = 0; li < std::max(1, numLayers); ++li) {
            layers.push_back({"LAYER_" + std::to_string(li + 1), true, 255});
        }
        frames.clear();
        for (int fi = 0; fi < std::max(1, numFrames); ++fi) {
            PxfFormat::FrameData f;
            f.name = "FRM_" + std::to_string(fi + 1);
            f.durationMs = 1000 / std::max(1, fps);
            f.visible = true;
            f.layerCels.resize(layers.size(), std::vector<uint32_t>(static_cast<size_t>(canvasW * canvasH), 0));
            frames.push_back(f);
        }
        activeLayer = std::max(0, static_cast<int>(layers.size()) - 1);
        activeFrame = 0;
        timelineScrollX = 0;
        panX = 0;
        panY = 0;
        zoom = std::clamp(380 / std::max(canvasW, canvasH), 1, 32);
        history.clear();
        historyIndex = -1;
        pushHistory("INIT PROJECT");
    }

    std::vector<uint32_t>& currentCel() {
        return frames[static_cast<size_t>(activeFrame)].layerCels[static_cast<size_t>(activeLayer)];
    }

    void pushHistory(const std::string& label) {
        if (historyIndex + 1 < static_cast<int>(history.size())) {
            history.erase(history.begin() + historyIndex + 1, history.end());
        }
        history.push_back({label, activeFrame, activeLayer, currentCel()});
        if (history.size() > 40) history.erase(history.begin());
        historyIndex = static_cast<int>(history.size()) - 1;
    }

    void undo() {
        if (historyIndex > 0) {
            historyIndex--;
            const auto& h = history[static_cast<size_t>(historyIndex)];
            activeFrame = std::min(h.frameIdx, static_cast<int>(frames.size()) - 1);
            activeLayer = std::min(h.layerIdx, static_cast<int>(layers.size()) - 1);
            currentCel() = h.celBackup;
            statusMsg = "UNDO: " + h.label;
        }
    }

    void redo() {
        if (historyIndex + 1 < static_cast<int>(history.size())) {
            historyIndex++;
            const auto& h = history[static_cast<size_t>(historyIndex)];
            activeFrame = std::min(h.frameIdx, static_cast<int>(frames.size()) - 1);
            activeLayer = std::min(h.layerIdx, static_cast<int>(layers.size()) - 1);
            currentCel() = h.celBackup;
            statusMsg = "REDO: " + h.label;
        }
    }

    void stampDot(std::vector<uint32_t>& buf, int cx, int cy, uint32_t col) {
        int r = std::max(0, brushSize - 1);
        int startOff = -r / 2;
        int endOff = startOff + brushSize - 1;
        for (int dy = startOff; dy <= endOff; ++dy) {
            for (int dx = startOff; dx <= endOff; ++dx) {
                if (brushShape == 1 && r > 0 && (dx * dx + dy * dy > (r * r) / 2 + 1)) continue;
                if (brushShape == 2 && r > 0 && (std::abs(dx) + std::abs(dy) > (r / 2) + 1)) continue;
                int px = cx + dx, py = cy + dy;
                if (px >= 0 && px < canvasW && py >= 0 && py < canvasH) {
                    size_t idx = static_cast<size_t>(py * canvasW + px);
                    if (alphaLock && (buf[idx] & 0xFF) == 0) continue;
                    buf[idx] = col;
                }
            }
        }
    }

    void stampPixel(std::vector<uint32_t>& buf, int cx, int cy, uint32_t col) {
        stampDot(buf, cx, cy, col);
        if (mirrorX) stampDot(buf, canvasW - 1 - cx, cy, col);
        if (mirrorY) stampDot(buf, cx, canvasH - 1 - cy, col);
        if (mirrorX && mirrorY) stampDot(buf, canvasW - 1 - cx, canvasH - 1 - cy, col);
    }

    void drawLine(std::vector<uint32_t>& buf, int x0, int y0, int x1, int y1, uint32_t col) {
        int dx = std::abs(x1 - x0), sx = x0 < x1 ? 1 : -1;
        int dy = -std::abs(y1 - y0), sy = y0 < y1 ? 1 : -1;
        int err = dx + dy;
        while (true) {
            stampPixel(buf, x0, y0, col);
            if (x0 == x1 && y0 == y1) break;
            int e2 = 2 * err;
            if (e2 >= dy) { err += dy; x0 += sx; }
            if (e2 <= dx) { err += dx; y0 += sy; }
        }
    }

    void drawCurve(std::vector<uint32_t>& buf, int x0, int y0, int x1, int y1, uint32_t col) {
        int dx = x1 - x0, dy = y1 - y0;
        float cx = (x0 + x1) * 0.5f - dy * 0.35f;
        float cy = (y0 + y1) * 0.5f + dx * 0.35f;
        int steps = std::max(12, (std::abs(dx) + std::abs(dy)) * 2);
        int px = x0, py = y0;
        for (int i = 1; i <= steps; ++i) {
            float t = static_cast<float>(i) / static_cast<float>(steps);
            float mt = 1.0f - t;
            int nx = static_cast<int>(std::round(mt * mt * x0 + 2 * mt * t * cx + t * t * x1));
            int ny = static_cast<int>(std::round(mt * mt * y0 + 2 * mt * t * cy + t * t * y1));
            drawLine(buf, px, py, nx, ny, col);
            px = nx; py = ny;
        }
    }

    void drawRectShape(std::vector<uint32_t>& buf, int x0, int y0, int x1, int y1, uint32_t col) {
        int minX = std::min(x0, x1), maxX = std::max(x0, x1);
        int minY = std::min(y0, y1), maxY = std::max(y0, y1);
        for (int y = minY; y <= maxY; ++y) {
            for (int x = minX; x <= maxX; ++x) {
                if (shapeFill || y == minY || y == maxY || x == minX || x == maxX) {
                    stampPixel(buf, x, y, col);
                }
            }
        }
    }

    void drawEllipseShape(std::vector<uint32_t>& buf, int x0, int y0, int x1, int y1, uint32_t col) {
        int minX = std::min(x0, x1), maxX = std::max(x0, x1);
        int minY = std::min(y0, y1), maxY = std::max(y0, y1);
        float rx = (maxX - minX) / 2.0f;
        float ry = (maxY - minY) / 2.0f;
        float cx = minX + rx;
        float cy = minY + ry;
        if (rx < 0.5f || ry < 0.5f) {
            drawRectShape(buf, x0, y0, x1, y1, col);
            return;
        }
        for (int y = minY; y <= maxY; ++y) {
            for (int x = minX; x <= maxX; ++x) {
                float nx = (x - cx) / rx;
                float ny = (y - cy) / ry;
                float d = nx * nx + ny * ny;
                if (shapeFill ? (d <= 1.05f) : (d <= 1.08f && d >= 0.68f)) {
                    stampPixel(buf, x, y, col);
                }
            }
        }
    }

    void drawDiamondShape(std::vector<uint32_t>& buf, int x0, int y0, int x1, int y1, uint32_t col) {
        int minX = std::min(x0, x1), maxX = std::max(x0, x1);
        int minY = std::min(y0, y1), maxY = std::max(y0, y1);
        int midX = (minX + maxX) / 2, midY = (minY + maxY) / 2;
        float rx = std::max(1.0f, (maxX - minX) * 0.5f);
        float ry = std::max(1.0f, (maxY - minY) * 0.5f);
        if (shapeFill) {
            for (int y = minY; y <= maxY; ++y) {
                for (int x = minX; x <= maxX; ++x) {
                    if (std::abs(x - midX) / rx + std::abs(y - midY) / ry <= 1.02f) {
                        stampPixel(buf, x, y, col);
                    }
                }
            }
        } else {
            drawLine(buf, midX, minY, maxX, midY, col);
            drawLine(buf, maxX, midY, midX, maxY, col);
            drawLine(buf, midX, maxY, minX, midY, col);
            drawLine(buf, minX, midY, midX, minY, col);
        }
    }

    void drawGradient(std::vector<uint32_t>& buf, int x0, int y0, int x1, int y1, uint32_t c1, uint32_t c2) {
        static const int bayer[4][4] = {
            { 0,  8,  2, 10}, {12,  4, 14,  6},
            { 3, 11,  1,  9}, {15,  7, 13,  5}
        };
        float dx = static_cast<float>(x1 - x0);
        float dy = static_cast<float>(y1 - y0);
        float lenSq = dx * dx + dy * dy;
        for (int y = 0; y < canvasH; ++y) {
            for (int x = 0; x < canvasW; ++x) {
                float t = lenSq < 1.0f ? 0.0f : ((x - x0) * dx + (y - y0) * dy) / lenSq;
                t = std::clamp(t, 0.0f, 1.0f);
                float threshold = (bayer[y & 3][x & 3] + 0.5f) / 16.0f;
                buf[static_cast<size_t>(y * canvasW + x)] = (t >= threshold) ? c2 : c1;
            }
        }
    }

    void floodFill(std::vector<uint32_t>& buf, int sx, int sy, uint32_t fillCol) {
        if (sx < 0 || sx >= canvasW || sy < 0 || sy >= canvasH) return;
        uint32_t target = buf[static_cast<size_t>(sy * canvasW + sx)];
        if (target == fillCol) return;
        std::queue<std::pair<int, int>> q;
        q.push({sx, sy});
        buf[static_cast<size_t>(sy * canvasW + sx)] = fillCol;
        const int dirs[4][2] = {{1,0},{-1,0},{0,1},{0,-1}};
        while (!q.empty()) {
            auto [cx, cy] = q.front();
            q.pop();
            for (auto& d : dirs) {
                int nx = cx + d[0], ny = cy + d[1];
                if (nx >= 0 && nx < canvasW && ny >= 0 && ny < canvasH) {
                    size_t idx = static_cast<size_t>(ny * canvasW + nx);
                    if (buf[idx] == target) {
                        buf[idx] = fillCol;
                        q.push({nx, ny});
                    }
                }
            }
        }
    }

    void applyContour(std::vector<uint32_t>& buf, uint32_t col) {
        std::vector<uint32_t> copy = buf;
        const int dirs[4][2] = {{1,0},{-1,0},{0,1},{0,-1}};
        for (int y = 0; y < canvasH; ++y) {
            for (int x = 0; x < canvasW; ++x) {
                if ((copy[static_cast<size_t>(y * canvasW + x)] & 0xFF) != 0) continue;
                for (auto& d : dirs) {
                    int nx = x + d[0], ny = y + d[1];
                    if (nx >= 0 && nx < canvasW && ny >= 0 && ny < canvasH) {
                        if ((copy[static_cast<size_t>(ny * canvasW + nx)] & 0xFF) != 0) {
                            buf[static_cast<size_t>(y * canvasW + x)] = col;
                            break;
                        }
                    }
                }
            }
        }
    }

    void shadePixel(std::vector<uint32_t>& buf, int x, int y, int delta) {
        if (x < 0 || x >= canvasW || y < 0 || y >= canvasH) return;
        uint32_t px = buf[static_cast<size_t>(y * canvasW + x)];
        if ((px & 0xFF) == 0) return;
        int r = std::clamp(static_cast<int>((px >> 24) & 0xFF) + delta, 0, 255);
        int g = std::clamp(static_cast<int>((px >> 16) & 0xFF) + delta, 0, 255);
        int b = std::clamp(static_cast<int>((px >> 8) & 0xFF) + delta, 0, 255);
        buf[static_cast<size_t>(y * canvasW + x)] =
            (static_cast<uint32_t>(r) << 24) |
            (static_cast<uint32_t>(g) << 16) |
            (static_cast<uint32_t>(b) << 8) |
            (px & 0xFF);
    }

    void flipHorizontal() {
        auto& cel = currentCel();
        for (int y = 0; y < canvasH; ++y)
            for (int x = 0; x < canvasW / 2; ++x)
                std::swap(cel[static_cast<size_t>(y * canvasW + x)], cel[static_cast<size_t>(y * canvasW + (canvasW - 1 - x))]);
        pushHistory("FLIP HORIZ");
    }

    void flipVertical() {
        auto& cel = currentCel();
        for (int y = 0; y < canvasH / 2; ++y)
            for (int x = 0; x < canvasW; ++x)
                std::swap(cel[static_cast<size_t>(y * canvasW + x)], cel[static_cast<size_t>((canvasH - 1 - y) * canvasW + x)]);
        pushHistory("FLIP VERT");
    }

    void rotate90CW() {
        auto& cel = currentCel();
        std::vector<uint32_t> out(cel.size(), 0);
        for (int y = 0; y < canvasH; ++y) {
            for (int x = 0; x < canvasW; ++x) {
                int nx = canvasW - 1 - y;
                int ny = x;
                if (nx >= 0 && nx < canvasW && ny >= 0 && ny < canvasH)
                    out[static_cast<size_t>(ny * canvasW + nx)] = cel[static_cast<size_t>(y * canvasW + x)];
            }
        }
        cel = out;
        pushHistory("ROTATE 90");
    }

    void invertColors() {
        auto& cel = currentCel();
        for (uint32_t& px : cel) {
            if ((px & 0xFF) == 0) continue;
            uint8_t r = 255 - static_cast<uint8_t>((px >> 24) & 0xFF);
            uint8_t g = 255 - static_cast<uint8_t>((px >> 16) & 0xFF);
            uint8_t b = 255 - static_cast<uint8_t>((px >> 8) & 0xFF);
            px = (static_cast<uint32_t>(r) << 24) | (static_cast<uint32_t>(g) << 16) | (static_cast<uint32_t>(b) << 8) | (px & 0xFF);
        }
        pushHistory("INVERT CEL");
    }

    void desaturateCel() {
        auto& cel = currentCel();
        for (uint32_t& px : cel) {
            if ((px & 0xFF) == 0) continue;
            uint8_t r = static_cast<uint8_t>((px >> 24) & 0xFF);
            uint8_t g = static_cast<uint8_t>((px >> 16) & 0xFF);
            uint8_t b = static_cast<uint8_t>((px >> 8) & 0xFF);
            uint8_t lum = static_cast<uint8_t>(0.299f * r + 0.587f * g + 0.114f * b);
            px = (static_cast<uint32_t>(lum) << 24) | (static_cast<uint32_t>(lum) << 16) | (static_cast<uint32_t>(lum) << 8) | (px & 0xFF);
        }
        pushHistory("DESATURATE");
    }

    void posterizeCel() {
        auto& cel = currentCel();
        for (uint32_t& px : cel) {
            if ((px & 0xFF) == 0) continue;
            uint8_t r = static_cast<uint8_t>(std::round(((px >> 24) & 0xFF) / 85.0f) * 85);
            uint8_t g = static_cast<uint8_t>(std::round(((px >> 16) & 0xFF) / 85.0f) * 85);
            uint8_t b = static_cast<uint8_t>(std::round(((px >> 8) & 0xFF) / 85.0f) * 85);
            px = (static_cast<uint32_t>(r) << 24) | (static_cast<uint32_t>(g) << 16) | (static_cast<uint32_t>(b) << 8) | (px & 0xFF);
        }
        pushHistory("POSTERIZE 4BIT");
    }

    void dropShadowCel() {
        auto& cel = currentCel();
        std::vector<uint32_t> copy = cel;
        for (int y = 0; y < canvasH - 1; ++y) {
            for (int x = 0; x < canvasW - 1; ++x) {
                if ((copy[static_cast<size_t>(y * canvasW + x)] & 0xFF) != 0) {
                    size_t dst = static_cast<size_t>((y + 1) * canvasW + (x + 1));
                    if ((copy[dst] & 0xFF) == 0) cel[dst] = 0x000000B4u;
                }
            }
        }
        pushHistory("1PX DROP SHADOW");
    }

    void wrapShiftCel(int dx, int dy) {
        auto& cel = currentCel();
        std::vector<uint32_t> out(cel.size(), 0);
        for (int y = 0; y < canvasH; ++y) {
            for (int x = 0; x < canvasW; ++x) {
                int nx = (x + dx + canvasW) % canvasW;
                int ny = (y + dy + canvasH) % canvasH;
                out[static_cast<size_t>(ny * canvasW + nx)] = cel[static_cast<size_t>(y * canvasW + x)];
            }
        }
        cel = out;
        pushHistory("WRAP SHIFT");
    }
};

static bool pointInRect(int x, int y, const SDL_Rect& r) {
    return x >= r.x && x < r.x + r.w && y >= r.y && y < r.y + r.h;
}

static Color unpackColor(uint32_t rgba) {
    return {
        static_cast<uint8_t>((rgba >> 24) & 0xFF),
        static_cast<uint8_t>((rgba >> 16) & 0xFF),
        static_cast<uint8_t>((rgba >> 8) & 0xFF),
        static_cast<uint8_t>(rgba & 0xFF)
    };
}

int main(int argc, char* argv[]) {
    (void)argc; (void)argv;
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_TIMER) != 0) {
        std::cerr << "SDL_Init failed: " << SDL_GetError() << "\n";
        return 1;
    }

    SDL_Window* win = SDL_CreateWindow(
        "PIXELFORGE v3.0 — Commercial Pixel Art & Spritesheet Studio [by DRUG_CAT]",
        SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED,
        1320, 840,
        SDL_WINDOW_SHOWN | SDL_WINDOW_RESIZABLE
    );
    SDL_Renderer* ren = SDL_CreateRenderer(win, -1, SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);
    SDL_SetRenderDrawBlendMode(ren, SDL_BLENDMODE_BLEND);
    SDL_StartTextInput();

    StudioState app;
    app.initProject(app.canvasW, app.canvasH, app.fps, 4, 3);

    bool running = true;
    while (running) {
        int winW = 1320, winH = 840;
        SDL_GetWindowSize(win, &winW, &winH);

        int timelineH = 188;
        int statusH = 22;
        int topBarsH = 74;
        int leftToolsW = 62;
        int paletteW = 182;
        int rightDockW = 248;

        SDL_Rect viewportRect = {
            leftToolsW + paletteW + 4,
            topBarsH,
            std::max(180, winW - leftToolsW - paletteW - rightDockW - 8),
            std::max(140, winH - topBarsH - timelineH - statusH)
        };

        int drawW = app.canvasW * app.zoom;
        int drawH = app.canvasH * app.zoom;
        int canvasOriginX = viewportRect.x + (viewportRect.w - drawW) / 2 + app.panX;
        int canvasOriginY = viewportRect.y + (viewportRect.h - drawH) / 2 + app.panY;

        SDL_Event ev;
        while (SDL_PollEvent(&ev)) {
            if (ev.type == SDL_QUIT) running = false;

            if (ev.type == SDL_TEXTINPUT && app.activeInput != ActiveInput::None) {
                char ch = ev.text.text[0];
                if (app.activeInput == ActiveInput::ProjectName) app.projectName += ev.text.text;
                else if (app.activeInput == ActiveInput::SaveDir) app.saveDirectory += ev.text.text;
                else if (app.activeInput == ActiveInput::RenameText) app.renameBuffer += ev.text.text;
                else if (std::isdigit(static_cast<unsigned char>(ch))) {
                    if (app.activeInput == ActiveInput::NewWidth) app.newW = std::clamp(app.newW * 10 + (ch - '0'), 1, 2048);
                    if (app.activeInput == ActiveInput::NewHeight) app.newH = std::clamp(app.newH * 10 + (ch - '0'), 1, 2048);
                    if (app.activeInput == ActiveInput::NewFps) app.newFps = std::clamp(app.newFps * 10 + (ch - '0'), 1, 120);
                }
            }

            if (ev.type == SDL_KEYDOWN) {
                SDL_Keycode k = ev.key.keysym.sym;
                bool ctrl = (SDL_GetModState() & KMOD_CTRL) != 0;

                if (app.activeInput != ActiveInput::None) {
                    if (k == SDLK_BACKSPACE) {
                        if (app.activeInput == ActiveInput::ProjectName && !app.projectName.empty()) app.projectName.pop_back();
                        if (app.activeInput == ActiveInput::SaveDir && !app.saveDirectory.empty()) app.saveDirectory.pop_back();
                        if (app.activeInput == ActiveInput::RenameText && !app.renameBuffer.empty()) app.renameBuffer.pop_back();
                        if (app.activeInput == ActiveInput::NewWidth) app.newW = std::max(1, app.newW / 10);
                        if (app.activeInput == ActiveInput::NewHeight) app.newH = std::max(1, app.newH / 10);
                        if (app.activeInput == ActiveInput::NewFps) app.newFps = std::max(1, app.newFps / 10);
                    } else if (k == SDLK_RETURN || k == SDLK_ESCAPE) {
                        app.activeInput = ActiveInput::None;
                    }
                    continue;
                }

                if (k == SDLK_ESCAPE) {
                    app.activeModal = ModalType::None;
                    app.openMenuId = -1;
                } else if (ctrl && k == SDLK_z) app.undo();
                else if (ctrl && k == SDLK_y) app.redo();
                else if (ctrl && k == SDLK_n) {
                    app.newW = app.canvasW; app.newH = app.canvasH; app.newFps = app.fps;
                    app.activeModal = ModalType::NewProject;
                }
                else if (ctrl && k == SDLK_o) {
                    app.browserPickFileMode = true;
                    app.browserCurrentDir = PxfFormat::expandHomePath(app.saveDirectory);
                    app.refreshBrowserEntries();
                    app.activeModal = ModalType::FileBrowser;
                }
                else if (ctrl && k == SDLK_s) app.activeModal = ModalType::SaveExport;
                else if (k == SDLK_b) app.activeTool = Tool::Pencil;
                else if (k == SDLK_f) app.activeTool = Tool::PixelPerfect;
                else if (k == SDLK_e) app.activeTool = Tool::Eraser;
                else if (k == SDLK_i) app.activeTool = Tool::Picker;
                else if (k == SDLK_g) app.activeTool = Tool::Bucket;
                else if (k == SDLK_l) app.activeTool = Tool::Line;
                else if (k == SDLK_q) app.activeTool = Tool::Curve;
                else if (k == SDLK_u) app.activeTool = Tool::Rect;
                else if (k == SDLK_o && !ctrl) app.activeTool = Tool::Ellipse;
                else if (k == SDLK_p) app.activeTool = Tool::Diamond;
                else if (k == SDLK_k) app.activeTool = Tool::Gradient;
                else if (k == SDLK_a) app.activeTool = Tool::Spray;
                else if (k == SDLK_r) app.activeTool = Tool::Replace;
                else if (k == SDLK_c) app.activeTool = Tool::Contour;
                else if (k == SDLK_j) app.activeTool = Tool::Jumble;
                else if (k == SDLK_n && !ctrl) app.activeTool = Tool::Noise;
                else if (k == SDLK_t) app.activeTool = Tool::Smudge;
                else if (k == SDLK_m) app.activeTool = Tool::Marquee;
                else if (k == SDLK_w) app.activeTool = Tool::MagicWand;
                else if (k == SDLK_v) app.activeTool = Tool::Move;
                else if (k == SDLK_d) app.activeTool = Tool::Dither;
                else if (k == SDLK_s && !ctrl) app.activeTool = Tool::Shading;
                else if (k == SDLK_h) app.activeTool = Tool::Hand;
                else if (k == SDLK_z && !ctrl) app.activeTool = Tool::Zoom;
                else if (k == SDLK_SPACE) app.isPlaying = !app.isPlaying;
            }

            if (ev.type == SDL_MOUSEWHEEL) {
                int mx, my;
                SDL_GetMouseState(&mx, &my);
                if (app.activeModal == ModalType::FileBrowser) {
                    app.browserScroll = std::max(0, app.browserScroll - ev.wheel.y);
                } else if (my >= winH - timelineH - statusH) {
                    app.timelineScrollX = std::max(0, app.timelineScrollX - ev.wheel.y);
                } else {
                    if (ev.wheel.y > 0) app.zoom = std::min(48, app.zoom + 1);
                    if (ev.wheel.y < 0) app.zoom = std::max(1, app.zoom - 1);
                }
            }

            if (ev.type == SDL_MOUSEBUTTONDOWN) {
                int mx = ev.button.x, my = ev.button.y;
                app.activeInput = ActiveInput::None;

                // 0. Functional Titlebar Window Controls (_, □, X)
                SDL_Rect minBtn = {winW - 60, 4, 18, 16};
                SDL_Rect maxBtn = {winW - 40, 4, 18, 16};
                SDL_Rect clsBtn = {winW - 20, 4, 18, 16};
                if (pointInRect(mx, my, minBtn)) {
                    SDL_MinimizeWindow(win);
                    continue;
                }
                if (pointInRect(mx, my, maxBtn)) {
                    if (app.isWindowMaximized) {
                        SDL_RestoreWindow(win);
                        app.isWindowMaximized = false;
                    } else {
                        SDL_MaximizeWindow(win);
                        app.isWindowMaximized = true;
                    }
                    continue;
                }
                if (pointInRect(mx, my, clsBtn)) {
                    running = false;
                    continue;
                }

                // 1. Modal Dialog Handling
                if (app.activeModal != ModalType::None) {
                    int mw = 500, mh = 370;
                    int modX = (winW - mw) / 2, modY = (winH - mh) / 2;
                    SDL_Rect closeBtn = {modX + mw - 22, modY + 5, 16, 15};
                    if (pointInRect(mx, my, closeBtn)) {
                        app.activeModal = ModalType::None;
                        continue;
                    }

                    if (app.activeModal == ModalType::NewProject) {
                        if (pointInRect(mx, my, {modX + 135, modY + 38, 340, 22})) app.activeInput = ActiveInput::ProjectName;
                        if (pointInRect(mx, my, {modX + 135, modY + 68, 265, 22})) app.activeInput = ActiveInput::SaveDir;
                        if (pointInRect(mx, my, {modX + 405, modY + 68, 70, 22})) {
                            app.browserPickFileMode = false;
                            app.browserCurrentDir = PxfFormat::expandHomePath(app.saveDirectory);
                            app.refreshBrowserEntries();
                            app.activeModal = ModalType::FileBrowser;
                            continue;
                        }
                        // Custom Width / Height / FPS direct numeric inputs & steppers
                        if (pointInRect(mx, my, {modX + 135, modY + 106, 80, 22})) { app.newW = 0; app.activeInput = ActiveInput::NewWidth; }
                        if (pointInRect(mx, my, {modX + 220, modY + 106, 26, 22})) app.newW = std::max(1, app.newW - 1);
                        if (pointInRect(mx, my, {modX + 250, modY + 106, 26, 22})) app.newW = std::min(1024, app.newW + 1);

                        if (pointInRect(mx, my, {modX + 135, modY + 136, 80, 22})) { app.newH = 0; app.activeInput = ActiveInput::NewHeight; }
                        if (pointInRect(mx, my, {modX + 220, modY + 136, 26, 22})) app.newH = std::max(1, app.newH - 1);
                        if (pointInRect(mx, my, {modX + 250, modY + 136, 26, 22})) app.newH = std::min(1024, app.newH + 1);

                        if (pointInRect(mx, my, {modX + 135, modY + 166, 80, 22})) { app.newFps = 0; app.activeInput = ActiveInput::NewFps; }
                        if (pointInRect(mx, my, {modX + 220, modY + 166, 26, 22})) app.newFps = std::max(1, app.newFps - 1);
                        if (pointInRect(mx, my, {modX + 250, modY + 166, 26, 22})) app.newFps = std::min(120, app.newFps + 1);

                        if (pointInRect(mx, my, {modX + 220, modY + 196, 26, 22})) app.newFramesCount = std::max(1, app.newFramesCount - 1);
                        if (pointInRect(mx, my, {modX + 250, modY + 196, 26, 22})) app.newFramesCount = std::min(64, app.newFramesCount + 1);

                        if (pointInRect(mx, my, {modX + 220, modY + 226, 26, 22})) app.newLayersCount = std::max(1, app.newLayersCount - 1);
                        if (pointInRect(mx, my, {modX + 250, modY + 226, 26, 22})) app.newLayersCount = std::min(16, app.newLayersCount + 1);

                        SDL_Rect createBtn = {modX + mw - 210, modY + mh - 36, 95, 24};
                        SDL_Rect cancelBtn = {modX + mw - 105, modY + mh - 36, 90, 24};
                        if (pointInRect(mx, my, createBtn)) {
                            app.initProject(app.newW, app.newH, app.newFps, app.newFramesCount, app.newLayersCount);
                            app.statusMsg = "CREATED CUSTOM CANVAS: " + std::to_string(app.canvasW) + "X" + std::to_string(app.canvasH);
                            app.activeModal = ModalType::None;
                        } else if (pointInRect(mx, my, cancelBtn)) {
                            app.activeModal = ModalType::None;
                        }
                    } else if (app.activeModal == ModalType::SaveExport) {
                        if (pointInRect(mx, my, {modX + 135, modY + 42, 340, 22})) app.activeInput = ActiveInput::ProjectName;
                        if (pointInRect(mx, my, {modX + 135, modY + 72, 265, 22})) app.activeInput = ActiveInput::SaveDir;
                        if (pointInRect(mx, my, {modX + 405, modY + 72, 70, 22})) {
                            app.browserPickFileMode = false;
                            app.browserCurrentDir = PxfFormat::expandHomePath(app.saveDirectory);
                            app.refreshBrowserEntries();
                            app.activeModal = ModalType::FileBrowser;
                            continue;
                        }
                        if (pointInRect(mx, my, {modX + 135, modY + 108, 28, 20})) app.exportCols = std::max(1, app.exportCols - 1);
                        if (pointInRect(mx, my, {modX + 205, modY + 108, 28, 20})) app.exportCols = std::min(32, app.exportCols + 1);
                        if (pointInRect(mx, my, {modX + 345, modY + 108, 28, 20})) app.exportPadding = std::max(0, app.exportPadding - 1);
                        if (pointInRect(mx, my, {modX + 415, modY + 108, 28, 20})) app.exportPadding = std::min(32, app.exportPadding + 1);

                        SDL_Rect savePxfBtn = {modX + 20, modY + mh - 36, 150, 24};
                        SDL_Rect expPngBtn  = {modX + 180, modY + mh - 36, 195, 24};
                        SDL_Rect closeM     = {modX + mw - 105, modY + mh - 36, 90, 24};
                        if (pointInRect(mx, my, savePxfBtn)) {
                            std::string fullPxf = PxfFormat::expandHomePath(app.saveDirectory) + "/" + app.projectName;
                            if (PxfFormat::savePxfProject(fullPxf, app.projectName, app.canvasW, app.canvasH, app.fps, app.layers, app.frames, app.palette, app.colorPatterns))
                                app.statusMsg = "SAVED PXF: " + fullPxf;
                            else
                                app.statusMsg = "ERROR SAVING PXF TO: " + fullPxf;
                            app.activeModal = ModalType::None;
                        } else if (pointInRect(mx, my, expPngBtn)) {
                            std::string baseDir = PxfFormat::expandHomePath(app.saveDirectory);
                            std::string pngOut = baseDir + "/" + app.projectName + "_sheet.png";
                            std::string jsonOut = baseDir + "/" + app.projectName + "_sheet.json";
                            if (PxfFormat::exportSpritesheetAndMeta(pngOut, jsonOut, app.canvasW, app.canvasH, app.exportCols, app.exportPadding, app.layers, app.frames))
                                app.statusMsg = "EXPORTED SHEET: " + pngOut;
                            else
                                app.statusMsg = "ERROR EXPORTING SHEET";
                            app.activeModal = ModalType::None;
                        } else if (pointInRect(mx, my, closeM)) {
                            app.activeModal = ModalType::None;
                        }
                    } else if (app.activeModal == ModalType::FileBrowser) {
                        // Interactive File & Folder Browser
                        int listY = modY + 68;
                        for (int i = 0; i < 10; ++i) {
                            int idx = app.browserScroll + i;
                            if (idx >= static_cast<int>(app.browserEntries.size())) break;
                            SDL_Rect rowR = {modX + 18, listY + i * 24, mw - 36, 22};
                            if (pointInRect(mx, my, rowR)) {
                                const auto& item = app.browserEntries[static_cast<size_t>(idx)];
                                if (item.isDirectory) {
                                    app.browserCurrentDir = item.fullPath;
                                    app.browserScroll = 0;
                                    app.refreshBrowserEntries();
                                } else if (app.browserPickFileMode) {
                                    if (PxfFormat::loadPxfProject(item.fullPath, app.projectName, app.canvasW, app.canvasH, app.fps, app.layers, app.frames, app.palette, app.colorPatterns)) {
                                        app.saveDirectory = app.browserCurrentDir;
                                        app.activeLayer = 0;
                                        app.activeFrame = 0;
                                        app.statusMsg = "LOADED PROJECT: " + item.fullPath;
                                        app.activeModal = ModalType::None;
                                    }
                                }
                                break;
                            }
                        }
                        // Use This Folder button (when picking save directory)
                        SDL_Rect useDirBtn = {modX + 18, modY + mh - 36, 175, 24};
                        SDL_Rect mkDirBtn  = {modX + 200, modY + mh - 36, 155, 24};
                        SDL_Rect cancelB   = {modX + mw - 105, modY + mh - 36, 90, 24};
                        if (!app.browserPickFileMode && pointInRect(mx, my, useDirBtn)) {
                            app.saveDirectory = app.browserCurrentDir;
                            app.statusMsg = "SELECTED FOLDER: " + app.saveDirectory;
                            app.activeModal = ModalType::SaveExport;
                        } else if (pointInRect(mx, my, mkDirBtn)) {
                            std::string newSub = app.browserCurrentDir + "/pixelforge_work";
                            PxfFormat::ensureParentDirectory(newSub + "/dummy");
                            app.browserCurrentDir = newSub;
                            app.refreshBrowserEntries();
                        } else if (pointInRect(mx, my, cancelB)) {
                            app.activeModal = ModalType::None;
                        }
                    } else if (app.activeModal == ModalType::RenameItem) {
                        if (pointInRect(mx, my, {modX + 20, modY + 60, mw - 40, 24})) app.activeInput = ActiveInput::RenameText;
                        SDL_Rect okBtn = {modX + mw - 200, modY + mh - 36, 85, 24};
                        if (pointInRect(mx, my, okBtn)) {
                            if (app.renamingFrame && app.renameTargetIdx < static_cast<int>(app.frames.size()))
                                app.frames[static_cast<size_t>(app.renameTargetIdx)].name = app.renameBuffer;
                            else if (!app.renamingFrame && app.renameTargetIdx < static_cast<int>(app.layers.size()))
                                app.layers[static_cast<size_t>(app.renameTargetIdx)].name = app.renameBuffer;
                            app.activeModal = ModalType::None;
                        }
                    } else if (app.activeModal == ModalType::About) {
                        app.activeModal = ModalType::None;
                    }
                    continue;
                }

                // 2. Open Menu Dropdown Dispatch
                if (app.openMenuId != -1) {
                    int menuX = 6 + app.openMenuId * 58;
                    int itemCount = (app.openMenuId == 1) ? 14 : 6;
                    SDL_Rect dropRect = {menuX, 46, 195, itemCount * 20 + 6};
                    if (pointInRect(mx, my, dropRect)) {
                        int idx = (my - 49) / 20;
                        if (app.openMenuId == 0) { // FILE
                            if (idx == 0) {
                                app.newW = app.canvasW; app.newH = app.canvasH; app.newFps = app.fps;
                                app.activeModal = ModalType::NewProject;
                            }
                            if (idx == 1) {
                                app.browserPickFileMode = true;
                                app.browserCurrentDir = PxfFormat::expandHomePath(app.saveDirectory);
                                app.refreshBrowserEntries();
                                app.activeModal = ModalType::FileBrowser;
                            }
                            if (idx == 2 || idx == 3) app.activeModal = ModalType::SaveExport;
                            if (idx == 4) {
                                app.browserPickFileMode = false;
                                app.browserCurrentDir = PxfFormat::expandHomePath(app.saveDirectory);
                                app.refreshBrowserEntries();
                                app.activeModal = ModalType::FileBrowser;
                            }
                            if (idx == 5) running = false;
                        } else if (app.openMenuId == 1) { // RICH EDIT MENU (14 PRO ITEMS)
                            if (idx == 0) app.undo();
                            if (idx == 1) app.redo();
                            if (idx == 2) { app.clipboard = app.currentCel(); app.clipW = app.canvasW; app.clipH = app.canvasH; std::fill(app.currentCel().begin(), app.currentCel().end(), 0); app.pushHistory("CUT CEL"); }
                            if (idx == 3) { app.clipboard = app.currentCel(); app.clipW = app.canvasW; app.clipH = app.canvasH; app.statusMsg = "COPIED CEL"; }
                            if (idx == 4 && app.clipboard.size() == app.currentCel().size()) { app.currentCel() = app.clipboard; app.pushHistory("PASTE CEL"); }
                            if (idx == 5) { std::fill(app.currentCel().begin(), app.currentCel().end(), 0); app.pushHistory("CLEAR CEL"); }
                            if (idx == 6) app.invertColors();
                            if (idx == 7) app.desaturateCel();
                            if (idx == 8) app.posterizeCel();
                            if (idx == 9) app.dropShadowCel();
                            if (idx == 10) { app.applyContour(app.currentCel(), app.primaryColor); app.pushHistory("1PX CONTOUR"); }
                            if (idx == 11) app.flipHorizontal();
                            if (idx == 12) app.flipVertical();
                            if (idx == 13) app.wrapShiftCel(1, 1);
                        } else if (app.openMenuId == 2) { // IMAGE
                            if (idx == 0) app.flipHorizontal();
                            if (idx == 1) app.flipVertical();
                            if (idx == 2) app.rotate90CW();
                            if (idx == 3) { app.applyContour(app.currentCel(), app.primaryColor); app.pushHistory("1PX CONTOUR"); }
                            if (idx == 4) app.dropShadowCel();
                            if (idx == 5) app.wrapShiftCel(1, 0);
                        } else if (app.openMenuId == 3) { // LAYER
                            if (idx == 0) {
                                app.layers.push_back({"LAYER_" + std::to_string(app.layers.size() + 1), true, 255});
                                for (auto& f : app.frames) f.layerCels.emplace_back(static_cast<size_t>(app.canvasW * app.canvasH), 0);
                                app.activeLayer = static_cast<int>(app.layers.size()) - 1;
                            }
                            if (idx == 1 && app.layers.size() > 1) {
                                app.layers.erase(app.layers.begin() + app.activeLayer);
                                for (auto& f : app.frames) f.layerCels.erase(f.layerCels.begin() + app.activeLayer);
                                app.activeLayer = std::max(0, app.activeLayer - 1);
                            }
                            if (idx == 2) {
                                app.renamingFrame = false; app.renameTargetIdx = app.activeLayer;
                                app.renameBuffer = app.layers[static_cast<size_t>(app.activeLayer)].name;
                                app.activeModal = ModalType::RenameItem;
                            }
                            if (idx == 3) {
                                app.layers[static_cast<size_t>(app.activeLayer)].visible = !app.layers[static_cast<size_t>(app.activeLayer)].visible;
                            }
                        } else if (app.openMenuId == 4) { // FRAME
                            if (idx == 0) {
                                PxfFormat::FrameData nf = app.frames[static_cast<size_t>(app.activeFrame)];
                                nf.name = "FRM_" + std::to_string(app.frames.size() + 1);
                                app.frames.push_back(nf);
                                app.activeFrame = static_cast<int>(app.frames.size()) - 1;
                            }
                            if (idx == 1 && app.frames.size() > 1) {
                                app.frames.erase(app.frames.begin() + app.activeFrame);
                                app.activeFrame = std::max(0, app.activeFrame - 1);
                            }
                            if (idx == 2) {
                                app.renamingFrame = true; app.renameTargetIdx = app.activeFrame;
                                app.renameBuffer = app.frames[static_cast<size_t>(app.activeFrame)].name;
                                app.activeModal = ModalType::RenameItem;
                            }
                            if (idx == 3) {
                                app.frames[static_cast<size_t>(app.activeFrame)].visible = !app.frames[static_cast<size_t>(app.activeFrame)].visible;
                            }
                            if (idx == 4) app.isPlaying = !app.isPlaying;
                        } else if (app.openMenuId == 5) { // VIEW
                            if (idx == 0) app.showGrid = !app.showGrid;
                            if (idx == 1) app.pixelGrid = !app.pixelGrid;
                            if (idx == 2) app.onionSkin = !app.onionSkin;
                            if (idx == 3) { app.panX = 0; app.panY = 0; app.zoom = std::clamp(380 / std::max(app.canvasW, app.canvasH), 1, 32); }
                        } else if (app.openMenuId == 6) { // HELP
                            app.activeModal = ModalType::About;
                        }
                        app.openMenuId = -1;
                        continue;
                    }
                    app.openMenuId = -1;
                }

                // 3. Top Menu Bar Clicks
                if (my >= 24 && my < 46) {
                    int clickedMenu = (mx - 6) / 58;
                    if (clickedMenu >= 0 && clickedMenu < 7) {
                        app.openMenuId = clickedMenu;
                        continue;
                    }
                }

                // 4. Quick Command & Tool Options Bar (y: 46..72)
                if (my >= 46 && my < 72) {
                    if (pointInRect(mx, my, {6, 49, 44, 20})) { app.newW = app.canvasW; app.newH = app.canvasH; app.activeModal = ModalType::NewProject; }
                    if (pointInRect(mx, my, {52, 49, 46, 20})) {
                        app.browserPickFileMode = true;
                        app.browserCurrentDir = PxfFormat::expandHomePath(app.saveDirectory);
                        app.refreshBrowserEntries();
                        app.activeModal = ModalType::FileBrowser;
                    }
                    if (pointInRect(mx, my, {100, 49, 46, 20})) app.activeModal = ModalType::SaveExport;
                    if (pointInRect(mx, my, {148, 49, 54, 20})) app.activeModal = ModalType::SaveExport;
                    if (pointInRect(mx, my, {208, 49, 44, 20})) app.undo();
                    if (pointInRect(mx, my, {254, 49, 44, 20})) app.redo();
                    if (pointInRect(mx, my, {306, 49, 22, 20})) app.zoom = std::max(1, app.zoom - 1);
                    if (pointInRect(mx, my, {370, 49, 22, 20})) app.zoom = std::min(48, app.zoom + 1);
                    if (pointInRect(mx, my, {396, 49, 42, 20})) { app.panX = 0; app.panY = 0; }
                    if (pointInRect(mx, my, {444, 49, 52, 20})) app.brushSize = (app.brushSize % 6) + 1;
                    if (pointInRect(mx, my, {498, 49, 56, 20})) app.brushShape = (app.brushShape + 1) % 3;
                    if (pointInRect(mx, my, {556, 49, 52, 20})) app.shapeFill = !app.shapeFill;
                    if (pointInRect(mx, my, {610, 49, 52, 20})) app.alphaLock = !app.alphaLock;
                    if (pointInRect(mx, my, {664, 49, 64, 20})) app.ditherPattern = (app.ditherPattern + 1) % 4;
                    if (pointInRect(mx, my, {730, 49, 44, 20})) app.mirrorX = !app.mirrorX;
                    if (pointInRect(mx, my, {776, 49, 44, 20})) app.mirrorY = !app.mirrorY;
                    if (pointInRect(mx, my, {822, 49, 46, 20})) app.showGrid = !app.showGrid;
                    if (pointInRect(mx, my, {870, 49, 52, 20})) app.onionSkin = !app.onionSkin;
                    continue;
                }

                // 5. Left 24-Tool Dock (2 cols x 12 rows)
                if (mx < leftToolsW && my >= topBarsH && my < winH - timelineH - statusH) {
                    int col = (mx - 5) / 26;
                    int row = (my - (topBarsH + 6)) / 24;
                    int idx = row * 2 + col;
                    if (col >= 0 && col < 2 && idx >= 0 && idx < 24) {
                        app.activeTool = static_cast<Tool>(idx);
                        app.statusMsg = std::string("ACTIVE TOOL: ") + TOOL_NAMES[idx];
                    }
                    continue;
                }

                // 6. Color Palette & Custom Color Patterns Dock
                if (mx >= leftToolsW && mx < leftToolsW + paletteW && my >= topBarsH && my < winH - timelineH - statusH) {
                    int gx = mx - (leftToolsW + 10);
                    int gy = my - (topBarsH + 24);
                    if (gx >= 0 && gy >= 0) {
                        int c = gx / 20;
                        int r = gy / 20;
                        int idx = r * 8 + c;
                        if (c < 8 && idx >= 0 && idx < static_cast<int>(app.palette.size())) {
                            if (ev.button.button == SDL_BUTTON_LEFT) app.primaryColor = app.palette[static_cast<size_t>(idx)];
                            else app.secondaryColor = app.palette[static_cast<size_t>(idx)];
                        }
                    }
                    // "+ ADD SWATCH" Button
                    int swRows = (static_cast<int>(app.palette.size()) + 7) / 8;
                    int addSwY = topBarsH + 28 + swRows * 20;
                    if (pointInRect(mx, my, {leftToolsW + 10, addSwY, paletteW - 20, 20})) {
                        app.palette.push_back(app.primaryColor);
                        app.statusMsg = "ADDED FOREGROUND TO SWATCHES";
                    }
                    // Custom Color Patterns selector & "+ PIN TO PATTERN"
                    int patY = addSwY + 52;
                    if (pointInRect(mx, my, {leftToolsW + 10, patY, 22, 18})) {
                        app.activePatternIdx = (app.activePatternIdx + static_cast<int>(app.colorPatterns.size()) - 1) % static_cast<int>(app.colorPatterns.size());
                    }
                    if (pointInRect(mx, my, {leftToolsW + paletteW - 32, patY, 22, 18})) {
                        app.activePatternIdx = (app.activePatternIdx + 1) % static_cast<int>(app.colorPatterns.size());
                    }
                    // Click on pattern swatches
                    int patSwY = patY + 22;
                    auto& curPat = app.colorPatterns[static_cast<size_t>(app.activePatternIdx)];
                    for (size_t pi = 0; pi < curPat.colors.size(); ++pi) {
                        SDL_Rect pr = {leftToolsW + 10 + static_cast<int>(pi % 6) * 26, patSwY + static_cast<int>(pi / 6) * 22, 24, 20};
                        if (pointInRect(mx, my, pr)) {
                            if (ev.button.button == SDL_BUTTON_LEFT) app.primaryColor = curPat.colors[pi];
                            else app.secondaryColor = curPat.colors[pi];
                        }
                    }
                    int pinY = patSwY + 48;
                    if (pointInRect(mx, my, {leftToolsW + 10, pinY, paletteW - 20, 20})) {
                        curPat.colors.push_back(app.primaryColor);
                        app.statusMsg = "PINNED COLOR TO PATTERN: " + curPat.name;
                    }
                    continue;
                }

                // 7. Right Dock (Navigator, History, Layers)
                if (mx >= winW - rightDockW && my >= topBarsH && my < winH - timelineH - statusH) {
                    int rx = winW - rightDockW;
                    SDL_Rect navBox = {rx + 10, topBarsH + 22, rightDockW - 20, 110};
                    if (pointInRect(mx, my, navBox)) {
                        float nx = static_cast<float>(mx - (navBox.x + navBox.w / 2)) / static_cast<float>(navBox.w);
                        float ny = static_cast<float>(my - (navBox.y + navBox.h / 2)) / static_cast<float>(navBox.h);
                        app.panX = static_cast<int>(-nx * drawW);
                        app.panY = static_cast<int>(-ny * drawH);
                        continue;
                    }
                    int histY = topBarsH + 142;
                    for (int hi = 0; hi < static_cast<int>(app.history.size()) && hi < 5; ++hi) {
                        int realIdx = std::max(0, static_cast<int>(app.history.size()) - 5) + hi;
                        SDL_Rect hr = {rx + 10, histY + 20 + hi * 17, rightDockW - 20, 16};
                        if (pointInRect(mx, my, hr)) {
                            app.historyIndex = realIdx;
                            app.currentCel() = app.history[static_cast<size_t>(realIdx)].celBackup;
                            continue;
                        }
                    }
                    int layY = topBarsH + 260;
                    if (pointInRect(mx, my, {rx + 10, layY + 20, 52, 20})) {
                        app.layers.push_back({"LAYER_" + std::to_string(app.layers.size() + 1), true, 255});
                        for (auto& f : app.frames) f.layerCels.emplace_back(static_cast<size_t>(app.canvasW * app.canvasH), 0);
                        app.activeLayer = static_cast<int>(app.layers.size()) - 1;
                    }
                    if (pointInRect(mx, my, {rx + 66, layY + 20, 52, 20})) {
                        app.renamingFrame = false; app.renameTargetIdx = app.activeLayer;
                        app.renameBuffer = app.layers[static_cast<size_t>(app.activeLayer)].name;
                        app.activeModal = ModalType::RenameItem;
                    }
                    if (pointInRect(mx, my, {rx + 122, layY + 20, 52, 20}) && app.layers.size() > 1) {
                        app.layers.erase(app.layers.begin() + app.activeLayer);
                        for (auto& f : app.frames) f.layerCels.erase(f.layerCels.begin() + app.activeLayer);
                        app.activeLayer = std::max(0, app.activeLayer - 1);
                    }
                    for (int li = 0; li < static_cast<int>(app.layers.size()); ++li) {
                        SDL_Rect lr = {rx + 10, layY + 46 + li * 26, rightDockW - 20, 24};
                        if (pointInRect(mx, my, lr)) {
                            if (mx < lr.x + 22) app.layers[static_cast<size_t>(li)].visible = !app.layers[static_cast<size_t>(li)].visible;
                            else app.activeLayer = li;
                        }
                    }
                    continue;
                }

                // 8. Bottom Animation Timeline (with Per-Frame Visibility & Horizontal Scrollbar)
                int timeY = winH - timelineH - statusH;
                if (my >= timeY && my < winH - statusH) {
                    if (pointInRect(mx, my, {10, timeY + 22, 50, 20})) app.isPlaying = !app.isPlaying;
                    if (pointInRect(mx, my, {64, timeY + 22, 58, 20})) {
                        PxfFormat::FrameData nf = app.frames[static_cast<size_t>(app.activeFrame)];
                        nf.name = "FRM_" + std::to_string(app.frames.size() + 1);
                        app.frames.push_back(nf);
                        app.activeFrame = static_cast<int>(app.frames.size()) - 1;
                    }
                    if (pointInRect(mx, my, {126, timeY + 22, 56, 20})) {
                        app.renamingFrame = true; app.renameTargetIdx = app.activeFrame;
                        app.renameBuffer = app.frames[static_cast<size_t>(app.activeFrame)].name;
                        app.activeModal = ModalType::RenameItem;
                    }
                    if (pointInRect(mx, my, {186, timeY + 22, 48, 20}) && app.frames.size() > 1) {
                        app.frames.erase(app.frames.begin() + app.activeFrame);
                        app.activeFrame = std::max(0, app.activeFrame - 1);
                    }

                    // Horizontal Scrollbar at bottom of timeline
                    int sbY = timeY + timelineH - 20;
                    SDL_Rect sbLeftBtn  = {140, sbY, 20, 16};
                    SDL_Rect sbRightBtn = {winW - 28, sbY, 20, 16};
                    SDL_Rect sbTrack    = {160, sbY, winW - 188, 16};
                    if (pointInRect(mx, my, sbLeftBtn)) {
                        app.timelineScrollX = std::max(0, app.timelineScrollX - 1);
                        continue;
                    }
                    if (pointInRect(mx, my, sbRightBtn)) {
                        app.timelineScrollX = std::min(std::max(0, static_cast<int>(app.frames.size()) - 1), app.timelineScrollX + 1);
                        continue;
                    }
                    if (pointInRect(mx, my, sbTrack)) {
                        app.draggingTimelineScroll = true;
                        float ratio = static_cast<float>(mx - sbTrack.x) / static_cast<float>(std::max(1, sbTrack.w));
                        app.timelineScrollX = std::clamp(static_cast<int>(ratio * app.frames.size()), 0, std::max(0, static_cast<int>(app.frames.size()) - 1));
                        continue;
                    }

                    // Frame headers (with per-frame visibility toggle!) & Cels
                    int startX = 140;
                    int maxVisibleCols = std::max(1, (winW - startX - 24) / 74);
                    for (int vi = 0; vi < maxVisibleCols; ++vi) {
                        int fi = app.timelineScrollX + vi;
                        if (fi >= static_cast<int>(app.frames.size())) break;
                        int fx = startX + vi * 74;
                        SDL_Rect visBtn = {fx + 2, timeY + 48, 16, 18};
                        SDL_Rect hdrR   = {fx, timeY + 46, 70, 22};
                        if (pointInRect(mx, my, visBtn)) {
                            app.frames[static_cast<size_t>(fi)].visible = !app.frames[static_cast<size_t>(fi)].visible;
                            app.statusMsg = std::string("FRAME ") + app.frames[static_cast<size_t>(fi)].name +
                                (app.frames[static_cast<size_t>(fi)].visible ? " VISIBLE" : " HIDDEN");
                            break;
                        }
                        if (pointInRect(mx, my, hdrR)) {
                            app.activeFrame = fi;
                        }
                        for (int li = 0; li < static_cast<int>(app.layers.size()) && li < 3; ++li) {
                            SDL_Rect celR = {fx, timeY + 72 + li * 26, 70, 24};
                            if (pointInRect(mx, my, celR)) {
                                app.activeFrame = fi;
                                app.activeLayer = li;
                            }
                        }
                    }
                    continue;
                }

                // 9. Center Canvas Viewport Interaction
                if (pointInRect(mx, my, viewportRect)) {
                    if (ev.button.button == SDL_BUTTON_MIDDLE || app.activeTool == Tool::Hand) {
                        app.isPanning = true;
                        app.dragStartX = mx;
                        app.dragStartY = my;
                        app.panStartX = app.panX;
                        app.panStartY = app.panY;
                        continue;
                    }
                    if (app.activeTool == Tool::Zoom) {
                        if (ev.button.button == SDL_BUTTON_LEFT) app.zoom = std::min(48, app.zoom + 2);
                        else app.zoom = std::max(1, app.zoom - 2);
                        continue;
                    }

                    int cx = (mx - canvasOriginX) / app.zoom;
                    int cy = (my - canvasOriginY) / app.zoom;
                    if (cx >= 0 && cx < app.canvasW && cy >= 0 && cy < app.canvasH) {
                        app.isDrawing = true;
                        app.dragStartX = cx;
                        app.dragStartY = cy;
                        app.strokeSnapshot = app.currentCel();
                        uint32_t col = (ev.button.button == SDL_BUTTON_RIGHT) ? app.secondaryColor : app.primaryColor;

                        switch (app.activeTool) {
                            case Tool::Pencil:
                            case Tool::PixelPerfect:
                                app.stampPixel(app.currentCel(), cx, cy, col);
                                break;
                            case Tool::Eraser:
                                app.stampPixel(app.currentCel(), cx, cy, 0);
                                break;
                            case Tool::Picker: {
                                uint32_t sampled = app.currentCel()[static_cast<size_t>(cy * app.canvasW + cx)];
                                if ((sampled & 0xFF) != 0) app.primaryColor = sampled;
                                app.isDrawing = false;
                                break;
                            }
                            case Tool::Bucket:
                                app.floodFill(app.currentCel(), cx, cy, col);
                                app.pushHistory("FLOOD FILL");
                                app.isDrawing = false;
                                break;
                            case Tool::Replace: {
                                uint32_t target = app.currentCel()[static_cast<size_t>(cy * app.canvasW + cx)];
                                for (uint32_t& px : app.currentCel()) if (px == target) px = col;
                                app.pushHistory("REPLACE COLOR");
                                app.isDrawing = false;
                                break;
                            }
                            case Tool::Contour:
                                app.applyContour(app.currentCel(), col);
                                app.pushHistory("1PX CONTOUR");
                                app.isDrawing = false;
                                break;
                            case Tool::Smudge:
                                app.smudgeCarry = app.currentCel()[static_cast<size_t>(cy * app.canvasW + cx)];
                                break;
                            default:
                                break;
                        }
                    }
                }
            }

            if (ev.type == SDL_MOUSEMOTION) {
                int mx = ev.motion.x, my = ev.motion.y;
                if (app.draggingTimelineScroll) {
                    int timeY = winH - timelineH - statusH;
                    int sbY = timeY + timelineH - 20;
                    SDL_Rect sbTrack = {160, sbY, winW - 188, 16};
                    float ratio = static_cast<float>(mx - sbTrack.x) / static_cast<float>(std::max(1, sbTrack.w));
                    app.timelineScrollX = std::clamp(static_cast<int>(ratio * app.frames.size()), 0, std::max(0, static_cast<int>(app.frames.size()) - 1));
                    continue;
                }
                if (app.isPanning) {
                    app.panX = app.panStartX + (mx - app.dragStartX);
                    app.panY = app.panStartY + (my - app.dragStartY);
                    continue;
                }
                int cx = (mx - canvasOriginX) / app.zoom;
                int cy = (my - canvasOriginY) / app.zoom;
                app.hoverCanvasX = (cx >= 0 && cx < app.canvasW) ? cx : -1;
                app.hoverCanvasY = (cy >= 0 && cy < app.canvasH) ? cy : -1;

                if (app.isDrawing) {
                    int clampedX = std::clamp(cx, 0, app.canvasW - 1);
                    int clampedY = std::clamp(cy, 0, app.canvasH - 1);
                    uint32_t col = (ev.motion.state & SDL_BUTTON_RMASK) ? app.secondaryColor : app.primaryColor;

                    switch (app.activeTool) {
                        case Tool::Pencil:
                        case Tool::PixelPerfect:
                            app.drawLine(app.currentCel(), app.dragStartX, app.dragStartY, clampedX, clampedY, col);
                            app.dragStartX = clampedX; app.dragStartY = clampedY;
                            break;
                        case Tool::Eraser:
                            app.drawLine(app.currentCel(), app.dragStartX, app.dragStartY, clampedX, clampedY, 0);
                            app.dragStartX = clampedX; app.dragStartY = clampedY;
                            break;
                        case Tool::Spray:
                            for (int i = 0; i < 5; ++i) {
                                int ox = (std::rand() % 7) - 3;
                                int oy = (std::rand() % 7) - 3;
                                app.stampPixel(app.currentCel(), clampedX + ox, clampedY + oy, col);
                            }
                            break;
                        case Tool::Jumble: {
                            int ox = clampedX + ((std::rand() % 3) - 1);
                            int oy = clampedY + ((std::rand() % 3) - 1);
                            if (ox >= 0 && ox < app.canvasW && oy >= 0 && oy < app.canvasH) {
                                std::swap(app.currentCel()[static_cast<size_t>(clampedY * app.canvasW + clampedX)],
                                          app.currentCel()[static_cast<size_t>(oy * app.canvasW + ox)]);
                            }
                            break;
                        }
                        case Tool::Noise: {
                            int jit = (std::rand() % 51) - 25;
                            app.shadePixel(app.currentCel(), clampedX, clampedY, jit);
                            break;
                        }
                        case Tool::Smudge: {
                            uint32_t dst = app.currentCel()[static_cast<size_t>(clampedY * app.canvasW + clampedX)];
                            if ((app.smudgeCarry & 0xFF) != 0 && (dst & 0xFF) != 0) {
                                uint8_t r = static_cast<uint8_t>((((app.smudgeCarry >> 24) & 0xFF) + ((dst >> 24) & 0xFF)) / 2);
                                uint8_t g = static_cast<uint8_t>((((app.smudgeCarry >> 16) & 0xFF) + ((dst >> 16) & 0xFF)) / 2);
                                uint8_t b = static_cast<uint8_t>((((app.smudgeCarry >> 8) & 0xFF) + ((dst >> 8) & 0xFF)) / 2);
                                uint32_t mixed = (static_cast<uint32_t>(r) << 24) | (static_cast<uint32_t>(g) << 16) | (static_cast<uint32_t>(b) << 8) | 0xFF;
                                app.currentCel()[static_cast<size_t>(clampedY * app.canvasW + clampedX)] = mixed;
                                app.smudgeCarry = mixed;
                            }
                            break;
                        }
                        case Tool::Dither: {
                            bool hit = ((clampedX + clampedY) % 2 == 0);
                            if (app.ditherPattern == 2) hit = (clampedX % 2 == 0);
                            if (app.ditherPattern == 3) hit = (clampedY % 2 == 0);
                            if (hit) app.stampPixel(app.currentCel(), clampedX, clampedY, col);
                            break;
                        }
                        case Tool::Shading:
                            app.shadePixel(app.currentCel(), clampedX, clampedY, (ev.motion.state & SDL_BUTTON_RMASK) ? -14 : 14);
                            break;
                        case Tool::Line:
                            app.currentCel() = app.strokeSnapshot;
                            app.drawLine(app.currentCel(), app.dragStartX, app.dragStartY, clampedX, clampedY, col);
                            break;
                        case Tool::Curve:
                            app.currentCel() = app.strokeSnapshot;
                            app.drawCurve(app.currentCel(), app.dragStartX, app.dragStartY, clampedX, clampedY, col);
                            break;
                        case Tool::Rect:
                            app.currentCel() = app.strokeSnapshot;
                            app.drawRectShape(app.currentCel(), app.dragStartX, app.dragStartY, clampedX, clampedY, col);
                            break;
                        case Tool::Ellipse:
                            app.currentCel() = app.strokeSnapshot;
                            app.drawEllipseShape(app.currentCel(), app.dragStartX, app.dragStartY, clampedX, clampedY, col);
                            break;
                        case Tool::Diamond:
                            app.currentCel() = app.strokeSnapshot;
                            app.drawDiamondShape(app.currentCel(), app.dragStartX, app.dragStartY, clampedX, clampedY, col);
                            break;
                        case Tool::Gradient:
                            app.currentCel() = app.strokeSnapshot;
                            app.drawGradient(app.currentCel(), app.dragStartX, app.dragStartY, clampedX, clampedY, app.primaryColor, app.secondaryColor);
                            break;
                        case Tool::Marquee:
                            app.hasSelection = true;
                            app.selectionRect = {
                                std::min(app.dragStartX, clampedX),
                                std::min(app.dragStartY, clampedY),
                                std::abs(clampedX - app.dragStartX) + 1,
                                std::abs(clampedY - app.dragStartY) + 1
                            };
                            break;
                        default:
                            break;
                    }
                }
            }

            if (ev.type == SDL_MOUSEBUTTONUP) {
                app.isPanning = false;
                app.draggingTimelineScroll = false;
                if (app.isDrawing) {
                    app.isDrawing = false;
                    app.pushHistory(TOOL_NAMES[static_cast<int>(app.activeTool)]);
                }
            }
        }

        // Playback Ticker (skips hidden frames!)
        uint32_t now = SDL_GetTicks();
        if (app.isPlaying) {
            uint32_t frameDur = static_cast<uint32_t>(std::max(20, app.frames[static_cast<size_t>(app.activeFrame)].durationMs));
            if (now - app.lastTick >= frameDur) {
                for (size_t step = 1; step <= app.frames.size(); ++step) {
                    int candidate = (app.activeFrame + static_cast<int>(step)) % static_cast<int>(app.frames.size());
                    if (app.frames[static_cast<size_t>(candidate)].visible) {
                        app.activeFrame = candidate;
                        break;
                    }
                }
                app.lastTick = now;
            }
        }

        // ====================================================================
        // RENDER UI
        // ====================================================================
        fillRect(ren, 0, 0, winW, winH, BG_FACE);

        // 1. Titlebar with functional Minimize (_), Maximize (□), Close (X)
        drawTitleBarGradient(ren, 2, 2, winW - 4, 20);
        drawText(ren, 8, 8, "PIXELFORGE v3.0 - PIXEL ART & SPRITESHEET STUDIO BY DRUG_CAT [" + app.projectName + "]", TEXT_WHITE, 1);
        drawButton(ren, {winW - 60, 4, 18, 16}, "_");
        drawButton(ren, {winW - 40, 4, 18, 16}, "O");
        drawButton(ren, {winW - 20, 4, 18, 16}, "X");

        // 2. Top Menu Bar
        drawRaisedPanel(ren, 2, 24, winW - 4, 22);
        const char* menus[7] = {"FILE", "EDIT", "IMAGE", "LAYER", "FRAME", "VIEW", "HELP"};
        for (int i = 0; i < 7; ++i) {
            SDL_Rect mr = {6 + i * 58, 26, 54, 18};
            if (app.openMenuId == i) drawSunkenPanel(ren, mr.x, mr.y, mr.w, mr.h, BG_LIGHT);
            drawText(ren, mr.x + 8, mr.y + 5, menus[i], TEXT_BLACK, 1);
        }

        // 3. Command & Tool Options Bar
        const char* shapeNames[3] = {"SQR", "CIR", "DIA"};
        const char* ditherNames[4] = {"BAYER", "CHECK", "VERT", "HORZ"};
        drawRaisedPanel(ren, 2, 46, winW - 4, 26);
        drawButton(ren, {6, 49, 44, 20}, "NEW");
        drawButton(ren, {52, 49, 46, 20}, "OPEN");
        drawButton(ren, {100, 49, 46, 20}, "SAVE");
        drawButton(ren, {148, 49, 54, 20}, "EXPORT");
        drawButton(ren, {208, 49, 44, 20}, "UNDO");
        drawButton(ren, {254, 49, 44, 20}, "REDO");
        drawButton(ren, {306, 49, 22, 20}, "-");
        drawSunkenPanel(ren, 330, 49, 38, 20, TEXT_WHITE);
        drawText(ren, 336, 55, std::to_string(app.zoom) + "X", TEXT_BLACK, 1);
        drawButton(ren, {370, 49, 22, 20}, "+");
        drawButton(ren, {396, 49, 42, 20}, "FIT");
        drawButton(ren, {444, 49, 52, 20}, "SZ:" + std::to_string(app.brushSize) + "P");
        drawButton(ren, {498, 49, 56, 20}, std::string("TIP:") + shapeNames[app.brushShape]);
        drawButton(ren, {556, 49, 52, 20}, app.shapeFill ? "FILL:Y" : "FILL:N", app.shapeFill);
        drawButton(ren, {610, 49, 52, 20}, app.alphaLock ? "ALOCK" : "FREE", app.alphaLock);
        drawButton(ren, {664, 49, 64, 20}, ditherNames[app.ditherPattern]);
        drawButton(ren, {730, 49, 44, 20}, "MIR-X", app.mirrorX);
        drawButton(ren, {776, 49, 44, 20}, "MIR-Y", app.mirrorY);
        drawButton(ren, {822, 49, 46, 20}, "GRID", app.showGrid);
        drawButton(ren, {870, 49, 52, 20}, "ONION", app.onionSkin);

        // 4. Left 24-Tool Dock
        int mainAreaH = winH - topBarsH - timelineH - statusH;
        drawRaisedPanel(ren, 2, topBarsH, leftToolsW - 2, mainAreaH);
        for (int i = 0; i < 24; ++i) {
            int col = i % 2;
            int row = i / 2;
            SDL_Rect tr = {5 + col * 26, topBarsH + 6 + row * 24, 24, 22};
            bool active = (static_cast<int>(app.activeTool) == i);
            if (active) drawSunkenPanel(ren, tr.x, tr.y, tr.w, tr.h, BG_LIGHT);
            else drawRaisedPanel(ren, tr.x, tr.y, tr.w, tr.h, BG_FACE);
            drawToolIcon(ren, tr.x + 4, tr.y + 3, i);
        }

        // 5. Color Palette & Custom Color Patterns Dock
        drawRaisedPanel(ren, leftToolsW, topBarsH, paletteW, mainAreaH);
        drawTitleBarGradient(ren, leftToolsW + 4, topBarsH + 4, paletteW - 8, 16);
        drawText(ren, leftToolsW + 8, topBarsH + 8, "SWATCHES & PATTERNS", TEXT_WHITE, 1);

        for (int i = 0; i < static_cast<int>(app.palette.size()); ++i) {
            int c = i % 8;
            int r = i / 8;
            int sx = leftToolsW + 10 + c * 20;
            int sy = topBarsH + 24 + r * 20;
            drawSunkenPanel(ren, sx, sy, 18, 18, unpackColor(app.palette[static_cast<size_t>(i)]));
        }
        int swRows = (static_cast<int>(app.palette.size()) + 7) / 8;
        int addSwY = topBarsH + 28 + swRows * 20;
        drawButton(ren, {leftToolsW + 10, addSwY, paletteW - 20, 20}, "+ ADD SWATCH");

        // Custom Color Patterns Box
        int patHeaderY = addSwY + 32;
        drawTitleBarGradient(ren, leftToolsW + 4, patHeaderY, paletteW - 8, 16);
        drawText(ren, leftToolsW + 8, patHeaderY + 4, "DESIGN COLOR PATTERN", TEXT_WHITE, 1);

        int patY = addSwY + 52;
        const auto& curPat = app.colorPatterns[static_cast<size_t>(app.activePatternIdx)];
        drawButton(ren, {leftToolsW + 10, patY, 22, 18}, "<");
        drawSunkenPanel(ren, leftToolsW + 34, patY, paletteW - 68, 18, TEXT_WHITE);
        drawText(ren, leftToolsW + 40, patY + 5, curPat.name.substr(0, 12), TEXT_BLACK, 1);
        drawButton(ren, {leftToolsW + paletteW - 32, patY, 22, 18}, ">");

        int patSwY = patY + 22;
        for (size_t pi = 0; pi < curPat.colors.size() && pi < 12; ++pi) {
            int px = leftToolsW + 10 + static_cast<int>(pi % 6) * 26;
            int py = patSwY + static_cast<int>(pi / 6) * 22;
            drawSunkenPanel(ren, px, py, 24, 20, unpackColor(curPat.colors[pi]));
        }
        int pinY = patSwY + 48;
        drawButton(ren, {leftToolsW + 10, pinY, paletteW - 20, 20}, "+ PIN TO PATTERN");

        // Active FG / BG Color Readout
        int fgY = pinY + 26;
        drawSunkenPanel(ren, leftToolsW + 10, fgY, 36, 36, unpackColor(app.primaryColor));
        drawSunkenPanel(ren, leftToolsW + 52, fgY + 8, 28, 28, unpackColor(app.secondaryColor));
        drawText(ren, leftToolsW + 86, fgY + 6, "FG/BG", TEXT_BLACK, 1);
        drawText(ren, leftToolsW + 86, fgY + 18, TOOL_NAMES[static_cast<int>(app.activeTool)], TITLE_NAVY, 1);

        // 6. Center Canvas Viewport (STRICT CLIPPING via SDL_RenderSetClipRect)
        drawSunkenPanel(ren, viewportRect.x, viewportRect.y, viewportRect.w, viewportRect.h, WORKSPACE_DARK);
        SDL_Rect innerClip = {viewportRect.x + 2, viewportRect.y + 2, viewportRect.w - 4, viewportRect.h - 4};
        SDL_RenderSetClipRect(ren, &innerClip);

        for (int y = 0; y < app.canvasH; ++y) {
            for (int x = 0; x < app.canvasW; ++x) {
                int px = canvasOriginX + x * app.zoom;
                int py = canvasOriginY + y * app.zoom;
                if (px + app.zoom < innerClip.x || px > innerClip.x + innerClip.w ||
                    py + app.zoom < innerClip.y || py > innerClip.y + innerClip.h) continue;

                Color chk = ((x + y) % 2 == 0) ? Color{204, 204, 204, 255} : Color{238, 238, 238, 255};
                fillRect(ren, px, py, app.zoom, app.zoom, chk);

                if (app.onionSkin && app.activeFrame > 0) {
                    for (size_t li = 0; li < app.layers.size(); ++li) {
                        if (!app.layers[li].visible) continue;
                        uint32_t prevPx = app.frames[static_cast<size_t>(app.activeFrame - 1)].layerCels[li][static_cast<size_t>(y * app.canvasW + x)];
                        if ((prevPx & 0xFF) != 0) {
                            Color oc = unpackColor(prevPx);
                            oc.a = 65;
                            fillRect(ren, px, py, app.zoom, app.zoom, oc);
                        }
                    }
                }

                for (size_t li = 0; li < app.layers.size(); ++li) {
                    if (!app.layers[li].visible) continue;
                    uint32_t col = app.frames[static_cast<size_t>(app.activeFrame)].layerCels[li][static_cast<size_t>(y * app.canvasW + x)];
                    if ((col & 0xFF) != 0) fillRect(ren, px, py, app.zoom, app.zoom, unpackColor(col));
                }
            }
        }

        if (app.showGrid && app.pixelGrid && app.zoom >= 6) {
            setColor(ren, {96, 96, 96, 90});
            for (int x = 0; x <= app.canvasW; ++x)
                SDL_RenderDrawLine(ren, canvasOriginX + x * app.zoom, canvasOriginY, canvasOriginX + x * app.zoom, canvasOriginY + drawH);
            for (int y = 0; y <= app.canvasH; ++y)
                SDL_RenderDrawLine(ren, canvasOriginX, canvasOriginY + y * app.zoom, canvasOriginX + drawW, canvasOriginY + y * app.zoom);
        }

        setColor(ren, TEXT_BLACK);
        SDL_Rect canvasBorder = {canvasOriginX - 1, canvasOriginY - 1, drawW + 2, drawH + 2};
        SDL_RenderDrawRect(ren, &canvasBorder);
        SDL_RenderSetClipRect(ren, nullptr);

        // 7. Right Dock (Navigator, History, Layers)
        int rx = winW - rightDockW;
        drawRaisedPanel(ren, rx, topBarsH, rightDockW - 2, mainAreaH);
        drawTitleBarGradient(ren, rx + 4, topBarsH + 4, rightDockW - 10, 16);
        drawText(ren, rx + 8, topBarsH + 8, "NAVIGATOR & PREVIEW", TEXT_WHITE, 1);
        SDL_Rect navBox = {rx + 10, topBarsH + 22, rightDockW - 20, 110};
        drawSunkenPanel(ren, navBox.x, navBox.y, navBox.w, navBox.h, WORKSPACE_DARK);
        int previewScale = std::max(1, std::min((navBox.w - 16) / app.canvasW, (navBox.h - 16) / app.canvasH));
        int pOx = navBox.x + (navBox.w - app.canvasW * previewScale) / 2;
        int pOy = navBox.y + (navBox.h - app.canvasH * previewScale) / 2;
        for (int y = 0; y < app.canvasH; ++y) {
            for (int x = 0; x < app.canvasW; ++x) {
                for (size_t li = 0; li < app.layers.size(); ++li) {
                    if (!app.layers[li].visible) continue;
                    uint32_t col = app.frames[static_cast<size_t>(app.activeFrame)].layerCels[li][static_cast<size_t>(y * app.canvasW + x)];
                    if ((col & 0xFF) != 0) fillRect(ren, pOx + x * previewScale, pOy + y * previewScale, previewScale, previewScale, unpackColor(col));
                }
            }
        }

        int histY = topBarsH + 140;
        drawTitleBarGradient(ren, rx + 4, histY, rightDockW - 10, 16);
        drawText(ren, rx + 8, histY + 4, "HISTORY STACK", TEXT_WHITE, 1);
        for (int hi = 0; hi < static_cast<int>(app.history.size()) && hi < 5; ++hi) {
            int realIdx = std::max(0, static_cast<int>(app.history.size()) - 5) + hi;
            SDL_Rect hr = {rx + 10, histY + 20 + hi * 17, rightDockW - 20, 16};
            bool cur = (realIdx == app.historyIndex);
            fillRect(ren, hr.x, hr.y, hr.w, hr.h, cur ? TITLE_NAVY : BG_LIGHT);
            drawText(ren, hr.x + 4, hr.y + 4, std::to_string(realIdx + 1) + ". " + app.history[static_cast<size_t>(realIdx)].label, cur ? TEXT_WHITE : TEXT_BLACK, 1);
        }

        int layY = topBarsH + 260;
        drawTitleBarGradient(ren, rx + 4, layY, rightDockW - 10, 16);
        drawText(ren, rx + 8, layY + 4, "LAYERS", TEXT_WHITE, 1);
        drawButton(ren, {rx + 10, layY + 20, 52, 20}, "+LAY");
        drawButton(ren, {rx + 66, layY + 20, 52, 20}, "NAME");
        drawButton(ren, {rx + 122, layY + 20, 52, 20}, "-DEL");
        for (int li = 0; li < static_cast<int>(app.layers.size()); ++li) {
            SDL_Rect lr = {rx + 10, layY + 46 + li * 26, rightDockW - 20, 24};
            bool sel = (li == app.activeLayer);
            drawRaisedPanel(ren, lr.x, lr.y, lr.w, lr.h, sel ? BG_LIGHT : BG_FACE);
            drawText(ren, lr.x + 6, lr.y + 8, app.layers[static_cast<size_t>(li)].visible ? "V" : "-", TEXT_BLACK, 1);
            drawSunkenPanel(ren, lr.x + 22, lr.y + 3, 18, 18, WORKSPACE_DARK);
            drawText(ren, lr.x + 46, lr.y + 8, app.layers[static_cast<size_t>(li)].name, sel ? TITLE_NAVY : TEXT_BLACK, 1);
        }

        // 8. Bottom Animation Timeline (with Per-Frame Visibility & Horizontal Scrollbar)
        int timeY = winH - timelineH - statusH;
        drawRaisedPanel(ren, 2, timeY, winW - 4, timelineH);
        drawTitleBarGradient(ren, 6, timeY + 4, winW - 12, 16);
        drawText(ren, 12, timeY + 8, "ANIMATION TIMELINE MATRIX — CLICK [V] ON FRAME HEADER TO TOGGLE VISIBILITY", TEXT_WHITE, 1);

        drawButton(ren, {10, timeY + 22, 50, 20}, app.isPlaying ? "STOP" : "PLAY", app.isPlaying);
        drawButton(ren, {64, timeY + 22, 58, 20}, "+FRAME");
        drawButton(ren, {126, timeY + 22, 56, 20}, "RENAME");
        drawButton(ren, {186, timeY + 22, 48, 20}, "-DEL");
        drawText(ren, 250, timeY + 28, "FRAMES: " + std::to_string(app.activeFrame + 1) + "/" + std::to_string(app.frames.size()), TEXT_BLACK, 1);

        int startX = 140;
        int maxVisibleCols = std::max(1, (winW - startX - 24) / 74);
        for (int vi = 0; vi < maxVisibleCols; ++vi) {
            int fi = app.timelineScrollX + vi;
            if (fi >= static_cast<int>(app.frames.size())) break;
            int fx = startX + vi * 74;
            bool fVis = app.frames[static_cast<size_t>(fi)].visible;
            SDL_Rect hdrR = {fx, timeY + 46, 70, 22};
            drawRaisedPanel(ren, hdrR.x, hdrR.y, hdrR.w, hdrR.h, (fi == app.activeFrame) ? TITLE_NAVY : BG_FACE);
            // Per-Frame Visibility Toggle button inside header
            drawButton(ren, {fx + 2, timeY + 48, 16, 18}, fVis ? "V" : "-", !fVis);
            drawText(ren, hdrR.x + 22, hdrR.y + 7, app.frames[static_cast<size_t>(fi)].name.substr(0, 7), (fi == app.activeFrame) ? TEXT_WHITE : TEXT_BLACK, 1);

            for (int li = 0; li < static_cast<int>(app.layers.size()) && li < 3; ++li) {
                if (vi == 0) drawText(ren, 12, timeY + 79 + li * 26, app.layers[static_cast<size_t>(li)].name.substr(0, 14), TEXT_BLACK, 1);
                SDL_Rect celR = {fx, timeY + 72 + li * 26, 70, 24};
                bool activeCel = (fi == app.activeFrame && li == app.activeLayer);
                drawSunkenPanel(ren, celR.x, celR.y, celR.w, celR.h, activeCel ? BG_LIGHT : WORKSPACE_DARK);
                if (!fVis) {
                    drawText(ren, celR.x + 12, celR.y + 8, "MUTED", BORDER_SHADOW, 1);
                }
            }
        }

        // Classic 3D Horizontal Scrollbar at bottom of timeline
        int sbY = timeY + timelineH - 20;
        drawButton(ren, {140, sbY, 20, 16}, "<");
        SDL_Rect sbTrack = {160, sbY, winW - 188, 16};
        drawSunkenPanel(ren, sbTrack.x, sbTrack.y, sbTrack.w, sbTrack.h, BG_LIGHT);
        int totalFrames = std::max(1, static_cast<int>(app.frames.size()));
        int thumbW = std::max(32, (sbTrack.w * std::min(totalFrames, maxVisibleCols)) / totalFrames);
        int maxThumbOffset = std::max(0, sbTrack.w - thumbW);
        int thumbX = sbTrack.x + (totalFrames > 1 ? (app.timelineScrollX * maxThumbOffset) / (totalFrames - 1) : 0);
        drawRaisedPanel(ren, thumbX, sbY + 1, thumbW, 14, BG_FACE);
        drawButton(ren, {winW - 28, sbY, 20, 16}, ">");

        // 9. Status Bar
        int statY = winH - statusH;
        drawRaisedPanel(ren, 2, statY, winW - 4, statusH - 2);
        drawSunkenPanel(ren, 6, statY + 2, 420, statusH - 6, BG_FACE);
        drawText(ren, 12, statY + 6, app.statusMsg, TEXT_BLACK, 1);
        drawSunkenPanel(ren, 430, statY + 2, 230, statusH - 6, BG_FACE);
        std::string xyStr = (app.hoverCanvasX >= 0)
            ? ("X:" + std::to_string(app.hoverCanvasX) + " Y:" + std::to_string(app.hoverCanvasY))
            : "X:-- Y:--";
        drawText(ren, 438, statY + 6, xyStr + " [" + std::to_string(app.canvasW) + "X" + std::to_string(app.canvasH) + "]", TEXT_BLACK, 1);
        drawSunkenPanel(ren, 664, statY + 2, winW - 670, statusH - 6, BG_FACE);
        drawText(ren, 672, statY + 6, "DIR: " + app.saveDirectory, TITLE_NAVY, 1);

        // 10. Open Dropdown Menu Overlay
        if (app.openMenuId != -1) {
            int menuX = 6 + app.openMenuId * 58;
            static const std::vector<std::vector<std::string>> MENU_ITEMS = {
                {"NEW PROJECT (CTRL+N)", "OPEN PROJECT (CTRL+O)", "SAVE .PXF (CTRL+S)", "EXPORT SPRITESHEET", "BROWSE SAVE FOLDER", "EXIT STUDIO"},
                {"UNDO (CTRL+Z)", "REDO (CTRL+Y)", "CUT CEL (CTRL+X)", "COPY CEL (CTRL+C)", "PASTE CEL (CTRL+V)", "CLEAR CEL (DEL)",
                 "INVERT COLORS", "DESATURATE (GRAY)", "POSTERIZE (4-BIT)", "1PX DROP SHADOW", "1PX CONTOUR OUTLINE",
                 "FLIP HORIZONTAL", "FLIP VERTICAL", "WRAP SHIFT (+1,+1)"},
                {"FLIP HORIZONTAL", "FLIP VERTICAL", "ROTATE 90 CW", "1PX CONTOUR OUTLINE", "1PX DROP SHADOW", "SEAMLESS SHIFT +1X"},
                {"NEW LAYER", "DELETE LAYER", "RENAME LAYER", "TOGGLE VISIBILITY"},
                {"DUPLICATE FRAME", "DELETE FRAME", "RENAME FRAME", "TOGGLE FRAME VISIBLE", "PLAY / PAUSE"},
                {"TOGGLE GRID", "TOGGLE PIXEL GRID", "TOGGLE ONION SKIN", "RESET VIEWPORT"},
                {"ABOUT PIXELFORGE BY DRUG_CAT"}
            };
            const auto& list = MENU_ITEMS[static_cast<size_t>(app.openMenuId)];
            SDL_Rect dropRect = {menuX, 46, 195, static_cast<int>(list.size()) * 20 + 6};
            drawRaisedPanel(ren, dropRect.x, dropRect.y, dropRect.w, dropRect.h, BG_FACE);
            for (size_t i = 0; i < list.size(); ++i) {
                drawText(ren, dropRect.x + 8, dropRect.y + 6 + static_cast<int>(i) * 20, list[i], TEXT_BLACK, 1);
            }
        }

        // 11. Active Modal Dialogs
        if (app.activeModal != ModalType::None) {
            fillRect(ren, 0, 0, winW, winH, {0, 0, 0, 120});
            int mw = 500, mh = 370;
            int modX = (winW - mw) / 2, modY = (winH - mh) / 2;
            drawRaisedPanel(ren, modX, modY, mw, mh, BG_FACE);
            drawTitleBarGradient(ren, modX + 3, modY + 3, mw - 6, 20);
            drawButton(ren, {modX + mw - 22, modY + 5, 16, 15}, "X");

            if (app.activeModal == ModalType::NewProject) {
                drawText(ren, modX + 10, modY + 9, "NEW CUSTOM PROJECT — 100% USER CONTROLLED", TEXT_WHITE, 1);

                drawText(ren, modX + 18, modY + 45, "FILE NAME:", TEXT_BLACK, 1);
                drawSunkenPanel(ren, modX + 135, modY + 38, 340, 22, TEXT_WHITE);
                drawText(ren, modX + 141, modY + 45, app.projectName + (app.activeInput == ActiveInput::ProjectName ? "_" : ""), TEXT_BLACK, 1);

                drawText(ren, modX + 18, modY + 75, "SAVE FOLDER:", TEXT_BLACK, 1);
                drawSunkenPanel(ren, modX + 135, modY + 68, 265, 22, TEXT_WHITE);
                drawText(ren, modX + 141, modY + 75, app.saveDirectory + (app.activeInput == ActiveInput::SaveDir ? "_" : ""), TEXT_BLACK, 1);
                drawButton(ren, {modX + 405, modY + 68, 70, 22}, "BROWSE");

                drawText(ren, modX + 18, modY + 113, "WIDTH (PX):", TEXT_BLACK, 1);
                drawSunkenPanel(ren, modX + 135, modY + 106, 80, 22, TEXT_WHITE);
                drawText(ren, modX + 142, modY + 113, std::to_string(app.newW) + (app.activeInput == ActiveInput::NewWidth ? "_" : ""), TEXT_BLACK, 1);
                drawButton(ren, {modX + 220, modY + 106, 26, 22}, "-");
                drawButton(ren, {modX + 250, modY + 106, 26, 22}, "+");

                drawText(ren, modX + 18, modY + 143, "HEIGHT (PX):", TEXT_BLACK, 1);
                drawSunkenPanel(ren, modX + 135, modY + 136, 80, 22, TEXT_WHITE);
                drawText(ren, modX + 142, modY + 143, std::to_string(app.newH) + (app.activeInput == ActiveInput::NewHeight ? "_" : ""), TEXT_BLACK, 1);
                drawButton(ren, {modX + 220, modY + 136, 26, 22}, "-");
                drawButton(ren, {modX + 250, modY + 136, 26, 22}, "+");

                drawText(ren, modX + 18, modY + 173, "TARGET FPS:", TEXT_BLACK, 1);
                drawSunkenPanel(ren, modX + 135, modY + 166, 80, 22, TEXT_WHITE);
                drawText(ren, modX + 142, modY + 173, std::to_string(app.newFps) + (app.activeInput == ActiveInput::NewFps ? "_" : ""), TEXT_BLACK, 1);
                drawButton(ren, {modX + 220, modY + 166, 26, 22}, "-");
                drawButton(ren, {modX + 250, modY + 166, 26, 22}, "+");

                drawText(ren, modX + 18, modY + 203, "INIT FRAMES:", TEXT_BLACK, 1);
                drawSunkenPanel(ren, modX + 135, modY + 196, 80, 22, TEXT_WHITE);
                drawText(ren, modX + 142, modY + 203, std::to_string(app.newFramesCount), TEXT_BLACK, 1);
                drawButton(ren, {modX + 220, modY + 196, 26, 22}, "-");
                drawButton(ren, {modX + 250, modY + 196, 26, 22}, "+");

                drawText(ren, modX + 18, modY + 233, "INIT LAYERS:", TEXT_BLACK, 1);
                drawSunkenPanel(ren, modX + 135, modY + 226, 80, 22, TEXT_WHITE);
                drawText(ren, modX + 142, modY + 233, std::to_string(app.newLayersCount), TEXT_BLACK, 1);
                drawButton(ren, {modX + 220, modY + 226, 26, 22}, "-");
                drawButton(ren, {modX + 250, modY + 226, 26, 22}, "+");

                drawButton(ren, {modX + mw - 210, modY + mh - 36, 95, 24}, "CREATE");
                drawButton(ren, {modX + mw - 105, modY + mh - 36, 90, 24}, "CANCEL");
            } else if (app.activeModal == ModalType::SaveExport) {
                drawText(ren, modX + 10, modY + 9, "SAVE PROJECT (.PXF) & EXPORT SPRITESHEET", TEXT_WHITE, 1);

                drawText(ren, modX + 18, modY + 48, "FILE NAME:", TEXT_BLACK, 1);
                drawSunkenPanel(ren, modX + 135, modY + 42, 340, 22, TEXT_WHITE);
                drawText(ren, modX + 141, modY + 49, app.projectName + (app.activeInput == ActiveInput::ProjectName ? "_" : ""), TEXT_BLACK, 1);

                drawText(ren, modX + 18, modY + 78, "SAVE FOLDER:", TEXT_BLACK, 1);
                drawSunkenPanel(ren, modX + 135, modY + 72, 265, 22, TEXT_WHITE);
                drawText(ren, modX + 141, modY + 79, app.saveDirectory + (app.activeInput == ActiveInput::SaveDir ? "_" : ""), TEXT_BLACK, 1);
                drawButton(ren, {modX + 405, modY + 72, 70, 22}, "BROWSE");

                drawText(ren, modX + 18, modY + 114, "SHEET COLS:", TEXT_BLACK, 1);
                drawButton(ren, {modX + 135, modY + 108, 28, 20}, "-");
                drawSunkenPanel(ren, modX + 165, modY + 108, 38, 20, TEXT_WHITE);
                drawText(ren, modX + 177, modY + 114, std::to_string(app.exportCols), TEXT_BLACK, 1);
                drawButton(ren, {modX + 205, modY + 108, 28, 20}, "+");

                drawText(ren, modX + 255, modY + 114, "PADDING:", TEXT_BLACK, 1);
                drawButton(ren, {modX + 345, modY + 108, 28, 20}, "-");
                drawSunkenPanel(ren, modX + 375, modY + 108, 38, 20, TEXT_WHITE);
                drawText(ren, modX + 385, modY + 114, std::to_string(app.exportPadding), TEXT_BLACK, 1);
                drawButton(ren, {modX + 415, modY + 108, 28, 20}, "+");

                drawButton(ren, {modX + 20, modY + mh - 36, 150, 24}, "SAVE .PXF PROJECT");
                drawButton(ren, {modX + 180, modY + mh - 36, 195, 24}, "EXPORT .PNG + .JSON");
                drawButton(ren, {modX + mw - 105, modY + mh - 36, 90, 24}, "CLOSE");
            } else if (app.activeModal == ModalType::FileBrowser) {
                drawText(ren, modX + 10, modY + 9, app.browserPickFileMode ? "OPEN .PXF PROJECT BROWSER" : "BROWSE DESTINATION SAVE FOLDER", TEXT_WHITE, 1);
                drawText(ren, modX + 18, modY + 38, "PATH: " + app.browserCurrentDir, TITLE_NAVY, 1);

                drawSunkenPanel(ren, modX + 16, modY + 64, mw - 32, 248, TEXT_WHITE);
                int listY = modY + 68;
                for (int i = 0; i < 10; ++i) {
                    int idx = app.browserScroll + i;
                    if (idx >= static_cast<int>(app.browserEntries.size())) break;
                    const auto& item = app.browserEntries[static_cast<size_t>(idx)];
                    SDL_Rect rowR = {modX + 18, listY + i * 24, mw - 36, 22};
                    fillRect(ren, rowR.x, rowR.y, rowR.w, rowR.h, (i % 2 == 0) ? BG_LIGHT : TEXT_WHITE);
                    drawText(ren, rowR.x + 8, rowR.y + 7, item.name, item.isDirectory ? TITLE_NAVY : TEXT_BLACK, 1);
                }

                if (!app.browserPickFileMode) {
                    drawButton(ren, {modX + 18, modY + mh - 36, 175, 24}, "SELECT THIS FOLDER");
                }
                drawButton(ren, {modX + 200, modY + mh - 36, 155, 24}, "+ NEW SUBFOLDER");
                drawButton(ren, {modX + mw - 105, modY + mh - 36, 90, 24}, "CANCEL");
            } else if (app.activeModal == ModalType::RenameItem) {
                drawText(ren, modX + 10, modY + 9, app.renamingFrame ? "RENAME FRAME" : "RENAME LAYER", TEXT_WHITE, 1);
                drawSunkenPanel(ren, modX + 20, modY + 60, mw - 40, 24, TEXT_WHITE);
                drawText(ren, modX + 26, modY + 68, app.renameBuffer + "_", TEXT_BLACK, 1);
                drawButton(ren, {modX + mw - 200, modY + mh - 36, 85, 24}, "APPLY");
            } else if (app.activeModal == ModalType::About) {
                drawText(ren, modX + 10, modY + 9, "ABOUT PIXELFORGE", TEXT_WHITE, 1);
                drawText(ren, modX + 24, modY + 55, "PIXELFORGE - COMMERCIAL PIXEL ART & SPRITESHEET STUDIO", TITLE_NAVY, 1);
                drawText(ren, modX + 24, modY + 80, "CREATED & ENGINEERED BY DRUG_CAT", TEXT_BLACK, 1);
                drawText(ren, modX + 24, modY + 105, "24 PRO PIXEL TOOLS + CUSTOM COLOR PATTERNS + NATIVE PXF V3", TEXT_BLACK, 1);
            }
        }

        SDL_RenderPresent(ren);
    }

    SDL_StopTextInput();
    SDL_DestroyRenderer(ren);
    SDL_DestroyWindow(win);
    SDL_Quit();
    return 0;
}

EOF_PIXELFORGE_PORTABLE
cat << 'EOF_PIXELFORGE_PORTABLE' > README.md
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

EOF_PIXELFORGE_PORTABLE
cat << 'EOF_PIXELFORGE_PORTABLE' > RELEASE_NOTES.md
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

EOF_PIXELFORGE_PORTABLE
cat << 'EOF_PIXELFORGE_PORTABLE' > build_portable_releases.sh
#!/usr/bin/env bash
# =============================================================================
# PIXELFORGE v3.0.0 — Portable Release Builder (Linux .tar.gz & Windows .zip)
# Engineered by DRUG_CAT
# =============================================================================
set -e

VERSION="3.0.0"
LINUX_DIR="dist/PixelForge-v${VERSION}-Linux-x86_64-Portable"
WIN_DIR="dist/PixelForge-v${VERSION}-Windows-x64-Portable"

echo "=================================================================="
echo "  PIXELFORGE v${VERSION} — Portable Release Packaging Suite"
echo "  Author: DRUG_CAT"
echo "=================================================================="

mkdir -p dist

# -----------------------------------------------------------------------------
# 1. Build Linux x86_64 Portable Release (.tar.gz)
# -----------------------------------------------------------------------------
echo "[1/3] Building Linux x86_64 Native Binary..."
if ! command -v g++ &> /dev/null; then
    echo "Installing g++ and SDL2 development libraries..."
    sudo apt-get update && sudo apt-get install -y build-essential cmake pkg-config libsdl2-dev
fi

rm -rf "${LINUX_DIR}"
mkdir -p "${LINUX_DIR}/bin" "${LINUX_DIR}/projects" "${LINUX_DIR}/exports"

g++ -std=c++17 -O3 src/main.cpp -o "${LINUX_DIR}/bin/pixelforge" $(sdl2-config --cflags --libs)

cat << 'EOF' > "${LINUX_DIR}/Launch_PixelForge_Portable.sh"
#!/usr/bin/env bash
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export HOME="${DIR}"
mkdir -p "${DIR}/projects" "${DIR}/exports"
exec "${DIR}/bin/pixelforge" "$@"
EOF
chmod +x "${LINUX_DIR}/Launch_PixelForge_Portable.sh" "${LINUX_DIR}/bin/pixelforge"

cp -f README.md "${LINUX_DIR}/README.md" 2>/dev/null || true
cp -f RELEASE_NOTES.md "${LINUX_DIR}/RELEASE_NOTES.md" 2>/dev/null || true

tar -czf "dist/PixelForge-v${VERSION}-Linux-x86_64-Portable.tar.gz" -C dist "PixelForge-v${VERSION}-Linux-x86_64-Portable"
echo "  -> Created: dist/PixelForge-v${VERSION}-Linux-x86_64-Portable.tar.gz"

# -----------------------------------------------------------------------------
# 2. Build Windows x64 Portable Release (.zip) via MinGW-w64 (if installed)
# -----------------------------------------------------------------------------
echo "[2/3] Preparing Windows x64 Portable Package..."
rm -rf "${WIN_DIR}"
mkdir -p "${WIN_DIR}/projects" "${WIN_DIR}/exports" "${WIN_DIR}/src"

cp -r src/* "${WIN_DIR}/src/"
cp -f CMakeLists.txt "${WIN_DIR}/" 2>/dev/null || true
cp -f README.md "${WIN_DIR}/README.md" 2>/dev/null || true
cp -f RELEASE_NOTES.md "${WIN_DIR}/RELEASE_NOTES.md" 2>/dev/null || true

cat << 'EOF' > "${WIN_DIR}/Launch_PixelForge_Portable.bat"
@echo off
SETLOCAL
SET "PORTABLE_DIR=%~dp0"
SET "USERPROFILE=%PORTABLE_DIR%"
IF NOT EXIST "%PORTABLE_DIR%projects" MKDIR "%PORTABLE_DIR%projects"
IF NOT EXIST "%PORTABLE_DIR%exports" MKDIR "%PORTABLE_DIR%exports"
IF EXIST "%PORTABLE_DIR%PixelForge.exe" (
    START "" "%PORTABLE_DIR%PixelForge.exe"
) ELSE (
    ECHO [PIXELFORGE] Native binary not yet compiled on this machine.
    ECHO Run build_windows_mingw.bat or compile with Visual Studio / MinGW-w64 + SDL2.
    PAUSE
)
EOF

cat << 'EOF' > "${WIN_DIR}/build_windows_mingw.bat"
@echo off
ECHO Compiling PIXELFORGE v3.0.0 Portable for Windows x64...
g++ -std=c++17 -O3 src/main.cpp -o PixelForge.exe -lmingw32 -lSDL2main -lSDL2 -mwindows
ECHO Done! Launch PixelForge.exe or Launch_PixelForge_Portable.bat
EOF

if command -v x86_64-w64-mingw32-g++ &> /dev/null && [ -d "/usr/x86_64-w64-mingw32" ]; then
    echo "  -> MinGW-w64 cross-compiler detected! Attempting Windows x64 cross-build..."
    x86_64-w64-mingw32-g++ -std=c++17 -O3 src/main.cpp -o "${WIN_DIR}/PixelForge.exe" \
        -static-libgcc -static-libstdc++ -lmingw32 -lSDL2main -lSDL2 -mwindows 2>/dev/null || \
        echo "  -> Note: SDL2 MinGW headers not pre-installed; source + portable batch scripts bundled."
fi

if command -v zip &> /dev/null; then
    (cd dist && zip -rq "PixelForge-v${VERSION}-Windows-x64-Portable.zip" "PixelForge-v${VERSION}-Windows-x64-Portable")
    echo "  -> Created: dist/PixelForge-v${VERSION}-Windows-x64-Portable.zip"
else
    tar -czf "dist/PixelForge-v${VERSION}-Windows-x64-Portable.tar.gz" -C dist "PixelForge-v${VERSION}-Windows-x64-Portable"
    echo "  -> Created: dist/PixelForge-v${VERSION}-Windows-x64-Portable.tar.gz"
fi

echo "[3/3] All Portable Release Artifacts Ready in ./dist/"
ls -lh dist/

EOF_PIXELFORGE_PORTABLE
cat << 'EOF_PIXELFORGE_PORTABLE' > prepare_github_repo.sh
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

EOF_PIXELFORGE_PORTABLE
cat << 'EOF_CURRENT_PXF' > projects/charanim.pxf
{
  "magic": "PXF2",
  "version": "3.0.0",
  "author": "DRUG_CAT",
  "name": "charanim.pxf",
  "savePath": "~/pixelforge_projects/charanim.pxf",
  "width": 32,
  "height": 32,
  "fps": 10,
  "palette": [
    "#000000",
    "#333333",
    "#666666",
    "#999999",
    "#cccccc",
    "#ffffff",
    "#7f0000",
    "#ff0000",
    "#ff8000",
    "#ffff00",
    "#80ff00",
    "#00aa00",
    "#008080",
    "#00ffff",
    "#0000ff",
    "#8000ff",
    "#ff00ff",
    "#804000",
    "#c08040",
    "#ffcc99",
    "#7f3f00",
    "#426b35",
    "#a0c850",
    "#e8d080",
    "#24385b",
    "#2649a1",
    "#6495ed",
    "#9bc5e8",
    "#5b294f",
    "#a54c78",
    "#d47fa5",
    "#efb7d0",
    "#6379bb"
  ],
  "colorPatterns": [
    {
      "id": "pattern-cybercat",
      "name": "Cyber-Cat Core",
      "colors": [
        "#000000",
        "#3f638e",
        "#00ffff",
        "#ff00ff",
        "#2649a1",
        "#ffcc99",
        "#80ff00",
        "#ff0000",
        "#6379bb"
      ]
    },
    {
      "id": "pattern-neon",
      "name": "DRUG_CAT Neon",
      "colors": [
        "#0d0814",
        "#53287d",
        "#ff52a8",
        "#2df5dc",
        "#ffe863",
        "#ffffff"
      ]
    },
    {
      "id": "pattern-warm",
      "name": "Sunset Metal",
      "colors": [
        "#1a1016",
        "#5b294f",
        "#a54c78",
        "#ff8000",
        "#ffff00",
        "#ffffff"
      ]
    }
  ],
  "activePatternId": "pattern-cybercat",
  "layers": [
    {
      "id": "layer-line",
      "name": "Line Art",
      "visible": true,
      "locked": false,
      "opacity": 100,
      "blendMode": "Normal"
    },
    {
      "id": "layer-color",
      "name": "Color",
      "visible": true,
      "locked": false,
      "opacity": 100,
      "blendMode": "Normal"
    },
    {
      "id": "layer-sketch",
      "name": "Sketch",
      "visible": true,
      "locked": false,
      "opacity": 75,
      "blendMode": "Normal"
    },
    {
      "id": "layer-bg",
      "name": "Background",
      "visible": true,
      "locked": false,
      "opacity": 100,
      "blendMode": "Normal"
    }
  ],
  "frames": [
    {
      "id": "frame-1",
      "durationMs": 120,
      "tag": "Idle_1",
      "visible": true
    },
    {
      "id": "frame-2",
      "durationMs": 120,
      "tag": "Idle_2",
      "visible": true
    },
    {
      "id": "frame-3",
      "durationMs": 100,
      "tag": "Attack_1",
      "visible": true
    },
    {
      "id": "frame-4",
      "durationMs": 100,
      "tag": "Attack_2",
      "visible": true
    },
    {
      "id": "frame-5",
      "durationMs": 110,
      "tag": "Run_1",
      "visible": true
    },
    {
      "id": "frame-6",
      "durationMs": 110,
      "tag": "Run_2",
      "visible": true
    }
  ],
  "hiddenCels": {},
  "cels": {
    "layer-line:frame-1": [
      139,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      21,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      6,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      19,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      22,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      22,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      22,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      23,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      172,
      0,
      0,
      0,
      0
    ],
    "layer-line:frame-2": [
      171,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      21,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      6,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      19,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      22,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      22,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      23,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      172,
      0,
      0,
      0,
      0
    ],
    "layer-line:frame-3": [
      139,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      21,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      6,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      17,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      19,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      22,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      22,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      22,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      23,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      172,
      0,
      0,
      0,
      0
    ],
    "layer-line:frame-4": [
      171,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      21,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      6,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      17,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      19,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      22,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      22,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      23,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      172,
      0,
      0,
      0,
      0
    ],
    "layer-line:frame-5": [
      139,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      21,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      6,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      19,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      21,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      4,
      0,
      0,
      0,
      0,
      3,
      0,
      0,
      0,
      255,
      171,
      0,
      0,
      0,
      0
    ],
    "layer-line:frame-6": [
      171,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      21,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      6,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      20,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      3,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      14,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      15,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      128,
      255,
      0,
      255,
      1,
      0,
      0,
      0,
      255,
      16,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      10,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      18,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      19,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      1,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      24,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      24,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      255,
      2,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      255,
      25,
      0,
      0,
      0,
      0,
      6,
      0,
      0,
      0,
      255,
      173,
      0,
      0,
      0,
      0
    ],
    "layer-color:frame-1": [
      171,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      0,
      255,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      0,
      255,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      255,
      204,
      153,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      23,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      24,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      24,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      24,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      204,
      0,
      0,
      0,
      0
    ],
    "layer-color:frame-2": [
      203,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      0,
      255,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      0,
      255,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      255,
      204,
      153,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      1,
      38,
      73,
      161,
      255,
      3,
      51,
      51,
      51,
      255,
      2,
      38,
      73,
      161,
      255,
      3,
      51,
      51,
      51,
      255,
      1,
      38,
      73,
      161,
      255,
      23,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      24,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      24,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      204,
      0,
      0,
      0,
      0
    ],
    "layer-color:frame-3": [
      171,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      255,
      0,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      255,
      0,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      255,
      204,
      153,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      23,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      24,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      24,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      24,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      204,
      0,
      0,
      0,
      0
    ],
    "layer-color:frame-4": [
      203,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      255,
      0,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      255,
      0,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      255,
      204,
      153,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      1,
      38,
      73,
      161,
      255,
      3,
      51,
      51,
      51,
      255,
      2,
      38,
      73,
      161,
      255,
      3,
      51,
      51,
      51,
      255,
      1,
      38,
      73,
      161,
      255,
      23,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      24,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      24,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      2,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      204,
      0,
      0,
      0,
      0
    ],
    "layer-color:frame-5": [
      171,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      0,
      255,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      0,
      255,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      255,
      204,
      153,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      22,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      4,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      22,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      4,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      22,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      4,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      22,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      4,
      0,
      0,
      0,
      0,
      3,
      51,
      51,
      51,
      255,
      203,
      0,
      0,
      0,
      0
    ],
    "layer-color:frame-6": [
      203,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      6,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      255,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      0,
      255,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      2,
      63,
      99,
      142,
      255,
      6,
      0,
      255,
      255,
      255,
      2,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      22,
      0,
      0,
      0,
      0,
      10,
      63,
      99,
      142,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      38,
      73,
      161,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      10,
      255,
      204,
      153,
      255,
      20,
      0,
      0,
      0,
      0,
      2,
      255,
      0,
      0,
      255,
      2,
      38,
      73,
      161,
      255,
      6,
      51,
      51,
      51,
      255,
      2,
      38,
      73,
      161,
      255,
      24,
      0,
      0,
      0,
      0,
      6,
      51,
      51,
      51,
      255,
      26,
      0,
      0,
      0,
      0,
      6,
      51,
      51,
      51,
      255,
      26,
      0,
      0,
      0,
      0,
      6,
      51,
      51,
      51,
      255,
      205,
      0,
      0,
      0,
      0
    ],
    "layer-sketch:frame-1": [
      1024,
      0,
      0,
      0,
      0
    ],
    "layer-sketch:frame-2": [
      1024,
      0,
      0,
      0,
      0
    ],
    "layer-sketch:frame-3": [
      1024,
      0,
      0,
      0,
      0
    ],
    "layer-sketch:frame-4": [
      1024,
      0,
      0,
      0,
      0
    ],
    "layer-sketch:frame-5": [
      1024,
      0,
      0,
      0,
      0
    ],
    "layer-sketch:frame-6": [
      1024,
      0,
      0,
      0,
      0
    ],
    "layer-bg:frame-1": [
      812,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      22,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      20,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      22,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      108,
      0,
      0,
      0,
      0
    ],
    "layer-bg:frame-2": [
      812,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      22,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      20,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      22,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      108,
      0,
      0,
      0,
      0
    ],
    "layer-bg:frame-3": [
      812,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      22,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      20,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      22,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      108,
      0,
      0,
      0,
      0
    ],
    "layer-bg:frame-4": [
      812,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      22,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      20,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      22,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      108,
      0,
      0,
      0,
      0
    ],
    "layer-bg:frame-5": [
      812,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      22,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      20,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      22,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      108,
      0,
      0,
      0,
      0
    ],
    "layer-bg:frame-6": [
      812,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      22,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      20,
      0,
      0,
      0,
      0,
      2,
      36,
      56,
      91,
      140,
      8,
      36,
      56,
      91,
      183,
      2,
      36,
      56,
      91,
      140,
      22,
      0,
      0,
      0,
      0,
      8,
      36,
      56,
      91,
      95,
      108,
      0,
      0,
      0,
      0
    ]
  }
}
EOF_CURRENT_PXF
chmod +x build_wsl.sh build_portable_releases.sh prepare_github_repo.sh
echo "=================================================================="
echo "  PIXELFORGE v3.0.0 Linux Portable Package Extracted!"
echo "  Directory: ./${PORTABLE_ROOT}"
echo "  Run: cd ${PORTABLE_ROOT} && ./build_portable_releases.sh"
echo "=================================================================="