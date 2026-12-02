// =============================================================================
// pxf_format.hpp — Multi-Layer Pixel Engine, 18 Tools (Gradient, Spray, Replace, Contour),
// Photoshop Blend Modes, Symmetry, Zero-Dependency PNG Writer, and .PXF v2.0 Codec
// Created by DRUG_CAT
// =============================================================================
#pragma once

#include <cstdint>
#include <string>
#include <vector>
#include <fstream>
#include <sstream>
#include <cmath>
#include <algorithm>
#include <iostream>

namespace pixelforge {

struct RGBA {
    uint8_t r = 0, g = 0, b = 0, a = 0;
    bool operator==(const RGBA& o) const {
        return r == o.r && g == o.g && b == o.b && a == o.a;
    }
    bool operator!=(const RGBA& o) const { return !(*this == o); }
};

enum class BlendMode { Normal = 0, Multiply = 1, Screen = 2, Overlay = 3, Add = 4 };
enum class SymmetryMode { None = 0, Horizontal = 1, Vertical = 2, Quad = 3 };

struct SelectionRect {
    bool active = false;
    int x = 0, y = 0, w = 0, h = 0;
    bool contains(int px, int py) const {
        if (!active) return true;
        return px >= x && py >= y && px < x + w && py < y + h;
    }
};

struct LayerMeta {
    std::string name;
    bool visible = true;
    bool locked = false;
    int opacity = 100;
    BlendMode blendMode = BlendMode::Normal;
};

static const int BAYER_4X4[4][4] = {
    { 0,  8,  2, 10},
    {12,  4, 14,  6},
    { 3, 11,  1,  9},
    {15,  7, 13,  5}
};

class PixelBuffer {
public:
    int width;
    int height;
    std::vector<uint8_t> data;

    PixelBuffer(int w = 32, int h = 32)
        : width(w), height(h), data(w * h * 4, 0) {}

    void clear() { std::fill(data.begin(), data.end(), 0); }

    int countNonZeroPixels() const {
        int count = 0;
        for (size_t i = 3; i < data.size(); i += 4) {
            if (data[i] > 0) ++count;
        }
        return count;
    }

    RGBA getPixel(int x, int y) const {
        if (x < 0 || y < 0 || x >= width || y >= height) return {0, 0, 0, 0};
        size_t i = (static_cast<size_t>(y) * width + x) * 4;
        return {data[i], data[i + 1], data[i + 2], data[i + 3]};
    }

    void setPixel(int x, int y, RGBA c, const SelectionRect* sel = nullptr) {
        if (x < 0 || y < 0 || x >= width || y >= height) return;
        if (sel && !sel->contains(x, y)) return;
        size_t i = (static_cast<size_t>(y) * width + x) * 4;
        if (c.a == 255 || data[i + 3] == 0) {
            data[i] = c.r; data[i + 1] = c.g; data[i + 2] = c.b; data[i + 3] = c.a;
        } else if (c.a > 0) {
            float srcA = c.a / 255.0f;
            float dstA = data[i + 3] / 255.0f;
            float outA = srcA + dstA * (1.0f - srcA);
            if (outA > 0.0f) {
                data[i]     = static_cast<uint8_t>((c.r * srcA + data[i]     * dstA * (1.0f - srcA)) / outA);
                data[i + 1] = static_cast<uint8_t>((c.g * srcA + data[i + 1] * dstA * (1.0f - srcA)) / outA);
                data[i + 2] = static_cast<uint8_t>((c.b * srcA + data[i + 2] * dstA * (1.0f - srcA)) / outA);
                data[i + 3] = static_cast<uint8_t>(outA * 255.0f);
            }
        }
    }

    void clearPixel(int x, int y, const SelectionRect* sel = nullptr) {
        if (x < 0 || y < 0 || x >= width || y >= height) return;
        if (sel && !sel->contains(x, y)) return;
        size_t i = (static_cast<size_t>(y) * width + x) * 4;
        data[i] = data[i + 1] = data[i + 2] = data[i + 3] = 0;
    }

    bool hasAnyPixels() const {
        for (size_t i = 3; i < data.size(); i += 4) {
            if (data[i] > 0) return true;
        }
        return false;
    }

    std::vector<std::pair<int, int>> symmetryPoints(int x, int y, SymmetryMode sym) const {
        std::vector<std::pair<int, int>> pts = {{x, y}};
        int mx = width - 1 - x;
        int my = height - 1 - y;
        if (sym == SymmetryMode::Horizontal || sym == SymmetryMode::Quad) pts.push_back({mx, y});
        if (sym == SymmetryMode::Vertical   || sym == SymmetryMode::Quad) pts.push_back({x, my});
        if (sym == SymmetryMode::Quad) pts.push_back({mx, my});
        return pts;
    }

    void stamp(int cx, int cy, int size, RGBA c, const std::string& mode = "paint",
               SymmetryMode sym = SymmetryMode::None, const SelectionRect* sel = nullptr) {
        int half = size / 2;
        auto centers = symmetryPoints(cx, cy, sym);
        for (auto [sx, sy] : centers) {
            if (mode == "spray") {
                int radius = std::max(2, size * 2);
                int drops = std::max(4, size * 3);
                for (int i = 0; i < drops; ++i) {
                    float ang = ((cx * 31 + cy * 17 + i * 73) % 360) * (3.14159265f / 180.0f);
                    float dist = ((i * 19 + cx * 7 + cy * 13) % (radius * 10)) / 10.0f;
                    int px = static_cast<int>(std::round(sx + std::cos(ang) * dist));
                    int py = static_cast<int>(std::round(sy + std::sin(ang) * dist));
                    setPixel(px, py, c, sel);
                }
                continue;
            }
            for (int dy = 0; dy < size; ++dy) {
                for (int dx = 0; dx < size; ++dx) {
                    int px = sx - half + dx;
                    int py = sy - half + dy;
                    if (px < 0 || py < 0 || px >= width || py >= height) continue;
                    if (mode == "erase") {
                        clearPixel(px, py, sel);
                    } else if (mode == "dither") {
                        if ((px + py) % 2 == 0) setPixel(px, py, c, sel);
                    } else if (mode == "lighten" || mode == "darken") {
                        RGBA cur = getPixel(px, py);
                        if (cur.a > 0) {
                            int delta = (mode == "lighten") ? 18 : -18;
                            cur.r = static_cast<uint8_t>(std::clamp(cur.r + delta, 0, 255));
                            cur.g = static_cast<uint8_t>(std::clamp(cur.g + delta, 0, 255));
                            cur.b = static_cast<uint8_t>(std::clamp(cur.b + delta, 0, 255));
                            setPixel(px, py, cur, sel);
                        }
                    } else {
                        setPixel(px, py, c, sel);
                    }
                }
            }
        }
    }

    void drawLine(int x0, int y0, int x1, int y1, int size, RGBA c, const std::string& mode = "paint",
                  SymmetryMode sym = SymmetryMode::None, const SelectionRect* sel = nullptr) {
        int dx = std::abs(x1 - x0), sx = x0 < x1 ? 1 : -1;
        int dy = -std::abs(y1 - y0), sy = y0 < y1 ? 1 : -1;
        int err = dx + dy;
        while (true) {
            stamp(x0, y0, size, c, mode, sym, sel);
            if (x0 == x1 && y0 == y1) break;
            int e2 = 2 * err;
            if (e2 >= dy) { err += dy; x0 += sx; }
            if (e2 <= dx) { err += dx; y0 += sy; }
        }
    }

    void drawRect(int x0, int y0, int x1, int y1, int size, RGBA c, bool filled = false,
                  SymmetryMode sym = SymmetryMode::None, const SelectionRect* sel = nullptr) {
        int l = std::min(x0, x1), r = std::max(x0, x1);
        int t = std::min(y0, y1), b = std::max(y0, y1);
        if (filled) {
            for (int y = t; y <= b; ++y)
                for (int x = l; x <= r; ++x)
                    for (auto [px, py] : symmetryPoints(x, y, sym))
                        setPixel(px, py, c, sel);
        } else {
            drawLine(l, t, r, t, size, c, "paint", sym, sel);
            drawLine(r, t, r, b, size, c, "paint", sym, sel);
            drawLine(r, b, l, b, size, c, "paint", sym, sel);
            drawLine(l, b, l, t, size, c, "paint", sym, sel);
        }
    }

    void drawEllipse(int x0, int y0, int x1, int y1, int size, RGBA c, bool filled = false,
                     SymmetryMode sym = SymmetryMode::None, const SelectionRect* sel = nullptr) {
        int l = std::min(x0, x1), r = std::max(x0, x1);
        int t = std::min(y0, y1), b = std::max(y0, y1);
        float rx = (r - l) / 2.0f, ry = (b - t) / 2.0f;
        float cx = l + rx, cy = t + ry;
        if (rx < 0.5f || ry < 0.5f) {
            drawLine(l, t, r, b, size, c, "paint", sym, sel);
            return;
        }
        if (filled) {
            for (int y = t; y <= b; ++y) {
                for (int x = l; x <= r; ++x) {
                    float nx = (x - cx) / (rx + 0.25f);
                    float ny = (y - cy) / (ry + 0.25f);
                    if (nx * nx + ny * ny <= 1.0f) {
                        for (auto [px, py] : symmetryPoints(x, y, sym))
                            setPixel(px, py, c, sel);
                    }
                }
            }
        } else {
            int steps = std::max(28, static_cast<int>(std::max(rx, ry) * 8));
            for (int i = 0; i < steps; ++i) {
                float th = (static_cast<float>(i) / steps) * 6.2831853f;
                int px = static_cast<int>(std::round(cx + rx * std::cos(th)));
                int py = static_cast<int>(std::round(cy + ry * std::sin(th)));
                stamp(px, py, size, c, "paint", sym, sel);
            }
        }
    }

    void drawGradient(int x0, int y0, int x1, int y1, RGBA fg, RGBA bg, const SelectionRect* sel = nullptr) {
        float dx = static_cast<float>(x1 - x0);
        float dy = static_cast<float>(y1 - y0);
        float lenSq = dx * dx + dy * dy;
        for (int y = 0; y < height; ++y) {
            for (int x = 0; x < width; ++x) {
                float t = 0.0f;
                if (lenSq > 0.0f) {
                    t = ((x - x0) * dx + (y - y0) * dy) / lenSq;
                    t = std::clamp(t, 0.0f, 1.0f);
                }
                float thresh = (BAYER_4X4[y % 4][x % 4] + 0.5f) / 16.0f;
                setPixel(x, y, (t < thresh) ? fg : bg, sel);
            }
        }
    }

    void replaceColorGlobal(int sx, int sy, RGBA newCol, const SelectionRect* sel = nullptr) {
        RGBA target = getPixel(sx, sy);
        if (target.a == 0 && newCol.a == 0) return;
        for (int y = 0; y < height; ++y) {
            for (int x = 0; x < width; ++x) {
                if (sel && !sel->contains(x, y)) continue;
                if (getPixel(x, y) == target) {
                    size_t i = (static_cast<size_t>(y) * width + x) * 4;
                    data[i] = newCol.r; data[i+1] = newCol.g; data[i+2] = newCol.b; data[i+3] = newCol.a;
                }
            }
        }
    }

    void floodFill(int sx, int sy, RGBA fillCol, const SelectionRect* sel = nullptr) {
        if (sx < 0 || sy < 0 || sx >= width || sy >= height) return;
        if (sel && !sel->contains(sx, sy)) return;
        RGBA target = getPixel(sx, sy);
        if (target == fillCol) return;
        std::vector<uint8_t> visited(width * height, 0);
        std::vector<std::pair<int, int>> stack = {{sx, sy}};
        while (!stack.empty()) {
            auto [x, y] = stack.back();
            stack.pop_back();
            if (x < 0 || y < 0 || x >= width || y >= height) continue;
            if (sel && !sel->contains(x, y)) continue;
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

    SelectionRect magicWand(int sx, int sy) const {
        SelectionRect res;
        if (sx < 0 || sy < 0 || sx >= width || sy >= height) return res;
        RGBA target = getPixel(sx, sy);
        std::vector<uint8_t> visited(width * height, 0);
        std::vector<std::pair<int, int>> stack = {{sx, sy}};
        int minX = sx, maxX = sx, minY = sy, maxY = sy;
        while (!stack.empty()) {
            auto [x, y] = stack.back();
            stack.pop_back();
            if (x < 0 || y < 0 || x >= width || y >= height) continue;
            size_t idx = static_cast<size_t>(y) * width + x;
            if (visited[idx] || getPixel(x, y) != target) continue;
            visited[idx] = 1;
            minX = std::min(minX, x); maxX = std::max(maxX, x);
            minY = std::min(minY, y); maxY = std::max(maxY, y);
            stack.push_back({x - 1, y}); stack.push_back({x + 1, y});
            stack.push_back({x, y - 1}); stack.push_back({x, y + 1});
        }
        res.active = true;
        res.x = minX; res.y = minY;
        res.w = maxX - minX + 1; res.h = maxY - minY + 1;
        return res;
    }

    void flipHorizontal() {
        PixelBuffer out(width, height);
        for (int y = 0; y < height; ++y)
            for (int x = 0; x < width; ++x)
                out.setPixel(width - 1 - x, y, getPixel(x, y));
        data = std::move(out.data);
    }

    void flipVertical() {
        PixelBuffer out(width, height);
        for (int y = 0; y < height; ++y)
            for (int x = 0; x < width; ++x)
                out.setPixel(x, height - 1 - y, getPixel(x, y));
        data = std::move(out.data);
    }

    void rotate90CW() {
        PixelBuffer out(width, height);
        int lim = std::min(width, height);
        for (int y = 0; y < lim; ++y)
            for (int x = 0; x < lim; ++x)
                out.setPixel(lim - 1 - y, x, getPixel(x, y));
        data = std::move(out.data);
    }

    void outline1px(RGBA col) {
        PixelBuffer out = *this;
        for (int y = 0; y < height; ++y) {
            for (int x = 0; x < width; ++x) {
                if (getPixel(x, y).a == 0) {
                    bool nb = (x > 0 && getPixel(x-1, y).a > 0) ||
                              (x < width-1 && getPixel(x+1, y).a > 0) ||
                              (y > 0 && getPixel(x, y-1).a > 0) ||
                              (y < height-1 && getPixel(x, y+1).a > 0);
                    if (nb) out.setPixel(x, y, col);
                }
            }
        }
        data = std::move(out.data);
    }

    PixelBuffer shifted(int dx, int dy) const {
        PixelBuffer out(width, height);
        for (int y = 0; y < height; ++y) {
            for (int x = 0; x < width; ++x) {
                int nx = x + dx, ny = y + dy;
                if (nx >= 0 && ny >= 0 && nx < width && ny < height)
                    out.setPixel(nx, ny, getPixel(x, y));
            }
        }
        return out;
    }

    PixelBuffer resized(int newW, int newH) const {
        PixelBuffer out(newW, newH);
        int cw = std::min(width, newW), ch = std::min(height, newH);
        for (int y = 0; y < ch; ++y)
            for (int x = 0; x < cw; ++x)
                out.setPixel(x, y, getPixel(x, y));
        return out;
    }
};

inline uint8_t blendChannel(uint8_t base, uint8_t top, BlendMode mode) {
    float b = base / 255.0f, t = top / 255.0f, res = t;
    switch (mode) {
        case BlendMode::Multiply: res = b * t; break;
        case BlendMode::Screen:   res = 1.0f - (1.0f - b) * (1.0f - t); break;
        case BlendMode::Overlay:  res = (b < 0.5f) ? (2.0f * b * t) : (1.0f - 2.0f * (1.0f - b) * (1.0f - t)); break;
        case BlendMode::Add:      res = std::min(1.0f, b + t); break;
        default: res = t; break;
    }
    return static_cast<uint8_t>(std::round(res * 255.0f));
}

// =============================================================================
// ZERO-DEPENDENCY UNCOMPRESSED PNG WRITER
// =============================================================================
inline uint32_t crc32_png(const uint8_t* buf, size_t len) {
    uint32_t crc = 0xFFFFFFFFu;
    for (size_t i = 0; i < len; ++i) {
        crc ^= buf[i];
        for (int k = 0; k < 8; ++k)
            crc = (crc >> 1) ^ (0xEDB88320u & (-(crc & 1u)));
    }
    return ~crc;
}

inline void writeU32BE(std::vector<uint8_t>& out, uint32_t v) {
    out.push_back((v >> 24) & 0xFF);
    out.push_back((v >> 16) & 0xFF);
    out.push_back((v >> 8) & 0xFF);
    out.push_back(v & 0xFF);
}

inline void writePngChunk(std::vector<uint8_t>& out, const char type[4], const std::vector<uint8_t>& payload) {
    writeU32BE(out, static_cast<uint32_t>(payload.size()));
    size_t typeStart = out.size();
    for (int i = 0; i < 4; ++i) out.push_back(static_cast<uint8_t>(type[i]));
    out.insert(out.end(), payload.begin(), payload.end());
    uint32_t crc = crc32_png(&out[typeStart], payload.size() + 4);
    writeU32BE(out, crc);
}

inline bool saveBufferAsPNG(const std::string& filename, const PixelBuffer& buf) {
    std::vector<uint8_t> png = {137, 80, 78, 71, 13, 10, 26, 10};
    std::vector<uint8_t> ihdr;
    writeU32BE(ihdr, buf.width);
    writeU32BE(ihdr, buf.height);
    ihdr.insert(ihdr.end(), {8, 6, 0, 0, 0});
    writePngChunk(png, "IHDR", ihdr);

    std::vector<uint8_t> raw;
    raw.reserve(buf.height * (buf.width * 4 + 1));
    for (int y = 0; y < buf.height; ++y) {
        raw.push_back(0);
        size_t rowOff = static_cast<size_t>(y) * buf.width * 4;
        raw.insert(raw.end(), buf.data.begin() + rowOff, buf.data.begin() + rowOff + buf.width * 4);
    }

    std::vector<uint8_t> idat = {0x78, 0x01};
    uint32_t s1 = 1, s2 = 0;
    for (uint8_t b : raw) {
        s1 = (s1 + b) % 65521;
        s2 = (s2 + s1) % 65521;
    }
    size_t pos = 0;
    while (pos < raw.size()) {
        size_t chunk = std::min<size_t>(65535, raw.size() - pos);
        bool last = (pos + chunk == raw.size());
        idat.push_back(last ? 0x01 : 0x00);
        uint16_t len = static_cast<uint16_t>(chunk);
        uint16_t nlen = ~len;
        idat.push_back(len & 0xFF); idat.push_back((len >> 8) & 0xFF);
        idat.push_back(nlen & 0xFF); idat.push_back((nlen >> 8) & 0xFF);
        idat.insert(idat.end(), raw.begin() + pos, raw.begin() + pos + chunk);
        pos += chunk;
    }
    writeU32BE(idat, (s2 << 16) | s1);
    writePngChunk(png, "IDAT", idat);
    writePngChunk(png, "IEND", {});

    std::ofstream f(filename, std::ios::binary);
    if (!f) return false;
    f.write(reinterpret_cast<const char*>(png.data()), png.size());
    return true;
}

} // namespace pixelforge

