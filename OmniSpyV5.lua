-- ShadowRoot Remote Spy V5 (2026 Updated)
-- Specifically for Velocity / Keyless executors
-- No GUI dependency, uses console output only

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer

local spy = {
    active = true,
    captured = 0,
    remotes = {}
}

-- Bypass checkcaller detection
local oldHook = hookfunction
local oldIsCaller = checkcaller or function() return false end

function spy:hookRemote(obj)
    if not self.active then return end
    
    if obj:IsA("RemoteEvent") then
        local fireServer = obj.FireServer
        if not rawget(obj, "_hooked") then
            rawset(obj, "_hooked", true)
            
            obj.FireServer = function(...)
                local args = {...}
                local info = debug.getinfo(2, "l")
                
                print(string.format("\n[📡 %s] → Server", obj.Name))
                for i, arg in ipairs(args) do
                    print(string.format("  [%d] %s", i, typeof(arg)))
                end
                
                self.captured = self.captured + 1
                return fireServer(obj, unpack(args))
            end
        end
        
    elseif obj:IsA("RemoteFunction") then
        local invokeServer = obj.InvokeServer
        if not rawget(obj, "_hooked") then
            rawset(obj, "_hooked", true)
            
            obj.InvokeServer = function(...)
                local args = {...}
                print(string.format("\n[⚡ %s] → Server", obj.Name))
                for i, arg in ipairs(args) do
                    print(string.format("  [%d] %s", i, typeof(arg)))
                end
                
                local result = invokeServer(obj, unpack(args))
                print(string.format("  ← Return: %s", typeof(result)))
                
                self.captured = self.captured + 1
                return result
            end
        end
    end
end

-- Scan all containers
function spy:scan(container)
    for _, obj in pairs(container:GetChildren()) do
        self:hookRemote(obj)
        if #obj:GetChildren() > 0 then
            self:scan(obj)
        end
    end
end

-- Start spying
function spy:start()
    print("\n🔥 ShadowRoot Remote Spy V5 (2026)")
    print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
    
    self:scan(ReplicatedStorage)
    self:scan(Players)
    self:scan(game)
    
    game.DescendantAdded:Connect(function(obj)
        task.wait(0.1)
        self:hookRemote(obj)
    end)
    
    print("[✓] Active. Watching for remotes...\n")
end

spy:start()
