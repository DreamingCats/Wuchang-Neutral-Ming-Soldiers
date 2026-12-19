local scripts = assert(arg[1])
package.path = scripts .. "/?.lua;" .. package.path
local timers, visible, created, removed = {}, {}, 0, 0
local function obj(id)
    return {IsValid=function() return true end, GetAddress=function() return id end}
end
local pc=obj(1)
pc.Pawn=obj(2)
package.loaded.UEHelpers = {GetPlayer=function() return pc.Pawn end,GetPlayerController=function() return pc end}
function ExecuteWithDelay(ms,cb) timers[#timers+1]={ms,cb} end
function ExecuteInGameThread(cb) cb() end
local function run(ms)
    for i,t in ipairs(timers) do if t[1]==ms then table.remove(timers,i)[2]() return end end
    error("timer missing")
end
function FText(x) return x end
local lib=obj(3)
function lib:Create(owner,cls,p)
    assert(owner==pc and pc==p)
    created=created+1
    local w=obj(100+created)
    local key="widget"..created
    visible[key]=w
    function w:GetFullName() return "Widget "..key end
    function w:SetVisibility(v) assert(v==3) end
    function w:AddToViewport(z) assert(z==30) end
    function w:HideKey(v) assert(v) end
    function w:IsInViewport() return true end
    function w:IsVisible() return true end
    function w:RemoveFromParent() visible[key]=nil removed=removed+1 end
    w.NPCName={SetVisibility=function(_,v) assert(v==1) end}
    w.RichText_TalkText={SetVisibility=w.SetVisibility,SetText=function(_,v) w.text=v end}
    return w
end
function StaticFindObject(k)
    if k:match("^widget") then return visible[k] end
    return lib
end
local sub=require("ming_subtitle")
sub.show(false) sub.show(false) run(100)
assert(created==1 and visible.widget1.text=="（明军中立mod）明军无意与无常为敌。")
sub.show(true) run(100)
assert(removed==1 and visible.widget2.text=="（明军中立mod）无常出手，受击的明军开始反击。")
run(3200)
assert(visible.widget2)
run(3200)
assert(not next(visible))
sub.show(false) pc.Pawn=obj(5) run(100)
assert(created==2)
print("PASS: subtitle merge, replacement, outdated timers, pawn change")
