local Valen = (function()
-- VALEN UI 1.1 | Standalone client library. No remote dependencies.
-- Return value: Library. See Example.client.luau for the public API.
local Library={}
-- All themes share the original Valen glass. Only accent elements change.
local baseColor=Color3.fromHex("08080C")
local surfaceColor=Color3.fromHex("C4E7FF")
local function colors(primary,accent,icon)
    local white=Color3.new(1,1,1)
    return {
        Primary=primary, Accent=accent, Icon=icon or accent:Lerp(white,.36),
        Deep=primary:Lerp(baseColor,.60), Highlight=accent:Lerp(white,.72),
        BadgeStart=primary:Lerp(accent,.16), BadgeEnd=accent:Lerp(primary,.22),
    }
end
local function palette(a,b)
    return colors(Color3.fromHex(a),Color3.fromHex(b))
end
local presets={
    Valen=palette("AD00D5","D50CDD"),
    Midnight=palette("4243BE","7861FF"),
    Lagoon=palette("006996","009EAA"),
    Matcha=palette("3E743C","62A447"),
    Sakura=palette("B34479","E86F94"),
    Ember=palette("B33122","E86331"),
    Glacier=palette("1463A0","249BD5"),
    Cherry=palette("99072F","DC2456"),
    Honey=palette("9A5505","D1901A"),
    Orchid=palette("6947C1","A760E1"),
    Graphite=palette("414650","747F90"),
    Aurora=palette("176F78","13AF87"),
}
local order={"Valen","Midnight","Lagoon","Matcha","Sakura","Ember","Glacier","Cherry","Honey","Orchid","Graphite","Aurora"}
function Library:CreateWindow(options)
    options=table.clone(options or {})
    local themes=table.clone(presets)
    local names=table.clone(order)
    for name,t in pairs(options.Themes or {}) do
        if not themes[name] then table.insert(names,name) end
        local primary=t.Primary or t.Accent or presets.Valen.Primary
        local accent=t.Accent or primary:Lerp(Color3.new(1,1,1),.15)
        themes[name]=colors(primary,accent,t.Icon)
    end
    local window={}
    local player = game:GetService("Players").LocalPlayer
    local host = player:WaitForChild("PlayerGui")
    local input = game:GetService("UserInputService")
    local ts = game:GetService("TweenService")
    local render = game:GetService("RunService")
    local id=options.Id or "ValenHubPreview"
    local previous = host:FindFirstChild(id)
    if previous then previous:Destroy() end
    local function new(kind,parent,props)
        local o=Instance.new(kind)
        for k,v in pairs(props) do o[k]=v end
        o.Parent=parent
        return o
    end
    local gui=new("ScreenGui",host,{Name=id,ResetOnSpawn=false,DisplayOrder=85,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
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
    local theme=themes[options.Theme or "Valen"] or themes.Valen
    local bindings={}
    gui.DescendantRemoving:Connect(function(obj) bindings[obj]=nil end)
    local function paint(o,prop,key)
        bindings[o]={prop,key}
        o[prop]=theme[key]
        return o
    end
    local function tintIcon(f)
        for _,o in ipairs(f:GetDescendants()) do
            if o:IsA("UIStroke") then paint(o,"Color","Icon")
            elseif o:IsA("Frame") and o.BackgroundTransparency<1 then paint(o,"BackgroundColor3","Icon") end
        end
        return f
    end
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
        return d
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
    local function mark(p,x,y,scale,image)
        image=image or options.Logo
        if image and image~="" then
            local value=tostring(image)
            if value:match("^%d+$") then value="rbxassetid://"..value end
            return new("ImageLabel",p,{BackgroundTransparency=1,Position=xy(x,y),Size=xy(64*scale,70*scale),Image=value,ScaleType=Enum.ScaleType.Fit})
        end
        local f=box(p,x,y,64,70,white,1)
        f.Name="Wings"
        new("UIScale",f,{Scale=scale})
        for _,side in ipairs({-1,1}) do
            local function wing(dx,dy,w,h,tilt,c)
                local a=box(f,32+side*dx,dy,w,h,c,0,math.floor(w*.45))
                a.AnchorPoint=Vector2.new(.5,.5) a.Rotation=side*tilt
                local colorKey=dx==18 and "Icon" or dx==20 and "Highlight" or dx==11 and "Highlight"
                    or w>20 and "Deep" or dy==30 and "Primary" or "Accent"
                paint(a,"BackgroundColor3",colorKey)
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
        paint(line(f,6,66,58,4,dark,6),"BackgroundColor3","Deep")
        paint(line(f,6,64,56,4,white,1.5),"BackgroundColor3","Highlight")
        box(f,29,30,6,25,dark,0,5)
        return f
    end
    -- A single translucent ink layer lets the scene tint the entire panel.
    -- Increase glass for more of the world to show through.
    local glass = math.clamp(options.Transparency or 0.23,0,.75)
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
    side.Name="Sidebar"
    local pane=box(root,264,60,775,739,rgb(196,231,255),.924,15)
    pane.Name="Frost"
    root.BackgroundColor3=baseColor
    pane.BackgroundColor3=surfaceColor
    top.BackgroundColor3=baseColor
    top.Name="Header"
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
    local miniLogo=mark(mini,7,5,.56)
    mini.Visible=false
    local function toggle()
        root.Visible=not root.Visible mini.Visible=not root.Visible
        drag=nil slider=nil
    end
    mini.Activated:Connect(toggle)
    bind(input.InputBegan,function(i,used)
        if not used and i.KeyCode==(options.ToggleKey or Enum.KeyCode.RightControl) then toggle() end
    end)
    for i,c in ipairs({rgb(254,95,87),rgb(255,192,62),rgb(56,201,90)}) do
        local b=btn(top,22+32*(i-1),21,19,19,c,0,12)
        b.Activated:Connect(function()
            if i==1 then gui:Destroy() elseif i==2 then toggle() else offset=Vector2.zero fit() end
        end)
    end
    local logo=mark(top,134,16,.4)
    local title=label(top,options.Title or "VALEN HUB",184,9,258,25,19,white,true)
    local byline=label(top,options.Subtitle or "by valen_vct",184,31,258,21,15,gray)
    local badgeX=184+math.clamp(math.max(#title.Text*12,#byline.Text*9)+12,124,260)
    title.Size=xy(badgeX-192,25)
    byline.Size=xy(badgeX-192,21)
    local function badge(x,w,k,str,key)
        local b=box(top,x,13,w,34,pink,0,13)
        b.Name=k=="Remotes" and "FPSBadge" or "AuthorBadge"
        paint(b,"BackgroundColor3",key)
        new("UIGradient",b,{Rotation=75,Color=ColorSequence.new(rgb(255,255,255),rgb(210,210,215))})
        paint(stroke(b,pink,3,.77),"Color","Accent")
        icon(b,k,11,5,white)
        return label(b,str,42,0,w-43,34,16,white,true)
    end
    local fps=badge(badgeX,125,"Remotes","FPS: --","BadgeStart")
    local author=badge(badgeX+136,math.clamp(62+#(options.Badge or byline.Text)*10,155,310),"Verified",options.Badge or byline.Text,"BadgeEnd")
    local elapsed,frames=0,0
    bind(render.RenderStepped,function(dt)
        elapsed+=dt frames+=1
        if elapsed>=.8 then fps.Text="FPS: "..math.floor(frames/elapsed+.5) elapsed,frames=0,0 end
    end)
    local searchBox=box(side,10,1,243,52,white,.892,14)
    tintIcon(icon(searchBox,"Search",17,14,violet))
    local search=new("TextBox",searchBox,{Text="",PlaceholderText=options.Search or "Search",PlaceholderColor3=gray,ClearTextOnFocus=false,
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

    -- Navigation and layout. No banner is created for a page unless requested.
    local pages,active,settings={},nil,nil
    local nav=box(side,0,59,258,535,white,1,nil,"ScrollingFrame")
    nav.Name="Tabs"
    nav.ScrollBarThickness=3
    nav.ScrollBarImageTransparency=.6
    nav.ScrollingDirection=Enum.ScrollingDirection.Y
    local popup,owner
    local shield=btn(root,0,0,1040,800,white,1)
    shield.Name="Dismiss"
    shield.Visible=false
    shield.ZIndex=20
    shield.Selectable=false
    local function dismiss()
        if not popup then return end
        popup:Destroy()
        popup=nil
        shield.Visible=false
        scroll.ScrollingEnabled=true
        scroll.Interactable=true
        nav.Interactable=true
        ease(owner.arrow,{Rotation=180})
        owner=nil
    end
    shield.Activated:Connect(dismiss)
    root:GetPropertyChangedSignal("Visible"):Connect(dismiss)
    scale:GetPropertyChangedSignal("Scale"):Connect(dismiss)
    bind(input.InputBegan,function(i)
        if not popup then return end
        if i.KeyCode==Enum.KeyCode.Escape then dismiss() return end
        if pressed(i) then
            for _,obj in ipairs(host:GetGuiObjectsAtPosition(i.Position.X,i.Position.Y)) do
                if obj==shield or obj==popup or obj:IsDescendantOf(popup) then return end
            end
            dismiss()
        end
    end)
    local empty=label(scroll,options.EmptyText or "No results",28,165,710,66,19,gray,false,true)
    local function layout(reset)
        dismiss()
        local query=search.Text:lower()
        local tabY=0
        for _,page in ipairs(pages) do
            local show=page==active
            local tab=page.tab
            if page~=settings then
                tab.Position=xy(10,tabY)
                tabY+=55
            end
            tab.BackgroundTransparency=show and navSelected or 1
            page.caption.TextColor3=show and white or gray
            if page.banner then page.banner.Visible=show end
            local y=page.banner and 142 or 10
            local found=false
            for _,section in ipairs(page.sections) do
                local match=false
                for _,item in ipairs(section.items) do
                    item.match=show and (query=="" or string.find((section.title.." "..item.title.Text.." "..item.desc.Text):lower(),query,1,true)~=nil)
                    match=match or item.match
                end
                found=found or match
                section.head.Visible=match and section.title~=""
                section.head.Position=xy(27,y)
                if section.head.Visible then y+=82 end
                local expanded=query~="" or not section.folded
                section.arrow.Rotation=expanded and 0 or 180
                for _,item in ipairs(section.items) do
                    item.frame.Visible=item.match and expanded
                    if item.frame.Visible then item.frame.Position=xy(36,y) y+=93 end
                end
            end
            if show then
                empty.Visible=not found and query~=""
                scroll.CanvasSize=xy(0,y+20)
            end
        end
        nav.CanvasSize=xy(0,tabY)
        if reset then scroll.CanvasPosition=Vector2.zero end
    end
    local function selectPage(page)
        active=page
        search.Text=""
        layout(true)
    end
    search:GetPropertyChangedSignal("Text"):Connect(function() layout(true) end)
    local function emit(fn,...)
        if fn then task.spawn(fn,...) end
    end
    local function makeRow(section,c)
        local b=btn(scroll,36,0,693,85,white,.934,19)
        b.BackgroundColor3=surfaceColor
        b.Name=c.Title or "Control"
        local text=label(b,b.Name,17,c.Description and 14 or 28,351,29,20,white,true)
        local desc=label(b,c.Description or "",17,45,351,26,17,gray)
        local item={frame=b,title=text,desc=desc}
        function item:SetTitle(v)
            text.Text=v
            layout()
            return self
        end
        function item:SetDescription(v)
            desc.Text=v or ""
            text.Position=xy(17,desc.Text=="" and 28 or 14)
            layout()
            return self
        end
        function item:GetValue() return self.Value end
        b.MouseEnter:Connect(function() if not popup then ease(b,{BackgroundTransparency=.886}) end end)
        b.MouseLeave:Connect(function() ease(b,{BackgroundTransparency=.934}) end)
        table.insert(section.items,item)
        layout()
        return item
    end
    local controls={}
    function controls:AddButton(c)
        local item=makeRow(self,c)
        item.title.Size=xy(565,29)
        item.desc.Size=xy(590,26)
        local art=tintIcon(icon(item.frame,c.Icon or "Up",650,30,violet))
        if not c.Icon then art.Rotation=90 end
        item.frame.Activated:Connect(function()
            if not popup then emit(c.Callback) end
        end)
        return item
    end
    function controls:AddToggle(c)
        local item=makeRow(self,c)
        item.desc.Size=xy(552,26)
        local track=box(item.frame,619,26,54,33,white,.08,18)
        local knob=box(track,3,3,27,27,white,0,16)
        function item:SetValue(v,silent)
            local on=v==true
            local changed=self.Value~=on
            self.Value=on
            if on then paint(track,"BackgroundColor3","Accent")
            else bindings[track]=nil track.BackgroundColor3=rgb(81,87,98) end
            ease(knob,{Position=xy(on and 24 or 3,3)})
            if changed and not silent then emit(c.Callback,on) end
            return self
        end
        item.frame.Activated:Connect(function() if not popup then item:SetValue(not item.Value) end end)
        return item:SetValue(c.Default,true)
    end
    function controls:AddSlider(c)
        local lo,hi,step=c.Min or 0,c.Max or 100,c.Step or 1
        assert(hi>lo and step>0,"Slider requires Max > Min and Step > 0")
        local item=makeRow(self,c)
        local display=label(item.frame,"",360,0,105,85,17,gray,false,true)
        local hit=btn(item.frame,464,16,218,53)
        hit.Name="Slider"
        local track=box(hit,10,24,198,5,white,.89,3)
        local fill=paint(box(track,0,0,0,5,pink,0,3),"BackgroundColor3","Accent")
        local ball=box(track,0,0,19,19,white,0,11)
        ball.AnchorPoint=Vector2.new(.5,.5)
        function item:SetValue(v,silent)
            local n=v>=hi and hi or math.clamp(lo+math.round((v-lo)/step)*step,lo,hi)
            local changed=self.Value~=n
            self.Value=n
            local fraction=(n-lo)/(hi-lo)
            display.Text=string.format("%.8g",n)..(c.Suffix or "")
            fill.Size=UDim2.fromScale(fraction,1)
            ball.Position=UDim2.fromScale(fraction,.5)
            if changed and not silent then emit(c.Callback,n) end
            return self
        end
        local function set(x)
            local f=math.clamp((x-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X),0,1)
            item:SetValue(lo+(hi-lo)*f)
        end
        hit.InputBegan:Connect(function(i)
            if not popup and pressed(i) then slider={i,set} set(i.Position.X) end
        end)
        return item:SetValue(c.Default or lo,true)
    end
    function controls:AddDropdown(c)
        local values=table.clone(c.Values or {})
        assert(#values>0,"Dropdown needs at least one value")
        local item=makeRow(self,c)
        local fieldBase=box(item.frame,378,17,297,50,navInk,.52,13)
        fieldBase.Name="Field"
        local field=btn(fieldBase,0,0,297,50,white,1,13)
        field.Name="Dropdown"
        local text=label(field,"",17,0,232,50,17,white,true)
        item.arrow=tintIcon(icon(field,"Up",256,13,violet))
        item.arrow.Rotation=180
        function item:SetValue(v,silent)
            assert(table.find(values,v),"Unknown dropdown option: "..tostring(v))
            local changed=self.Value~=v
            self.Value=v
            text.Text=tostring(v)
            if owner==item then dismiss() end
            if changed and not silent then emit(c.Callback,v) end
            return self
        end
        field.MouseEnter:Connect(function() if not popup then ease(field,{BackgroundTransparency=navHover}) end end)
        field.MouseLeave:Connect(function() ease(field,{BackgroundTransparency=1}) end)
        function item:Open()
            if not item.frame.Visible or not root.Visible then return end
            dismiss()
            slider=nil
            local pos=(field.AbsolutePosition-root.AbsolutePosition)/scale.Scale
            local h=math.min(6,#values)*46+16
            local y=pos.Y+56
            if y+h>792 then y=pos.Y-h-6 end
            shield.Visible=true
            scroll.ScrollingEnabled=false
            scroll.Interactable=false
            nav.Interactable=false
            owner=item
            popup=box(root,pos.X,y,297,h,baseColor:Lerp(rgb(40,40,45),.65),glass,15,"ScrollingFrame")
            popup.Name="Options"
            popup.ZIndex=21
            popup.Active=true
            popup.ScrollBarThickness=4
            popup.ScrollBarImageColor3=theme.Icon
            popup.ScrollingDirection=Enum.ScrollingDirection.Y
            popup.CanvasSize=xy(0,#values*46+16)
            popup.ClipsDescendants=true
            stroke(popup,white,1,.94)
            ease(item.arrow,{Rotation=0})
            ease(item.frame,{BackgroundTransparency=.934})
            for i,v in ipairs(values) do
                local selected=v==item.Value
                local b=btn(popup,8,8+(i-1)*46,279,43,white,selected and navSelected or 1,12)
                b.Name=tostring(v)
                local x=12
                if c.Swatches and themes[v] then
                    box(b,10,13,16,16,themes[v].Accent,0,9)
                    x=36
                end
                label(b,tostring(v),x,0,230-x,43,17,selected and white or gray,true)
                if selected then icon(b,"Check",241,9,theme.Icon) end
                b.MouseEnter:Connect(function() if not selected then b.BackgroundTransparency=navHover end end)
                b.MouseLeave:Connect(function() if not selected then b.BackgroundTransparency=1 end end)
                b.Activated:Connect(function() item:SetValue(v) end)
            end
            popup.CanvasPosition=Vector2.new(0,math.max(0,(table.find(values,item.Value)-5)*46))
        end
        field.Activated:Connect(function() item:Open() end)
        return item:SetValue(c.Default or values[1],true)
    end

    local function addTab(c,isSettings)
        local page={sections={}}
        table.insert(pages,page)
        local b=btn(isSettings and side or nav,10,isSettings and 602 or 0,231,48,white,1,13)
        page.tab=b
        b.Name=c.Title
        tintIcon(icon(b,c.Icon or "Player",13,12,violet))
        page.caption=label(b,c.Title,46,0,174,48,17,gray,true)
        function page:Select() selectPage(self) end
        function page:SetTitle(v) self.caption.Text=v end
        function page:AddBanner(cfg)
            if self.banner then self.banner:Destroy() end
            local banner=box(scroll,26,25,714,108,pink,0,24)
            banner.Name="Banner"
            self.banner=banner
            paint(banner,"BackgroundColor3","Primary")
            paint(stroke(banner,pink,6,.88),"Color","Accent")
            new("UIGradient",banner,{Color=ColorSequence.new(rgb(250,243,255),rgb(235,255,255)),Rotation=22})
            self.bannerLogo=mark(banner,22,19,1,cfg.Logo)
            self.ownLogo=cfg.Logo~=nil
            label(banner,cfg.Title or title.Text,108,25,580,30,20,white,true)
            label(banner,cfg.Description or "",108,55,580,30,17,white).TextTransparency=.16
            layout()
            return banner
        end
        function page:RemoveBanner()
            if self.banner then self.banner:Destroy() self.banner=nil layout() end
        end
        function page:AddSection(name)
            local section=setmetatable({title=name or "",items={}}, {__index=controls})
            table.insert(self.sections,section)
            section.head=btn(scroll,27,0,712,82)
            section.head.Name="Section"
            label(section.head,section.title,15,0,600,82,22,white,true)
            section.arrow=tintIcon(icon(section.head,"Up",670,29,violet))
            section.head.Activated:Connect(function()
                if not popup then section.folded=not section.folded layout() end
            end)
            layout()
            return section
        end
        b.Activated:Connect(function() if not popup then page:Select() end end)
        b.MouseEnter:Connect(function() if not popup and active~=page then b.BackgroundTransparency=navHover end end)
        b.MouseLeave:Connect(function() if active~=page then b.BackgroundTransparency=1 end end)
        if isSettings then settings=page end
        if not active or #pages==2 then active=page end
        layout()
        return page
    end
    function window:AddTab(c)
        if type(c)=="string" then c={Title=c} end
        return addTab(c,false)
    end
    function window:Notify(titleText,body) notice(titleText,body or "","Info") end
    function window:Toggle() toggle() end
    function window:Destroy() gui:Destroy() end
    function window:SetTitle(name,sub,badgeText)
        title.Text=name
        if sub then byline.Text=sub end
        if badgeText then
            author.Text=badgeText
            local width=math.clamp(62+#badgeText*10,155,310)
            author.Parent.Size=xy(width,34)
            author.Size=xy(width-43,34)
        end
        local x=184+math.clamp(math.max(#title.Text*12,#byline.Text*9)+12,124,260)
        title.Size=xy(x-192,25)
        byline.Size=xy(x-192,21)
        fps.Parent.Position=xy(x,13)
        author.Parent.Position=xy(x+136,13)
    end
    function window:SetLogo(image)
        options.Logo=image
        logo:Destroy()
        miniLogo:Destroy()
        logo=mark(top,134,16,.4)
        miniLogo=mark(mini,7,5,.56)
        for _,p in ipairs(pages) do
            if p.banner and not p.ownLogo then
                p.bannerLogo:Destroy()
                p.bannerLogo=mark(p.banner,22,19,1,image)
            end
        end
    end
    function window:SetTransparency(v)
        glass=math.clamp(v,0,.75)
        root.BackgroundTransparency=glass
        if popup then popup.BackgroundTransparency=glass end
        if self.GlassSlider then self.GlassSlider:SetValue(glass*100,true) end
    end
    function window:SetTheme(name)
        assert(themes[name],"Unknown theme: "..tostring(name))
        dismiss()
        theme=themes[name]
        self.Theme=name
        for o,pair in pairs(bindings) do
            if o.Parent then o[pair[1]]=theme[pair[2]] end
        end
        if self.ThemePicker then self.ThemePicker:SetValue(name,true) end
        emit(options.OnThemeChanged,name)
    end
    window.Gui=gui
    window.Theme=themes[options.Theme] and options.Theme or "Valen"
    window.Settings=addTab({Title=options.SettingsTitle or "Settings",Icon="Settings"},true)
    local appearance=settings:AddSection(options.AppearanceTitle or "Appearance")
    window.ThemePicker=appearance:AddDropdown({
        Title=options.ThemeTitle or "Theme",Description=options.ThemeHint or "Choose a color palette",
        Values=names,Default=window.Theme,Swatches=true,
        Callback=function(v) window:SetTheme(v) end
    })
    window.GlassSlider=appearance:AddSlider({
        Title=options.GlassTitle or "Transparency",Description=options.GlassHint or "Window and dropdown",
        Min=0,Max=75,Default=glass*100,Suffix="%",Callback=function(v) window:SetTransparency(v/100) end
    })
    return window
end
return Library

end)()
-- Edit this example to build your own interface. Settings is automatic.
local window = Valen:CreateWindow({
    Title = "VALEN HUB",
    Subtitle = "by valen_vct",
    Badge = "by valen_vct",
    Logo = "", -- Roblox image ID or rbxassetid://... ; empty = butterfly
    Theme = "Valen",
    Transparency = 0.23,
    Themes = {
        ["Blueberry"] = {
            Primary = Color3.fromRGB(70, 55, 182),
            Accent = Color3.fromRGB(127, 134, 255),
        },
    },
})

local player = window:AddTab({ Title = "Player", Icon = "Player" })
-- Optional. Remove this call to hide the banner and reclaim its space.
player:AddBanner({
    Title = "VALEN HUB",
    Description = "VALEN HUB  •  Player tools and utilities",
})
local group = player:AddSection("Controls")
local choice = group:AddDropdown({
    Title = "Mode", Description = "เลือกรูปแบบ", Values = {"Classic", "Studio", "Focus"},
    Default = "Classic", Callback = function(value) print("Mode", value) end,
})
local amount = group:AddSlider({
    Title = "Volume", Description = "ปรับค่าตัวเลข", Min = 0, Max = 100,
    Step = 1, Default = 50, Suffix = "%", Callback = function(value) print("Volume", value) end,
})
local enabled = group:AddToggle({
    Title = "Notifications", Description = "แสดงการแจ้งเตือน", Default = true,
    Callback = function(on) print("Notifications", on) end,
})
group:AddButton({
    Title = "Preview", Description = "แสดงค่าปัจจุบัน", Icon = "Info",
    Callback = function()
        local message = choice:GetValue() .. "  •  " .. amount:GetValue() .. "%"
        if enabled:GetValue() then window:Notify("Preview", message) else print(message) end
    end,
})
local second = window:AddTab({Title = "Tools", Icon = "Explorer"})
second:AddSection("Tools"):AddButton({
    Title = "Reset values", Description = "คืนค่าเริ่มต้น", Icon = "Check",
    Callback = function()
        choice:SetValue("Classic")
        amount:SetValue(50)
        enabled:SetValue(true)
        player:Select()
    end,
})
