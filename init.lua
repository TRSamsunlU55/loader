-- init.lua (TRSamsunlU55/loader/main/init.lua)
return function(ArgKey, AutoGame)
	local HttpService = game:GetService("HttpService")
	local Players = game:GetService("Players")
	local CoreGui = game:GetService("CoreGui")

	local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

	local API_BASE = "https://pdas-pocket-gbp-every.trycloudflare.com"
	local AUTH_ENDPOINT = API_BASE .. "/api/auth"
	local SAVE_FILE = "TacticalSuite_Key.txt"

	local requestFunc = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
	if not requestFunc then
		warn("[TACTICAL LOADER] Executor HTTP request desteklemiyor.")
		return
	end

	local function GetClientHWID()
		if typeof(gethwid) == "function" then
			local ok, id = pcall(gethwid)
			if ok and id and tostring(id) ~= "" then
				return tostring(id)
			end
		end
		return tostring(game:GetService("RbxAnalyticsService"):GetClientId())
	end

	local InitialKey = ""
	if typeof(ArgKey) == "string" and #ArgKey > 4 then
		InitialKey = ArgKey:gsub("%s+", "")
	elseif typeof(isfile) == "function" and typeof(readfile) == "function" and isfile(SAVE_FILE) then
		pcall(function()
			InitialKey = readfile(SAVE_FILE):gsub("%s+", "")
		end)
	end

	local Gui = Instance.new("ScreenGui")
	Gui.Name = "TacticalPaidLoader_" .. tostring(math.random(1000, 9999))
	Gui.ResetOnSpawn = false
	Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local pOk = false
	if typeof(gethui) == "function" then
		pOk = pcall(function() Gui.Parent = gethui() end)
	end
	if not pOk then
		pOk = pcall(function() Gui.Parent = CoreGui end)
	end
	if not pOk then
		Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end

	local Main = Instance.new("Frame")
	Main.Size = UDim2.new(0, 420, 0, 270)
	Main.Position = UDim2.new(0.5, -210, 0.5, -135)
	Main.BackgroundColor3 = Color3.fromRGB(14, 15, 21)
	Main.BorderSizePixel = 0
	Main.Active = true
	Main.Draggable = true
	Main.Parent = Gui

	Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
	local MainStroke = Instance.new("UIStroke")
	MainStroke.Color = Color3.fromRGB(255, 70, 90)
	MainStroke.Thickness = 1.3
	MainStroke.Parent = Main

	local Header = Instance.new("TextLabel")
	Header.Size = UDim2.new(1, -24, 0, 38)
	Header.Position = UDim2.new(0, 14, 0, 6)
	Header.BackgroundTransparency = 1
	Header.Text = "TACTICAL SUITE  //  PREMIUM LOADER"
	Header.Font = Enum.Font.GothamBlack
	Header.TextSize = 14
	Header.TextColor3 = Color3.fromRGB(245, 246, 250)
	Header.TextXAlignment = Enum.TextXAlignment.Left
	Header.Parent = Main

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Size = UDim2.new(0, 26, 0, 26)
	CloseBtn.Position = UDim2.new(1, -34, 0, 10)
	CloseBtn.BackgroundColor3 = Color3.fromRGB(28, 30, 40)
	CloseBtn.Text = "X"
	CloseBtn.Font = Enum.Font.GothamBold
	CloseBtn.TextSize = 12
	CloseBtn.TextColor3 = Color3.fromRGB(255, 85, 105)
	CloseBtn.Parent = Main
	Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
	CloseBtn.MouseButton1Click:Connect(function() Gui:Destroy() end)

	local SubInfo = Instance.new("TextLabel")
	SubInfo.Size = UDim2.new(1, -28, 0, 20)
	SubInfo.Position = UDim2.new(0, 14, 0, 42)
	SubInfo.BackgroundTransparency = 1
	SubInfo.Text = "Haftalik lisans anahtarinizi kontrol edin ve baslatilacak oyunu secin."
	SubInfo.Font = Enum.Font.Gotham
	SubInfo.TextSize = 11
	SubInfo.TextColor3 = Color3.fromRGB(165, 172, 192)
	SubInfo.TextXAlignment = Enum.TextXAlignment.Left
	SubInfo.Parent = Main

	local KeyBox = Instance.new("TextBox")
	KeyBox.Size = UDim2.new(1, -28, 0, 36)
	KeyBox.Position = UDim2.new(0, 14, 0, 72)
	KeyBox.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
	KeyBox.PlaceholderText = "OLV-XXXX-XXXX-XXXX"
	KeyBox.Text = InitialKey
	KeyBox.Font = Enum.Font.GothamBold
	KeyBox.TextSize = 13
	KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
	KeyBox.PlaceholderColor3 = Color3.fromRGB(105, 112, 130)
	KeyBox.ClearTextOnFocus = false
	KeyBox.Parent = Main
	Instance.new("UICorner", KeyBox).CornerRadius = UDim.new(0, 7)

	local StatusLbl = Instance.new("TextLabel")
	StatusLbl.Size = UDim2.new(1, -28, 0, 24)
	StatusLbl.Position = UDim2.new(0, 14, 0, 116)
	StatusLbl.BackgroundTransparency = 1
	StatusLbl.Text = InitialKey ~= "" and "Durum: Key hazir, oyun secin..." or "Durum: Lisans bekleniyor..."
	StatusLbl.Font = Enum.Font.GothamSemibold
	StatusLbl.TextSize = 11
	StatusLbl.TextColor3 = Color3.fromRGB(245, 185, 55)
	StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
	StatusLbl.Parent = Main

	local function LaunchGamePayload(gameCode, gameLabel)
		local enteredKey = KeyBox.Text:gsub("%s+", "")
		if #enteredKey < 8 then
			StatusLbl.TextColor3 = Color3.fromRGB(255, 75, 90)
			StatusLbl.Text = "Hata: Gecerli bir lisans anahtari girin!"
			return
		end

		StatusLbl.TextColor3 = Color3.fromRGB(245, 185, 55)
		StatusLbl.Text = gameLabel .. " icin lisans ve HWID dogrulaniyor..."

		task.spawn(function()
			local ok, response = pcall(function()
				return requestFunc({
					Url = AUTH_ENDPOINT,
					Method = "POST",
					Headers = {["Content-Type"] = "application/json"},
					Body = HttpService:JSONEncode({
						license_key = enteredKey,
						hwid = GetClientHWID(),
						game_id = gameCode
					})
				})
			end)

			if not ok or not response or not response.Body then
				StatusLbl.TextColor3 = Color3.fromRGB(255, 75, 90)
				StatusLbl.Text = "Auth sunucusuna ulasilamadi."
				return
			end

			local decOk, data = pcall(function()
				return HttpService:JSONDecode(response.Body)
			end)

			if not decOk or typeof(data) ~= "table" then
				StatusLbl.TextColor3 = Color3.fromRGB(255, 75, 90)
				StatusLbl.Text = "Sunucu gecersiz yanit dondurdu."
				return
			end

			if not data.ok then
				StatusLbl.TextColor3 = Color3.fromRGB(255, 75, 90)
				StatusLbl.Text = "Reddedildi: " .. tostring(data.error)
				return
			end

			if typeof(writefile) == "function" then
				pcall(writefile, SAVE_FILE, enteredKey)
			end

			StatusLbl.TextColor3 = Color3.fromRGB(70, 235, 130)
			StatusLbl.Text = "Onaylandi! Kalan: " .. tostring(data.remaining_text) .. " — Yukleniyor..."
			task.wait(0.6)

			local fn, loadErr = loadstring(data.payload)
			if not fn then
				StatusLbl.TextColor3 = Color3.fromRGB(255, 75, 90)
				StatusLbl.Text = "Derleme hatasi: " .. tostring(loadErr)
				return
			end

			Gui:Destroy()
			task.spawn(fn)
		end)
	end

	local MM2Btn = Instance.new("TextButton")
	MM2Btn.Size = UDim2.new(0.48, -10, 0, 44)
	MM2Btn.Position = UDim2.new(0, 14, 0, 152)
	MM2Btn.BackgroundColor3 = Color3.fromRGB(245, 175, 40)
	MM2Btn.Text = "MURDER MYSTERY 2\n(Tactical Suite V4.1)"
	MM2Btn.Font = Enum.Font.GothamBold
	MM2Btn.TextSize = 11
	MM2Btn.TextColor3 = Color3.fromRGB(16, 17, 22)
	MM2Btn.Parent = Main
	Instance.new("UICorner", MM2Btn).CornerRadius = UDim.new(0, 7)
	MM2Btn.MouseButton1Click:Connect(function()
		LaunchGamePayload("mm2", "Murder Mystery 2")
	end)

	local TTKBtn = Instance.new("TextButton")
	TTKBtn.Size = UDim2.new(0.48, -10, 0, 44)
	TTKBtn.Position = UDim2.new(0.52, -4, 0, 152)
	TTKBtn.BackgroundColor3 = Color3.fromRGB(255, 70, 90)
	TTKBtn.Text = "TTK TESTING [INFECTED]\n(Tactical Suite V8)"
	TTKBtn.Font = Enum.Font.GothamBold
	TTKBtn.TextSize = 11
	TTKBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	TTKBtn.Parent = Main
	Instance.new("UICorner", TTKBtn).CornerRadius = UDim.new(0, 7)
	TTKBtn.MouseButton1Click:Connect(function()
		LaunchGamePayload("ttk", "TTK Testing")
	end)

	local Footer = Instance.new("TextLabel")
	Footer.Size = UDim2.new(1, -28, 0, 42)
	Footer.Position = UDim2.new(0, 14, 0, 208)
	Footer.BackgroundTransparency = 1
	Footer.Text = "• Ilk giriste anahtar otomatik olarak HWID adresinize kilitlenir.\n• Paylasilan veya suresi dolan anahtarlar engellenir."
	Footer.Font = Enum.Font.Gotham
	Footer.TextSize = 10
	Footer.TextColor3 = Color3.fromRGB(130, 138, 158)
	Footer.TextXAlignment = Enum.TextXAlignment.Left
	Footer.TextWrapped = true
	Footer.Parent = Main

	if typeof(AutoGame) == "string" and (AutoGame == "mm2" or AutoGame == "ttk") then
		LaunchGamePayload(AutoGame, AutoGame:upper())
	end
end
