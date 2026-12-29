-- ctrl+f2 "SA_SemiTempestAxe" and "SA Semi-Tempest Axes" and replace them.

local toolkits = {} -- or toolkits

--Make sure to put the "treeToolkit" folder into autorun. Put each treetoolkit library inside that folder too.

--RedToolkits and Toolkit1314 by ?? @ https://github.com/YANPOP/RedToolkits-BehaviorTreeToolkit1314
--Behavior Tree Toolkit by Orca'x @ https://github.com/Orcax-1399/behaviorTreeToolKit
--Behavior Tree Editor by praydog @ https://github.com/praydog/RE-BHVT-Editor
--Yun's Modules by YunWulian @ https://github.com/yun-wulian/yun_modules

local module1 = require("treeToolkit/toolkits")
local module2 = require("treeToolkit/RedToolkits")
local module3 = require("treeToolkit/toolkits1314")
--local yun = require("yunwulian/yun_modules")

-- Merge each module's methods into the toolkits table. I have no idea how this works, but it does lol.
for key, value in pairs(module1) do
    toolkits[key] = value
end

for key, value in pairs(module2) do
    toolkits[key] = value
end

for key, value in pairs(module3) do
    toolkits[key] = value
end

-- UTILS
local function setActionFieldbyActionName(NodeID, ActionName, FieldName, FieldValue)
    local Action = toolkits:getActionByName(NodeID, ActionName)
    Action:set_field(FieldName, FieldValue)
end

local function AutoNodeJump(motbank, motid, framethreshold, targetNodeID)
    if toolkits:checkMotBank(motbank) and toolkits:checkMotId(motid) and toolkits:getNowFrame() > framethreshold then
        toolkits:jumpToNode(targetNodeID)
    end
end

local function ControlledNodeJump(motbank, motid, CommandButton2, framethreshold, targetNodeID)
    if toolkits:checkMotBank(motbank) and toolkits:checkMotId(motid) and toolkits:isKeyOn(CommandButton2) and toolkits:getNowFrame() > framethreshold then
        toolkits:jumpToNode(targetNodeID)
    end
end

local function ControlledNodeJumpWithCurrentNode(motbank, motid, currentNodeID, CommandButton2, framethreshold, targetNodeID)
    if toolkits:checkMotBank(motbank) and toolkits:checkMotId(motid) and toolkits:getCurrentNodeID() == currentNodeID and toolkits:isKeyOn(CommandButton2) and toolkits:getNowFrame() > framethreshold then
        toolkits:jumpToNode(targetNodeID)
    end
end

local function ReplaceTransitionEZ(NodeID, ConditionID, DefaultTransitionNode, NewTransitionNode, toggle)
    if toggle == true then
        toolkits:replaceTransition(NodeID, ConditionID, NewTransitionNode)
    else
        toolkits:replaceTransition(NodeID, ConditionID, DefaultTransitionNode)
    end
end

local function ModifyConditionEZ(ConditionID, ConditionFieldName, DefaultFieldValue, NewFieldValue, booleantoggle)
    if booleantoggle == true then
        toolkits:modifyConditionField(ConditionID, ConditionFieldName, NewFieldValue)
    else
        toolkits:modifyConditionField(ConditionID, ConditionFieldName, DefaultFieldValue)
    end
end

local function eraseActionEZ(NodeID, ActionIndex, booleantoggle)
    if booleantoggle then
        toolkits:eraseAction(NodeID, ActionIndex)
    else
        toolkits:addAction(NodeID, ActionIndex)
    end
end

local function SetMotionSpeedEZ(actionIndex, NewSpeed, booleantoggle)
    if booleantoggle then
        toolkits:setMotionSpeed(actionIndex, NewSpeed)
    else
        toolkits:setMotionSpeed(actionIndex, 1.0)
    end
end

local function AttackRotation(turninganglerange, motbank, motid, framethreshold, framelimit)
    if toolkits:checkMotBank(motbank) and toolkits:checkMotId(motid) and toolkits:getNowFrame() > framethreshold and framelimit > toolkits:getNowFrame() then
        yunmod.turn_to_lstick_dir(turninganglerange)
    end
end


-- LOAD SETTINGS OR VARIABLES
local settings = json.load_file("SA_SemiTempestAxe.json") or {
    --settings variables here.
    SA_SemiTempestAxeOn = true,
    SA_SemiTempestAxeSpeedUpFinisherOn = true,
    SA_SemiTempestAxeSpeedMax = 1.5,
    SA_SemiTempestAxeSpeedIncrement = 1,

}


local delta=0.01
local lastTime = os.clock() --time since the script started running. Requires being called in the update loop every frame to work properly
local function getDeltaTime()
    --deltaTime
    local currentTime = os.clock()
    local delta = (currentTime - lastTime)
    lastTime=currentTime;
    return delta
end

local currentSpeed = 1.0

local function enableSASemiTempestAxe()
    local currentNode = toolkits:getCurrentNodeID()
    
    if currentNode == 3184510967 --wild swing loop
        --wild swing finisher states. Tried with 175 MotID but it was jank
        or currentNode == 3221946607
        or currentNode == 2772597937
        or currentNode == 3325637054
        or currentNode == 3977536125
        or currentNode == 3977536126
    then -- 4237 - tempest axe section
        if (currentSpeed < settings.SA_SemiTempestAxeSpeedMax) then
            currentSpeed = currentSpeed + settings.SA_SemiTempestAxeSpeedIncrement * delta * 0.1
        end

        if currentSpeed > settings.SA_SemiTempestAxeSpeedMax then
            currentSpeed = settings.SA_SemiTempestAxeSpeedMax --clamp
        end
    else -- if not in one of those actions
        currentSpeed = 1.0 --the moment it stops set it back to defaut speed
    end

    --print(currentSpeed)

    toolkits:setMotionSpeed(9754, currentSpeed)

    -- 4096/4313 - wild swing finisher section. Only if wild swing reached the max speed, speed up finisher
    if settings.SA_SemiTempestAxeSpeedUpFinisherOn == true then
    -- I debated whether to keep this limit or not. However, I noticed it was hard to tell when the speed maxed out (I may update this to have a visual effect or something, idk), so I removed this condition. Now it's dynamic speed based on your swing speed.
    -- if currentSpeed == settings.SA_SemiTempestAxeSpeedMax then 
        toolkits:setMotionSpeed(8977, currentSpeed)
        toolkits:setMotionSpeed(9813, currentSpeed)
    -- else
    --     toolkits:setMotionSpeed(8977, 1.0) --failed to reach max swing speed
    --     toolkits:setMotionSpeed(9813, 1.0)
    -- end
    end

end

local function disableSASemiTempestAxe()
    --just in case
    currentSpeed=1.0;
    toolkits:setMotionSpeed(9754, currentSpeed)
    toolkits:setMotionSpeed(8977, currentSpeed)
    toolkits:setMotionSpeed(9813, currentSpeed)
end

local weapontype
local weaponEquipped

local function SA_SemiTempestAxe()
    if --[[settings.SA_SemiTempestAxeOn == true and]] toolkits:checkInMainField() == true then
        weapontype = toolkits:getMasterPlayerUtils().playerWeaponType -- Find the players weapon type.

        if weapontype == 1 then --weapontype numbers are in toolkits. -- 1 is SA
            weaponEquipped = true
        else
            weaponEquipped = false
            return
        end

        if weaponEquipped then -- write code here
            if settings.SA_SemiTempestAxeOn == true then
                enableSASemiTempestAxe()
            else
                disableSASemiTempestAxe()
            end
        end
    end
end

-- MAIN - If you'd like, you can split the various parts of your mod into separate functions. I just user one big one, personally.
re.on_frame(function()
    delta = getDeltaTime()
    --constantly refreshed functions/code goes here.
    SA_SemiTempestAxe()
end)

-- SETTINGS & SCRIPT GENERATED UI
re.on_draw_ui((function()
    local toggle = false

    if imgui.tree_node("SA Semi-Tempest Axe") == true then

        toggle, settings.SA_SemiTempestAxeOn = imgui.checkbox("Toggle Semi-Tempest Axe", settings.SA_SemiTempestAxeOn)
        toggle, settings.SA_SemiTempestAxeSpeedUpFinisherOn = imgui.checkbox("Speed up finisher", settings.SA_SemiTempestAxeSpeedUpFinisherOn)

        imgui.text("Max Swing Speed:")
        toggle, settings.SA_SemiTempestAxeSpeedMax = imgui.drag_float("Def: 1.5", settings.SA_SemiTempestAxeSpeedMax,0.1, 1.0, 2.0)

        imgui.text("Swing acceleration:")
        ui_speedIncrement, settings.SA_SemiTempestAxeSpeedIncrement = imgui.drag_float("Def: 1", settings.SA_SemiTempestAxeSpeedIncrement, 0.1, 1.0, 3.0)

        imgui.tree_pop()
    end
end))

local function saveSettings()
    json.dump_file("SA_SemiTempestAxe.json", settings)
end

re.on_config_save(function()
    saveSettings()
end)
