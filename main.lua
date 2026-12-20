
local mf = require("morefonts")

local text = ""
local Ytext = ""

local Xselected = false
local Yselected = false

local Screem = true

local MonShow = false

local cursorVisible = true
local YcursorVisible = true
local frameN = 0
local blinkTimer = 0.5

local img1 = paintutils.loadImage("001-Layer-1.nfp")
local img2 = paintutils.loadImage("002-Layer-2.nfp")
local img = paintutils.loadImage("004-Layer-3.nfp")
local img4 = paintutils.loadImage("005-Layer-4.nfp")
local img5 = paintutils.loadImage("003-Layer-5.nfp")

local layer4X = 1
local layer4Y = 1

local function drawBar(opts)
  mon = mon or peripheral.find("monitor")
  if not mon then return false, "no monitor" end

  opts = opts or {}
  local pct = math.max(0, math.min(1, opts.pct or 0))
  local eta = opts.eta
  local dist = opts.dist

  local w, h = mon.getSize()
  local label = string.format("%3d%%", math.floor(pct * 100 + 0.5))
  local barW = math.max(1, w - #label - 1)
  local fill = math.floor(barW * pct + 0.5)
  local row = math.max(1, math.floor(h / 2))

  mon.setBackgroundColor(colors.black)
  mon.clear()

  mon.setCursorPos(1, row)
  mon.setBackgroundColor(colors.gray)
  mon.write(string.rep(" ", barW))
  mon.setBackgroundColor(colors.lime)
  mon.write(string.rep(" ", fill))

  mon.setBackgroundColor(colors.black)
  mon.setTextColor(colors.white)
  mon.setCursorPos(barW + 2, row)
  mon.write(label)

  if row + 1 <= h then
    local m = eta and math.floor(eta / 60) or 0
    local s = eta and math.floor(eta % 60) or 0
    mon.setCursorPos(1, row + 1)
    mon.setTextColor(colors.cyan)
    mon.write(eta and string.format("ETA %02d:%02d", m, s) or "ETA --:--")
  end

  if row + 2 <= h then
    mon.setCursorPos(1, row + 2)
    mon.setTextColor(colors.yellow)
    mon.write(dist and string.format("DST %.0fm", dist) or "DST --")
  end

  return true
end

for y, row in pairs(img) do
    if Screem == false then
        for x, color in pairs(row) do
            if color == colors.white then
                row[x] = colors.red
            end
        end
    else 
        for x, color in pairs(row) do
            if color == colors.white then
                row[x] = colors.green
            end
        end
    end
end

local logDir = "log"
local logFile = logDir .. "/log.txt"

if not fs.exists(logDir) then
    fs.makeDir(logDir)
end

local function log(message)
    local file = fs.open(logFile, "a")

    file.writeLine(
        "[" .. os.date("%H:%M:%S") .. "] " .. tostring(message)
    )

    file.close()
end

local function writeX(text)
    term.setBackgroundColor(colors.pink)
    local displayText = string.sub(tostring(text), -7)

    if Xselected and cursorVisible then
        displayText = displayText .. "|"
    end

    mf.writeOn(term, "        ", 8.1, 4.5, {
        font = "fonts/my 3x5 tiny mono pixel font",
    })

    mf.writeOn(term, displayText, 8.1, 4.5, {
        font = "fonts/my 3x5 tiny mono pixel font",
    })
end

local function writeY(text)
    term.setBackgroundColor(colors.pink)
    local displayText = string.sub(tostring(text), -7)

    if Yselected and YcursorVisible then
        displayText = displayText .. "|"
    end

    mf.writeOn(term, "        ", 8.1, 14.5, {
        font = "fonts/my 3x5 tiny mono pixel font",
    })

    mf.writeOn(term, displayText, 8.1, 14.5, {
        font = "fonts/my 3x5 tiny mono pixel font",
    })
end

local function draw(x, y)
    layer4X = x or layer4X
    layer4Y = y or layer4Y

    term.setBackgroundColor(colors.pink)
    term.setTextColor(colors.white)
    term.clear()

    paintutils.drawImage(img1, 1, 1)
    paintutils.drawImage(img2, 1, 1)
    paintutils.drawImage(img, 1, 1)
    paintutils.drawImage(img4, layer4X, layer4Y)
    paintutils.drawImage(img5, 1, 1)

    writeX(text)
    writeY(Ytext)
end

local function playDFPWM(filename)
    local speaker = peripheral.find("speaker")
    if not speaker then error("No speaker connected") end

    local dfpwm = require("cc.audio.dfpwm")
    local decoder = dfpwm.make_decoder()

    local file = fs.open(filename, "rb")
    if not file then error("File not found: " .. filename) end

    while true do
        local chunk = file.read(16 * 1024)
        if not chunk then break end

        local buffer = decoder(chunk)

        while not speaker.playAudio(buffer) do
            os.pullEvent("speaker_audio_empty")
        end
    end

    file.close()
end

playDFPWM("u_31vnwfmzt6-error-126627.dfpwm")

local function isInsideImg(x, y, image)
    return image[y] ~= nil and image[y][x] ~= nil
end

local function AnimArrow(int)
    local drawArrowInt = int or 0.005
    local frame = os.startTimer(drawArrowInt)

    repeat
        local x, q = os.pullEvent()

        if x == "timer" and q == frame then
            frameN = frameN + 1
            frame = os.startTimer(drawArrowInt)
            log("Frame: ".. frameN)
            draw(frameN,1)
        end
    until frameN == 14
    os.sleep(0.25)
    draw(1, 1)
    log("sent")
end


local function isInside(x, y, x1, y1, x2, y2)
    return x >= x1 and x <= x2
       and y >= y1 and y <= y2
end

local numberKeys = {
    [keys.zero] = "0",
    [keys.one] = "1",
    [keys.two] = "2",
    [keys.three] = "3",
    [keys.four] = "4",
    [keys.five] = "5",
    [keys.six] = "6",
    [keys.seven] = "7",
    [keys.eight] = "8",
    [keys.nine] = "9"
}

draw(1, 1)



local timer = os.startTimer(blinkTimer)
local Ytimer = os.startTimer(blinkTimer)

while true do
    local a, b, c, d, e = os.pullEvent()

    if a == "key" then
        if Xselected then
            if b == keys.backspace then
                text = text:sub(1, -2)
            elseif numberKeys[b] then
                text = text .. numberKeys[b]
            end

            cursorVisible = true
            writeX(text)

        elseif Yselected then
            if b == keys.backspace then
                Ytext = Ytext:sub(1, -2)
            elseif numberKeys[b] then
                Ytext = Ytext .. numberKeys[b]
            end

            YcursorVisible = true
            writeY(Ytext)
        end

    elseif a == "mouse_click" then
        if b == 1 and isInside(c, d, 7, 2, 24, 8) then
            Xselected = true
            Yselected = false

            cursorVisible = true
            YcursorVisible = false

            log("X selection: " .. tostring(Xselected))

            writeX(text)
            writeY(Ytext)

        elseif b == 1 and isInside(c, d, 7, 12, 24, 18) then
            Yselected = true
            Xselected = false

            YcursorVisible = true
            cursorVisible = false

            log("Y selection: " .. tostring(Yselected))

            writeX(text)
            writeY(Ytext)

        elseif isInsideImg(c,d, img4) then
            if (tonumber(Ytext) or 0) > 0 and (tonumber(text) or 0) > 0 then
                AnimArrow()
                Ytext = ""
                text =""
                draw(1,1)
            else
                playDFPWM("u_31vnwfmzt6-error-126627.dfpwm")
            end

        elseif isInsideImg(c,d,img) and Screem then 
            MonShow = true

        else
            Xselected = false
            Yselected = false

            cursorVisible = false
            YcursorVisible = false

            writeX(text)
            writeY(Ytext)
        end

    elseif a == "timer" then
        if b == timer then
            if Xselected then
                cursorVisible = not cursorVisible
                writeX(text)
            end

            timer = os.startTimer(blinkTimer)

        elseif b == Ytimer then
            if Yselected then
                YcursorVisible = not YcursorVisible
                writeY(Ytext)
            end

            Ytimer = os.startTimer(blinkTimer)
        end
    end
end
