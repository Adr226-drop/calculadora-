Application = {
    content = {
        width = 720,
        height = 1280,
        scale = "letterBox",
        fps = 60
    }
}
display.setStatusBar(display.HiddenStatusBar)

-- ====== 1. Configuración de Colores ======
local BG      = { 0.15, 0.40, 0.90 } -- Azul más vibrante
local BLACK   = { 0, 0, 0 }
local WHITE   = { 1, 1, 1 }
local BUTTON_BG = { 0.1, 0.1, 0.1 }  -- Gris muy oscuro para botones

-- ====== 2. Fondo ======
local bg = display.newRect(display.contentCenterX, display.contentCenterY,
                           display.actualContentWidth, display.actualContentHeight)
bg:setFillColor(unpack(BG))

-- ====== 3. Gestión de Área Segura ======
local safeTop    = display.safeScreenOriginY
local safeLeft   = display.safeScreenOriginX
local safeW      = display.safeActualContentWidth
local safeH      = display.safeActualContentHeight

-- ====== 4. Funciones de UI Mejoradas ======

-- Etiquetas más grandes (Aumentado de 42 a 55)
local function makeLabelLeft(text, x, y)
    local t = display.newText({
        text = text,
        x = x, y = y,
        font = native.systemFontBold,
        fontSize = 55 
    })
    t.anchorX = 0
    t:setFillColor(unpack(WHITE))
    return t
end

-- Título de resultado más grande (Aumentado de 46 a 60)
local function makeLabelCenter(text, x, y, size)
    local t = display.newText({
        text = text,
        x = x, y = y,
        font = native.systemFontBold,
        fontSize = size or 60
    })
    t:setFillColor(unpack(WHITE))
    return t
end

-- Input más alto y con texto más grande
local function makeInput(x, y, w, h)
    local border = display.newRect(x, y, w, h)
    border:setFillColor(1, 1, 1) -- Fondo blanco para el input
    border.strokeWidth = 6
    border:setStrokeColor(unpack(BLACK))

    local tf = native.newTextField(x, y, w - 20, h - 10)
    tf.inputType = "number"
    tf.hasBackground = false
    tf.align = "center"
    tf.size = 45 -- Texto interno más grande
    tf:setTextColor(0, 0, 0)

    return tf, border
end

-- Botones MASIVOS (Aumentado tamaño de fuente de 96 a 120)
local function makeButton(symbol, x, y, size, onTap)
    local r = display.newRoundedRect(x, y, size, size, 20) -- Bordes redondeados
    r:setFillColor(unpack(BUTTON_BG))
    r.strokeWidth = 4
    r:setStrokeColor(1,1,1, 0.5)

    local txt = display.newText({
        text = symbol,
        x = x, y = y - 5, -- Ajuste visual centrado
        font = native.systemFontBold,
        fontSize = 120 
    })
    txt:setFillColor(unpack(WHITE))

    r:addEventListener("tap", function()
        -- Efecto visual simple al tocar
        transition.to(r, { time=100, xScale=0.9, yScale=0.9, onComplete=function()
            transition.to(r, { time=100, xScale=1, yScale=1 })
        end})
        onTap()
        return true
    end)

    return r, txt
end

-- ====== 5. Lógica ======
local function formatNumber(n)
    if n == math.floor(n) then return tostring(n) end
    local s = string.format("%.4f", n)
    s = s:gsub("(%..-)0+$", "%1"):gsub("%.$", "")
    return s
end

-- ====== 6. Layout Ajustado ======

local marginX = safeLeft + safeW * 0.10
local fieldW  = safeW * 0.80
local fieldH  = 110 -- Altura fija más cómoda para dedos

local y1Label = safeTop + safeH * 0.12
local y1Field = safeTop + safeH * 0.20
local y2Label = safeTop + safeH * 0.32
local y2Field = safeTop + safeH * 0.40
local yResTitle = safeTop + safeH * 0.52
local yResValue = safeTop + safeH * 0.60

makeLabelLeft("Número 1:", marginX, y1Label)
local tf1 = makeInput(display.contentCenterX, y1Field, fieldW, fieldH)

makeLabelLeft("Número 2:", marginX, y2Label)
local tf2 = makeInput(display.contentCenterX, y2Field, fieldW, fieldH)

makeLabelCenter("RESULTADO", display.contentCenterX, yResTitle, 50)

-- Texto de resultado MAS GRANDE (Aumentado a 100)
local resValue = display.newText({
    text = "---",
    x = display.contentCenterX,
    y = yResValue,
    font = native.systemFontBold,
    fontSize = 100
})
resValue:setFillColor(1, 1, 0) -- Amarillo para que resalte mucho

-- ====== 7. Botones Gigantes ======

local btnSize = safeW * 0.32 -- Botones mucho más anchos
local gapX    = safeW * 0.22
local baseY   = safeTop + safeH * 0.78
local gapY    = safeH * 0.14

local function operate(op)
    native.setKeyboardFocus(nil)
    local a = tonumber(tf1.text:gsub(",", "."))
    local b = tonumber(tf2.text:gsub(",", "."))

    if not a or not b then
        native.showAlert("Atención", "Introduce ambos números", {"OK"})
        return
    end

    local r
    if op == "+" then r = a + b
    elseif op == "-" then r = a - b
    elseif op == "x" then r = a * b
    elseif op == "/" then
        if b == 0 then 
            native.showAlert("Error", "División por cero", {"OK"}) 
            return 
        end
        r = a / b
    end
    resValue.text = formatNumber(r)
end

makeButton("+", display.contentCenterX - gapX, baseY, btnSize, function() operate("+") end)
makeButton("-", display.contentCenterX + gapX, baseY, btnSize, function() operate("-") end)
makeButton("×", display.contentCenterX - gapX, baseY + gapY, btnSize, function() operate("x") end)
makeButton("÷", display.contentCenterX + gapX, baseY + gapY, btnSize, function() operate("/") end)

-- Cerrar teclado al tocar fondo
bg:addEventListener("tap", function() native.setKeyboardFocus(nil) end)
