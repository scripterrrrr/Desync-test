local player = game.Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local is_desynced = false
local run_service = game:GetService("RunService")
local DE_SYNC_STEP_NAME = "DesyncPositionStep"

local DESYNC_HEIGHT = -150
local surface_position = nil
local under_map_position = nil

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DesyncToggleGui"
ScreenGui.Parent = PlayerGui

local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleDesyncButton"
ToggleButton.Size = UDim2.new(0, 150, 0, 50)
ToggleButton.Position = UDim2.new(0.8, -75, 0.9, -25) 
ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Text = "DESYNC: ВЫКЛ"
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.TextSize = 20
ToggleButton.Parent = ScreenGui

local function attempt_desync_loop()
    if not is_desynced or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end

    local hroot = player.Character.HumanoidRootPart
    if not hroot then return end

    pcall(function()
        hroot.CFrame = CFrame.new(under_map_position) 
    end)

    hroot.CFrame = CFrame.new(surface_position)
end

local function toggle_desync(enabled)
    local char = player.Character
    local hroot = char and char:FindFirstChild("HumanoidRootPart")

    if not char or not hroot then return end

    if enabled then
        surface_position = hroot.CFrame.Position
        under_map_position = surface_position - Vector3.new(0, DESYNC_HEIGHT, 0)

        pcall(function()
            hroot.CFrame = CFrame.new(under_map_position)
        end)

        run_service:BindToRenderStep(DE_SYNC_STEP_NAME, Enum.RenderPriority.Heartbeat.Value, attempt_desync_loop)
    else
        if run_service:IsBound(DE_SYNC_STEP_NAME) then
            run_service:UnbindFromRenderStep(DE_SYNC_STEP_NAME)
        end

        if surface_position then
            hroot.CFrame = CFrame.new(surface_position)
        end
    end
end

local function update_button_state()
    if is_desynced then
        ToggleButton.Text = "DESYNC: ВКЛ"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
    else
        ToggleButton.Text = "DESYNC: ВЫКЛ"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end
end

ToggleButton.MouseButton1Click:Connect(function()
    is_desynced = not is_desynced
    update_button_state()
    toggle_desync(is_desynced)
end)

update_button_state()

player.CharacterAdded:Connect(function()
    if is_desynced then
        wait(0.5) 
        toggle_desync(true)
    end
end)
