
const $ = id => document.getElementById(id);

const canvas = $('canvas');
const ctx = canvas.getContext('2d');

let currentColor = '#2649a1';
let currentTool = 'Pencil';
let drawing = false;
let layers = ['Sketch', 'Line Art', 'Color', 'Background'];
let activeLayer = 0;
let frameCount = 24;
let selectedFrame = 0;
let history = [];
let redoStack = [];

const colors = [
    '#000000','#333333','#666666','#999999',
    '#cccccc','#ffffff','#7f0000','#ff0000',
    '#ff8000','#ffff00','#80ff00','#00aa00',
    '#008080','#00ffff','#0000ff','#8000ff',
    '#ff00ff','#804000','#c08040','#ffcc99',
    '#7f3f00','#426b35','#a0c850','#e8d080',
    '#24385b','#4169a1','#6495ed','#9bc5e8',
    '#5b294f','#a54c78','#d47fa5','#efb7d0'
];

function initializeCanvas() {
    ctx.clearRect(0, 0, 128, 128);
}

function saveHistory() {
    history.push(ctx.getImageData(0, 0, 128, 128));
    if (history.length > 35) history.shift();
    redoStack = [];
}

function undo() {
    if (!history.length) return;
    redoStack.push(ctx.getImageData(0, 0, 128, 128));
    ctx.putImageData(history.pop(), 0, 0);
}

function redo() {
    if (!redoStack.length) return;
    history.push(ctx.getImageData(0, 0, 128, 128));
    ctx.putImageData(redoStack.pop(), 0, 0);
}

function createPalette() {
    colors.forEach(color => {
        const button = document.createElement('button');
        button.className = 'swatch';
        button.style.background = color;
        button.title = color;
        button.onclick = () => setColor(color);
        $('palette').appendChild(button);
    });
}

function setColor(color) {
    currentColor = color;
    $('hex').value = color.slice(1);
    $('colorPreview').style.background = color;

    const value = parseInt(color.slice(1), 16);

    $('red').value = value >> 16 & 255;
    $('green').value = value >> 8 & 255;
    $('blue').value = value & 255;
}

function getCoordinates(event) {
    const rect = canvas.getBoundingClientRect();

    return {
        x: Math.max(0, Math.min(127,
            Math.floor((event.clientX - rect.left) * 128 / rect.width))),
        y: Math.max(0, Math.min(127,
            Math.floor((event.clientY - rect.top) * 128 / rect.height)))
    };
}

function paint(event) {
    const {x, y} = getCoordinates(event);

    $('coordinates').textContent = `X: ${x} Y: ${y} RGBA`;

    if (currentTool === 'Picker') {
        const data = ctx.getImageData(x, y, 1, 1).data;
        setColor('#' + [data[0], data[1], data[2]]
            .map(v => v.toString(16).padStart(2, '0')).join(''));
        return;
    }

    if (currentTool === 'Eraser') {
        ctx.clearRect(x, y, 1, 1);
        return;
    }

    if (currentTool === 'Fill') {
        ctx.fillStyle = currentColor;
        ctx.fillRect(0, 0, 128, 128);
        return;
    }

    if (currentTool === 'Pencil') {
        const size = Number($('brushSize').value);

        ctx.globalAlpha = Number($('opacity').value) / 100;
        ctx.fillStyle = currentColor;
        ctx.fillRect(x, y, size, size);
        ctx.globalAlpha = 1;
    }
}

canvas.addEventListener('pointerdown', event => {
    drawing = true;
    saveHistory();
    canvas.setPointerCapture(event.pointerId);
    paint(event);
});

canvas.addEventListener('pointermove', event => {
    if (drawing) paint(event);
});

canvas.addEventListener('pointerup', () => drawing = false);
canvas.addEventListener('pointercancel', () => drawing = false);

function selectTool(button) {
    currentTool = button.dataset.tool;
    $('toolName').textContent = currentTool;

    document.querySelectorAll('[data-tool]').forEach(item => {
        item.classList.toggle('active', item === button);
    });

    $('status').textContent = currentTool + ' tool selected';
}

document.querySelectorAll('[data-tool]').forEach(button => {
    button.onclick = () => selectTool(button);
});

$('undo').onclick = undo;
$('redo').onclick = redo;

$('hex').onchange = event => {
    let value = event.target.value.replace('#', '');
    if (/^[0-9a-f]{6}$/i.test(value)) setColor('#' + value);
};

['red', 'green', 'blue'].forEach(id => {
    $(id).oninput = () => {
        const r = Number($('red').value);
        const g = Number($('green').value);
        const b = Number($('blue').value);

        setColor('#' + [r, g, b]
            .map(v => v.toString(16).padStart(2, '0')).join(''));
    };
});

$('opacity').oninput = event => {
    $('opacityValue').textContent = event.target.value + '%';
};

$('pixelGrid').onchange = event => {
    canvas.style.backgroundImage = event.target.checked
        ? 'linear-gradient(to right,#0003 1px,transparent 1px),linear-gradient(to bottom,#0003 1px,transparent 1px)'
        : 'none';
};

$('gridToggle').onclick = () => {
    $('pixelGrid').checked = !$('pixelGrid').checked;
    $('pixelGrid').dispatchEvent(new Event('change'));
    $('gridToggle').classList.toggle('active', $('pixelGrid').checked);
};

function renderLayers() {
    const container = $('layers');
    container.innerHTML = '';

    layers.forEach((name, index) => {
        const row = document.createElement('div');
        row.className = 'layer' + (index === activeLayer ? ' active' : '');
        row.textContent = '◉　' + name;

        row.onclick = () => {
            activeLayer = index;
            $('layerName').value = name;
            renderLayers();
        };

        container.appendChild(row);
    });
}

$('addLayer').onclick = () => {
    layers.unshift('Layer ' + (layers.length + 1));
    activeLayer = 0;
    renderLayers();
};

$('duplicateLayer').onclick = () => {
    layers.splice(activeLayer, 0, layers[activeLayer] + ' Copy');
    renderLayers();
};

$('deleteLayer').onclick = () => {
    if (layers.length <= 1) return;

    layers.splice(activeLayer, 1);
    activeLayer = Math.max(0, activeLayer - 1);
    renderLayers();
};

$('layerName').onchange = event => {
    layers[activeLayer] = event.target.value;
    renderLayers();
};

function renderTimeline() {
    const header = $('frameHeader');
    const rows = $('frameRows');

    header.innerHTML = '<span>Layer / Frame</span>';

    for (let i = 1; i <= frameCount; i++) {
        const cell = document.createElement('span');
        cell.textContent = i;
        header.appendChild(cell);
    }

    rows.innerHTML = '';

    layers.forEach(name => {
        const row = document.createElement('div');
        row.className = 'frame-row';

        const label = document.createElement('div');
        label.className = 'frame-name';
        label.textContent = '◉　' + name;
        row.appendChild(label);

        for (let i = 0; i < frameCount; i++) {
            const cell = document.createElement('div');
            cell.className = 'frame-cell';

            if (i % 3 === 0) cell.classList.add('key');
            if (i === selectedFrame) cell.classList.add('selected');

            cell.onclick = () => {
                selectedFrame = i;
                renderTimeline();
                $('status').textContent = 'Frame ' + (i + 1);
            };

            row.appendChild(cell);
        }

        rows.appendChild(row);
    });
}

$('addFrame').onclick = () => {
    frameCount = Math.min(48, frameCount + 1);
    renderTimeline();
};

$('deleteFrame').onclick = () => {
    frameCount = Math.max(1, frameCount - 1);
    selectedFrame = Math.min(selectedFrame, frameCount - 1);
    renderTimeline();
};

$('play').onclick = event => {
    const button = event.currentTarget;
    button.classList.toggle('active');
    button.textContent = button.classList.contains('active') ? 'Ⅱ' : '▶';
};

$('task').onclick = () => {
    const dialog = $('taskDialog');
    const bar = $('progressBar');
    dialog.style.display = 'flex';

    let progress = 0;

    const timer = setInterval(() => {
        progress += 5;
        bar.style.width = progress + '%';

        if (progress >= 100) {
            clearInterval(timer);
            $('closeDialog').textContent = 'Close';
        }
    }, 100);

    $('closeDialog').onclick = () => {
        clearInterval(timer);
        dialog.style.display = 'none';
        bar.style.width = '0%';
        $('closeDialog').textContent = 'Cancel';
    };
};

$('swapColors').onclick = () => setColor('#ffffff');
$('defaultColors').onclick = () => setColor('#000000');

$('save').onclick = () => {
    $('status').textContent = 'PXF save pipeline pending';
};

$('open').onclick = () => {
    $('status').textContent = 'Project import pipeline pending';
};

createPalette();
renderLayers();
renderTimeline();
initializeCanvas();
setColor(currentColor);
