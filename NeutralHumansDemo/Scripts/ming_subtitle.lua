-- Independent, noninteractive lower dialogue widget. Never open a dialogue.
local ui = require("UEHelpers")
local M = {}
local path = "/Game/Game/WidgetsNew/DialogueMain/NewDialogueText.NewDialogueText_C"
local prefix = "（明军中立mod）"
local active, pending

local function valid(o) return o and o:IsValid() end
local function resolve(ref)
    if not ref then return end
    local w = StaticFindObject(ref.path)
    if valid(w) and w:GetAddress() == ref.address then return w end
end
local function later(ms, fn)
    ExecuteWithDelay(ms, function()
        ExecuteInGameThread(function()
            local ok, err = pcall(fn)
            if not ok then print("[NeutralHumansDemo] subtitle error " .. tostring(err) .. "\n") end
        end)
    end)
end

local function display(job)
    if job ~= pending then return end
    pending = nil
    local pc = ui.GetPlayerController()
    if not valid(pc) or not valid(pc.Pawn) or pc.Pawn:GetAddress() ~= job.pawn then return end
    local lib = StaticFindObject("/Script/UMG.Default__WidgetBlueprintLibrary")
    local cls = StaticFindObject(path)
    if not valid(cls) and LoadAsset then LoadAsset(path) cls = StaticFindObject(path) end
    assert(valid(lib) and valid(cls), "NewDialogueText unavailable")
    local old = resolve(active)
    if old then old:RemoveFromParent() end
    active = nil
    local w = lib:Create(pc, cls, pc)
    assert(valid(w), "subtitle creation failed")
    local ok, err = pcall(function()
        w:AddToViewport(30)
        w:SetVisibility(3)
        w.NPCName:SetVisibility(1)
        w.RichText_TalkText:SetText(FText(prefix .. (job.hostile
            and "无常出手，受击的明军开始反击。" or "明军无意与无常为敌。")))
        w.RichText_TalkText:SetVisibility(3)
        w:HideKey(true)
        assert(w:IsInViewport() and w:IsVisible(), "subtitle hidden")
        job.path = assert(w:GetFullName():match("^%S+ (.+)$"))
        job.address = w:GetAddress()
        active = job
        later(3200, function()
            if active ~= job then return end
            active = nil
            local widget = resolve(job)
            if widget then widget:RemoveFromParent() end
        end)
    end)
    if not ok then active = nil w:RemoveFromParent() error(err) end
end

function M.show(hostile)
    local pawn = ui.GetPlayer()
    if not valid(pawn) then return end
    local id = pawn:GetAddress()
    local current = pending or active
    if current and current.pawn == id and (current.hostile or not hostile) then return end
    local job = {hostile=hostile, pawn=id}
    pending = job
    later(100, function() display(job) end)
end

return M
