// =============================================================================
// pxf_format.hpp — Proprietary .PXF (PixelForge Exchange Format v2.0) C++17 Codec
// Cross-platform RLE RGBA Cel Serializer & Spritesheet Atlas Packer
// =============================================================================
#pragma once

#include <cstdint>
#include <string>
#include <vector>
#include <fstream>
#include <sstream>
#include <stdexcept>
#include <algorithm>

namespace pixelforge {

struct RGBA {
    uint8_t r = 0, g = 0, b = 0, a = 0;
    bool operator==(const RGBA& o) const {
        return r == o.r && g == o.g && b == o.b && a == o.a;
    }
    bool operator!=(const RGBA& o) const { return !(*this == o); }
};

enum class BlendMode { Normal, Multiply, Screen, Overlay, Add };

struct Layer {
    std::string id;
    std::string name;
    bool visible = true;
    bool locked = false;
    int opacity = 100;
    BlendMode blendMode = BlendMode::Normal;
};

struct Frame {
    std::string id;
    int durationMs = 100;
    std::string tag;
};

class PixelBuffer {
public:
    int width;
    int height;
    std::vector<uint8_t> data;

    PixelBuffer(int w = 128, int h = 128)
        : width(w), height(h), data(w * h * 4, 0) {}

    void clear() { std::fill(data.begin(), data.end(), 0); }

    RGBA getPixel(int x, int y) const {
        if (x < 0 || y < 0 || x >= width || y >= height) return {0, 0, 0, 0};
        size_t i = (static_cast<size_t>(y) * width + x) * 4;
        return {data[i], data[i + 1], data[i + 2], data[i + 3]};
    }

    void setPixel(int x, int y, RGBA c) {
        if (x < 0 || y < 0 || x >= width || y >= height) return;
        size_t i = (static_cast<size_t>(y) * width + x) * 4;
        data[i] = c.r;
        data[i + 1] = c.g;
        data[i + 2] = c.b;
        data[i + 3] = c.a;
    }

    // Bresenham Line
    void drawLine(int x0, int y0, int x1, int y1, int brushSize, RGBA c) {
        int dx = std::abs(x1 - x0), sx = x0 < x1 ? 1 : -1;
        int dy = -std::abs(y1 - y0), sy = y0 < y1 ? 1 : -1;
        int err = dx + dy;
        while (true) {
            stamp(x0, y0, brushSize, c);
            if (x0 == x1 && y0 == y1) break;
            int e2 = 2 * err;
            if (e2 >= dy) { err += dy; x0 += sx; }
            if (e2 <= dx) { err += dx; y0 += sy; }
        }
    }

    void stamp(int cx, int cy, int size, RGBA c) {
        int half = size / 2;
        for (int dy = 0; dy < size; ++dy) {
            for (int dx = 0; dx < size; ++dx) {
                setPixel(cx - half + dx, cy - half + dy, c);
            }
        }
    }

    // Non-recursive Scanline Flood Fill
    void floodFill(int sx, int sy, RGBA fillCol) {
        RGBA target = getPixel(sx, sy);
        if (target == fillCol) return;
        std::vector<uint8_t> visited(width * height, 0);
        std::vector<std::pair<int, int>> stack = {{sx, sy}};
        while (!stack.empty()) {
            auto [x, y] = stack.back();
            stack.pop_back();
            if (x < 0 || y < 0 || x >= width || y >= height) continue;
            size_t idx = static_cast<size_t>(y) * width + x;
            if (visited[idx] || getPixel(x, y) != target) continue;
            visited[idx] = 1;
            setPixel(x, y, fillCol);
            stack.push_back({x - 1, y});
            stack.push_back({x + 1, y});
            stack.push_back({x, y - 1});
            stack.push_back({x, y + 1});
        }
    }

    // RLE Compression for .PXF file saving
    std::vector<uint32_t> encodeRLE() const {
        std::vector<uint32_t> out;
        size_t i = 0;
        while (i < data.size()) {
            uint8_t r = data[i], g = data[i+1], b = data[i+2], a = data[i+3];
            uint32_t run = 1;
            while (i + run * 4 < data.size() && run < 65535 &&
                   data[i + run*4] == r && data[i + run*4 + 1] == g &&
                   data[i + run*4 + 2] == b && data[i + run*4 + 3] == a) {
                ++run;
            }
            out.push_back(run);
            out.push_back(r);
            out.push_back(g);
            out.push_back(b);
            out.push_back(a);
            i += run * 4;
        }
        return out;
    }
};

} // namespace pixelforge
