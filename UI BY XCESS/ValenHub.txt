-- VALEN HUB | UI only. Run on the client, or as a LocalScript in StarterPlayerScripts.
-- Right Ctrl toggles the panel. Red closes it; yellow minimizes; green recenters.
local player = game:GetService("Players").LocalPlayer
local host = player:WaitForChild("PlayerGui")
local input = game:GetService("UserInputService")
local ts = game:GetService("TweenService")
local render = game:GetService("RunService")
local previous = host:FindFirstChild("ValenHubPreview")
if previous then previous:Destroy() end
local function new(kind,parent,props)
    local o=Instance.new(kind)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local gui=new("ScreenGui",host,{Name="ValenHubPreview",ResetOnSpawn=false,DisplayOrder=85,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local links={}
local function bind(event,fn)
    table.insert(links,event:Connect(fn))
end
gui.Destroying:Connect(function()
    for _,c in ipairs(links) do c:Disconnect() end
end)
local rgb,xy=Color3.fromRGB,UDim2.fromOffset
local white=rgb(252,249,255)
local gray=rgb(199,195,208)
local violet=rgb(172,113,223)
local pink=rgb(219,13,239)
local dark=rgb(15,13,23)
local function ease(o,properties)
    ts:Create(o,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),properties):Play()
end
local function round(o,r)
    new("UICorner",o,{CornerRadius=UDim.new(0,r)})
    return o
end
local function box(p,x,y,w,h,color,trans,r,kind)
    local o=new(kind or "Frame",p,{Position=xy(x,y),Size=xy(w,h),BackgroundColor3=color or white,BackgroundTransparency=trans or 0,BorderSizePixel=0})
    if r then round(o,r) end
    if kind=="TextButton" then o.Text="" o.AutoButtonColor=false end
    return o
end
local function btn(p,x,y,w,h,c,t,r)
    return box(p,x,y,w,h,c,t or 1,r,"TextButton")
end
local function label(p,str,x,y,w,h,size,c,bold,center)
    return new("TextLabel",p,{Text=str,Size=xy(w,h),Position=xy(x,y),TextColor3=c or white,TextSize=size+1,
        Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,BackgroundTransparency=1,
        TextXAlignment=center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function stroke(o,c,t,a)
    return new("UIStroke",o,{Color=c,Thickness=t,Transparency=a or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function line(p,x,y,u,v,c,t)
    local d=box(p,(x+u)/2,(y+v)/2,math.sqrt((u-x)^2+(v-y)^2)+1,t or 2,c,0,2)
    d.AnchorPoint=Vector2.new(.5,.5)
    d.Rotation=math.deg(math.atan2(v-y,u-x))
end
local function ring(p,x,y,r,c)
    stroke(box(p,x-r,y-r,2*r,2*r,c,1,r),c,2)
end
local function icon(p,k,x,y,c)
    local f=box(p,x,y,24,24,white,1)
    local function path(a)
        for i=3,#a,2 do line(f,a[i-2],a[i-1],a[i],a[i+1],c,2) end
    end
    if k=="Search" then ring(f,10,10,9,c) path{17,17,23,23}
    elseif k=="Player" then ring(f,12,7,4,c) path{5,20,6,16,9,14,15,14,18,16,19,20}
    elseif k=="Dumper" then path{5,3,14,3,19,8,19,21,5,21,5,3} path{14,3,14,9,19,9} path{9,14,15,14}
    elseif k=="Remotes" then path{2,12,6,12,9,3,15,21,18,12,22,12}
    elseif k=="Explorer" then
        path{12,8,12,12,5,12,5,16} path{12,12,19,12,19,16}
        for _,a in ipairs({{9,2},{2,16},{16,16}}) do stroke(box(f,a[1],a[2],6,5,c,1,1),c,1.6) end
    elseif k=="Display" then path{2,4,22,4,22,17,2,17,2,4} path{12,17,12,21} path{8,21,16,21} path{9,8,12,11,9,14}
    elseif k=="Contact" then path{3,20,4,14,3,10,5,6,9,3,15,3,20,7,21,13,18,18,12,20,8,19,3,20}
    elseif k=="Settings" then
        ring(f,12,12,7,c) ring(f,12,12,2,c)
        for i=1,8 do local a=i*math.pi/4 local u,v=math.cos(a),math.sin(a) path{12+8*u,12+8*v,12+10*u,12+10*v} end
    elseif k=="Up" then path{6,15,12,9,18,15}
    elseif k=="Check" then path{2,12,9,19,22,5}
    elseif k=="Info" then ring(f,12,12,11,c) line(f,12,11,12,17,c) ring(f,12,7,.6,c)
    else ring(f,12,12,9,c) path{8,12,11,15,16,9} end
    return f
end
-- Layered two-wing mark, drawn entirely with GUI primitives.
local function mark(p,x,y,scale)
    local f=box(p,x,y,64,70,white,1)
    new("UIScale",f,{Scale=scale})
    for _,side in ipairs({-1,1}) do
        local function wing(dx,dy,w,h,tilt,c)
            local a=box(f,32+side*dx,dy,w,h,c,0,math.floor(w*.45))
            a.AnchorPoint=Vector2.new(.5,.5) a.Rotation=side*tilt
        end
        wing(15,31,23,40,34,rgb(53,9,78))
        wing(14,50,21,24,-30,rgb(57,9,78))
        wing(15,30,17,33,34,rgb(128,26,179))
        wing(14,50,14,18,-28,rgb(149,43,188))
        wing(18,24,8,18,36,rgb(196,67,245))
        wing(20,21,4,7,26,rgb(247,191,255))
        wing(11,50,5,11,-25,rgb(237,160,253))
        line(f,32,34,32+side*9,14,dark,2)
    end
    line(f,6,66,58,4,rgb(43,4,71),6)
    line(f,6,64,56,4,rgb(241,158,255),1.5)
    box(f,29,30,6,25,dark,0,5)
end
-- A single translucent ink layer lets the scene tint the entire panel.
-- Increase glass for more of the world to show through.
local glass = 0.23
local root=box(gui,0,0,1040,800,rgb(8,8,12),glass,22)
root.Name="Window"
root.AnchorPoint=Vector2.new(.5,.5)
root.Active=true
local scale=new("UIScale",root,{Scale=1})
local offset=Vector2.zero
local function fit()
    local s=gui.AbsoluteSize
    if s.X<1 or s.Y<1 then return end
    local z=math.min((s.X-16)/1040,(s.Y-16)/800,math.max(.68,s.X/2560,s.Y/1440),1.2)
    scale.Scale=math.max(.1,z)
    local mx,my=math.max(0,s.X/2-520*z),math.max(0,s.Y/2-400*z)
    offset=Vector2.new(math.clamp(offset.X,-mx,mx),math.clamp(offset.Y,-my,my))
    root.Position=UDim2.new(.5,offset.X,.5,offset.Y)
end
fit()
bind(gui:GetPropertyChangedSignal("AbsoluteSize"),fit)
stroke(root,rgb(18,13,28),1.5,.58)
local top=box(root,0,0,1040,60,rgb(8,5,20),.74,21)

local navInk=rgb(8,7,17)
local navHover,navSelected=.957,.939
local side=box(root,0,60,264,740,navInk,.96,18)
local pane=box(root,264,60,775,739,rgb(196,231,255),.924,15)
pane.Name="Frost"
new("UIGradient",pane,{Rotation=90,Transparency=NumberSequence.new(.02,.17)})
box(root,263,68,1,705,white,.964)
local drag,slider
top.Active=true
local function pressed(i)
    return i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch
end
top.InputBegan:Connect(function(i)
    if pressed(i) then drag={i,i.Position,offset} end
end)
bind(input.InputChanged,function(i)
    if drag and (drag[1]==i or (drag[1].UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
        local d=i.Position-drag[2]
        offset=drag[3]+Vector2.new(d.X,d.Y) fit()
    elseif slider and (slider[1]==i or i.UserInputType==Enum.UserInputType.MouseMovement) then slider[2](i.Position.X) end
end)
bind(input.InputEnded,function(i)
    if pressed(i) then drag=nil slider=nil end
end)
local mini=btn(gui,12,92,50,50,dark,.05,16)
mark(mini,7,5,.56)
mini.Visible=false
local function toggle()
    root.Visible=not root.Visible mini.Visible=not root.Visible
    drag=nil slider=nil
end
mini.Activated:Connect(toggle)
bind(input.InputBegan,function(i,used)
    if not used and i.KeyCode==Enum.KeyCode.RightControl then toggle() end
end)
for i,c in ipairs({rgb(254,95,87),rgb(255,192,62),rgb(56,201,90)}) do
    local b=btn(top,22+32*(i-1),21,19,19,c,0,12)
    b.Activated:Connect(function()
        if i==1 then gui:Destroy() elseif i==2 then toggle() else offset=Vector2.zero fit() end
    end)
end
mark(top,134,16,.4)
label(top,"VALEN HUB",184,9,120,25,19,white,true)
label(top,"by valen_vct",184,31,120,21,15,gray)
local function badge(x,w,k,c,str)
    local b=box(top,x,13,w,34,c,0,13)
    stroke(b,c,4,.82)
    icon(b,k,11,5,white)
    return label(b,str,42,0,w-43,34,16,white,true)
end
local fps=badge(308,116,"Remotes",rgb(178,5,219),"FPS: --")
badge(435,155,"Verified",rgb(220,6,221),"by valen_vct")
local elapsed,frames=0,0
bind(render.RenderStepped,function(dt)
    elapsed+=dt frames+=1
    if elapsed>=.8 then fps.Text="FPS: "..math.floor(frames/elapsed+.5) elapsed,frames=0,0 end
end)
local searchBox=box(side,10,1,243,52,white,.892,14)
icon(searchBox,"Search",17,14,violet)
local search=new("TextBox",searchBox,{Text="",PlaceholderText="Search",PlaceholderColor3=gray,ClearTextOnFocus=false,
    TextColor3=white,TextSize=19,Font=Enum.Font.GothamMedium,TextXAlignment=Enum.TextXAlignment.Left,
    BackgroundTransparency=1,Size=xy(180,52),Position=xy(54,0)})
local face=new("ImageLabel",side,{Size=xy(56,56),Position=xy(19,665),BackgroundColor3=dark,BackgroundTransparency=.4,
    Image="rbxthumb://type=AvatarHeadShot&id="..player.UserId.."&w=150&h=150"})
round(face,28)
label(side,player.DisplayName,92,667,162,28,19,white,true)
label(side,player.Name,92,695,162,24,16,gray)
local scroll=box(root,264,61,758,728,white,1,nil,"ScrollingFrame")
scroll.Name="Content"
scroll.ScrollBarThickness=5
scroll.ScrollBarImageTransparency=.62
scroll.ScrollBarImageColor3=gray
scroll.ScrollingDirection=Enum.ScrollingDirection.Y
scroll.ClipsDescendants=true
local banner=box(scroll,26,27,714,108,rgb(183,0,220),0,24)
stroke(banner,pink,6,.89)
new("UIGradient",banner,{Color=ColorSequence.new(rgb(250,243,255),rgb(235,255,255)),Rotation=22})
mark(banner,22,19,1)
label(banner,"VALEN HUB",108,25,540,30,20,white,true)
local subtitle=label(banner,"",108,55,580,30,17,rgb(241,188,255))
local toastArea=box(gui,0,0,400,190,dark,1)
toastArea.AnchorPoint=Vector2.new(1,1)
toastArea.Position=UDim2.new(.985,0,.88,0)
local toastScale=new("UIScale",toastArea,{Scale=scale.Scale})
bind(scale:GetPropertyChangedSignal("Scale"),function() toastScale.Scale=scale.Scale end)
local notices={}
local function reflow()
    for i,t in ipairs(notices) do ease(t,{Position=xy(0,104-(i-1)*97)}) end
end
local function notice(title,body,kind)
    if #notices>=2 then table.remove(notices,1):Destroy() end
    local t=box(toastArea,430,104,400,86,dark,.09,23)
    icon(t,kind or "Info",25,25,white)
    label(t,title,74,13,274,30,20,white,true)
    label(t,body,74,44,310,26,16,gray)
    local close=btn(t,351,5,43,43)
    label(close,"×",0,0,43,43,23,gray,false,true)
    table.insert(notices,t) reflow()
    local function dismiss()
        if not gui.Parent then return end
        local n=table.find(notices,t)
        if n then table.remove(notices,n) t:Destroy() reflow() end
    end
    close.Activated:Connect(dismiss)
    task.delay(4,dismiss)
end
local pages={"Player","Dumper","Remotes","Explorer","Contact","Settings"}
local tabs,groups={},{}
local active="Dumper"
local dropdownOpen=false
local function group(title,page)
    local head=btn(scroll,27,0,712,82)
    label(head,title,15,0,600,82,22,white,true)
    local arrow=icon(head,"Up",670,29,violet)
    local g={page=page or "Player",title=title,head=head,arrow=arrow,rows={}}
    table.insert(groups,g)
    return g
end
local movement=group("Movement")
local character=group("Character")
local function row(group,title,desc)
    local b=btn(scroll,36,0,693,85,rgb(213,233,244),.934,19)
    b.Name=title
    label(b,title,17,14,416,29,20,white,true)
    label(b,desc,17,45,480,26,18,gray)
    b.MouseEnter:Connect(function()
        if not dropdownOpen then ease(b,{BackgroundTransparency=.886}) end
    end)
    b.MouseLeave:Connect(function() ease(b,{BackgroundTransparency=.934}) end)
    local item={frame=b,query=string.lower(title.." "..desc.." "..group.title)}
    table.insert(group.rows,item)
    return b
end
local function switch(group,title,desc,initial)
    local b=row(group,title,desc)
    local on=initial==true
    local ink=rgb(29,19,37)
    local off=rgb(81,87,98)
    local track=box(b,619,26,54,33,on and ink or off,.08,18)
    local knob=box(track,on and 24 or 3,3,27,27,white,0,16)
    stroke(knob,white,1,.84)
    b.Activated:Connect(function()
        on=not on
        ease(track,{BackgroundColor3=on and ink or off})
        ease(knob,{Position=xy(on and 24 or 3,3)})
    end)
end
local function range(title,min,max)
    local b=row(movement,title,min.." = normal")
    local value=label(b,tostring(min),481,0,52,85,17,gray,false,true)
    local hit=btn(b,543,16,142,53)
    local track=box(hit,10,24,122,5,white,.91,3)
    local fill=box(track,0,0,0,5,pink,0,3)
    local ball=box(track,0,0,19,19,white,0,11)
    ball.AnchorPoint=Vector2.new(.5,.5)
    ball.Position=UDim2.fromScale(0,.5)
    local function set(x)
        local fraction=math.clamp((x-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X),0,1)
        local v=math.round(min+fraction*(max-min))
        value.Text=tostring(v)
        fill.Size=UDim2.fromScale(fraction,1)
        ball.Position=UDim2.fromScale(fraction,.5)
    end
    hit.InputBegan:Connect(function(i)
        if pressed(i) then slider={i,set} set(i.Position.X) end
    end)
end
switch(movement,"Fly","Fly around using WASD + Space/Shift")
range("Speed",16,250)
range("Jump",50,350)
local reset=row(movement,"Reset Character","Reset character to spawn")
local glyph=box(reset,651,30,24,24,white,1)
for j=0,1 do
    local a0=math.rad(15+j*180)
    for i=0,7 do
        local a=a0+i*math.rad(18)
        local b=a+math.rad(18)
        line(glyph,12+10*math.cos(a),12+10*math.sin(a),12+10*math.cos(b),12+10*math.sin(b),violet,2.5)
    end
    local sign=j==0 and -1 or 1
    local x,y=12+sign*9.5,12-sign*3.5
    line(glyph,x,y,x,y+sign*6,violet,2.5)
    line(glyph,x,y,x-sign*6,y,violet,2.5)
end
reset.Activated:Connect(function()
    glyph.Rotation=0 ease(glyph,{Rotation=360})
    notice("Player","Interface preview only")
end)
switch(character,"Noclip","Pass through objects")
switch(character,"Infinite Jump","Jump while in the air")
switch(character,"R15","Character rig preview")
-- Static presentation rows. No script, remote or runtime access.
local hint=box(scroll,26,14,714,76,white,.936,17)
hint.Name="RootSelector"
hint.ZIndex=4
label(hint,"Root",18,9,370,28,20,white,true)
label(hint,"เลือก Root ที่ต้องการ",18,37,370,27,17,gray)
-- Only labels: changing this selection never reads any game objects.
local choices={"Workspace","ReplicatedStorage","StarterGui","StarterPlayer","Lighting"}
local picked=1
local fieldBase=box(hint,400,13,297,50,navInk,.52,13)
fieldBase.Name="Field"
local field=btn(fieldBase,0,0,297,50,white,1,13)
field.Name="Dropdown"
local fieldHover=false
local function tintField()
    ease(field,{BackgroundTransparency=fieldHover and navHover or 1})
end
field.MouseEnter:Connect(function() fieldHover=true tintField() end)
field.MouseLeave:Connect(function() fieldHover=false tintField() end)
local selectedText=label(field,choices[picked],17,0,230,50,17,white,true)
local caret=icon(field,"Up",256,13,violet)
caret.Rotation=180
local menu=box(hint,400,70,297,16+46*#choices,rgb(30,30,35),glass,15)
menu.Name="Options"
menu.Active=true
menu.ZIndex=6
menu.Visible=false
stroke(menu,white,1,.94)
-- Sink the entire click before restoring the controls underneath.
local shield=btn(scroll,0,0,758,728,white,1)
shield.Name="DismissDropdown"
shield.ZIndex=3
shield.Visible=false
shield.Selectable=false
local optionButtons={}
local function setOpen(open)
    if open==dropdownOpen then return end
    dropdownOpen=open
    menu.Visible=open
    shield.Visible=open
    for _,section in ipairs(groups) do
        section.head.Interactable=not open
        for _,item in ipairs(section.rows) do
            item.frame.Interactable=not open
            if open then ease(item.frame,{BackgroundTransparency=.934}) end
        end
    end
    ease(caret,{Rotation=open and 0 or 180})
    if not open then
        fieldHover=false tintField()
        for i,item in ipairs(optionButtons) do item.button.BackgroundTransparency=i==picked and navSelected or 1 end
    end
    if open then scroll.CanvasPosition=Vector2.zero end
end
local function choose(index)
    picked=index
    selectedText.Text=choices[index]
    for i,item in ipairs(optionButtons) do
        item.tick.Visible=i==index
        item.text.TextColor3=i==index and white or gray
        item.button.BackgroundTransparency=i==index and navSelected or 1
    end
    setOpen(false)
end
for i,name in ipairs(choices) do
    local button=btn(menu,8,8+(i-1)*46,281,43,white,1,12)
    button.Name=name
    local text=label(button,name,12,0,225,43,17,gray,true)
    local tick=icon(button,"Check",243,9,violet)
    optionButtons[i]={button=button,text=text,tick=tick}
    button.Activated:Connect(function() choose(i) end)
    button.MouseEnter:Connect(function() if i~=picked then button.BackgroundTransparency=navHover end end)
    button.MouseLeave:Connect(function() if i~=picked then button.BackgroundTransparency=1 end end)
end
choose(1)
field.Activated:Connect(function() setOpen(not menu.Visible) end)
shield.Activated:Connect(function() setOpen(false) end)
bind(input.InputBegan,function(i)
    if dropdownOpen and i.KeyCode==Enum.KeyCode.Escape then setOpen(false) end
end)
bind(input.InputEnded,function(i)
    if not dropdownOpen or not pressed(i) then return end
    local point=i.Position
    task.defer(function()
        if not dropdownOpen or not gui.Parent then return end
        for _,obj in ipairs(host:GetGuiObjectsAtPosition(point.X,point.Y)) do
            if obj==field or obj==menu or obj:IsDescendantOf(field) or obj:IsDescendantOf(menu) then return end
        end
        setOpen(false)
    end)
end)
scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
    if menu.Visible and scroll.CanvasPosition.Y>1 then setOpen(false) end
end)
root:GetPropertyChangedSignal("Visible"):Connect(function() setOpen(false) end)
local scriptsPreview=group("Scripts","Dumper")
local remotesPreview=group("Remotes","Dumper")
local function sample(section,title,desc,art)
    local field=row(section,title,desc)
    if art then
        icon(field,art,651,30,violet)
        field.Activated:Connect(function() notice(title,"UI preview only") end)
    end
end
sample(scriptsPreview,"Dump Status","พร้อมใช้งาน")
switch(scriptsPreview,"LocalScript","รวม LocalScript ในการ Dump",true)
switch(scriptsPreview,"ModuleScript","รวม ModuleScript ในการ Dump",true)
sample(scriptsPreview,"Dump Scripts","บันทึก Script และ Source ทั้งหมด","Dumper")
sample(scriptsPreview,"Dump Client Runtime","บันทึก Script ที่ฝั่ง Client มองเห็น","Display")
sample(remotesPreview,"Dump Status","พร้อมใช้งาน")
switch(remotesPreview,"RemoteEvent","รวม RemoteEvent ในการ Dump",true)
switch(remotesPreview,"RemoteFunction","รวม RemoteFunction ในการ Dump",true)
local empty=label(scroll,"",28,165,710,66,19,gray,false,true)
local function layout()
    local q=search.Text:lower()
    subtitle.Text="VALEN HUB  •  "..active.." tools and utilities"
    for k,t in pairs(tabs) do
        t.frame.BackgroundTransparency=k==active and navSelected or 1
        t.text.TextColor3=k==active and white or gray
    end
    local dumper=active=="Dumper"
    banner.Visible=not dumper
    setOpen(false)
    hint.Visible=dumper
    local start=dumper and 90 or 136
    local y=start
    for _,g in ipairs(groups) do
        local any=false
        for _,item in ipairs(g.rows) do
            item.match=active==g.page and (q=="" or string.find(item.query,q,1,true)~=nil)
            any=any or item.match
        end
        g.head.Visible=any
        g.head.Position=xy(27,y)
        if any then y+=86 end
        local expanded=not g.folded or q~=""
        ease(g.arrow,{Rotation=expanded and 0 or 180})
        for _,item in ipairs(g.rows) do
            item.frame.Visible=item.match and expanded
            if item.frame.Visible then
                item.frame.Position=xy(36,y) y+=93
            end
        end
    end
    empty.Visible=y==start
    empty.Text=(active=="Player" or dumper) and "No results" or active.."  •  UI preview"
    scroll.CanvasSize=xy(0,y+28)
    scroll.CanvasPosition=Vector2.zero
end
for _,g in ipairs(groups) do
    g.head.Activated:Connect(function() g.folded=not g.folded layout() end)
end
for i,k in ipairs(pages) do
    local b=btn(side,10,61+(i-1)*55,231,48,white,1,13)
    b.Name=k
    icon(b,k,13,12,rgb(143,96,185))
    tabs[k]={frame=b,text=label(b,k,46,0,174,48,17,gray,true)}
    b.Activated:Connect(function() active=k search.Text="" layout() end)
    b.MouseEnter:Connect(function() if active~=k then b.BackgroundTransparency=navHover end end)
    b.MouseLeave:Connect(function() if active~=k then b.BackgroundTransparency=1 end end)
end
search:GetPropertyChangedSignal("Text"):Connect(function()
    if search.Text~="" and active~="Dumper" then active="Player" end
    layout()
end)
layout()
notice("VALEN HUB","Loaded — Right Ctrl to toggle","Check")


