-- ═══════════════════════════════════════════════════════════════
--  AD HUB V.48.1 — REPARADO + FIX VERIFICACIÓN → HUB
--  Fixes: race condition ALLOWED / kg.Parent tras Destroy
-- ═══════════════════════════════════════════════════════════════

local _DEBUG = true
local function dbg(msg)
    if _DEBUG then
        pcall(function() print("[ADHUB] "..tostring(msg)) end)
    end
end
dbg("=== INICIO SCRIPT ===")

local _P, _LP, _RS, _T, _UIS
do
    local ok, err = pcall(function()
        _P   = game:GetService("Players")
        _LP  = _P.LocalPlayer
        _RS  = game:GetService("RunService")
        _T   = game:GetService("TweenService")
        _UIS = game:GetService("UserInputService")
    end)
    if not ok then
        warn("[ADHUB] Error crítico cargando servicios:", err)
        return
    end
    dbg("Servicios OK · LP=".._LP.Name)
end

if not _G.ADHUB then _G.ADHUB = {} end
_G.ADHUB.ALLOWED = false
_G.ADHUB.CLOSED = false
_G.ADHUB.VERSION = "48.1"

-- ═══════════════════════════════════════════════════════════════
--  BLOQUE 1: GET KEY
-- ═══════════════════════════════════════════════════════════════
local GROUP_ID  = 172431427
local GROUP_URL = "https://www.roblox.com/communities/172431427/Mylife-store"

local KCT = {
    BG=Color3.fromRGB(14,14,18), Card=Color3.fromRGB(28,28,38),
    Tx=Color3.fromRGB(245,245,250), Sb=Color3.fromRGB(140,140,160),
    A=Color3.fromRGB(130,110,250), G=Color3.fromRGB(110,200,100),
    Rd=Color3.fromRGB(230,90,90), Gd=Color3.fromRGB(230,180,90),
    Bl=Color3.fromRGB(100,160,240), Ln=Color3.fromRGB(45,45,60),
}

local function buildGetKey()
    local KG = Instance.new("ScreenGui")
    KG.Name = "ADHUB_GetKey"
    KG.ResetOnSpawn = false
    KG.DisplayOrder = 10000
    KG.IgnoreGuiInset = true
    KG.Parent = _LP:WaitForChild("PlayerGui")

    local backdrop = Instance.new("Frame", KG)
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = KCT.BG
    backdrop.BackgroundTransparency = 0.35
    backdrop.BorderSizePixel = 0
    backdrop.Active = true

    local M = Instance.new("Frame", backdrop)
    M.Size = UDim2.new(0, 400, 0, 460)
    M.Position = UDim2.new(0.5, -200, 0.5, -230)
    M.BackgroundColor3 = KCT.BG
    M.BorderSizePixel = 0
    M.ClipsDescendants = true
    Instance.new("UICorner", M).CornerRadius = UDim.new(0, 12)
    local mStroke = Instance.new("UIStroke", M)
    mStroke.Color = KCT.A
    mStroke.Thickness = 1

    local header = Instance.new("Frame", M)
    header.Size = UDim2.new(1, 0, 0, 56)
    header.BackgroundColor3 = KCT.Card
    header.BorderSizePixel = 0
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

    local hFix = Instance.new("Frame", header)
    hFix.Size = UDim2.new(1, 0, 0, 12)
    hFix.Position = UDim2.new(0, 0, 1, -12)
    hFix.BackgroundColor3 = KCT.Card
    hFix.BorderSizePixel = 0

    local hTitle = Instance.new("TextLabel", header)
    hTitle.Size = UDim2.new(1, -20, 0, 28)
    hTitle.Position = UDim2.new(0, 14, 0, 8)
    hTitle.BackgroundTransparency = 1
    hTitle.Text = "🔐 AD HUB V.48 — ACCESO"
    hTitle.TextColor3 = KCT.A
    hTitle.Font = Enum.Font.GothamBold
    hTitle.TextSize = 14
    hTitle.TextXAlignment = Enum.TextXAlignment.Left

    local hSub = Instance.new("TextLabel", header)
    hSub.Size = UDim2.new(1, -20, 0, 14)
    hSub.Position = UDim2.new(0, 14, 0, 34)
    hSub.BackgroundTransparency = 1
    hSub.Text = "Verificación de membresía requerida"
    hSub.TextColor3 = KCT.Sb
    hSub.Font = Enum.Font.Gotham
    hSub.TextSize = 10
    hSub.TextXAlignment = Enum.TextXAlignment.Left

    local xBtn = Instance.new("TextButton", M)
    xBtn.Size = UDim2.new(0, 20, 0, 20)
    xBtn.Position = UDim2.new(1, -26, 0, 8)
    xBtn.BackgroundColor3 = KCT.Rd
    xBtn.Text = "×"
    xBtn.TextColor3 = Color3.new(1, 1, 1)
    xBtn.Font = Enum.Font.GothamBold
    xBtn.TextSize = 14
    xBtn.BorderSizePixel = 0
    xBtn.AutoButtonColor = false
    Instance.new("UICorner", xBtn).CornerRadius = UDim.new(0, 5)

    local content = Instance.new("ScrollingFrame", M)
    content.Size = UDim2.new(1, -20, 1, -70)
    content.Position = UDim2.new(0, 10, 0, 62)
    content.BackgroundTransparency = 1
    content.BorderSizePixel = 0
    content.ScrollBarThickness = 3
    content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    content.CanvasSize = UDim2.new(0, 0, 0, 0)

    local cLayout = Instance.new("UIListLayout", content)
    cLayout.Padding = UDim.new(0, 4)
    cLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local cPadding = Instance.new("UIPadding", content)
    cPadding.PaddingTop = UDim.new(0, 2)
    cPadding.PaddingBottom = UDim.new(0, 4)
    cPadding.PaddingLeft = UDim.new(0, 2)
    cPadding.PaddingRight = UDim.new(0, 2)

    local function mkCard(parent, h, order)
        local c = Instance.new("Frame", parent)
        c.Size = UDim2.new(1, 0, 0, h)
        c.BackgroundColor3 = KCT.Card
        c.BorderSizePixel = 0
        c.LayoutOrder = order or 0
        Instance.new("UICorner", c).CornerRadius = UDim.new(0, 6)
        local s = Instance.new("UIStroke", c)
        s.Color = KCT.Ln
        s.Thickness = 1
        return c
    end

    local function mkInfo(parent, order, title, body, accent)
        local c = mkCard(parent, 96, order)
        local acc = Instance.new("Frame", c)
        acc.Size = UDim2.new(0, 3, 1, -12)
        acc.Position = UDim2.new(0, 6, 0, 6)
        acc.BackgroundColor3 = accent or KCT.A
        acc.BorderSizePixel = 0
        Instance.new("UICorner", acc).CornerRadius = UDim.new(1, 0)

        local t = Instance.new("TextLabel", c)
        t.Size = UDim2.new(1, -22, 0, 16)
        t.Position = UDim2.new(0, 16, 0, 8)
        t.BackgroundTransparency = 1
        t.Text = title
        t.TextColor3 = accent or KCT.A
        t.Font = Enum.Font.GothamBold
        t.TextSize = 10
        t.TextXAlignment = Enum.TextXAlignment.Left

        local b = Instance.new("TextLabel", c)
        b.Size = UDim2.new(1, -22, 0, 66)
        b.Position = UDim2.new(0, 16, 0, 26)
        b.BackgroundTransparency = 1
        b.Text = body
        b.TextColor3 = KCT.Tx
        b.Font = Enum.Font.Gotham
        b.TextSize = 10
        b.TextWrapped = true
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.TextYAlignment = Enum.TextYAlignment.Top
        return c
    end

    local function mkButton(parent, order, text, color)
        local b = Instance.new("TextButton", parent)
        b.Size = UDim2.new(1, 0, 0, 32)
        b.BackgroundColor3 = KCT.Card
        b.Text = text
        b.TextColor3 = color or KCT.A
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.LayoutOrder = order or 0
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        local s = Instance.new("UIStroke", b)
        s.Color = color or KCT.A
        s.Thickness = 1
        return b
    end

    local function mkStatusRow(parent, order)
        local c = mkCard(parent, 28, order)
        local dot = Instance.new("Frame", c)
        dot.Size = UDim2.new(0, 8, 0, 8)
        dot.Position = UDim2.new(0, 10, 0.5, -4)
        dot.BackgroundColor3 = KCT.Sb
        dot.BorderSizePixel = 0
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

        local l = Instance.new("TextLabel", c)
        l.Size = UDim2.new(1, -30, 1, 0)
        l.Position = UDim2.new(0, 26, 0, 0)
        l.BackgroundTransparency = 1
        l.Text = "Esperando verificación..."
        l.TextColor3 = KCT.Sb
        l.Font = Enum.Font.GothamBold
        l.TextSize = 10
        l.TextXAlignment = Enum.TextXAlignment.Left
        return c, dot, l
    end

    mkInfo(content, 1, "📌 REQUISITO OBLIGATORIO",
        "Debes ser miembro de la comunidad:\n\n" ..
        "• Nombre: Mylife-store\n" ..
        "• ID: 172431427\n" ..
        "• Enlace: roblox.com/communities/172431427",
        KCT.A)

    mkInfo(content, 2, "⚙️ CÓMO ACCEDER",
        "1. Pulsa «🌐 ABRIR GRUPO» para copiar la URL.\n" ..
        "2. Pégala en tu navegador y únete a la comunidad.\n" ..
        "3. Vuelve a Roblox y pulsa «✅ VERIFICAR ACCESO».\n" ..
        "4. El hub se cargará automáticamente.",
        KCT.Bl)

    local btnOpen = mkButton(content, 3, "🌐 ABRIR GRUPO", KCT.Bl)
    local btnVerify = mkButton(content, 4, "✅ VERIFICAR ACCESO", KCT.A)
    local statusRow, statusDot, statusLbl = mkStatusRow(content, 5)
    local btnExit = mkButton(content, 6, "✖ CERRAR SIN VERIFICAR", KCT.Rd)

    local function setStatus(text, color)
        statusLbl.Text = text
        statusLbl.TextColor3 = color
        statusDot.BackgroundColor3 = color
    end

    local function closeKey()
        _G.ADHUB.ALLOWED = false
        _G.ADHUB.CLOSED = true
        pcall(function() KG:Destroy() end)
    end

    xBtn.MouseButton1Click:Connect(closeKey)
    btnExit.MouseButton1Click:Connect(closeKey)

    btnOpen.MouseButton1Click:Connect(function()
        local copied = false
        pcall(function()
            if setclipboard then
                setclipboard(GROUP_URL)
                copied = true
            end
        end)
        if not copied then
            pcall(function()
                if openurl then
                    openurl(GROUP_URL)
                    copied = true
                end
            end)
        end
        if not copied then
            pcall(function()
                local tb = Instance.new("TextBox", KG)
                tb.Size = UDim2.new(0, 1, 0, 1)
                tb.Position = UDim2.new(-2, 0, -2, 0)
                tb.Text = GROUP_URL
                tb:CaptureFocus()
                tb.SelectionStart = 1
                tb.SelectionStop = -1
                task.delay(0.1, function()
                    pcall(function() tb:ReleaseFocus() end)
                    task.delay(0.1, function() tb:Destroy() end)
                end)
                copied = true
            end)
        end
        if copied then
            setStatus("📋 URL copiada. Pégala en tu navegador.", KCT.Gd)
        else
            setStatus("⚠️ Copia manual: " .. GROUP_URL, KCT.Gd)
        end
        local orig = btnOpen.TextColor3
        btnOpen.TextColor3 = KCT.G
        task.delay(1.2, function()
            if btnOpen and btnOpen.Parent then
                btnOpen.TextColor3 = orig
            end
        end)
    end)

    btnVerify.MouseButton1Click:Connect(function()
        btnVerify.Active = false
        btnVerify.Text = "⏳ VERIFICANDO..."
        btnVerify.TextColor3 = KCT.Sb
        btnVerify.UIStroke.Color = KCT.Sb
        setStatus("Consultando a Roblox...", KCT.Sb)

        local ok, isIn = pcall(function()
            return _LP:IsInGroupAsync(GROUP_ID)
        end)

        if ok and isIn then
            setStatus("✅ Acceso concedido. Cargando hub...", KCT.G)
            btnVerify.Text = "✅ VERIFICADO"
            btnVerify.TextColor3 = KCT.G
            btnVerify.UIStroke.Color = KCT.G
            _T:Create(btnVerify.UIStroke, TweenInfo.new(0.4), {Thickness = 3}):Play()
            task.delay(0.4, function()
                _T:Create(btnVerify.UIStroke, TweenInfo.new(0.3), {Thickness = 1}):Play()
            end)
            task.wait(0.9)
            -- FIX 1: si el usuario canceló durante el wait, no activar Hub
            if _G.ADHUB.CLOSED then
                dbg("Usuario canceló durante el wait de verificación")
                return
            end
            pcall(function() KG:Destroy() end)
            _G.ADHUB.ALLOWED = true
            dbg("Verificación OK · ALLOWED=true")
        else
            setStatus("❌ Aún no estás en el grupo. Únete y reintenta.", KCT.Rd)
            btnVerify.Text = "🔄 REINTENTAR"
            btnVerify.TextColor3 = KCT.A
            btnVerify.UIStroke.Color = KCT.A
            btnVerify.Active = true
            local origPos = btnVerify.Position
            _T:Create(btnVerify, TweenInfo.new(0.08), {
                Position = origPos + UDim2.new(0, 6, 0, 0)
            }):Play()
            task.delay(0.08, function()
                _T:Create(btnVerify, TweenInfo.new(0.08), {
                    Position = origPos - UDim2.new(0, 4, 0, 0)
                }):Play()
                task.delay(0.08, function()
                    _T:Create(btnVerify, TweenInfo.new(0.1), {
                        Position = origPos
                    }):Play()
                end)
            end)
        end
    end)

    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = i.Position
            startPos = M.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    header.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement
            or i.UserInputType == Enum.UserInputType.Touch then
            dragInput = i
        end
    end)
    _UIS.InputChanged:Connect(function(i)
        if i == dragInput and dragging then
            local delta = i.Position - dragStart
            M.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    return KG
end

do
    local isStudio = false
    pcall(function() isStudio = _RS:IsStudio() end)
    dbg("isStudio="..tostring(isStudio))

    if isStudio then
        _G.ADHUB.ALLOWED = true
        dbg("Studio detectado, saltando Get Key")
    else
        local ok, kg = pcall(buildGetKey)
        if not ok then
            warn("[ADHUB] Error construyendo Get Key:", kg)
            return
        end
        dbg("Get Key construido OK")

        local waited = 0
        while not _G.ADHUB.ALLOWED do
            task.wait(0.2)
            -- FIX 2: re-chequeo INMEDIATO tras yield
            -- Evita que `not kg.Parent` dispare return cuando KG:Destroy() ya ocurrió
            if _G.ADHUB.ALLOWED then break end
            waited = waited + 0.2
            if _G.ADHUB.CLOSED then
                dbg("Usuario cerró sin verificar")
                return
            end
            if not kg or not kg.Parent then
                dbg("Get Key destruido sin verificar")
                return
            end
            if waited > 120 then
                warn("[ADHUB] Timeout 120s esperando verificación")
                pcall(function() kg:Destroy() end)
                return
            end
        end
        dbg("Verificación completada, continuando con hub")
    end
end

-- ═══════════════════════════════════════════════════════════════
--  BLOQUE 2: AD HUB V.48 — HUB MEJORADO
-- ═══════════════════════════════════════════════════════════════
dbg("=== INICIANDO HUB ===")

local S={}
for _,n in ipairs{"TweenService","UserInputService","RunService","Players","Lighting","Workspace","VirtualUser","Stats","VirtualInputManager","TeleportService"}do
    pcall(function()S[n]=game:GetService(n)end)
end
local T,U,R=S.TweenService,S.UserInputService,S.RunService
local P,L,W=S.Players,S.Lighting,S.Workspace
local VU=S.VirtualUser
local LP=P.LocalPlayer
local PG=LP:WaitForChild("PlayerGui")
pcall(function()U.MouseIconEnabled=false end)
dbg("Servicios hub OK")

local C={
    ESP=false,ESPName=true,ESPHealth=true,ESPDist=true,ESPChams=true,ESPDistColor=true,
    Aim=false,AimActive=false,AimHasTarget=false,Sticky=true,Smooth=0.15,FOV=120,Part="Head",Pred=true,
    AlwaysOn=true,Key=Enum.KeyCode.E,Hold=true,AimMaxDist=500,AimTeam=true,
    SilentAim=false,TriggerBot=false,
    FOVCircle=true,
    HB=false,Sz=4,Vis=true,All=true,NPC=false,
    Fly=false,FlySpd=60,Spd=false,SpdVal=40,Car=false,CarSpd=60,
    TPKey=Enum.KeyCode.T,TPDist=3,
    NoRec=false,IJ=false,AV=false,AF=false,AR=false,AutoF=false,AutoS=false,ASD=0.08,
    Noclip=false,Pickup=false,PR=20,AFK=true,FB=false,
}

local CT={
    BG=Color3.fromRGB(14,14,18),Card=Color3.fromRGB(28,28,38),
    Tx=Color3.fromRGB(245,245,250),Sb=Color3.fromRGB(140,140,160),
    A=Color3.fromRGB(130,110,250),G=Color3.fromRGB(110,200,100),
    Rd=Color3.fromRGB(230,90,90),Gd=Color3.fromRGB(230,180,90),
    Bl=Color3.fromRGB(100,160,240),Ln=Color3.fromRGB(45,45,60),
}

local EB={}
local HBc={} local HBo={}
local lastT,lastTT=nil,0
local LOCK=3.0
local mM=0
local manT,manTE=nil,0
local posH={}
local spMode="ws"
local fireW=nil
local LP_Char=nil
local LP_HRP=nil
local lastMove=0
local FOVCircle=nil
local PICKUP_CACHE={}
local PICKUP_LAST=0
local AIM_BIND="aim_"..math.random(100000,999999)

local function rName(prefix)
    local chars="abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local s=""
    for i=1,6 do
        local k=math.random(1,#chars)
        s=s..chars:sub(k,k)
    end
    return (prefix or "").."_"..s
end

local NG=Instance.new("ScreenGui",PG)
NG.Name=rName("ng")
NG.ResetOnSpawn=false
NG.DisplayOrder=1000
NG.IgnoreGuiInset=true
local NH=Instance.new("Frame",NG)
NH.Size=UDim2.new(0,220,1,0)
NH.Position=UDim2.new(1,-230,0,0)
NH.BackgroundTransparency=1
local NL=Instance.new("UIListLayout",NH)
NL.VerticalAlignment=Enum.VerticalAlignment.Bottom
NL.Padding=UDim.new(0,3)

local function N(t,d)
    if not t then return end
    local f=Instance.new("Frame",NH)
    f.Size=UDim2.new(1,0,0,30)
    f.BackgroundColor3=CT.Card
    f.BorderSizePixel=0
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,6)
    local l=Instance.new("TextLabel",f)
    l.Size=UDim2.fromScale(1,1)
    l.BackgroundTransparency=1
    l.Text=tostring(t)..(d and (": "..tostring(d)) or "")
    l.TextColor3=CT.Tx
    l.Font=Enum.Font.GothamBold
    l.TextSize=10
    task.delay(2.5,function() pcall(function() f:Destroy() end) end)
end

local JS={vec=Vector2.zero,drag=false,ctr=Vector2.zero,R=40}
local JG=Instance.new("ScreenGui",PG)
JG.Name=rName("jg")
JG.ResetOnSpawn=false
JG.DisplayOrder=997
JG.IgnoreGuiInset=true

local JF=Instance.new("Frame",JG)
JF.Size=UDim2.new(0,120,0,120)
JF.Position=UDim2.new(0,20,1,-140)
JF.BackgroundColor3=CT.Card
JF.BackgroundTransparency=0.4
JF.BorderSizePixel=0
JF.Visible=false
Instance.new("UICorner",JF).CornerRadius=UDim.new(1,0)
Instance.new("UIStroke",JF).Color=CT.A

local JK=Instance.new("Frame",JF)
JK.Size=UDim2.new(0,50,0,50)
JK.Position=UDim2.new(0.5,-25,0.5,-25)
JK.BackgroundColor3=CT.A
JK.BackgroundTransparency=0.15
JK.BorderSizePixel=0
Instance.new("UICorner",JK).CornerRadius=UDim.new(1,0)

local function jsKnob(dx,dy) JK.Position=UDim2.new(0.5,-25+dx,0.5,-25+dy) end

JF.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
        JS.drag=true
        JS.ctr=JF.AbsolutePosition+(JF.AbsoluteSize/2)
    end
end)
U.InputEnded:Connect(function(i)
    if JS.drag and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1) then
        JS.drag=false
        JS.vec=Vector2.zero
        jsKnob(0,0)
    end
end)
U.InputChanged:Connect(function(i)
    if not JS.drag then return end
    if i.UserInputType~=Enum.UserInputType.Touch and i.UserInputType~=Enum.UserInputType.MouseMovement then return end
    local pos=Vector2.new(i.Position.X,i.Position.Y)
    local d=pos-JS.ctr
    if d.Magnitude>JS.R then d=d.Unit*JS.R end
    JS.vec=d/JS.R
    jsKnob(d.X,d.Y)
end)

local G=Instance.new("ScreenGui",PG)
G.Name=rName("hub")
G.ResetOnSpawn=false
G.DisplayOrder=999
G.IgnoreGuiInset=true

local M=Instance.new("Frame",G)
M.Size=UDim2.new(0,460,0,380)
M.Position=UDim2.new(0.5,-230,0.5,-190)
M.BackgroundColor3=CT.BG
M.BorderSizePixel=0
M.ClipsDescendants=true
Instance.new("UICorner",M).CornerRadius=UDim.new(0,12)
Instance.new("UIStroke",M).Color=CT.A

local dr,ds,sp=false,nil,nil
M.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        dr=true
        ds=i.Position
        sp=M.Position
    end
end)
U.InputChanged:Connect(function(i)
    if dr and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
        local d=i.Position-ds
        M.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
    end
end)
U.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=false end
end)

local side=Instance.new("Frame",M)
side.Size=UDim2.new(0,100,1,0)
side.BackgroundColor3=CT.Card
side.BorderSizePixel=0
Instance.new("UICorner",side).CornerRadius=UDim.new(0,12)

local content=Instance.new("Frame",M)
content.Size=UDim2.new(1,-110,1,-40)
content.Position=UDim2.new(0,106,0,34)
content.BackgroundTransparency=1

local logo=Instance.new("TextLabel",side)
logo.Text="AD HUB V48"
logo.Size=UDim2.new(1,0,0,30)
logo.BackgroundTransparency=1
logo.TextColor3=CT.A
logo.Font=Enum.Font.GothamBold
logo.TextSize=11

local close=Instance.new("TextButton",M)
close.Size=UDim2.new(0,22,0,22)
close.Position=UDim2.new(1,-28,0,6)
close.BackgroundColor3=CT.Rd
close.Text="×"
close.TextColor3=Color3.new(1,1,1)
close.Font=Enum.Font.GothamBold
close.TextSize=14
close.BorderSizePixel=0
close.AutoButtonColor=false
Instance.new("UICorner",close).CornerRadius=UDim.new(0,5)

-- FIX 3: handler del botón × del Hub (faltaba)
close.MouseButton1Click:Connect(function()
    G.Enabled = false
    HG.Enabled = false
    TBG.Enabled = false
    JG.Enabled = false
end)

local TABS={}
local PAGES={}

local function mkPage(n)
    local p=Instance.new("ScrollingFrame",content)
    p.Size=UDim2.fromScale(1,1)
    p.BackgroundTransparency=1
    p.Visible=false
    p.ScrollBarThickness=4
    p.AutomaticCanvasSize=Enum.AutomaticSize.Y
    local ll=Instance.new("UIListLayout",p)
    ll.Padding=UDim.new(0,3)
    local pd=Instance.new("UIPadding",p)
    pd.PaddingTop=UDim.new(0,4)
    pd.PaddingBottom=UDim.new(0,40)
    pd.PaddingLeft=UDim.new(0,4)
    pd.PaddingRight=UDim.new(0,4)
    PAGES[n]=p
    return p
end

local function mkTab(n,txt,ord)
    local b=Instance.new("TextButton",side)
    b.Size=UDim2.new(0.9,0,0,22)
    b.Position=UDim2.new(0.05,0,0,34+(ord-1)*24)
    b.BackgroundTransparency=1
    b.Text=txt
    b.Font=Enum.Font.GothamBold
    b.TextColor3=CT.Sb
    b.TextSize=10
    b.AutoButtonColor=false
    TABS[n]=b
    b.MouseButton1Click:Connect(function()
        for _,pg in pairs(PAGES) do pg.Visible=false end
        PAGES[n].Visible=true
        for k,bt in pairs(TABS) do
            bt.TextColor3=(k==n) and CT.A or CT.Sb
        end
    end)
end

local function mkBase(p,h)
    local c=Instance.new("Frame",p)
    c.Size=UDim2.new(1,0,0,h)
    c.BackgroundColor3=CT.Card
    c.BorderSizePixel=0
    Instance.new("UICorner",c).CornerRadius=UDim.new(0,6)
    Instance.new("UIStroke",c).Color=CT.Ln
    return c
end

local function mkT(p,ttl,cb,init)
    local c=mkBase(p,34)
    local l=Instance.new("TextLabel",c)
    l.Size=UDim2.new(1,-40,1,0)
    l.Position=UDim2.new(0,10,0,0)
    l.BackgroundTransparency=1
    l.Text=ttl
    l.TextColor3=CT.Tx
    l.Font=Enum.Font.GothamBold
    l.TextSize=10
    l.TextXAlignment=Enum.TextXAlignment.Left
    local pl=Instance.new("Frame",c)
    pl.Size=UDim2.new(0,32,0,16)
    pl.Position=UDim2.new(1,-42,0.5,-8)
    pl.BackgroundColor3=CT.BG
    pl.BorderSizePixel=0
    Instance.new("UICorner",pl).CornerRadius=UDim.new(1,0)
    local k=Instance.new("Frame",pl)
    k.Size=UDim2.new(0,12,0,12)
    k.Position=UDim2.new(0,2,0.5,-6)
    k.BackgroundColor3=CT.Sb
    k.BorderSizePixel=0
    Instance.new("UICorner",k).CornerRadius=UDim.new(1,0)
    local act=init==true
    if act then
        k.Position=UDim2.new(1,-14,0.5,-6)
        k.BackgroundColor3=CT.A
        pl.BackgroundColor3=CT.A:Lerp(CT.BG,0.7)
    end
    local b=Instance.new("TextButton",pl)
    b.Size=UDim2.fromScale(1,1)
    b.BackgroundTransparency=1
    b.Text=""
    b.MouseButton1Click:Connect(function()
        act=not act
        if act then
            T:Create(k,TweenInfo.new(0.15),{Position=UDim2.new(1,-14,0.5,-6),BackgroundColor3=CT.A}):Play()
            T:Create(pl,TweenInfo.new(0.15),{BackgroundColor3=CT.A:Lerp(CT.BG,0.7)}):Play()
        else
            T:Create(k,TweenInfo.new(0.15),{Position=UDim2.new(0,2,0.5,-6),BackgroundColor3=CT.Sb}):Play()
            T:Create(pl,TweenInfo.new(0.15),{BackgroundColor3=CT.BG}):Play()
        end
        if cb then cb(act) end
    end)
    return c
end

local function mkB(p,txt,cb)
    local b=Instance.new("TextButton",p)
    b.Size=UDim2.new(1,0,0,28)
    b.BackgroundColor3=CT.Card
    b.Text=txt
    b.TextColor3=CT.A
    b.Font=Enum.Font.GothamBold
    b.TextSize=10
    b.AutoButtonColor=false
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
    Instance.new("UIStroke",b).Color=CT.A
    b.MouseButton1Click:Connect(function() if cb then cb() end end)
    return b
end

local function mkS(p,ttl,mn,mx,init,cb)
    local c=mkBase(p,36)
    local l=Instance.new("TextLabel",c)
    l.Size=UDim2.new(1,-20,0,12)
    l.Position=UDim2.new(0,10,0,4)
    l.BackgroundTransparency=1
    l.Text=ttl..": "..string.format("%.2f",init)
    l.TextColor3=CT.A
    l.Font=Enum.Font.GothamBold
    l.TextSize=9
    l.TextXAlignment=Enum.TextXAlignment.Left
    local bar=Instance.new("Frame",c)
    bar.Size=UDim2.new(1,-20,0,4)
    bar.Position=UDim2.new(0,10,0,26)
    bar.BackgroundColor3=CT.BG
    bar.BorderSizePixel=0
    Instance.new("UICorner",bar).CornerRadius=UDim.new(1,0)
    local fill=Instance.new("Frame",bar)
    fill.Size=UDim2.new((init-mn)/(mx-mn),0,1,0)
    fill.BackgroundColor3=CT.A
    fill.BorderSizePixel=0
    Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
    local btn=Instance.new("TextButton",bar)
    btn.Size=UDim2.fromScale(1,1)
    btn.BackgroundTransparency=1
    btn.Text=""
    local dg=false
    local function upd(i)
        if bar.AbsoluteSize.X <= 0 then return end
        local pp=math.clamp((i.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
        fill.Size=UDim2.new(pp,0,1,0)
        local v=mn+pp*(mx-mn)
        l.Text=ttl..": "..string.format("%.2f",v)
        if cb then cb(v) end
    end
    btn.InputBegan:Connect(function(i)
        if i.UserInputType.Name:find("Mouse") or i.UserInputType==Enum.UserInputType.Touch then
            dg=true
            upd(i)
        end
    end)
    btn.InputEnded:Connect(function(i)
        if i.UserInputType.Name:find("Mouse") or i.UserInputType==Enum.UserInputType.Touch then dg=false end
    end)
    U.InputChanged:Connect(function(i) if dg then upd(i) end end)
    return c
end

local function mkSec(p,ttl,cl)
    local wr=Instance.new("Frame",p)
    wr.Size=UDim2.new(1,0,0,0)
    wr.BackgroundTransparency=1
    wr.AutomaticSize=Enum.AutomaticSize.Y
    local wl=Instance.new("UIListLayout",wr)
    wl.Padding=UDim.new(0,2)
    local hd=Instance.new("TextButton",wr)
    hd.Size=UDim2.new(1,0,0,24)
    hd.BackgroundColor3=CT.Card
    hd.BorderSizePixel=0
    hd.Text=""
    hd.AutoButtonColor=false
    Instance.new("UICorner",hd).CornerRadius=UDim.new(0,6)
    Instance.new("UIStroke",hd).Color=cl or CT.A
    local l=Instance.new("TextLabel",hd)
    l.Size=UDim2.fromScale(1,1)
    l.BackgroundTransparency=1
    l.Text=ttl
    l.TextColor3=cl or CT.A
    l.Font=Enum.Font.GothamBold
    l.TextSize=10
    local bd=Instance.new("Frame",wr)
    bd.Size=UDim2.new(1,0,0,0)
    bd.BackgroundTransparency=1
    bd.AutomaticSize=Enum.AutomaticSize.Y
    bd.Visible=true
    local bl=Instance.new("UIListLayout",bd)
    bl.Padding=UDim.new(0,2)
    local open=true
    hd.MouseButton1Click:Connect(function()
        open=not open
        bd.Visible=open
    end)
    return bd
end

local pESP=mkPage("esp")
local pCmb=mkPage("cmb")
local pHB=mkPage("hb")
local pMov=mkPage("mov")
local pMsc=mkPage("msc")
mkTab("esp","🌲 ESP",1)
mkTab("cmb","⚔️ COMBATE",2)
mkTab("hb","⬛ HITBOX",3)
mkTab("mov","🏃 MOV",4)
mkTab("msc","⚙️ MISC",5)
pESP.Visible=true
TABS.esp.TextColor3=CT.A
dbg("Tabs creados OK")

local function isEnemy(pl)
    if not pl or pl==LP then return false end
    if not C.AimTeam then return true end
    local mt=LP.Team
    if not mt then return true end
    return pl.Team~=mt
end

local function clearESP(pl)
    if EB[pl] then
        pcall(function()
            if EB[pl].h then EB[pl].h:Destroy() end
            if EB[pl].b then EB[pl].b:Destroy() end
        end)
        EB[pl]=nil
    end
end

local function applyESP(pl)
    if not pl or pl==LP then return false end
    if not C.ESP then return false end
    local ch=pl.Character
    if not ch then return false end
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    local hum=ch:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return false end
    if EB[pl] then
        local e=EB[pl]
        local okH=(e.h and e.h.Parent==ch) or not C.ESPChams
        local okB=(e.b and e.b.Parent==hrp) or not (C.ESPName or C.ESPHealth or C.ESPDist)
        if okH and okB then return true end
    end
    clearESP(pl)
    local e={}
    if C.ESPChams then
        local hl=Instance.new("Highlight",ch)
        hl.Name=rName("hl")
        hl.FillColor=CT.Rd
        hl.OutlineColor=CT.Rd
        hl.FillTransparency=0.55
        hl.OutlineTransparency=0
        hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
        e.h=hl
    end
    if C.ESPName or C.ESPHealth or C.ESPDist then
        local bb=Instance.new("BillboardGui",hrp)
        bb.Name=rName("bb")
        bb.Size=UDim2.new(0,150,0,40)
        bb.StudsOffset=Vector3.new(0,3.5,0)
        bb.AlwaysOnTop=true
        bb.MaxDistance=500
        local lbl=Instance.new("TextLabel",bb)
        lbl.Size=UDim2.fromScale(1,1)
        lbl.BackgroundTransparency=1
        lbl.TextColor3=CT.Rd
        lbl.Font=Enum.Font.GothamBold
        lbl.TextSize=10
        lbl.TextStrokeTransparency=0
        lbl.TextYAlignment=Enum.TextYAlignment.Top
        e.b=bb
        e.l=lbl
    end
    EB[pl]=e
    return true
end

local function refreshESP()
    local wanted={}
    if C.ESP then
        for _,pl in ipairs(P:GetPlayers()) do
            if pl~=LP then wanted[pl]=true end
        end
    end
    for pl in pairs(EB) do
        if not wanted[pl] then clearESP(pl) end
    end
    for pl in pairs(wanted) do
        if not EB[pl] then applyESP(pl) end
    end
end

local function getPing()
    local p=0.05
    pcall(function()
        local s=S.Stats.Network.ServerStatsItem["Data Ping"]
        if s then p=s:GetValue()/1000 end
    end)
    return math.clamp(p,0.02,0.5)
end

local function getVel(part)
    if not posH[part] then posH[part]={} end
    local h=posH[part]
    local now=os.clock()
    table.insert(h,{p=part.Position,t=now})
    while #h>12 do table.remove(h,1) end
    if #h<3 then return Vector3.zero end
    local tv,tw=Vector3.zero,0
    for i=2,#h do
        local dt=h[i].t-h[i-1].t
        if dt>0.001 and dt<0.5 then
            local v=(h[i].p-h[i-1].p)/dt
            if v.Magnitude<500 then
                local w=i/#h
                tv=tv+v*w
                tw=tw+w
            end
        end
    end
    if tw<0.01 then return Vector3.zero end
    return tv/tw
end

local function predPos(part,camP)
    local p=part.Position
    if not C.Pred then return p end
    local v=getVel(part)
    if v.Magnitude<1.0 then return p end
    local d=(p-camP).Magnitude
    local t=getPing()+d/2000
    return p+v*t
end

local function getAimPart(pl)
    local ch=pl.Character
    if not ch then return nil end
    local hd=ch:FindFirstChild("Head")
    local to=ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
    local hr=ch:FindFirstChild("HumanoidRootPart")
    if C.Part=="Head" then return hd or to or hr end
    if C.Part=="Torso" then return to or hd or hr end
    return hr
end

local function score(pl,tp,hum,cam,cen,myPos,camP)
    if not tp or not hum or hum.Health<=0 then return nil end
    local d=(tp.Position-myPos).Magnitude
    if d>C.AimMaxDist then return nil end
    local pp=C.Pred and predPos(tp,camP) or tp.Position
    local sp,os_=cam:WorldToViewportPoint(pp)
    if not os_ or sp.Z<=0 then return nil end
    local sd=(Vector2.new(sp.X,sp.Y)-cen).Magnitude
    if sd>=C.FOV then return nil end
    return sd,pp
end

local function getTarget()
    local pls=P:GetPlayers()
    if #pls<=1 then return nil,nil end
    local cam=W.CurrentCamera
    if not cam then return nil,nil end
    if not LP_HRP then return nil,nil end
    local vp=cam.ViewportSize
    local cen=Vector2.new(vp.X/2,vp.Y/2)
    local myPos=LP_HRP.Position
    local camP=cam.CFrame.Position
    local lockDur=C.Sticky and LOCK or 0.6
    local fovM=C.Sticky and 4.5 or 2.2

    if manT and os.clock()<manTE then
        if manT.Character and manT.Character:FindFirstChildOfClass("Humanoid") then
            local h=manT.Character:FindFirstChildOfClass("Humanoid")
            if h and h.Health>0 then
                local p=getAimPart(manT)
                if p then
                    lastT=p
                    lastTT=os.clock()
                    return p,predPos(p,camP)
                end
            end
        end
        manT=nil
    end

    if lastT and os.clock()-lastTT<lockDur then
        local valid=false
        if lastT.Parent and lastT.Parent.Parent then
            local h=lastT.Parent:FindFirstChildOfClass("Humanoid")
            if h and h.Health>0 and h.Parent==lastT.Parent then valid=true end
        end
        if not valid then lastT=nil lastTT=0 end
    end

    if lastT and os.clock()-lastTT<lockDur then
        if lastT.Parent and lastT.Parent.Parent then
            local h=lastT.Parent:FindFirstChildOfClass("Humanoid")
            if h and h.Health>0 then
                local pp=predPos(lastT,camP)
                local sp,os_=cam:WorldToViewportPoint(pp)
                if os_ and sp.Z>0 then
                    local sd=(Vector2.new(sp.X,sp.Y)-cen).Magnitude
                    if sd<C.FOV*fovM then
                        if C.Sticky then lastTT=os.clock() end
                        return lastT,pp
                    end
                end
            end
        end
    end

    local b,bs,bp=nil,math.huge,nil
    for _,pl in ipairs(pls) do
        if pl~=LP and pl.Character and isEnemy(pl) then
            local tp=getAimPart(pl)
            local h=pl.Character:FindFirstChildOfClass("Humanoid")
            local s,p=score(pl,tp,h,cam,cen,myPos,camP)
            if s and s<bs then bs=s b=tp bp=p end
        end
    end
    if b then
        if b~=lastT then lastTT=os.clock() end
        lastT=b
    end
    return b,bp
end

local function aimLoop(dt)
    if not C.AimActive then C.AimHasTarget=false return end
    local cam=W.CurrentCamera
    if not cam or not LP_Char then C.AimHasTarget=false return end
    local tgt,pp=getTarget()
    if not tgt or not pp then C.AimHasTarget=false return end
    C.AimHasTarget=true
    if C.SilentAim then return end
    local tk=os.clock()
    local camP=cam.CFrame.Position
    local angD=math.acos(math.clamp(cam.CFrame.LookVector:Dot((pp-camP).Unit),-1,1))
    local tST=lastTT>0 and (tk-lastTT) or 999
    local isNew=tST<0.15
    local sticky=C.Sticky and not isNew
    local st,dm
    if sticky then
        st=15+0.9*100
        dm=7+0.9*12
    else
        st=(1-C.Smooth)*25+8
        dm=2*math.sqrt(st)*0.85
        if isNew then st=st*2.5 dm=dm*1.3 end
    end
    local tM=tk-mM
    if tM<0.20 then
        local b=1-(tM/0.20)
        st=st*(1-b*(sticky and 0.12 or 0.45))
    end
    local al=math.clamp(st*dt/(1+dm*dt),0.02,1)
    if angD<0.03 then al=math.max(al,sticky and 0.6 or 0.35) end
    local ja=sticky and 0.0006 or 0.003
    local jit=Vector3.new(math.sin(tk*6)*ja,math.cos(tk*5)*ja,math.sin(tk*4)*ja)
    local fCF=CFrame.new(camP,pp+jit)
    if isNew then
        cam.CFrame=cam.CFrame:Lerp(CFrame.new(camP,pp),math.min(1,al*2.2))
        return
    end
    cam.CFrame=cam.CFrame:Lerp(fCF,al)
end

local function startAim()
    C.AimActive=true
    pcall(function() R:UnbindFromRenderStep(AIM_BIND) end)
    pcall(function() R:BindToRenderStep(AIM_BIND,Enum.RenderPriority.Camera.Value+1,aimLoop) end)
end

local function stopAim()
    C.AimActive=false
    pcall(function() R:UnbindFromRenderStep(AIM_BIND) end)
    C.AimHasTarget=false
end

U.InputChanged:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseMovement then
        local m=i.Delta.Magnitude
        if m>0.3 then
            mM=os.clock()
            lastMove=os.clock()
            local bt=C.Sticky and 12.0 or 3.5
            if C.AimActive and C.AimHasTarget and m>bt then
                lastT=nil
                lastTT=0
                manT=nil
            end
        end
    end
end)

local function mkFOVCircle()
    if FOVCircle then
        pcall(function() FOVCircle:Destroy() end)
        FOVCircle=nil
    end
    if not C.FOVCircle or not C.Aim then return end
    local sg=Instance.new("ScreenGui",PG)
    sg.Name=rName("fov")
    sg.ResetOnSpawn=false
    sg.DisplayOrder=996
    sg.IgnoreGuiInset=true
    local f=Instance.new("Frame",sg)
    f.Size=UDim2.new(0,C.FOV*2,0,C.FOV*2)
    f.Position=UDim2.new(0.5,-C.FOV,0.5,-C.FOV)
    f.BackgroundTransparency=1
    f.BorderSizePixel=0
    local c=Instance.new("UICorner",f)
    c.CornerRadius=UDim.new(1,0)
    local s=Instance.new("UIStroke",f)
    s.Color=CT.A
    s.Thickness=1.5
    s.Transparency=0.4
    FOVCircle=sg
end

local function tpBehind()
    local tgt=lastT or manT
    if not tgt then return false,"Sin target" end
    if not tgt.Parent or not tgt.Parent.Parent then return false,"Inválido" end
    local pl=P:GetPlayerFromCharacter(tgt.Parent)
    if not pl or not pl.Character then return false,"Perdido" end
    local th=pl.Character:FindFirstChild("HumanoidRootPart")
    local mh=LP_HRP
    if not th or not mh then return false,"Sin HRP" end
    local bp=th.Position-th.CFrame.LookVector*C.TPDist+Vector3.new(0,3,0)
    local pc=mh.CFrame
    mh.CFrame=CFrame.new(bp,th.Position)
    task.wait(0.1)
    if LP_HRP and LP_HRP.Parent then
        if (LP_HRP.Position-th.Position).Magnitude>100 then
            LP_HRP.CFrame=pc
            return false,"Anti-cheat"
        end
    end
    return true,pl.Name
end

fireW=function()
    local now=os.clock()
    if fireW._l and now-fireW._l<0.035 then return false end
    fireW._l=now
    local ch=LP.Character
    if not ch then return false end
    local tl=ch:FindFirstChildWhichIsA("Tool")
    if not tl then return false end
    pcall(function() tl:Activate() end)
    local cam=W.CurrentCamera
    if cam and S.VirtualInputManager then
        local vp=cam.ViewportSize
        local cx,cy=math.floor(vp.X/2),math.floor(vp.Y/2)
        pcall(function()
            S.VirtualInputManager:SendMouseButtonEvent(cx,cy,0,true,game,0)
            task.delay(0.01,function()
                pcall(function()
                    S.VirtualInputManager:SendMouseButtonEvent(cx,cy,0,false,game,0)
                end)
            end)
        end)
    end
    return true
end

local function savePart(pt)
    return {s=pt.Size,t=pt.Transparency,m=pt.Material,c=pt.Color,cc=pt.CanCollide}
end

local function isBody(pt)
    if not pt:IsA("BasePart") then return false end
    if pt:FindFirstAncestorOfClass("Tool") then return false end
    return true
end

local function saveOrig(ch)
    if HBo[ch] then return end
    local d={p={},h=nil}
    for _,pt in ipairs(ch:GetDescendants()) do
        if isBody(pt) then
            if pt.Name=="HumanoidRootPart" then
                d.h={s=pt.Size,cc=pt.CanCollide}
            else
                d.p[pt]=savePart(pt)
            end
        end
    end
    HBo[ch]=d
end

local function restoreHB(ch)
    if HBc[ch] and HBc[ch].c then
        pcall(function() HBc[ch].c:Disconnect() end)
        HBc[ch]=nil
    end
    local d=HBo[ch]
    if not d then return end
    for pt,i in pairs(d.p) do
        if pt and pt.Parent then
            pcall(function()
                pt.Size=i.s
                pt.Transparency=i.t
                pt.Material=i.m
                pt.Color=i.c
                pt.CanCollide=i.cc
            end)
        end
    end
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    if hrp and d.h then
        pcall(function()
            hrp.Size=d.h.s
            hrp.CanCollide=d.h.cc
        end)
    end
    HBo[ch]=nil
end

local function applyHB(ch)
    if not ch or ch==LP.Character then return end
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if HBc[ch] and HBc[ch].c then
        HBc[ch].c:Disconnect()
        HBc[ch]=nil
    end
    if not C.HB then return end
    saveOrig(ch)
    local d=HBo[ch]
    if not d then return end
    local conn
    conn=R.Heartbeat:Connect(function()
        if not ch.Parent or not hrp.Parent then
            conn:Disconnect()
            HBc[ch]=nil
            restoreHB(ch)
            return
        end
        if not C.HB then
            restoreHB(ch)
            return
        end
        local now=os.clock()
        if HBc[ch] and HBc[ch].lu and now-HBc[ch].lu<0.05 then return end
        if HBc[ch] then HBc[ch].lu=now end
        local fac=C.Sz/2
        for pt,o in pairs(d.p) do
            if pt and pt.Parent then
                local ns=Vector3.new(o.s.X*fac,o.s.Y*fac,o.s.Z*fac)
                if (pt.Size-ns).Magnitude>0.05 then
                    pcall(function() pt.Size=ns end)
                end
                if pt.CanCollide then pcall(function() pt.CanCollide=false end) end
                if C.Vis and o.t<0.5 then
                    if pt.Material~=Enum.Material.Neon then
                        pcall(function() pt.Material=Enum.Material.Neon end)
                    end
                    if pt.Color~=Color3.fromRGB(195,90,55) then
                        pcall(function() pt.Color=Color3.fromRGB(195,90,55) end)
                    end
                    if pt.Transparency~=0.65 then
                        pcall(function() pt.Transparency=0.65 end)
                    end
                end
            end
        end
        if d.h then
            local hf=math.min(fac,6)
            local ns=Vector3.new(d.h.s.X*hf,d.h.s.Y*math.min(hf,3),d.h.s.Z*hf)
            if (hrp.Size-ns).Magnitude>0.05 then
                pcall(function() hrp.Size=ns end)
            end
            if hrp.CanCollide then pcall(function() hrp.CanCollide=false end) end
        end
    end)
    HBc[ch]={c=conn,ch=ch,hrp=hrp,lu=0}
end

local function restoreAllHB()
    local keys={}
    for ch in pairs(HBo) do table.insert(keys,ch) end
    for _,ch in ipairs(keys) do restoreHB(ch) end
    for ch,d in pairs(HBc) do
        if d and d.c then pcall(function() d.c:Disconnect() end) end
    end
    HBc={}
    HBo={}
end

local function refreshHB()
    for _,pl in ipairs(P:GetPlayers()) do
        if pl~=LP and pl.Character then
            if C.All or isEnemy(pl) then applyHB(pl.Character) end
        end
    end
    if C.NPC then
        for _,m in ipairs(W:GetDescendants()) do
            if m:IsA("Model") and not P:GetPlayerFromCharacter(m)
                and m:FindFirstChildOfClass("Humanoid")
                and m:FindFirstChild("HumanoidRootPart") then
                applyHB(m)
            end
        end
    end
end

local function toggleFly(on)
    if not on then
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h.PlatformStand=false end) end
        return
    end
    local ch=LP.Character
    if not ch then return end
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    local h=ch:FindFirstChildOfClass("Humanoid")
    if not hrp or not h then return end
    pcall(function() hrp:SetNetworkOwner(LP) end)
    pcall(function() h.PlatformStand=true end)
    hrp.Anchored=false
end

R.RenderStepped:Connect(function(dt)
    if C.Fly then
        local ch=LP.Character
        local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
        local h=ch and ch:FindFirstChildOfClass("Humanoid")
        if not hrp or not h then C.Fly=false return end
        if not h.PlatformStand then pcall(function() h.PlatformStand=true end) end
        if hrp.Anchored then hrp.Anchored=false end
        local cam=W.CurrentCamera
        local v=Vector3.zero
        if cam then
            if U:IsKeyDown(Enum.KeyCode.W) then v+=cam.CFrame.LookVector end
            if U:IsKeyDown(Enum.KeyCode.S) then v-=cam.CFrame.LookVector end
            if U:IsKeyDown(Enum.KeyCode.A) then v-=cam.CFrame.RightVector end
            if U:IsKeyDown(Enum.KeyCode.D) then v+=cam.CFrame.RightVector end
            if JS.vec.Magnitude>0.05 then
                v+=cam.CFrame.LookVector*(-JS.vec.Y)
                v+=cam.CFrame.RightVector*JS.vec.X
            end
            if U:IsKeyDown(Enum.KeyCode.Space) then v+=Vector3.yAxis end
            if U:IsKeyDown(Enum.KeyCode.LeftControl) then v-=Vector3.yAxis end
        end
        if v.Magnitude>0 then
            local md=v.Unit*C.FlySpd*dt
            if md.Magnitude>0.6 then md=md.Unit*0.6 end
            hrp.CFrame=hrp.CFrame+md
        end
        hrp.AssemblyLinearVelocity=Vector3.zero
        hrp.AssemblyAngularVelocity=Vector3.zero
    end
    if C.AR and not C.Fly then
        local ch=LP.Character
        if ch then
            local h=ch:FindFirstChildOfClass("Humanoid")
            if h and (h.PlatformStand or h:GetState()==Enum.HumanoidStateType.Physics) then
                pcall(function()
                    h.PlatformStand=false
                    h:ChangeState(Enum.HumanoidStateType.GettingUp)
                end)
            end
        end
    end
    if C.AF and not C.Fly then
        local hrp=LP_HRP
        if hrp and hrp.Velocity.Magnitude>150 then hrp.Velocity=Vector3.zero end
    end
    if C.Noclip then
        local ch=LP.Character
        if ch then
            for _,pt in ipairs(ch:GetDescendants()) do
                if pt:IsA("BasePart") and pt.CanCollide then
                    pcall(function() pt.CanCollide=false end)
                end
            end
        end
    end
end)

local function getMD(h)
    local md=h.MoveDirection
    if md.Magnitude>0.1 then return Vector3.new(md.X,0,md.Z).Unit end
    local cam=W.CurrentCamera
    if not cam then return Vector3.zero end
    local v=Vector3.zero
    if U:IsKeyDown(Enum.KeyCode.W) then v+=cam.CFrame.LookVector end
    if U:IsKeyDown(Enum.KeyCode.S) then v-=cam.CFrame.LookVector end
    if U:IsKeyDown(Enum.KeyCode.A) then v-=cam.CFrame.RightVector end
    if U:IsKeyDown(Enum.KeyCode.D) then v+=cam.CFrame.RightVector end
    local flat=Vector3.new(v.X,0,v.Z)
    if flat.Magnitude<0.05 then return Vector3.zero end
    return flat.Unit
end

R.RenderStepped:Connect(function(dt)
    if not C.Spd or C.Fly then return end
    local ch=LP.Character
    if not ch then return end
    local h=ch:FindFirstChildOfClass("Humanoid")
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    if not h or not hrp then return end
    if spMode=="ws" then
        if math.abs(h.WalkSpeed-C.SpdVal)>1 then h.WalkSpeed=C.SpdVal end
    elseif spMode=="cf" then
        if h.WalkSpeed~=16 then h.WalkSpeed=16 end
        local md=getMD(h)
        if md.Magnitude>0.1 then
            local delta=md*C.SpdVal*dt
            local ms=math.min(2.5,C.SpdVal*dt*1.5)
            if delta.Magnitude>ms then delta=delta.Unit*ms end
            hrp.CFrame=hrp.CFrame+delta
        end
    end
end)

local FC={a=false,s=nil,r=nil,m=nil,sa={}}

local function getSeat()
    local ch=LP.Character
    if not ch then return nil end
    local h=ch:FindFirstChildOfClass("Humanoid")
    return h and h.SeatPart or nil
end

local function restoreFC()
    for p,s in pairs(FC.sa) do
        if p and p.Parent then pcall(function() p.Anchored=s end) end
    end
    FC.sa={}
    if FC.r and FC.r.Parent then
        pcall(function() FC.r:SetNetworkOwner(nil) end)
    end
    FC.a=false
    FC.s=nil
    FC.r=nil
    FC.m=nil
end

local function toggleFC(on)
    restoreFC()
    if not on then return end
    if C.Fly then C.Fly=false toggleFly(false) end
    local seat=getSeat()
    if not seat then
        N("FlyCar","Sube a un vehículo")
        C.Car=false
        JF.Visible=false
        return
    end
    local ch=LP.Character
    local h=ch and ch:FindFirstChildOfClass("Humanoid")
    if not h then C.Car=false return end
    local r=seat
    pcall(function()
        if seat.AssemblyRootPart then r=seat.AssemblyRootPart end
    end)
    FC.s=seat
    FC.r=r
    FC.a=true
    FC.m=seat:FindFirstAncestorOfClass("Model")
    local parts={}
    local function add(p)
        if p and p:IsA("BasePart") then table.insert(parts,p) end
    end
    add(seat)
    add(r)
    pcall(function()
        for _,p in ipairs(seat:GetConnectedParts(true)) do add(p) end
    end)
    if FC.m then
        for _,p in ipairs(FC.m:GetDescendants()) do
            if p:IsA("BasePart") then add(p) end
            if #parts>300 then break end
        end
    end
    local anchored=0
    for _,p in ipairs(parts) do
        if FC.sa[p]==nil then FC.sa[p]=p.Anchored end
        if not p.Anchored then
            pcall(function() p.Anchored=true end)
            anchored=anchored+1
        end
    end
    N("FlyCar","Anchor "..anchored.." parts")
end

task.spawn(function()
    while task.wait(0.5) do
        if C.Car and not FC.a then
            if getSeat() then toggleFC(true) end
        end
    end
end)

R.RenderStepped:Connect(function(dt)
    if not FC.a then return end
    local seat,r=FC.s,FC.r
    if not seat or not seat.Parent or not r or not r.Parent then
        toggleFC(false)
        C.Car=false
        JF.Visible=C.Fly
        return
    end
    local ch=LP.Character
    local h=ch and ch:FindFirstChildOfClass("Humanoid")
    if not h or h.SeatPart~=seat then
        toggleFC(false)
        C.Car=false
        JF.Visible=C.Fly
        return
    end
    local cam=W.CurrentCamera
    if not cam then return end
    local v=Vector3.zero
    if U:IsKeyDown(Enum.KeyCode.W) then v+=cam.CFrame.LookVector end
    if U:IsKeyDown(Enum.KeyCode.S) then v-=cam.CFrame.LookVector end
    if U:IsKeyDown(Enum.KeyCode.A) then v-=cam.CFrame.RightVector end
    if U:IsKeyDown(Enum.KeyCode.D) then v+=cam.CFrame.RightVector end
    if JS.vec.Magnitude>0.05 then
        v+=cam.CFrame.LookVector*(-JS.vec.Y)
        v+=cam.CFrame.RightVector*JS.vec.X
    end
    if U:IsKeyDown(Enum.KeyCode.Space) then v+=Vector3.yAxis end
    if U:IsKeyDown(Enum.KeyCode.LeftControl) then v-=Vector3.yAxis end
    for p in pairs(FC.sa) do
        if p and p.Parent and not p.Anchored then
            pcall(function() p.Anchored=true end)
        end
    end
    if v.Magnitude>0.01 then
        local md=v.Unit*C.CarSpd*dt
        for p in pairs(FC.sa) do
            if p and p.Parent then
                pcall(function() p.CFrame=p.CFrame+md end)
            end
        end
        local hrp=ch:FindFirstChild("HumanoidRootPart")
        if hrp then pcall(function() hrp.CFrame=hrp.CFrame+md end) end
    end
end)

local FBS=nil
local function fullBright(on)
    if on then
        if not FBS then
            FBS={B=L.Brightness,F=L.FogEnd,A=L.Ambient,O=L.OutdoorAmbient,S=L.GlobalShadows}
        end
        pcall(function()
            L.Brightness=3
            L.FogEnd=1e6
            L.Ambient=Color3.fromRGB(255,255,255)
            L.OutdoorAmbient=Color3.fromRGB(255,255,255)
            L.GlobalShadows=false
        end)
    else
        if FBS then
            pcall(function()
                L.Brightness=FBS.B
                L.FogEnd=FBS.F
                L.Ambient=FBS.A
                L.OutdoorAmbient=FBS.O
                L.GlobalShadows=FBS.S
            end)
            FBS=nil
        end
    end
end

local HG=Instance.new("ScreenGui",PG)
HG.Name=rName("hud")
HG.ResetOnSpawn=false
HG.DisplayOrder=998
HG.IgnoreGuiInset=true
local HUD=Instance.new("Frame",HG)
HUD.Size=UDim2.new(0,260,0,24)
HUD.Position=UDim2.new(1,-270,0,8)
HUD.BackgroundColor3=CT.Card
HUD.BackgroundTransparency=0.15
HUD.BorderSizePixel=0
Instance.new("UICorner",HUD).CornerRadius=UDim.new(0,8)
local HT=Instance.new("TextLabel",HUD)
HT.Size=UDim2.fromScale(1,1)
HT.BackgroundTransparency=1
HT.Text="⚡ -- FPS | · | · | 🔫 0"
HT.TextColor3=CT.Tx
HT.Font=Enum.Font.GothamBold
HT.TextSize=9

local fpsC,fpsT,fpsV=0,0,60
R.RenderStepped:Connect(function(dt)
    fpsC=fpsC+1
    fpsT=fpsT+dt
    if fpsT>=0.5 then
        fpsV=math.clamp(math.floor(fpsC/fpsT+0.5),1,300)
        fpsC=0
        fpsT=0
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        local ping=0
        pcall(function()
            local s=S.Stats.Network.ServerStatsItem["Data Ping"]
            if s then ping=math.floor(s:GetValue()) end
        end)
        local aS="·"
        if C.AimActive and C.AimHasTarget then
            aS=C.Sticky and "🧲" or "🎯"
        elseif C.AimActive then
            aS="◎"
        end
        local fS="·"
        if C.Fly then fS="✈️" elseif C.Car then fS="🚗" end
        local eC=0
        for _ in pairs(EB) do eC=eC+1 end
        local eS=C.ESP and ("🌲"..eC) or "·"
        HT.Text=string.format("⚡ %d FPS | %dms | %d p | %s %s %s",fpsV,ping,#P:GetPlayers(),aS,fS,eS)
    end
end)

local TBG=Instance.new("ScreenGui",PG)
TBG.Name=rName("tp")
TBG.ResetOnSpawn=false
TBG.DisplayOrder=1002
TBG.IgnoreGuiInset=true
local TB=Instance.new("TextButton",TBG)
TB.Size=UDim2.new(0,150,0,30)
TB.AnchorPoint=Vector2.new(0.5,0)
TB.Position=UDim2.new(0.5,0,0,15)
TB.BackgroundColor3=Color3.fromRGB(230,60,60)
TB.BackgroundTransparency=0.05
TB.Text="⚡ TELETRANSPORTARSE"
TB.TextColor3=Color3.new(1,1,1)
TB.Font=Enum.Font.GothamBold
TB.TextSize=10
TB.Visible=false
TB.AutoButtonColor=false
Instance.new("UICorner",TB).CornerRadius=UDim.new(0,8)
Instance.new("UIStroke",TB).Color=Color3.new(1,1,1)

local tPP=0
TB.MouseButton1Click:Connect(function()
    local ok,msg=tpBehind()
    if ok then N("TP","→ "..msg) else N("TP",msg) end
end)

R.RenderStepped:Connect(function(dt)
    local has=C.AimActive and C.AimHasTarget
    if TB.Visible~=has then TB.Visible=has end
    if has then
        tPP=tPP+dt*4
        local p=(math.sin(tPP)+1)*0.5
        TB.BackgroundColor3=Color3.fromRGB(
            math.floor(220+p*35),
            math.floor(50+p*40),
            math.floor(50+p*40)
        )
    end
end)

local lastESPu=0
R.Heartbeat:Connect(function()
    local now=os.clock()
    if now-lastESPu<0.1 then return end
    lastESPu=now
    for pl,data in pairs(EB) do
        if data.l and pl.Character then
            local mH=LP_HRP
            local tH=pl.Character:FindFirstChild("HumanoidRootPart")
            local h=pl.Character:FindFirstChildOfClass("Humanoid")
            if mH and tH and h then
                local d=(mH.Position-tH.Position).Magnitude
                local txt={}
                if C.ESPName then table.insert(txt,pl.Name) end
                if C.ESPHealth then table.insert(txt,"❤ "..math.floor(h.Health)) end
                if C.ESPDist then table.insert(txt,"📏 "..math.floor(d).."m") end
                data.l.Text=table.concat(txt," | ")
                local col=CT.Rd
                if C.ESPDistColor then
                    if d<100 then col=CT.G
                    elseif d<300 then col=CT.Gd
                    else col=CT.Rd end
                end
                data.l.TextColor3=col
            end
        end
    end
end)

local EG=setmetatable({},{__mode="k"})

local function setupP(pl)
    if pl==LP then return end
    if EG[pl] then return end
    EG[pl]=true
    if C.ESP then
        task.spawn(function()
            for i=1,8 do
                if not C.ESP then return end
                if EB[pl] then return end
                if applyESP(pl) then return end
                task.wait(0.2+i*0.05)
            end
        end)
    end
    pl.CharacterAdded:Connect(function(char)
        clearESP(pl)
        task.spawn(function()
            task.wait(0.25)
            if C.ESP then
                for i=1,12 do
                    if not C.ESP then return end
                    if EB[pl] then break end
                    if applyESP(pl) then break end
                    task.wait(0.2+i*0.05)
                end
            end
            task.wait(0.3)
            if C.HB and char and char.Parent and (C.All or isEnemy(pl)) then
                if not HBc[char] then applyHB(char) end
            end
        end)
    end)
    pl.CharacterRemoving:Connect(function()
        clearESP(pl)
    end)
end

for _,pl in ipairs(P:GetPlayers()) do setupP(pl) end

P.PlayerAdded:Connect(function(pl)
    setupP(pl)
    if pl~=LP then
        task.spawn(function()
            task.wait(0.4)
            N("👥",pl.Name)
        end)
    end
end)
P.PlayerRemoving:Connect(function(pl)
    clearESP(pl)
    EG[pl]=nil
    if pl.Character and HBc[pl.Character] then
        restoreHB(pl.Character)
    end
end)

task.spawn(function()
    while task.wait(0.25) do
        if C.ESP then
            for _,pl in ipairs(P:GetPlayers()) do
                if pl~=LP and not EB[pl] then
                    local ch=pl.Character
                    if ch then
                        local hrp=ch:FindFirstChild("HumanoidRootPart")
                        if hrp and ch:FindFirstChildOfClass("Humanoid") then
                            applyESP(pl)
                        end
                    end
                end
            end
        end
        if C.HB then
            for _,pl in ipairs(P:GetPlayers()) do
                if pl~=LP and (C.All or isEnemy(pl)) then
                    local ch=pl.Character
                    if ch and not HBc[ch] then
                        local hrp=ch:FindFirstChild("HumanoidRootPart")
                        if hrp then applyHB(ch) end
                    end
                end
            end
        end
    end
end)

LP.CharacterAdded:Connect(function(char)
    LP_Char=char
    task.spawn(function()
        task.wait(0.5)
        LP_HRP=char:FindFirstChild("HumanoidRootPart")
        if C.Fly then toggleFly(true) end
        if C.Car then
            task.wait(0.5)
            toggleFC(true)
            JF.Visible=true
        end
        if C.Spd then
            local h=char:FindFirstChildOfClass("Humanoid")
            if h then h.WalkSpeed=C.SpdVal end
        end
    end)
end)
if LP.Character then
    LP_Char=LP.Character
    LP_HRP=LP.Character:FindFirstChild("HumanoidRootPart")
end

task.spawn(function()
    while task.wait(300) do
        local ok, isIn = pcall(function()
            return LP:IsInGroupAsync(GROUP_ID)
        end)
        if ok and not isIn then
            N("⚠️ ACCESO","Ya no estás en el grupo")
            task.wait(2)
            pcall(function() G:Destroy() end)
            return
        end
    end
end)

local es=mkSec(pESP,"▸ ESP",CT.A)
mkT(es,"ESP ON/OFF",function(v) C.ESP=v refreshESP() end)
mkT(es,"ESP CHAMS",function(v) C.ESPChams=v refreshESP() end,true)
mkT(es,"ESP NAME",function(v) C.ESPName=v refreshESP() end,true)
mkT(es,"ESP HEALTH",function(v) C.ESPHealth=v refreshESP() end,true)
mkT(es,"ESP DIST",function(v) C.ESPDist=v refreshESP() end,true)
mkT(es,"DIST COLORS",function(v) C.ESPDistColor=v end,true)

local es2=mkSec(pESP,"▸ ENV",CT.A)
mkT(es2,"FULLBRIGHT",function(v)
    C.FB=v
    fullBright(v)
    N("FB",v and "ON" or "OFF")
end)

local cs=mkSec(pCmb,"▸ AIMBOT STICKY",CT.Rd)
mkT(cs,"AIMBOT",function(v)
    C.Aim=v
    if v then
        if C.AlwaysOn then startAim() end
        mkFOVCircle()
    else
        stopAim()
        mkFOVCircle()
    end
end)
mkT(cs,"SILENT AIM 🎯",function(v)
    C.SilentAim=v
    N("Silent",v and "ON" or "OFF")
end)
mkT(cs,"STICKY 🧲",function(v) C.Sticky=v end,true)
mkT(cs,"ALWAYS ON",function(v)
    C.AlwaysOn=v
    if C.Aim then
        if v then startAim() else stopAim() end
    end
end,true)
mkT(cs,"FOV CIRCLE",function(v)
    C.FOVCircle=v
    mkFOVCircle()
end,true)
mkS(cs,"SMOOTH",0,1,0.15,function(v) C.Smooth=v end)
mkS(cs,"FOV",30,400,120,function(v)
    C.FOV=v
    mkFOVCircle()
end)
mkS(cs,"MAX DIST",100,1500,500,function(v) C.AimMaxDist=v end)
mkT(cs,"PREDICT",function(v) C.Pred=v end,true)

local cs2=mkSec(pCmb,"▸ TP",CT.Gd)
mkB(cs2,"⚡ TP DETRÁS",function()
    local ok,msg=tpBehind()
    if ok then N("TP","→ "..msg) else N("TP",msg) end
end)
mkS(cs2,"TP DIST",1,10,3,function(v) C.TPDist=math.floor(v) end)

mkB(cs2,"⚠ RESET ALL",function()
    C.Aim=false
    stopAim()
    C.HB=false
    restoreAllHB()
    C.Fly=false
    toggleFly(false)
    C.Car=false
    toggleFC(false)
    C.Spd=false
    C.ESP=false
    refreshESP()
    mkFOVCircle()
    JF.Visible=false
    N("Reset","Todo desactivado")
end)

local hs=mkSec(pHB,"▸ HITBOX",CT.Rd)
mkT(hs,"ACTIVAR HITBOX",function(v)
    C.HB=v
    if v then
        refreshHB()
        N("HB","ON")
    else
        restoreAllHB()
        N("HB","OFF")
    end
end)
mkS(hs,"TAMAÑO",2,15,4,function(v) C.Sz=math.floor(v) end)
mkT(hs,"VISUAL NEON",function(v) C.Vis=v end,true)
mkT(hs,"APLICA A TODOS",function(v)
    C.All=v
    refreshHB()
end,true)
mkT(hs,"INCLUIR NPCs",function(v)
    C.NPC=v
    refreshHB()
end)

local ms=mkSec(pMov,"▸ FLY",CT.A)
mkT(ms,"FLY",function(v)
    C.Fly=v
    toggleFly(v)
    JF.Visible=v or C.Car
    if v and C.Car then
        C.Car=false
        toggleFC(false)
    end
end)
mkS(ms,"FLY SPEED",20,200,60,function(v) C.FlySpd=v end)

local ms2=mkSec(pMov,"▸ FLY CAR",CT.G)
mkT(ms2,"FLY CAR",function(v)
    C.Car=v
    toggleFC(v)
    JF.Visible=v or C.Fly
    if v and C.Fly then
        C.Fly=false
        toggleFly(false)
    end
end)
mkS(ms2,"CAR SPEED",20,300,60,function(v) C.CarSpd=v end)
mkB(ms2,"🚪 SALIR + APAGAR",function()
    C.Car=false
    toggleFC(false)
    JF.Visible=C.Fly
    local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if h then pcall(function() h.Sit=false end) end
end)

local ms3=mkSec(pMov,"▸ SPEED",CT.Gd)
mkT(ms3,"SPEED",function(v)
    C.Spd=v
    if not v then
        local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed=16 end
    end
end)
mkS(ms3,"VALUE",16,200,40,function(v) C.SpdVal=v end)

local ms4=mkSec(pMov,"▸ PROTECT",CT.Bl)
mkT(ms4,"NOCLIP",function(v) C.Noclip=v end)
mkT(ms4,"INF JUMP",function(v) C.IJ=v end)
mkT(ms4,"ANTI-VOID",function(v) C.AV=v end)
mkT(ms4,"ANTI-FLING",function(v) C.AF=v end)
mkT(ms4,"ANTI-RAGDOLL",function(v) C.AR=v end)

local mc1=mkSec(pMsc,"▸ WEAPONS",CT.Gd)
mkT(mc1,"NO RECOIL",function(v) C.NoRec=v end)
mkT(mc1,"AUTO FIRE",function(v) C.AutoF=v end)
mkT(mc1,"AUTO SHOOT",function(v) C.AutoS=v end)
mkS(mc1,"SHOOT DELAY",0.02,0.5,0.08,function(v) C.ASD=v end)

local mc2=mkSec(pMsc,"▸ AUTOFARM",CT.G)
mkT(mc2,"AUTO-PICKUP",function(v) C.Pickup=v end)
mkS(mc2,"PICKUP RAD",5,60,20,function(v) C.PR=math.floor(v) end)

local mc3=mkSec(pMsc,"▸ UTIL",CT.A)
mkT(mc3,"ANTI-AFK",function(v) C.AFK=v end,true)
mkB(mc3,"🌐 SERVER HOP",function()
    pcall(function()
        if S.TeleportService then
            S.TeleportService:Teleport(game.PlaceId)
        end
    end)
end)

dbg("UI construida OK")

task.spawn(function()
    while task.wait(0.03) do
        if C.AutoF then
            pcall(function()
                local tl=LP.Character and LP.Character:FindFirstChildWhichIsA("Tool")
                if tl and fireW then fireW() end
            end)
        else
            task.wait(0.15)
        end
    end
end)

task.spawn(function()
    local last=0
    while task.wait(0.02) do
        if C.AutoS and C.AimActive and C.AimHasTarget then
            local now=os.clock()
            if now-last>=C.ASD then
                local ch=LP.Character
                local tl=ch and ch:FindFirstChildWhichIsA("Tool")
                if tl and fireW then
                    if fireW() then last=now end
                end
            end
        end
    end
end)

R.RenderStepped:Connect(function()
    local cam=W.CurrentCamera
    if not cam then return end
    if C.NoRec and not C.AimActive then
        if os.clock()-lastMove>0.3 then
            local cp=math.asin(math.clamp(cam.CFrame.LookVector.Y,-1,1))
            if cp>0.001 then
                cam.CFrame=CFrame.new(cam.CFrame.Position)
                    *CFrame.Angles(0,math.atan2(-cam.CFrame.LookVector.X,-cam.CFrame.LookVector.Z),0)
            end
        end
    end
end)

task.spawn(function()
    while task.wait(5) do
        for part,tbl in pairs(posH) do
            if not part.Parent then
                posH[part]=nil
            elseif #tbl>0 and os.clock()-tbl[#tbl].t>3 then
                posH[part]=nil
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.4) do
        if C.AV then
            local hrp=LP_HRP
            if hrp and hrp.Position.Y<-50 then
                hrp.CFrame=CFrame.new(hrp.Position.X,50,hrp.Position.Z)
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        if C.Pickup then
            local myH=LP_HRP
            if myH then
                local myPos=myH.Position
                local now=os.clock()
                if PICKUP_LAST==0 or now-PICKUP_LAST>5 then
                    PICKUP_CACHE={}
                    fo
