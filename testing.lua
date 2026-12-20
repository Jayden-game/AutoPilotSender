

local function drawBar(mon, pct, eta, dist)
    local mon = mon or peripheral.find("monitor")
    pct = math.max(0, math.min(1, pct or 0))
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
end

drawBar(nil, 0.42, 30,500)