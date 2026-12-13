-- CART3R.JAILBREAK // FINAL PERFECT FPS BOOST v11 (Volleyball Legends)
-- Giữ: Mặt sân sáng + Lưới + Đường line + Bảng tỉ số + Trái banh + Vòng xanh chạm đất
-- Xóa: Toàn bộ đồ trang trí Giáng sinh, tường, cửa sổ, trần, đèn, hiệu ứng nặng

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local SAFE_GUI_NAMES = {
	"Chat", "BubbleChat", "Backpack", "PlayerList", "EmotesMenu", "TopBarApp"
}

-- 1. Kiểm tra bộ phận nhân vật
local function isCharacterPart(inst: Instance): boolean
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and inst:IsDescendantOf(plr.Character) then
			return true
		end
	end
	return false
end

-- 2. Tìm mặt sân chính
local function findMainCourt(): BasePart?
	local bestCourt: BasePart? = nil
	local maxArea = 0
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Anchored and obj.Size.Y < 6 then
			local area = obj.Size.X * obj.Size.Z
			if area > 1500 and area > maxArea then
				maxArea = area
				bestCourt = obj
			end
		end
	end
	return bestCourt
end

local mainCourt = findMainCourt()

-- 3. Kiểm tra vị trí có nằm gọn bên trong vùng chơi của sân không
local function isInsidePlayableCourt(pos: Vector3, maxHeight: number): boolean
	if not mainCourt then return true end
	local rel = mainCourt.CFrame:PointToObjectSpace(pos)
	-- Thu hẹp biên X/Z một chút để loại bỏ hộp quà/người tuyết đặt sát mép ngoài sân
	local inX = math.abs(rel.X) <= (mainCourt.Size.X * 0.46)
	local inZ = math.abs(rel.Z) <= (mainCourt.Size.Z * 0.46)
	local inY = (rel.Y >= -1.5) and (rel.Y <= maxHeight)
	return inX and inZ and inY
end

-- 4. Nhận diện TRÁI BANH (kể cả mọi skin trong Inventory & banh mới spawn)
local function isVolleyball(part: BasePart): boolean
	if isCharacterPart(part) then return false end

	local lower = string.lower(part.Name)
	local parentLower = part.Parent and string.lower(part.Parent.Name) or ""
	if string.find(lower, "ball", 1, true) or string.find(lower, "volleyball", 1, true)
		or string.find(parentLower, "ball", 1, true) or string.find(parentLower, "volleyball", 1, true) then
		return true
	end

	-- Banh không Anchored (vật lý) hoặc có kích thước quả bóng (1.5 -> 5.5 studs)
	local s = part.Size
	local isBallDims = (s.X >= 1.4 and s.X <= 5.5) and (s.Y >= 1.4 and s.Y <= 5.5) and (s.Z >= 1.4 and s.Z <= 5.5)

	if not part.Anchored and isBallDims then
		return true
	end

	-- Trường hợp game dùng Anchored + CFrame để điều khiển bóng bay trong vùng sân
	if isBallDims and isInsidePlayableCourt(part.Position, 45) then
		-- Loại trừ các khối vuông/hộp quà nằm bệt sát mép sân (Y rất thấp và đứng yên)
		if part.Position.Y > (mainCourt and (mainCourt.Position.Y + 1.8) or 2) then
			return true
		end
	end

	return false
end

-- 5. Nhận diện VÒNG TRÒN XANH CHẠM ĐẤT khi đập banh (đĩa mỏng sát mặt sân bên trong sân)
local function isGroundImpactRing(part: BasePart): boolean
	if isCharacterPart(part) then return false end

	local lower = string.lower(part.Name)
	local parentLower = part.Parent and string.lower(part.Parent.Name) or ""
	for _, kw in ipairs({ "ring", "circle", "impact", "landing", "zone", "target", "indicator", "mark", "hit", "spike" }) do
		if string.find(lower, kw, 1, true) or string.find(parentLower, kw, 1, true) then
			return true
		end
	end

	local s = part.Size
	local dims = { s.X, s.Y, s.Z }
	table.sort(dims)
	-- Vật thể dẹt mỏng (<= 0.7 studs) có đường kính 1.5 -> 14 studs và nằm trong lòng sân
	local isThinDisc = (dims[1] <= 0.7) and (dims[2] >= 1.5 and dims[2] <= 14) and (dims[3] >= 1.5 and dims[3] <= 14)
	if isThinDisc and isInsidePlayableCourt(part.Position, 2.5) then
		return true
	end

	return false
end

-- 6. Bộ lọc tổng hợp: CHỈ GIỮ MẶT SÂN + LƯỚI + ĐƯỜNG LINE + BANH + VÒNG XANH CHẠM ĐẤT
local function shouldKeepPart(part: BasePart): boolean
	if isCharacterPart(part) then return true end
	if isVolleyball(part) or isGroundImpactRing(part) then return true end

	-- Mặt sân chính
	if part == mainCourt or (part.Anchored and part.Size.X > 35 and part.Size.Z > 35 and part.Size.Y < 6) then
		return true
	end

	local s = part.Size
	local lower = string.lower(part.Name)
	local parentLower = part.Parent and string.lower(part.Parent.Name) or ""

	-- Đường line trắng trên sân (mỏng, dẹt, nằm sát mặt sân)
	local isLine = part.Anchored and (s.Y <= 0.45)
		and ((s.X <= 1.2 and s.Z >= 4) or (s.Z <= 1.2 and s.X >= 4))
		and isInsidePlayableCourt(part.Position, 2.0)
	if isLine then
		return true
	end

	-- Lưới & 2 cột lưới ở giữa sân
	if string.find(lower, "net", 1, true) or string.find(parentLower, "net", 1, true) then
		return true
	end
	local isNetOrPole = part.Anchored and isInsidePlayableCourt(part.Position, 13)
		and (
			((s.X > 18 or s.Z > 18) and s.Y >= 1.5 and s.Y <= 12 and (s.X <= 3 or s.Z <= 3)) -- tấm lưới
			or (s.Y >= 4 and s.Y <= 13 and s.X <= 2.2 and s.Z <= 2.2) -- cột lưới 2 bên
		)
	if isNetOrPole then
		return true
	end

	return false
end

-- 7. Tối ưu ánh sáng cho sân sáng rõ, không bóng đổ
local function optimizeLighting()
	Lighting.GlobalShadows = false
	Lighting.EnvironmentSpecularScale = 0
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.Brightness = 3.2
	Lighting.Ambient = Color3.fromRGB(185, 185, 185)
	Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
	Lighting.ClockTime = 14

	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("PostEffect") or child:IsA("Atmosphere") or child:IsA("Clouds") then
			child:Destroy()
		end
	end
end

-- 8. Áp dụng hiển thị cho từng Part
local function processPart(part: BasePart)
	if isCharacterPart(part) then return end
	part.CastShadow = false

	if shouldKeepPart(part) then
		if part == mainCourt then
			part.Material = Enum.Material.SmoothPlastic
			part.Reflectance = 0
		end
		return
	end

	-- Ẩn sạch toàn bộ đồ trang trí thừa (hộp quà, người tuyết, cây thông, tường, cửa, mái...)
	part.Transparency = 1
	for _, child in ipairs(part:GetChildren()) do
		if child:IsA("Decal") or child:IsA("Texture") then
			child.Transparency = 1
		elseif child:IsA("SurfaceGui") or child:IsA("BillboardGui") then
			child.Enabled = false
		end
	end
end

local function processEffects(inst: Instance)
	if inst.Parent and inst.Parent:IsA("BasePart") and (isVolleyball(inst.Parent) or isGroundImpactRing(inst.Parent)) then
		return
	end
	if inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles") then
		inst.Enabled = false
	elseif inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
		inst.Enabled = false
	end
end

local function optimizeGui()
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end

	for _, gui in ipairs(playerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and not table.find(SAFE_GUI_NAMES, gui.Name) then
			local keep = false
			for _, desc in ipairs(gui:GetDescendants()) do
				if desc:IsA("ImageButton") or desc:IsA("TextButton") then
					keep = true
					break
				end
				if desc:IsA("TextLabel") and (string.find(desc.Text, "%d") or string.find(string.lower(desc.Name), "score")) then
					keep = true
					break
				end
			end
			if not keep then
				gui.Enabled = false
			end
		end
	end
end

-- Khởi chạy toàn bộ
optimizeLighting()
for _, obj in ipairs(workspace:GetDescendants()) do
	processEffects(obj)
	if obj:IsA("BasePart") then
		processPart(obj)
	end
end
optimizeGui()

-- Theo dõi mọi object mới spawn trong trận (trái banh mới + vòng tròn xanh khi đập banh)
workspace.DescendantAdded:Connect(function(desc)
	task.defer(function()
		if not desc or not desc.Parent then return end
		processEffects(desc)
		if desc:IsA("BasePart") then
			processPart(desc)
		elseif desc:IsA("Decal") or desc:IsA("Texture") or desc:IsA("SurfaceGui") then
			local p = desc.Parent
			if p and p:IsA("BasePart") and (isVolleyball(p) or isGroundImpactRing(p)) then
				if desc:IsA("SurfaceGui") then
					desc.Enabled = true
				else
					desc.Transparency = 0
				end
			end
		end
	end)
end)
