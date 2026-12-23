# VALEN UI 1.1

ไลบรารี Luau ฝั่ง Client สำหรับ Roblox ใช้ PlayerGui ไม่ต้องใช้ GitHub หรือไลบรารีเสริม

## เปิดตัวอย่างใน Studio

เลือกใช้วิธีเดียวเพื่อไม่ให้หน้าต่างซ้ำกัน

1. **ไฟล์เดียว** สร้าง LocalScript ใน StarterPlayer > StarterPlayerScripts วางโค้ดจาก ValenStandalone.client.luau แล้วกด Play แก้ตัวอย่างได้ท้ายไฟล์ตรงข้อความ Edit this example
2. **แยกไลบรารี** สร้าง ModuleScript ชื่อ main ใน StarterPlayerScripts วางเนื้อหา main.lua แล้วสร้าง LocalScript ข้างกันและวาง Example.client.luau กด Play
3. **โมเดลตัวอย่าง** นำเข้า ValenDemo.rbxmx ใน StarterPlayerScripts ภายในโฟลเดอร์ ValenDemo มี main กับ Example อยู่ด้วยกันแล้ว

ใช้ Right Ctrl เพื่อซ่อนหรือเปิดหน้าต่าง ลากแถบด้านบนเพื่อย้าย จุดสีแดงปิดและล้าง UI สีเหลืองย่อ สีเขียวจัดกึ่งกลาง

## สร้าง UI ของตัวเอง

```lua
local Valen = require(script.Parent:WaitForChild("main"))
local window = Valen:CreateWindow({
    Title = "MY HUB", Subtitle = "by Team", Badge = "Team",
    Logo = "", Theme = "Midnight", Transparency = 0.23,
})
local tab = window:AddTab({ Title = "Home", Icon = "Player" })
local section = tab:AddSection("Controls")
local mode = section:AddDropdown({Title="Mode", Values={"A","B"}, Default="A"})
local volume = section:AddSlider({Title="Volume", Min=0, Max=100, Step=5, Default=50})
section:AddToggle({Title="Enabled", Default=true, Callback=function(on) print(on) end})
section:AddButton({Title="Preview", Callback=function()
    window:Notify(mode:GetValue(), tostring(volume:GetValue()))
end})
```

**แบนเนอร์** ถ้าไม่เรียกจะไม่มีแถบหรือช่องว่างด้านบน ตัวอย่าง Player เรียกไว้ ส่วน Tools และ Settings ไม่เรียก

```lua
tab:AddBanner({Title="MY HUB", Description="Welcome", Logo=""})
tab:RemoveBanner()
```

**ปรับแต่ง**
- ทุกธีมใช้พื้นหลัง Valen เดียวกัน รวมถึงธีมที่สร้างเอง ค่า Base และ Surface เดิมจะไม่มีผล ป้าย FPS และชื่อผู้สร้างใช้เฉดสีจาก Primary และ Accent
- Logo รับเลขรูป Roblox หรือ rbxassetid:// ตามด้วยเลขรูปที่เกมมีสิทธิ์ใช้ ถ้าเว้นว่างใช้ผีเสื้อ
- window:SetTitle("ชื่อ", "คำรอง", "ป้าย") และ window:SetLogo("") เปลี่ยนหัวหน้าต่างและโลโก้
- window:SetTheme("Lagoon") และ window:SetTransparency(0.25) เปลี่ยนธีมกับความโปร่งใส 0 ถึง 0.75
- ธีมในตัวมี Valen, Midnight, Lagoon, Matcha, Sakura, Ember, Glacier, Cherry, Honey, Orchid, Graphite และ Aurora
- ตัวอย่าง Themes.Blueberry สาธิตการสร้างธีมด้วย Color3 สำหรับ Primary, Accent และ Icon โดยไม่ต้องแก้ main.lua
- ตั้ง Search, SettingsTitle, AppearanceTitle, ThemeTitle, ThemeHint, GlassTitle, GlassHint และ EmptyText ใน CreateWindow เพื่อเปลี่ยนข้อความ
- เปลี่ยน ToggleKey เป็น Enum.KeyCode ที่ต้องการ หากต้องการหลายหน้าต่างให้ตั้ง Id และ ToggleKey แตกต่างกัน
- ใช้ window.Settings:AddSection("ชื่อหมวด") เพื่อเพิ่มรายการใน Settings ที่สร้างอัตโนมัติ
- ไอคอนที่เลือกได้ ได้แก่ Player, Explorer, Settings, Contact, Info, Check, Search, Display, Remotes และ Dumper
- เพิ่ม Description ให้ปุ่มได้ ใช้ SetTitle และ SetDescription กับตัวควบคุมที่สร้างไว้
- Dropdown, Slider และ Toggle ใช้ GetValue() กับ SetValue(value) ได้ หากไม่ต้องการเรียก Callback ให้ใช้ SetValue(value, true)
- เรียก tab:Select() เพื่อเปิดแท็บ และ window:Destroy() เพื่อปิด UI และตัดการเชื่อมต่อ
- ค่าปรับแต่งอยู่ในหน่วยความจำระหว่างรัน ไม่มีการเขียนไฟล์หรือบันทึกข้ามรอบ

เมื่อต้องการแจกไลบรารีให้ส่ง main.lua พร้อม Example.client.luau หรือแจกไฟล์รวมสำหรับลองใช้งานได้ทันที
