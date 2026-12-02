#!/bin/bash
# ============================================================
# PIXELFORGE — SDL2 Win98-style Pixel Editor
# One-shot setup + build script for WSL
# ============================================================
set -euo pipefail
cd "$(dirname "$0")"
PROJECT_DIR="$(pwd)"
echo "==> Project: $PROJECT_DIR"

# ---------- 1) Dependencies ----------
echo "==> Installing SDL2 toolchain..."
sudo apt-get update -qq
sudo apt-get install -y -qq \
    build-essential cmake pkg-config \
    libsdl2-dev libsdl2-ttf-dev libsdl2-image-dev \
    fonts-dejavu-core 2>&1 | tail -3

# ---------- 2) Copy icons ----------
ICON_SRC="/tmp/pixelforge-vintage-icons/static/icons"
mkdir -p assets/icons src build
if [ -d "$ICON_SRC" ]; then
    echo "==> Copying vintage icons from $ICON_SRC..."
    cp -f "$ICON_SRC"/*.png assets/icons/ 2>/dev/null || true
    echo "    copied $(ls assets/icons/*.png 2>/dev/null | wc -l) icons"
else
    echo "!! WARNING: $ICON_SRC not found — app will use text fallbacks"
fi

# ---------- 3) CMakeLists.txt ----------
echo "==> Writing CMakeLists.txt..."
cat > CMakeLists.txt << 'CMAKE_END'
cmake_minimum_required(VERSION 3.16)
project(PixelForge CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(PkgConfig REQUIRED)
pkg_check_modules(SDL2      REQUIRED sdl2)
pkg_check_modules(SDL2_TTF  REQUIRED SDL2_ttf)
pkg_check_modules(SDL2_IMG  REQUIRED SDL2_image)

add_executable(pixelforge src/main.cpp)
target_include_directories(pixelforge PRIVATE
    ${SDL2_INCLUDE_DIRS} ${SDL2_TTF_INCLUDE_DIRS} ${SDL2_IMG_INCLUDE_DIRS})
target_link_libraries(pixelforge PRIVATE
    ${SDL2_LIBRARIES} ${SDL2_TTF_LIBRARIES} ${SDL2_IMG_LIBRARIES})
target_compile_options(pixelforge PRIVATE -O2 -Wall -Wno-unused-variable)

add_custom_command(TARGET pixelforge POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_directory
        ${CMAKE_SOURCE_DIR}/assets $<TARGET_FILE_DIR:pixelforge>/assets)
CMAKE_END

# ---------- 4) main.cpp ----------
echo "==> Writing src/main.cpp..."
cat > src/main.cpp << 'CPP_END'
// ============================================================
// PIXELFORGE — SDL2 Win98 Pixel Art Studio
// Visual parity with provided HTML/CSS reference
// ============================================================
#include <SDL2/SDL.h>
#include <SDL2/SDL_ttf.h>
#include <SDL2/SDL_image.h>
#include <string>
#include <vector>
#include <array>
#include <unordered_map>
#include <algorithm>
#include <cstdio>
#include <cstdint>
#include <cstring>
#include <cmath>

// ---------- Window ----------
constexpr int WIN_W = 1300;
constexpr int WIN_H = 850;

// ---------- CSS colors ----------
const SDL_Color C_DESKTOP   = {128,128,128,255};
const SDL_Color C_SILVER    = {192,192,192,255};
const SDL_Color C_WHITE     = {255,255,255,255};
const SDL_Color C_BLACK     = {0,0,0,255};
const SDL_Color C_TEXT      = {17,17,17,255};
const SDL_Color C_NAVY      = {0,0,128,255};
const SDL_Color C_DARKGRAY  = {85,85,85,255};
const SDL_Color C_MIDGRAY   = {119,119,119,255};
const SDL_Color C_LTGRAY    = {170,170,170,255};
const SDL_Color C_CHECK_A   = {133,133,133,255};
const SDL_Color C_CHECK_B   = {119,119,119,255};

// ---------- Palette (from CSS) ----------
const uint32_t PALETTE[32] = {
    0x000000,0x333333,0x666666,0x999999,
    0xcccccc,0xffffff,0x7f0000,0xff0000,
    0xff8000,0xffff00,0x80ff00,0x00aa00,
    0x008080,0x00ffff,0x0000ff,0x8000ff,
    0xff00ff,0x804000,0xc08040,0xffcc99,
    0x7f3f00,0x426b35,0xa0c850,0xe8d080,
    0x24385b,0x4169a1,0x6495ed,0x9bc5e8,
    0x5b294f,0xa54c78,0xd47fa5,0xefb7d0
};

inline SDL_Color u32color(uint32_t rgb, uint8_t a=255) {
    return {(uint8_t)((rgb>>16)&0xFF),(uint8_t)((rgb>>8)&0xFF),(uint8_t)(rgb&0xFF),a};
}
inline bool ptInRect(int x,int y,const SDL_Rect&r){
    return x>=r.x && y>=r.y && x<r.x+r.w && y<r.y+r.h;
}

// ---------- Bevels ----------
void bevelRaised(SDL_Renderer*R,const SDL_Rect&r,int t=2){
    SDL_SetRenderDrawColor(R,255,255,255,255);
    for(int i=0;i<t;++i){
        SDL_RenderDrawLine(R,r.x+i,r.y+i,r.x+r.w-1-i,r.y+i);
        SDL_RenderDrawLine(R,r.x+i,r.y+i,r.x+i,r.y+r.h-1-i);
    }
    SDL_SetRenderDrawColor(R,85,85,85,255);
    for(int i=0;i<t;++i){
        SDL_RenderDrawLine(R,r.x+r.w-1-i,r.y+i,r.x+r.w-1-i,r.y+r.h-1-i);
        SDL_RenderDrawLine(R,r.x+i,r.y+r.h-1-i,r.x+r.w-1-i,r.y+r.h-1-i);
    }
}
void bevelSunken(SDL_Renderer*R,const SDL_Rect&r,int t=2){
    SDL_SetRenderDrawColor(R,85,85,85,255);
    for(int i=0;i<t;++i){
        SDL_RenderDrawLine(R,r.x+i,r.y+i,r.x+r.w-1-i,r.y+i);
        SDL_RenderDrawLine(R,r.x+i,r.y+i,r.x+i,r.y+r.h-1-i);
    }
    SDL_SetRenderDrawColor(R,255,255,255,255);
    for(int i=0;i<t;++i){
        SDL_RenderDrawLine(R,r.x+r.w-1-i,r.y+i,r.x+r.w-1-i,r.y+r.h-1-i);
        SDL_RenderDrawLine(R,r.x+i,r.y+r.h-1-i,r.x+r.w-1-i,r.y+r.h-1-i);
    }
}
void fillRect(SDL_Renderer*R,const SDL_Rect&r,SDL_Color c){
    SDL_SetRenderDrawColor(R,c.r,c.g,c.b,c.a);
    SDL_RenderFillRect(R,&r);
}
void lineH(SDL_Renderer*R,int x,int y,int w,SDL_Color c){
    SDL_SetRenderDrawColor(R,c.r,c.g,c.b,c.a);
    SDL_RenderDrawLine(R,x,y,x+w-1,y);
}
void lineV(SDL_Renderer*R,int x,int y,int h,SDL_Color c){
    SDL_SetRenderDrawColor(R,c.r,c.g,c.b,c.a);
    SDL_RenderDrawLine(R,x,y,x,y+h-1);
}

// ---------- Text ----------
void drawTextL(SDL_Renderer*R,TTF_Font*f,const std::string&s,int x,int y,SDL_Color c){
    if(s.empty()||!f)return;
    SDL_Surface*su=TTF_RenderUTF8_Blended(f,s.c_str(),c);
    if(!su)return;
    SDL_Texture*t=SDL_CreateTextureFromSurface(R,su);
    SDL_Rect d{x,y,su->w,su->h};
    SDL_RenderCopy(R,t,nullptr,&d);
    SDL_DestroyTexture(t);SDL_FreeSurface(su);
}
void drawTextC(SDL_Renderer*R,TTF_Font*f,const std::string&s,const SDL_Rect&r,SDL_Color c){
    if(s.empty()||!f)return;
    SDL_Surface*su=TTF_RenderUTF8_Blended(f,s.c_str(),c);
    if(!su)return;
    SDL_Texture*t=SDL_CreateTextureFromSurface(R,su);
    SDL_Rect d{r.x+(r.w-su->w)/2,r.y+(r.h-su->h)/2,su->w,su->h};
    SDL_RenderCopy(R,t,nullptr,&d);
    SDL_DestroyTexture(t);SDL_FreeSurface(su);
}
int textW(TTF_Font*f,const std::string&s){
    if(!f||s.empty())return 0;
    int w=0,h=0;TTF_SizeUTF8(f,s.c_str(),&w,&h);return w;
}

// ---------- App state ----------
enum Tool { T_PENCIL=0,T_ERASER,T_PICKER,T_FILL,T_LINE,T_RECT,T_ELLIPSE,T_MOVE,T_HAND,T_ZOOM };
const char* TOOL_NAMES[] = {"Pencil","Eraser","Picker","Fill","Line","Rectangle","Ellipse","Move","Hand","Zoom"};
const int TOOL_COUNT = 10;

struct App {
    SDL_Window*win=nullptr;
    SDL_Renderer*ren=nullptr;
    TTF_Font*f12=nullptr, *f12b=nullptr, *f11=nullptr, *f10=nullptr;
    std::unordered_map<std::string,SDL_Texture*> icons;
    SDL_Texture*spectrumTex=nullptr;
    SDL_Texture*hueTex=nullptr;
    SDL_Texture*canvasTex=nullptr;
    std::vector<uint32_t> pixels;   // 128x128 ARGB

    SDL_Color currentColor{0x26,0x49,0xa1,255};
    int tool=0;
    int brushSize=1;
    int opacity=100;
    bool showGrid=true;
    std::vector<std::string> layers{"Sketch","Line Art","Color","Background"};
    int activeLayer=0;
    int frameCount=24;
    int selectedFrame=0;
    std::string status="Ready";

    bool dialogOpen=false;
    Uint32 dialogStart=0;

    int mx=-1,my=-1;
    bool mouseDown=false;
    bool drawing=false;
    int px=-1,py=-1;

    // Layout
    SDL_Rect rTitle{0,0,WIN_W,26};
    SDL_Rect rMenu{0,26,WIN_W,26};
    SDL_Rect rToolbar{0,52,WIN_W,39};
    SDL_Rect rToolOpt{0,91,WIN_W,35};
    SDL_Rect rToolsCol{0,126,42,508};
    SDL_Rect rLeft{42,126,190,508};
    SDL_Rect rCanvas{232,126,WIN_W-232-205,508};
    SDL_Rect rRight{WIN_W-205,126,205,508};
    SDL_Rect rTimeline{0,634,WIN_W,190};
    SDL_Rect rStatus{0,824,WIN_W,26};
    SDL_Rect rCanvasDraw; // computed
    int canvasScale=3;

    // Dynamic buttons for press-state
    struct Hit { SDL_Rect r; int action; int param; };
    std::vector<Hit> hits; // rebuilt each frame
} app;

// ---------- Font loading ----------
TTF_Font* tryFont(int sz,bool bold){
    const char*R[]={"/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
                    "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
                    "/usr/share/fonts/TTF/DejaVuSans.ttf",nullptr};
    const char*B[]={"/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
                    "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
                    "/usr/share/fonts/TTF/DejaVuSans-Bold.ttf",nullptr};
    const char**paths=bold?B:R;
    for(int i=0;paths[i];++i){TTF_Font*f=TTF_OpenFont(paths[i],sz);if(f)return f;}
    return nullptr;
}

// ---------- Icon loading ----------
SDL_Texture* loadIcon(const std::string&name){
    std::string p="assets/icons/"+name;
    SDL_Surface*s=IMG_Load(p.c_str());
    if(!s)return nullptr;
    SDL_Texture*t=SDL_CreateTextureFromSurface(app.ren,s);
    SDL_SetTextureBlendMode(t,SDL_BLENDMODE_BLEND);
    SDL_FreeSurface(s);
    return t;
}
SDL_Texture* icon(const std::string&n){
    auto it=app.icons.find(n);
    if(it!=app.icons.end())return it->second;
    SDL_Texture*t=loadIcon(n);app.icons[n]=t;return t;
}
void drawIconFit(const std::string&name,const SDL_Rect&r){
    SDL_Texture*t=icon(name);
    if(!t){ // fallback: gray square with first letter
        fillRect(app.ren,r,C_LTGRAY);bevelSunken(app.ren,r,1);
        return;
    }
    SDL_Rect d{r.x+2,r.y+2,r.w-4,r.h-4};
    SDL_RenderCopy(app.ren,t,nullptr,&d);
}

// ---------- Spectrum / Hue textures ----------
SDL_Texture* makeSpectrum(int w,int h){
    SDL_Texture*t=SDL_CreateTexture(app.ren,SDL_PIXELFORMAT_ARGB8888,
                                    SDL_TEXTUREACCESS_STATIC,w,h);
    std::vector<uint32_t>px(w*h);
    for(int y=0;y<h;++y)for(int x=0;x<w;++x){
        float wa=1.0f-(float)x/(w-1);
        float ba=(float)y/(h-1);
        float r=36*(1-wa)+255*wa;
        float g=78*(1-wa)+255*wa;
        float b=209*(1-wa)+255*wa;
        r*=(1-ba);g*=(1-ba);b*=(1-ba);
        uint8_t R=(uint8_t)r,G=(uint8_t)g,B=(uint8_t)b;
        px[y*w+x]=0xFF000000|(R<<16)|(G<<8)|B;
    }
    SDL_UpdateTexture(t,nullptr,px.data(),w*4);
    return t;
}
SDL_Texture* makeHue(int w,int h){
    SDL_Texture*t=SDL_CreateTexture(app.ren,SDL_PIXELFORMAT_ARGB8888,
                                    SDL_TEXTUREACCESS_STATIC,w,h);
    std::vector<uint32_t>px(w*h);
    for(int x=0;x<w;++x){
        float hue=(float)x/(w-1)*360.0f;
        int i=(int)(hue/60)%6;
        float f=hue/60-(int)(hue/60);
        float q=1-f,tt=f;
        float r=0,g=0,b=0;
        switch(i){
            case 0:r=1;g=tt;b=0;break;
            case 1:r=q;g=1;b=0;break;
            case 2:r=0;g=1;b=tt;break;
            case 3:r=0;g=q;b=1;break;
            case 4:r=tt;g=0;b=1;break;
            case 5:r=1;g=0;b=q;break;
        }
        uint8_t R=(uint8_t)(r*255),G=(uint8_t)(g*255),B=(uint8_t)(b*255);
        for(int y=0;y<h;++y)px[y*w+x]=0xFF000000|(R<<16)|(G<<8)|B;
    }
    SDL_UpdateTexture(t,nullptr,px.data(),w*4);
    return t;
}

// ---------- Layout helper ----------
void computeCanvasRect(){
    int aw=app.rCanvas.w, ah=app.rCanvas.h-27;
    int mxPad=30,myPad=30;
    int maxS=std::min((aw-mxPad)/128,(ah-myPad)/128);
    if(maxS<1)maxS=1;
    if(maxS>6)maxS=6;
    app.canvasScale=maxS;
    int size=128*maxS;
    app.rCanvasDraw.x=app.rCanvas.x+(aw-size)/2;
    app.rCanvasDraw.y=app.rCanvas.y+27+(ah-size)/2;
    app.rCanvasDraw.w=size;app.rCanvasDraw.h=size;
}

// ---------- Drawing sections ----------
void drawTitlebar(){
    // gradient #000080 -> #1084d0
    SDL_Rect r=app.rTitle;
    for(int x=0;x<r.w;++x){
        float t=(float)x/r.w;
        uint8_t R=(uint8_t)(0x10*t);
        uint8_t G=(uint8_t)(0x00*(1-t)+0x84*t);
        uint8_t B=(uint8_t)(0x80*(1-t)+0xd0*t);
        SDL_SetRenderDrawColor(app.ren,R,G,B,255);
        SDL_RenderDrawLine(app.ren,x,r.y,x,r.y+r.h-1);
    }
    // app icon
    SDL_Rect iconR{r.x+4,r.y+3,20,20};
    fillRect(app.ren,iconR,C_SILVER);
    bevelRaised(app.ren,iconR,1);
    drawTextC(app.ren,app.f10b?app.f10b:app.f12b,"PF",iconR,C_NAVY);
    // title
    drawTextL(app.ren,app.f12b,"PIXELFORGE — Pixel Art & Animation Studio",
              r.x+30,r.y+6,C_WHITE);
    // window controls
    int bw=20,bh=19,gap=3;
    int cx=r.x+r.w-4-bw*3-gap*2;
    for(int i=0;i<3;++i){
        SDL_Rect b{cx,r.y+3,bw,bh};
        bool pr=app.mouseDown&&ptInRect(app.mx,app.my,b);
        fillRect(app.ren,b,C_SILVER);
        pr?bevelSunken(app.ren,b,1):bevelRaised(app.ren,b,1);
        const char*lbl[]={"_","□","×"};
        drawTextC(app.ren,app.f12b,lbl[i],b,C_BLACK);
        cx+=bw+gap;
    }
}

void drawMenubar(){
    SDL_Rect r=app.rMenu;
    fillRect(app.ren,r,C_SILVER);
    lineH(app.ren,r.x,r.y+r.h-1,r.w,C_MIDGRAY);
    const char*items[]={"File","Edit","Sprite","Layer","Frame","Select","View","Help"};
    int x=r.x+7;
    for(const char*it:items){
        int w=textW(app.f12,it)+14;
        SDL_Rect br{x,r.y, w, r.h};
        bool hov=ptInRect(app.mx,app.my,br);
        if(hov){
            fillRect(app.ren,br,C_NAVY);
            drawTextL(app.ren,app.f12,it,x+7,r.y+7,C_WHITE);
        } else {
            drawTextL(app.ren,app.f12,it,x+7,r.y+7,C_TEXT);
        }
        x+=w;
    }
}

void drawToolbar(){
    SDL_Rect r=app.rToolbar;
    fillRect(app.ren,r,C_SILVER);
    lineH(app.ren,r.x,r.y+r.h-1,r.w,C_MIDGRAY);
    int x=r.x+7,y=r.y+5,bh=28;
    auto btn=[&](const std::string&label,int w){
        SDL_Rect b{x,y,w,bh};
        bool pr=app.mouseDown&&ptInRect(app.mx,app.my,b);
        fillRect(app.ren,b,C_SILVER);
        pr?bevelSunken(app.ren,b):bevelRaised(app.ren,b);
        drawTextC(app.ren,app.f12,label,b,C_TEXT);
        x+=w+4;
        return b;
    };
    auto iconBtn=[&](const std::string&ic,int w){
        SDL_Rect b{x,y,w,bh};
        bool pr=app.mouseDown&&ptInRect(app.mx,app.my,b);
        fillRect(app.ren,b,C_SILVER);
        pr?bevelSunken(app.ren,b):bevelRaised(app.ren,b);
        drawIconFit(ic,b);
        x+=w+4;
        return b;
    };
    auto sep=[&](){ lineV(app.ren,x+2,y-2,bh+4,C_MIDGRAY); x+=8; };
    iconBtn("paint_file_0.png",28);   // open
    iconBtn("paint_file_1.png",28);   // save
    sep();
    iconBtn("history_0.png",28);      // undo
    iconBtn("history_1.png",28);      // redo
    sep();
    btn("▦",28); btn("▤",28); btn("◉",28);
    sep();
    SDL_Rect runB{x,y,90,bh};
    bool pr=app.mouseDown&&ptInRect(app.mx,app.my,runB);
    fillRect(app.ren,runB,C_SILVER);
    pr?bevelSunken(app.ren,runB):bevelRaised(app.ren,runB);
    drawTextC(app.ren,app.f12,"Run Task…",runB,C_TEXT);
    x+=94;
    SDL_Rect gridB{x,y,110,bh};
    bool pr2=app.mouseDown&&ptInRect(app.mx,app.my,gridB);
    fillRect(app.ren,gridB,app.showGrid?C_LTGRAY:C_SILVER);
    pr2?bevelSunken(app.ren,gridB):bevelRaised(app.ren,gridB);
    drawTextC(app.ren,app.f12,"Pixel Grid",gridB,C_TEXT);
}

void drawToolOptions(){
    SDL_Rect r=app.rToolOpt;
    fillRect(app.ren,r,C_SILVER);
    lineH(app.ren,r.x,r.y+r.h-1,r.w,C_DARKGRAY);
    int x=r.x+7,y=r.y+7;
    drawTextL(app.ren,app.f12b,TOOL_NAMES[app.tool],x,y,C_TEXT);
    x+=textW(app.f12b,TOOL_NAMES[app.tool])+15;
    lineV(app.ren,x,r.y+4,r.h-8,C_MIDGRAY);x+=8;
    drawTextL(app.ren,app.f12,"Size",x,y,C_TEXT);x+=34;
    // Size input box
    SDL_Rect szBox{x,y-2,50,22};
    fillRect(app.ren,szBox,C_WHITE);bevelSunken(app.ren,szBox,1);
    drawTextL(app.ren,app.f12,std::to_string(app.brushSize),x+8,y+1,C_TEXT);
    x+=58;
    drawTextL(app.ren,app.f12,"Opacity",x,y,C_TEXT);x+=52;
    // Opacity slider
    SDL_Rect sl{x,y+6,110,10};
    fillRect(app.ren,sl,C_SILVER);bevelSunken(app.ren,sl,1);
    int thumbX=sl.x+(sl.w-10)*app.opacity/100;
    SDL_Rect th{thumbX,sl.y-1,10,12};
    fillRect(app.ren,th,C_SILVER);bevelRaised(app.ren,th,1);
    x+=118;
    drawTextL(app.ren,app.f12,std::to_string(app.opacity)+"%",x,y+1,C_TEXT);x+=48;
    lineV(app.ren,x,r.y+4,r.h-8,C_MIDGRAY);x+=8;
    // Checkbox
    SDL_Rect cb{x,y+2,13,13};
    fillRect(app.ren,cb,C_WHITE);bevelSunken(app.ren,cb,1);
    if(app.showGrid){
        SDL_SetRenderDrawColor(app.ren,0,0,0,255);
        SDL_RenderDrawLine(app.ren,cb.x+3,cb.y+6,cb.x+5,cb.y+9);
        SDL_RenderDrawLine(app.ren,cb.x+5,cb.y+9,cb.x+10,cb.y+3);
    }
    x+=20;
    drawTextL(app.ren,app.f12,"Show pixel borders",x,y,C_TEXT);
}

void drawToolsColumn(){
    SDL_Rect r=app.rToolsCol;
    fillRect(app.ren,r,C_SILVER);
    lineV(app.ren,r.x+r.w-1,r.y,r.h,C_DARKGRAY);
    int x=r.x+5,y=r.y+5;
    auto tbtn=[&](int toolIdx,const std::string&glyph,const std::string&iconName){
        SDL_Rect b{x,y,32,30};
        bool active=(app.tool==toolIdx);
        bool pr=app.mouseDown&&ptInRect(app.mx,app.my,b);
        fillRect(app.ren,b,active?C_LTGRAY:C_SILVER);
        (active||pr)?bevelSunken(app.ren,b):bevelRaised(app.ren,b);
        if(!iconName.empty()&&icon(iconName))
            drawIconFit(iconName,b);
        else
            drawTextC(app.ren,app.f12,glyph,b,C_TEXT);
        // store hit region for event handler
        app.hits.push_back({b,100,toolIdx});
        y+=34;
    };
    tbtn(T_PENCIL,"✎","paint_old_0.png");
    tbtn(T_ERASER,"▱","write_red.png");
    tbtn(T_PICKER,"⌁","paint_old_1.png");
    tbtn(T_FILL,"▨","themes_2.png");
    lineH(app.ren,r.x+8,y+2,26,C_MIDGRAY);y+=8;
    tbtn(T_LINE,"／","");
    tbtn(T_RECT,"▭","");
    tbtn(T_ELLIPSE,"◯","");
    lineH(app.ren,r.x+8,y+2,26,C_MIDGRAY);y+=8;
    tbtn(T_MOVE,"✥","");
    tbtn(T_HAND,"✋","");
    tbtn(T_ZOOM,"⌕","magnifying_glass_0.png");
    lineH(app.ren,r.x+8,y+2,26,C_MIDGRAY);y+=8;
    // color swap / default
    SDL_Rect b1{x,y,32,30},b2{x,y+34,32,30};
    fillRect(app.ren,b1,C_SILVER);bevelRaised(app.ren,b1);
    drawTextC(app.ren,app.f12,"⇄",b1,C_TEXT);
    app.hits.push_back({b1,200,0});
    fillRect(app.ren,b2,C_SILVER);bevelRaised(app.ren,b2);
    drawTextC(app.ren,app.f12,"◐",b2,C_TEXT);
    app.hits.push_back({b2,200,1});
}

void drawLeftPanel(){
    SDL_Rect r=app.rLeft;
    fillRect(app.ren,r,C_SILVER);
    lineV(app.ren,r.x+r.w-1,r.y,r.h,C_DARKGRAY);
    // panel title
    SDL_Rect title{r.x,r.y,r.w,25};
    drawTextL(app.ren,app.f12b,"Color Palette",title.x+6,title.y+7,C_TEXT);
    lineH(app.ren,title.x,title.y+title.h-1,title.w,C_MIDGRAY);
    // palette grid: 8 cols x 4 rows, gap 3, padding 7
    int px=r.x+7,py=r.y+32;
    int cellW=(r.w-14-3*7)/8;
    int cellH=20;
    for(int row=0;row<4;++row)for(int col=0;col<8;++col){
        int idx=row*8+col;
        SDL_Rect b{px+col*(cellW+3),py+row*(cellH+3),cellW,cellH};
        fillRect(app.ren,b,u32color(PALETTE[idx]));
        bevelSunken(app.ren,b,1);
        app.hits.push_back({b,300,idx});
    }
    // Color Selector section
    int sy=py+4*(cellH+3)+12;
    drawTextL(app.ren,app.f12b,"Color Selector",r.x+8,sy,C_TEXT);
    sy+=20;
    // Spectrum
    SDL_Rect spec{r.x+8,sy,r.w-16,120};
    fillRect(app.ren,spec,C_BLACK);
    bevelSunken(app.ren,spec,2);
    SDL_Rect specIn{spec.x+2,spec.y+2,spec.w-4,spec.h-4};
    if(!app.spectrumTex){
        app.spectrumTex=makeSpectrum(specIn.w,specIn.h);
    }
    SDL_RenderCopy(app.ren,app.spectrumTex,nullptr,&specIn);
    // Picker dot
    SDL_Rect dot{specIn.x+(int)(specIn.w*0.7f),specIn.y+(int)(specIn.h*0.3f),9,9};
    SDL_SetRenderDrawColor(app.ren,255,255,255,255);
    SDL_RenderDrawRect(app.ren,&dot);
    SDL_SetRenderDrawColor(app.ren,0,0,0,255);
    SDL_Rect dot2{dot.x-1,dot.y-1,dot.w+2,dot.h+2};
    SDL_RenderDrawRect(app.ren,&dot2);
    sy=spec.y+spec.h+8;
    // Hue strip
    SDL_Rect hue{r.x+8,sy,r.w-16,14};
    fillRect(app.ren,hue,C_BLACK);
    bevelSunken(app.ren,hue,2);
    SDL_Rect hueIn{hue.x+2,hue.y+2,hue.w-4,hue.h-4};
    if(!app.hueTex) app.hueTex=makeHue(hueIn.w,hueIn.h);
    SDL_RenderCopy(app.ren,app.hueTex,nullptr,&hueIn);
    sy=hue.y+hue.h+10;
    // Hex input
    int hx=r.x+8;
    drawTextL(app.ren,app.f12,"#",hx,sy+4,C_TEXT);hx+=12;
    SDL_Rect hexBox{hx,sy,r.w-80,24};
    fillRect(app.ren,hexBox,C_WHITE);bevelSunken(app.ren,hexBox,2);
    char hexbuf[16];
    snprintf(hexbuf,sizeof(hexbuf),"%02x%02x%02x",app.currentColor.r,app.currentColor.g,app.currentColor.b);
    drawTextL(app.ren,app.f12,hexbuf,hexBox.x+4,hexBox.y+5,C_TEXT);
    // Color preview
    SDL_Rect preview{r.x+r.w-64,sy,30,24};
    fillRect(app.ren,preview,app.currentColor);
    bevelSunken(app.ren,preview,2);
    sy+=32;
    // RGB sliders
    const char*labels[3]={"R","G","B"};
    int vals[3]={app.currentColor.r,app.currentColor.g,app.currentColor.b};
    for(int i=0;i<3;++i){
        drawTextL(app.ren,app.f12,labels[i],r.x+8,sy+3,C_TEXT);
        SDL_Rect sl{r.x+28,sy+7,r.w-36,10};
        fillRect(app.ren,sl,C_SILVER);bevelSunken(app.ren,sl,1);
        int thumbX=sl.x+(sl.w-10)*vals[i]/255;
        SDL_Rect th{thumbX,sl.y-1,10,12};
        fillRect(app.ren,th,C_SILVER);bevelRaised(app.ren,th,1);
        sy+=22;
    }
}

void drawCanvasPanel(){
    SDL_Rect r=app.rCanvas;
    fillRect(app.ren,r,C_DESKTOP);
    // header
    SDL_Rect hdr{r.x,r.y,r.w,27};
    fillRect(app.ren,hdr,C_SILVER);
    lineH(app.ren,hdr.x,hdr.y+hdr.h-1,hdr.w,C_DARKGRAY);
    drawTextL(app.ren,app.f12b,"charanim.pxf",hdr.x+8,hdr.y+7,C_TEXT);
    drawTextL(app.ren,app.f12,"128 × 128 px",hdr.x+hdr.w/2-40,hdr.y+7,C_TEXT);
    drawTextL(app.ren,app.f12,std::to_string(app.canvasScale*100)+"%",hdr.x+hdr.w-40,hdr.y+7,C_TEXT);

    // Canvas area with checkerboard
    SDL_Rect area{r.x,r.y+27,r.w,r.h-27};
    // checkerboard pattern (9px)
    const int ck=9;
    for(int y=area.y;y<area.y+area.h;y+=ck){
        for(int x=area.x;x<area.x+area.w;x+=ck){
            bool alt=(((x-area.x)/ck)+((y-area.y)/ck))&1;
            SDL_Rect c{x,y,std::min(x+ck,area.x+area.w),std::min(y+ck,area.y+area.h)};
            c.w-=c.x;c.h-=c.y;
            fillRect(app.ren,c,alt?C_CHECK_A:C_CHECK_B);
        }
    }
    // Pixel texture
    SDL_Rect cr=app.rCanvasDraw;
    // border
    SDL_SetRenderDrawColor(app.ren,51,51,51,255);
    SDL_RenderDrawRect(app.ren,&cr);
    SDL_Rect crIn{cr.x+1,cr.y+1,cr.w-2,cr.h-2};
    SDL_SetTextureBlendMode(app.canvasTex,SDL_BLENDMODE_BLEND);
    SDL_RenderCopy(app.ren,app.canvasTex,nullptr,&crIn);
    // pixel grid
    if(app.showGrid){
        SDL_SetRenderDrawColor(app.ren,0,0,0,60);
        for(int i=0;i<=128;++i){
            int x=crIn.x+i*app.canvasScale;
            SDL_RenderDrawLine(app.ren,x,crIn.y,x,crIn.y+crIn.h-1);
        }
        for(int i=0;i<=128;++i){
            int y=crIn.y+i*app.canvasScale;
            SDL_RenderDrawLine(app.ren,crIn.x,y,crIn.x+crIn.w-1,y);
        }
    }
    // coordinates overlay
    SDL_Rect coord{area.x+8,area.y+area.h-30,140,22};
    fillRect(app.ren,coord,C_SILVER);bevelRaised(app.ren,coord);
    char buf[64];
    snprintf(buf,sizeof(buf),"X: %d  Y: %d  RGBA",app.px,app.py);
    drawTextL(app.ren,app.f10,buf,coord.x+4,coord.y+5,C_TEXT);
    // Task dialog
    if(app.dialogOpen){
        SDL_Rect ov{area.x,area.y,area.w,area.h};
        SDL_SetRenderDrawBlendMode(app.ren,SDL_BLENDMODE_BLEND);
        SDL_SetRenderDrawColor(app.ren,0,0,0,100);
        SDL_RenderFillRect(app.ren,&ov);
        SDL_Rect dlg{area.x+area.w/2-160,area.y+area.h/2-70,320,140};
        fillRect(app.ren,dlg,C_SILVER);
        bevelRaised(app.ren,dlg);
        SDL_Rect tt{dlg.x+2,dlg.y+2,dlg.w-4,22};
        fillRect(app.ren,tt,C_NAVY);
        drawTextL(app.ren,app.f12b,"PIXELFORGE — Processing Task",tt.x+6,tt.y+5,C_WHITE);
        // progress
        float t=(SDL_GetTicks()-app.dialogStart)/2000.0f;
        if(t>1)t=1;
        int prog=(int)(t*100);
        SDL_Rect bar{dlg.x+10,dlg.y+60,dlg.w-20,16};
        fillRect(app.ren,bar,C_WHITE);bevelSunken(app.ren,bar,2);
        SDL_Rect barIn{bar.x+2,bar.y+2,(bar.w-4)*prog/100,bar.h-4};
        fillRect(app.ren,barIn,C_NAVY);
        char pb[32];snprintf(pb,sizeof(pb),"Preparing... %d%%",prog);
        drawTextL(app.ren,app.f12,pb,dlg.x+10,dlg.y+35,C_TEXT);
        if(t>=1){
            SDL_Rect cb{dlg.x+dlg.w-90,dlg.y+dlg.h-30,80,22};
            fillRect(app.ren,cb,C_SILVER);bevelRaised(app.ren,cb);
            drawTextC(app.ren,app.f12,"Close",cb,C_TEXT);
            app.hits.push_back({cb,901,0});
        }
    }
}

void drawRightPanel(){
    SDL_Rect r=app.rRight;
    fillRect(app.ren,r,C_SILVER);
    lineV(app.ren,r.x,r.y,r.h,C_DARKGRAY);
    // Tabs
    SDL_Rect tabs{r.x,r.y,r.w,25};
    const char*names[]={"Layers","Frames","Info"};
    int tw=r.w/3;
    for(int i=0;i<3;++i){
        SDL_Rect t{tabs.x+i*tw,tabs.y,tw,25};
        fillRect(app.ren,t,i==0?C_SILVER:C_SILVER);
        if(i==0)bevelRaised(app.ren,t,1);
        else { lineV(app.ren,t.x,t.y+2,t.h-4,C_MIDGRAY); bevelSunken(app.ren,t,1); }
        drawTextC(app.ren,app.f12,names[i],t,C_TEXT);
    }
    // Layer properties title
    int y=r.y+28;
    drawTextL(app.ren,app.f12b,"Layer Properties",r.x+8,y+6,C_TEXT);
    lineH(app.ren,r.x,y+23,r.w,C_MIDGRAY);
    y+=26;
    // Layer list
    for(size_t i=0;i<app.layers.size();++i){
        SDL_Rect row{r.x+4,y+(int)i*30,r.w-8,30};
        bool act=((int)i==app.activeLayer);
        if(act) fillRect(app.ren,row,C_NAVY);
        else {
            SDL_SetRenderDrawColor(app.ren,170,170,170,255);
            SDL_RenderDrawLine(app.ren,row.x,row.y+row.h-1,row.x+row.w-1,row.y+row.h-1);
        }
        drawTextL(app.ren,app.f12,"◉",row.x+4,row.y+9,act?C_WHITE:C_TEXT);
        drawTextL(app.ren,app.f12,app.layers[i],row.x+22,row.y+9,act?C_WHITE:C_TEXT);
        app.hits.push_back({row,400,(int)i});
    }
    y+=app.layers.size()*30+6;
    // Layer action buttons
    int bw=(r.w-16)/3;
    SDL_Rect b1{r.x+4,y,bw,26}, b2{r.x+8+bw,y,bw,26}, b3{r.x+12+bw*2,y,bw,26};
    fillRect(app.ren,b1,C_SILVER);bevelRaised(app.ren,b1);
    drawTextC(app.ren,app.f10,"+ New",b1,C_TEXT);app.hits.push_back({b1,401,0});
    fillRect(app.ren,b2,C_SILVER);bevelRaised(app.ren,b2);
    drawTextC(app.ren,app.f10,"▣ Copy",b2,C_TEXT);app.hits.push_back({b2,402,0});
    fillRect(app.ren,b3,C_SILVER);bevelRaised(app.ren,b3);
    drawTextC(app.ren,app.f10,"× Del",b3,C_TEXT);app.hits.push_back({b3,403,0});
    y+=34;
    // Selected layer props
    drawTextL(app.ren,app.f12b,"Selected Layer",r.x+8,y+2,C_TEXT);y+=22;
    drawTextL(app.ren,app.f12,"Name",r.x+8,y+4,C_TEXT);
    SDL_Rect nb{r.x+55,y,r.w-63,22};
    fillRect(app.ren,nb,C_WHITE);bevelSunken(app.ren,nb,1);
    drawTextL(app.ren,app.f12,app.layers[app.activeLayer],nb.x+4,nb.y+3,C_TEXT);
}

void drawTimeline(){
    SDL_Rect r=app.rTimeline;
    fillRect(app.ren,r,C_SILVER);
    lineH(app.ren,r.x,r.y,r.w,C_WHITE);
    // Header
    SDL_Rect hdr{r.x+4,r.y+4,r.w-8,26};
    drawTextL(app.ren,app.f12b,"Timeline",hdr.x+4,hdr.y+6,C_TEXT);
    int bx=hdr.x+70;
    SDL_Rect play{bx,hdr.y,26,24};
    fillRect(app.ren,play,C_SILVER);bevelRaised(app.ren,play);
    drawTextC(app.ren,app.f12,"▶",play,C_TEXT);app.hits.push_back({play,500,0});
    bx+=30;
    SDL_Rect stop{bx,hdr.y,26,24};
    fillRect(app.ren,stop,C_SILVER);bevelRaised(app.ren,stop);
    drawTextC(app.ren,app.f12,"■",stop,C_TEXT);
    bx+=30;
    SDL_Rect addF{bx,hdr.y,70,24};
    fillRect(app.ren,addF,C_SILVER);bevelRaised(app.ren,addF);
    drawTextC(app.ren,app.f10,"+ Frame",addF,C_TEXT);app.hits.push_back({addF,501,0});
    bx+=74;
    SDL_Rect delF{bx,hdr.y,70,24};
    fillRect(app.ren,delF,C_SILVER);bevelRaised(app.ren,delF);
    drawTextC(app.ren,app.f10,"– Frame",delF,C_TEXT);app.hits.push_back({delF,502,0});
    bx+=78;
    drawTextL(app.ren,app.f12,"FPS",bx,hdr.y+6,C_TEXT);bx+=30;
    SDL_Rect fpsBox{bx,hdr.y,40,24};
    fillRect(app.ren,fpsBox,C_WHITE);bevelSunken(app.ren,fpsBox,1);
    drawTextL(app.ren,app.f12,"12",fpsBox.x+6,fpsBox.y+4,C_TEXT);
    // Grid
    int gy=r.y+34;
    int labelW=170,cellW=24,cellH=24;
    // Header row
    SDL_Rect hgh{r.x,gy,r.w,cellH};
    fillRect(app.ren,hgh,C_SILVER);
    lineH(app.ren,hgh.x,hgh.y+hgh.h-1,hgh.w,C_MIDGRAY);
    // Column numbers
    int visibleFrames=std::min(app.frameCount,(r.w-labelW)/cellW);
    for(int i=0;i<visibleFrames;++i){
        SDL_Rect c{r.x+labelW+i*cellW,gy,cellW,cellH};
        lineV(app.ren,c.x+c.w-1,c.y+2,c.h-4,C_LTGRAY);
        drawTextC(app.ren,app.f10,std::to_string(i+1),c,C_TEXT);
    }
    drawTextL(app.ren,app.f12,"Layer / Frame",r.x+6,gy+7,C_TEXT);
    // Layer rows
    gy+=cellH;
    int rowH=27;
    int maxRows=(r.y+r.h-gy-4)/rowH;
    for(size_t li=0;li<app.layers.size()&&(int)li<maxRows;++li){
        SDL_Rect row{r.x,gy+(int)li*rowH,r.w,rowH};
        lineH(app.ren,row.x,row.y+row.h-1,row.w,C_LTGRAY);
        drawTextL(app.ren,app.f12,"◉",row.x+6,row.y+7,C_TEXT);
        drawTextL(app.ren,app.f12,app.layers[li],row.x+22,row.y+7,C_TEXT);
        for(int i=0;i<visibleFrames;++i){
            SDL_Rect c{r.x+labelW+i*cellW,row.y,cellW,rowH};
            lineV(app.ren,c.x+c.w-1,c.y,c.h,C_LTGRAY);
            // keyframe pattern
            if(i%3==0){
                fillRect(app.ren,c,C_LTGRAY);
            }
            // selected frame
            if(i==app.selectedFrame){
                fillRect(app.ren,c,C_NAVY);
            }
            app.hits.push_back({c,600,i});
        }
    }
}

void drawStatusbar(){
    SDL_Rect r=app.rStatus;
    fillRect(app.ren,r,C_SILVER);
    lineH(app.ren,r.x,r.y,r.w,C_WHITE);
    drawTextL(app.ren,app.f10,app.status,r.x+8,r.y+8,C_TEXT);
    drawTextL(app.ren,app.f10,"128 × 128",r.x+r.w/2-80,r.y+8,C_TEXT);
    drawTextL(app.ren,app.f10,std::to_string(app.canvasScale*100)+"%",r.x+r.w/2+20,r.y+8,C_TEXT);
    SDL_Rect box{r.x+r.w-60,r.y+4,52,18};
    fillRect(app.ren,box,C_SILVER);bevelSunken(app.ren,box,1);
    drawTextC(app.ren,app.f10,"RGBA",box,C_TEXT);
}

// ---------- Canvas pixel update ----------
void updateCanvasTexture(){
    SDL_UpdateTexture(app.canvasTex,nullptr,app.pixels.data(),128*4);
}
void setPixel(int x,int y,SDL_Color c,int size){
    for(int dy=0;dy<size;++dy)for(int dx=0;dx<size;++dx){
        int xx=x+dx,yy=y+dy;
        if(xx<0||yy<0||xx>=128||yy>=128)continue;
        uint32_t v=(uint32_t(c.a)<<24)|(uint32_t(c.r)<<16)|(uint32_t(c.g)<<8)|uint32_t(c.b);
        // blend with existing
        uint32_t&p=app.pixels[yy*128+xx];
        uint8_t sa=c.a, da=(p>>24)&0xFF;
        if(sa==255){p=v;continue;}
        float a=sa/255.0f, ia=1-a;
        uint8_t r=(uint8_t)(c.r*a+((p>>16)&0xFF)*ia);
        uint8_t g=(uint8_t)(c.g*a+((p>>8)&0xFF)*ia);
        uint8_t b=(uint8_t)(c.b*a+(p&0xFF)*ia);
        uint8_t na=(uint8_t)std::min(255,(int)(sa+da*(1-a)));
        p=(uint32_t(na)<<24)|(uint32_t(r)<<16)|(uint32_t(g)<<8)|uint32_t(b);
    }
}

// ---------- Event handling ----------
void handleClick(int x,int y){
    // rebuild hits happens in render; here just scan
    for(auto&h:app.hits){
        if(!ptInRect(x,y,h.r))continue;
        switch(h.action){
        case 100: app.tool=h.param; app.status=std::string(TOOL_NAMES[h.param])+" selected"; break;
        case 200:
            if(h.param==0){
                // swap: invert current color
                app.currentColor={uint8_t(255-app.currentColor.r),uint8_t(255-app.currentColor.g),uint8_t(255-app.currentColor.b),255};
            } else {
                app.currentColor={0,0,0,255};
            }
            break;
        case 300:
            app.currentColor=u32color(PALETTE[h.param]);
            break;
        case 400:
            app.activeLayer=h.param;
            break;
        case 401:
            app.layers.insert(app.layers.begin(),"Layer "+std::to_string(app.layers.size()+1));
            app.activeLayer=0; break;
        case 402:
            app.layers.insert(app.layers.begin()+app.activeLayer,app.layers[app.activeLayer]+" Copy");
            break;
        case 403:
            if(app.layers.size()>1){app.layers.erase(app.layers.begin()+app.activeLayer);
                if(app.activeLayer>0)--app.activeLayer;}
            break;
        case 500: app.status="Playing..."; break;
        case 501: if(app.frameCount<48)++app.frameCount; break;
        case 502: if(app.frameCount>1)--app.frameCount;
                  if(app.selectedFrame>=app.frameCount)app.selectedFrame=app.frameCount-1;
                  break;
        case 600: app.selectedFrame=h.param; app.status="Frame "+std::to_string(h.param+1); break;
        case 900:
            app.dialogOpen=true; app.dialogStart=SDL_GetTicks();
            break;
        case 901: app.dialogOpen=false; break;
        }
        return;
    }
    // Toolbar buttons (top bar) — check separately
    {
        SDL_Rect runB{app.rToolbar.x+280+16+3*32,app.rToolbar.y+5,90,28};
        if(ptInRect(x,y,runB)){app.dialogOpen=true;app.dialogStart=SDL_GetTicks();return;}
    }
    // Canvas click
    if(ptInRect(x,y,app.rCanvasDraw)){
        int cxp=(x-app.rCanvasDraw.x)/app.canvasScale;
        int cyp=(y-app.rCanvasDraw.y)/app.canvasScale;
        if(cxp>=0&&cxp<128&&cyp>=0&&cyp<128){
            if(app.tool==T_PENCIL) setPixel(cxp,cyp,app.currentColor,app.brushSize);
            else if(app.tool==T_ERASER){SDL_Color er{0,0,0,0};setPixel(cxp,cyp,er,app.brushSize);}
            else if(app.tool==T_PICKER){
                uint32_t p=app.pixels[cyp*128+cxp];
                app.currentColor={(uint8_t)((p>>16)&0xFF),(uint8_t)((p>>8)&0xFF),(uint8_t)(p&0xFF),255};
            }
            else if(app.tool==T_FILL){ setPixel(cxp,cyp,app.currentColor,1); }
            updateCanvasTexture();
            app.drawing=true; app.px=cxp; app.py=cyp;
        }
    }
}

// ---------- Init ----------
bool initApp(){
    if(SDL_Init(SDL_INIT_VIDEO)<0){fprintf(stderr,"SDL_Init: %s\n",SDL_GetError());return false;}
    if(TTF_Init()<0){fprintf(stderr,"TTF_Init: %s\n",SDL_GetError());return false;}
    int imgFlags=IMG_INIT_PNG;
    if(!(IMG_Init(imgFlags)&imgFlags)){fprintf(stderr,"IMG_Init: %s\n",IMG_GetError());return false;}

    app.win=SDL_CreateWindow("PIXELFORGE — Pixel Art & Animation Studio",
        SDL_WINDOWPOS_CENTERED,SDL_WINDOWPOS_CENTERED,WIN_W,WIN_H,SDL_WINDOW_SHOWN);
    if(!app.win)return false;
    app.ren=SDL_CreateRenderer(app.win,-1,SDL_RENDERER_ACCELERATED|SDL_RENDERER_PRESENTVSYNC);
    if(!app.ren)app.ren=SDL_CreateRenderer(app.win,-1,SDL_RENDERER_SOFTWARE);
    if(!app.ren)return false;

    app.f12=tryFont(13,false);
    app.f12b=tryFont(13,true);
    app.f11=tryFont(12,false);
    app.f10=tryFont(11,false);
    if(!app.f12){fprintf(stderr,"No font found\n");return false;}

    app.pixels.assign(128*128,0);
    app.canvasTex=SDL_CreateTexture(app.ren,SDL_PIXELFORMAT_ARGB8888,
                                    SDL_TEXTUREACCESS_STREAMING,128,128);
    SDL_SetTextureBlendMode(app.canvasTex,SDL_BLENDMODE_BLEND);
    updateCanvasTexture();

    computeCanvasRect();
    return true;
}
void closeApp(){
    for(auto&kv:app.icons)if(kv.second)SDL_DestroyTexture(kv.second);
    if(app.spectrumTex)SDL_DestroyTexture(app.spectrumTex);
    if(app.hueTex)SDL_DestroyTexture(app.hueTex);
    if(app.canvasTex)SDL_DestroyTexture(app.canvasTex);
    if(app.f12)TTF_CloseFont(app.f12);
    if(app.f12b)TTF_CloseFont(app.f12b);
    if(app.f11)TTF_CloseFont(app.f11);
    if(app.f10)TTF_CloseFont(app.f10);
    if(app.ren)SDL_DestroyRenderer(app.ren);
    if(app.win)SDL_DestroyWindow(app.win);
    IMG_Quit();TTF_Quit();SDL_Quit();
}

// ---------- Main ----------
int main(int,char**){
    if(!initApp())return 1;
    bool running=true;
    while(running){
        SDL_Event e;
        while(SDL_PollEvent(&e)){
            switch(e.type){
            case SDL_QUIT: running=false; break;
            case SDL_MOUSEMOTION:
                app.mx=e.motion.x; app.my=e.motion.y;
                if(app.drawing&&ptInRect(app.mx,app.my,app.rCanvasDraw)){
                    int cxp=(app.mx-app.rCanvasDraw.x)/app.canvasScale;
                    int cyp=(app.my-app.rCanvasDraw.y)/app.canvasScale;
                    if(cxp>=0&&cxp<128&&cyp>=0&&cyp<128&&(cxp!=app.px||cyp!=app.py)){
                        if(app.tool==T_PENCIL)setPixel(cxp,cyp,app.currentColor,app.brushSize);
                        else if(app.tool==T_ERASER){SDL_Color er{0,0,0,0};setPixel(cxp,cyp,er,app.brushSize);}
                        updateCanvasTexture();
                        app.px=cxp;app.py=cyp;
                    }
                }
                break;
            case SDL_MOUSEBUTTONDOWN:
                if(e.button.button==SDL_BUTTON_LEFT){
                    app.mx=e.button.x; app.my=e.button.y;
                    app.mouseDown=true;
                    // rebuild hit regions by drawing once? simpler: click after next render
                    // But hits are empty on first frame. Force a rebuild:
                }
                break;
            case SDL_MOUSEBUTTONUP:
                if(e.button.button==SDL_BUTTON_LEFT){
                    if(app.mouseDown){
                        // perform click using hit regions built during last frame
                        handleClick(e.button.x,e.button.y);
                        app.mouseDown=false;
                    }
                    app.drawing=false;
                }
                break;
            }
        }

        // ---- Render ----
        app.hits.clear();
        SDL_SetRenderDrawColor(app.ren,C_DESKTOP.r,C_DESKTOP.g,C_DESKTOP.b,255);
        SDL_RenderClear(app.ren);

        drawTitlebar();
        drawMenubar();
        drawToolbar();
        drawToolOptions();
        drawToolsColumn();
        drawLeftPanel();
        drawCanvasPanel();
        drawRightPanel();
        drawTimeline();
        drawStatusbar();

        SDL_RenderPresent(app.ren);
    }
    closeApp();
    return 0;
}
CPP_END

# ---------- 5) run.sh ----------
cat > run.sh << 'RUN_END'
#!/bin/bash
cd "$(dirname "$0")/build" || exit 1
if [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
    echo "ERROR: No display detected."
    echo "  On Windows 11 with WSLg: should work by default."
    echo "  On Windows 10: install VcXsrv, run it, then: export DISPLAY=\$(cat /etc/resolv.conf | grep nameserver | awk '{print \$2}'):0"
    exit 1
fi
exec ./pixelforge "$@"
RUN_END
chmod +x run.sh

# ---------- 6) Build ----------
echo "==> Configuring CMake..."
cmake -B build -DCMAKE_BUILD_TYPE=Release -Wno-dev

echo "==> Building..."
cmake --build build -j"$(nproc)"

echo ""
echo "============================================"
echo "  ✅  Build complete!"
echo "============================================"
echo "  Run:    ./run.sh"
echo "  Or:     cd build && ./pixelforge"
echo "============================================"
