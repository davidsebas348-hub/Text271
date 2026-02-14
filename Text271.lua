-- =========================
-- TOGGLE HOLD FIX
-- =========================

if _G.PROMPT_HOLD_FIX then
	-- 🔴 APAGAR
	_G.PROMPT_HOLD_FIX = false
	print("Hold Fix OFF")
	return
end

-- 🟢 ENCENDER
_G.PROMPT_HOLD_FIX = true
print("Hold Fix ON")

_G.HOLD_CONNECTIONS = _G.HOLD_CONNECTIONS or {}

local function fixPrompt(prompt)
	if not _G.PROMPT_HOLD_FIX then return end
	if not prompt:IsA("ProximityPrompt") then return end
	if _G.HOLD_CONNECTIONS[prompt] then return end

	local holding = false
	local connections = {}

	connections[#connections+1] = prompt.PromptButtonHoldBegan:Connect(function()
		if not _G.PROMPT_HOLD_FIX then return end
		holding = true
	end)

	connections[#connections+1] = prompt.PromptButtonHoldEnded:Connect(function()
		if not _G.PROMPT_HOLD_FIX then return end
		if holding then
			task.wait(0.05)
			pcall(function()
				prompt:InputHoldBegin()
			end)
		end
	end)

	connections[#connections+1] = prompt.Triggered:Connect(function()
		holding = false
	end)

	_G.HOLD_CONNECTIONS[prompt] = connections
end

-- Aplicar a existentes
for _, obj in pairs(workspace:GetDescendants()) do
	fixPrompt(obj)
end

-- Detectar nuevos
if not _G.HOLD_MAIN_CONNECTION then
	_G.HOLD_MAIN_CONNECTION = workspace.DescendantAdded:Connect(fixPrompt)
end
