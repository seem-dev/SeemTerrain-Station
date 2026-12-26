--!strict

--[[
    Copyright 2026 Seem

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Created by Seem | GitHub: https://github.com/seem-dev | Discord: On GitHub
]]

--=======================================
-- SERVICES
--=======================================
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local terrain = workspace:WaitForChild("Terrain") :: Terrain
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local replicated = game:GetService("ReplicatedStorage")

--=======================================
-- OBJECT REFERENCES
--=======================================
local dependencies = script.dependencies

--=======================================
-- MODULES
--=======================================
local SeemsMathUtils = require(dependencies.SeemsMathUtils)
local SeemsDoors = require(dependencies.SeemsDoors)
local SeemsGUL = require(dependencies.SeemsGUL)

local SeemsWeatherTypes = require(script.SeemsWeatherTypes)

--=======================================
-- USED BY FUNCTIONS (OPTIONALLY CHANGABLE)
--=======================================
local box_name = "SeemsWeather_Particle_Box"
local maximum_particle_lifetime = 20 -- when weather is switched: after how many seconds the old particles are destroyed (enabled is set to false immediately on switch)

--=======================================
-- MODULE BEGIN
--=======================================
local SeemsWeather = {}

--[[
	@brief Animates the Clock-Time of the Lighting (-Service) to the given
	clock_time.
	
	@param clock_time The clock-time to animate to.
	@param duration The duration of the animation.
	@param tween_delay An optional delay for the animation to start.
	@param custom_tween_info Optionally a custom tween-info can be given, meaning duration & tween_delay are NOT set (you do it in your own custom_tween_info).
	
	@return tween The tween (is already played).
]]
function SeemsWeather.animate_to_clock_time(
	clock_time: number, 
	duration: number,
	tween_delay: number?,
	custom_tween_info: TweenInfo?
): Tween

	-- TweenInfo is read only (so like info.Time = duration will throw an error)
	local info = custom_tween_info or TweenInfo.new(
		duration,
		Enum.EasingStyle.Linear,
		Enum.EasingDirection.InOut
	)

	local goal = {ClockTime = clock_time}

	local tween = TS:Create(Lighting, info, goal)
	tween:Play()

	return tween
end

--[[
	@brief Clears the Lighting-Service by destroying all Lighting related children.
	
	@return nothing
]]
function SeemsWeather.clear_lighting_service()
	for i, v in pairs(Lighting:GetChildren()) do
		if v:IsA("BlurEffect")
			or v:IsA("BloomEffect")
			or v:IsA("Atmosphere")
			or v:IsA("SunRaysEffect")
			or v:IsA("Sky")
			or v:IsA("DepthOfFieldEffect")
			or v:IsA("ColorCorrectionEffect")
		then 
			v:Destroy()
		end
	end
end

--[[
	@brief Destroys all particle-boxes in the camera (studio and client supported).
]]
function SeemsWeather.clear_particles()
	if RunService:IsStudio() then
		local cam = workspace.Camera :: Camera
		
		for i, v in pairs(cam:GetChildren()) do
			if v:IsA("BasePart") then
				if v:FindFirstChildOfClass("ParticleEmitter") then
					v:Destroy()
				end
			end
		end
	else 
		local cam = workspace.CurrentCamera :: Camera

		for i, v in pairs(cam:GetChildren()) do
			if v:IsA("BasePart") then
				if v:FindFirstChildOfClass("ParticleEmitter") then
					v:Destroy()
				end
			end
		end
	end
end

--[[
	@brief Clears the all Clouds in workspace by destroying them.
	Note: It is searched in workspace instead of only in terrain, as somewhy clouds are still used
	when somewhere in workspace.
	
	@return nothing
]]
function SeemsWeather.clear_terrain_clouds()
	for i, v in pairs(workspace:GetDescendants()) do
		if v:IsA("Clouds") then
			v:Destroy()
		end
	end
end

--[[
	@brief Checks if the given clock_time is day- or night-time.
	
	@param clock_time The clock_time to check if it is day or night.
	@param day_start_clock_time The Clock-Time when the day starts.
	@param night_start_clock_time The Clock-Time when the night starts.
	
	@return bool Returns a boolean: true means day, false means night. Nil is returned if clock_time is not in the space of the given day- and night-time.
]]
function SeemsWeather.get_clock_time_from_cycle(
	day_night_cycle_toc: SeemsWeatherTypes.DayNightCycle,
	elapsedInCycle: number
)
	local day_duration_in_seconds = day_night_cycle_toc.DayDurationInSeconds
	local night_duration_in_seconds = day_night_cycle_toc.NightDurationInSeconds
	
	if elapsedInCycle < day_duration_in_seconds then
		-- create alpha for lerp (because our goal is to complete DayDurationInSeconds)
		local alpha = elapsedInCycle / day_duration_in_seconds

		--[[
			Then we lerp to the goal: Night, as we are in the day currently.
			
			Example:
			alpha = 0.57
			DayDurationInSeconds = 300
			DayStartClockTime = 6
			NightStartClockTime = 18
			
			lerp = 9.42
		]]
		local lerp = math.lerp(
			day_night_cycle_toc.DayStartClockTime,
			day_night_cycle_toc.NightStartClockTime,
			alpha
		)

		--[[
			Because ClockTime goes from 24 to 0 and then upwards (1, 2, 3, etc).
			We use the module to go past that midpoint (here: 24 i.e 0).
			Remember how modulo works:
			n = 9.42
			modulo = 9.42 % 24 = 9.42 -> no rest-amount
			
			but with n>24:
			n = 26
			modulo = 26 % 24 = 2 -> we pass 24 (i.e 0), so we start at 2 to continue.
			
			So technically, here in day % 24 is only a double layer of safety
			which is only used, if day_night_cycle_toc.NightStartClockTime - day_night_cycle_toc.DayStartClockTime is bigger
			than 24 (a whole day). But because this should almost always be lower than 24, it does not get used.
		]]

		return lerp % 24
	else -- elapsedInCycle is bigger than DayDurationInSeconds
		--warn("-------")
		--[[
			Example:
			DayDurationInSeconds = 400
			NightDurationInSeconds = 600
			total_cycle = 1000
			
			elapsedInCycle = 450 (example: warn(workspace:GetServerTimeNow() % 1000))
			nighElapsed = 450 - 400 = 50 -> we passed 50 seconds of the night (we got past 50 seconds of the day-end)
			remember: nightElapsed will maximum be day_night_cycle_toc.NightDurationInSeconds because of how elapsedInCycle is calculated:
			it is calculated like that:
			local elapsedInCycle = now % total_cycle
			where now is a UNIX-time (looks like 1797952668.412301 for example)
			and total_cycle is = DayDurationInSeconds + NightDurationInSeconds
			so elapsedInCycle in THIS if statement (is bigger than day_night_cycle_toc.DayDurationInSeconds)
			could be 450 as it's bigger than DayDurationInSeconds!
		]]
		local nightElapsed = elapsedInCycle - day_duration_in_seconds

		-- warn((1000-400) / 600)
		--local alpha_two_days = nightElapsed / day_duration_in_seconds
		local alpha = nightElapsed / night_duration_in_seconds --nightElapsed / night_duration_in_seconds --(day_duration_in_seconds + night_duration_in_seconds)
		
		--warn("nightElapsed: "..tostring(nightElapsed))
		--warn("alpha: "..tostring(alpha))
		
		--[[
			A simple lerp would not work, as we now want to go from night to day.
			But because clocktime has a 24h-time-format, we'd need to pass 24(i.e 0) and doing that
			with lerp would not work.
		]]
		--local lerp = math.lerp(
		--	day_night_cycle_toc.NightStartClockTime,
		--	day_night_cycle_toc.DayStartClockTime,
		--	alpha
		--)
		
		--[[
			We gotta get past that 24-hour (i.e 0), so what we do is, we start from night again,
			but we need to move/map the day-time (as in a plain lerp we'd go back as in this example night is 18clocktime and day 6clocktime).
			So what we do is, we set the goal (day) + the double of the distance between night and day.
			
			So for example the goal in this lerp would be:
			= 6 + ((18 - 6) * 2)
			= 6 + (12 * 2)
			= 6 + 24
			= 30 -> 30 would be our goal, and to check if the distance is correct:
			30 (goal) - 18 (night, i.e start) = 12 -> correct as 18 (night) - 6 (day) = 12 too.
			I've checked the whole thing with other values and the mapping works as long as
			NightStartClockTime is bigger than  DayStartClockTime.
			
			Now there is still a problem. In this lerp, we'd just pass 24 at some point of alpha (in this example already when alpha = 0.5),
			but again: we need to go past 24(i.e 0-clocktime). So what we simply do is use result of the lerp modulo 24 (as clocktime goes from 0-24 i.e 0-0 with a span of 24),
			so for example:
			
			lerp = 25
			result = 25 (lerp) % 24 = 1 -> correct! we get past 24(i.e 0)
			
			And in this example when alpha = 1, we get this:
			lerp = math.lerp(18, 30, 1) = 30
			result = 30 (lerp) % 24 = 6 -> we are back on 6 (day) and we leave this if statement and go to the day-if-statement again.
			And so this whole thing loops.
		]]
		
		--local goal = day_night_cycle_toc.DayStartClockTime + ((day_night_cycle_toc.NightStartClockTime - day_night_cycle_toc.DayStartClockTime) * 2)
		local goal = day_night_cycle_toc.DayStartClockTime + ((day_night_cycle_toc.NightStartClockTime - day_night_cycle_toc.DayStartClockTime) * 2)
		
		local lerp = math.lerp(
			day_night_cycle_toc.NightStartClockTime,
			goal,
			alpha
		)
		
		--[[
			-- frame 1
			  alpha: 0.4982444445292155
			  goal: 30
			  lerp: 23.978933334350586
			  result: 23.978933334350586
			  
			-- frame 2
			  alpha: 0.5001280572679307
			  goal: 30
			  lerp: 24.001536687215168
			  result: 0.0015366872151680866
			  
			-- somewhy when alpha is >= 0.5 result gets scaled
			
			-- Frames after frame2:
			  
			  alpha: 0.5020417239930894
			  goal: 30
			  lerp: 24.024500687917072
			  result: 0.024500687917072383
			  
			  alpha: 0.5036681095759074
			  goal: 30
			  lerp: 24.04401731491089
			  result: 0.04401731491088867
			  
			  alpha: 0.5048212740156386
			  goal: 30
			  lerp: 24.057855288187664
			  result: 0.057855288187663945
			  
			  alpha: 0.5057901673846774
			  goal: 30
			  lerp: 24.069482008616127
			  result: 0.06948200861612719
			  
			  alpha: 0.5075762801700168
			  goal: 30
			  lerp: 24.0909153620402
			  result: 0.09091536204019945
			  
			  alpha: 0.5089317825105455
			  goal: 30
			  lerp: 24.107181390126545
			  result: 0.10718139012654504
			  
			  alpha: 0.509705106417338
			  goal: 30
			  lerp: 24.116461277008057
			  result: 0.11646127700805664
			  
			  alpha: 0.5108378330866495
			  goal: 30
			  lerp: 24.130053997039795
			  result: 0.13005399703979492
			  
			  alpha: 0.5119993289311727
			  goal: 30
			  lerp: 24.143991947174072
			  result: 0.14399194717407227
			  
			  alpha: 0.5137830045488145
			  goal: 30
			  lerp: 24.165396054585774
			  result: 0.16539605458577356
			  
			  alpha: 0.5153998268975152
			  goal: 30
			  lerp: 24.18479792277018
			  result: 0.18479792277017992
			  
			  alpha: 0.5165369510650635
			  goal: 30
			  lerp: 24.19844341278076
			  result: 0.19844341278076172
			  
			  alpha: 0.5179220570458306
			  goal: 30
			  lerp: 24.215064684549965
			  result: 0.21506468454996508
			  
			  alpha: 0.5197021166483561
			  goal: 30
			  lerp: 24.236425399780273
			  result: 0.23642539978027344
			  
			  alpha: 0.521268884340922
			  goal: 30
			  lerp: 24.255226612091064
			  result: 0.25522661209106445
			  
			  alpha: 0.5223453839619955
			  goal: 30
			  lerp: 24.268144607543945
			  result: 0.2681446075439453
			  
			  alpha: 0.5236675606833564
			  goal: 30
			  lerp: 24.28401072820028
			  result: 0.28401072820027906
			  
			  alpha: 0.5244388315412734
			  goal: 30
			  lerp: 24.29326597849528
			  result: 0.29326597849528113
			  
			  alpha: 0.5258413950602213
			  goal: 30
			  lerp: 24.310096740722656
			  result: 0.31009674072265625
			  
			  alpha: 0.5269846121470133
			  goal: 30
			  lerp: 24.32381534576416
			  result: 0.32381534576416016
			  
			  alpha: 0.5283718903859457
			  goal: 30
			  lerp: 24.340462684631348
			  result: 0.34046268463134766
			  
			  alpha: 0.5301864941914877
			  goal: 30
			  lerp: 24.36223793029785
			  result: 0.36223793029785156
			  
			  alpha: 0.5316157208548652
			  goal: 30
			  lerp: 24.379388650258385
			  result: 0.37938865025838453
			  
			  alpha: 0.5327239433924357
			  goal: 30
			  lerp: 24.39268732070923
			  result: 0.3926873207092285
			  
			  alpha: 0.533728387620714
			  goal: 30
			  lerp: 24.404740651448567
			  result: 0.4047406514485665
			  
			  alpha: 0.5348921616872152
			  goal: 30
			  lerp: 24.418705940246582
			  result: 0.41870594024658203
			  
			  alpha: 0.5362736119164361
			  goal: 30
			  lerp: 24.43528334299723
			  result: 0.4352833429972307
			  
			  alpha: 0.537450393040975
			  goal: 30
			  lerp: 24.4494047164917
			  result: 0.4494047164916992
			  
			  alpha: 0.5388628906673856
			  goal: 30
			  lerp: 24.46635468800863
			  result: 0.46635468800862867
			  
			 Somewhy currently our alpha is too slow:
			  ------- still in night
			  alpha: 0.5539461639192369
			  ClockTime: 0.6472222208976746
			  elapsed: 14.971030950546265
			  
			  ----- night passed, day statement starts
			  ClockTime: 6.0172224044799805
			  elapsed: 0.007209062576293945
			  
			  There is a huge step between two frames (see clocktime).
			  This very likely means our alpha is too slow (as it's just on 0.55, but our elapsedInCycle is correct as it repeats corresponding to the day- and night-durations.)
			  I found it out... I did local night_duration_in_seconds = day_night_cycle_toc.NightStartClockTime
			  instead of  local night_duration_in_seconds = day_night_cycle_toc.NightDurationInSeconds...
			  Now I changed it and now it works...
		]]
		--warn("goal: "..tostring(goal))
		--warn("lerp: "..tostring(lerp))
		
		local result = lerp % 24
		
		--warn("result: "..tostring(result))
		
		return result
	end
end

--[[
	@brief Calculates the remaining duration of the clock_time of the following values:
	
	@param clock_time The clock_time to calcualte the remaining duration.
	@param goal_clock_time The goal_clock_time.
	@param total_distance The total_distance to calculate the remaining duration.
	@param total_duration The total_duration it takes to complete the total_distance.
]]
function SeemsWeather.remaining_clock_time_till_goal(
	clock_time: number,
	goal_clock_time: number,
	total_distance: number,
	total_duration: number
)
	local already_covered_distance = math.abs(goal_clock_time - clock_time)

	return SeemsMathUtils.get_remaining_time(
		total_duration,
		total_distance,
		already_covered_distance
	)
end

--[[
	@brief Adds dynamic clouds if not done already. Used by SeemsWeather.
	
	@return Clouds The roblox dynamic-clouds-instance.
]]
function SeemsWeather.upsert_dynamic_clouds(): Clouds
	local clouds = terrain:FindFirstChildOfClass("Clouds")

	if not clouds then
		clouds = Instance.new("Clouds")
		clouds.Parent = terrain
	end

	return clouds :: Clouds
end

--[[
	@brief Creates a particle_box with the given particle_box_settings in the Studio-Camera or a client-character.
	
	@param particle_box_settings The Particle-Box-Settings (SeemsWeatherTypes.settings)
	@param character? If given, the client-character is used, if not, the Studio-Camera is used!
	
	@return RBXScriptConnection, Part, ParticleEmitter Returns the RBXScriptConnection (created by SeemsGUL.pv_instance_follows_pv_instance; RunService.RenderStepped) and the created or found box and the created Particle-Emitter.
]]
function SeemsWeather.create_particle_box(
	particle_box_settings: SeemsWeatherTypes.settings,
	character: Model? -- not given means studio purpose (studio camera is used instead of characters camera)	
)
	--[[
		Creates a box in a pv-instance and a particle-emitter with the 
		distribution-method. 
		
		Returns the part and the particle-emitter.
	]]
	local function create_box_in_pv_instance(pv_instance: PVInstance): (Part, ParticleEmitter)
		local box = Instance.new("Part")
		box.Size = particle_box_settings.box_size
		box.CanCollide = false
		box.CanTouch = false
		box.CanQuery = false
		box.Anchored = true
		--box.Transparency = 1
		box.CastShadow = false
		box.Name = box_name
		box.Parent = pv_instance
		box.Position = pv_instance:GetPivot().Position -- don't rotate (only set position) as the particles would rotate with the camera which wouldn't make sense (e.g. raindrops not falling directly down the world-y-axis)

		local particle_emitter: ParticleEmitter
		if particle_box_settings.particle_box_distribution_method == "attachment" then
			local attachment = Instance.new("Attachment")
			attachment.Parent = box
			attachment.Position = box.Position

			particle_emitter = Instance.new("ParticleEmitter")
			particle_emitter.Parent = attachment
		else -- volume
			particle_emitter = Instance.new("ParticleEmitter")
			particle_emitter.Parent = box
		end

		return box, particle_emitter
	end

	local cam = workspace.Camera -- default: Studio-Camera
	local conn: RBXScriptConnection

	local box: Part
	local particle_emitter: ParticleEmitter

	-- INFO: We upsert the box in each if statement as there are two different types of cameras used (1. Client-Camera 2. Studio-Camera)

	if character then
		cam = workspace.CurrentCamera :: Camera -- client camera

		local created_box, created_particle_emitter = create_box_in_pv_instance(cam)
		box = created_box
		particle_emitter = created_particle_emitter

		if cam then

			conn = SeemsGUL.pv_instance_follows_pv_instance(
				box,
				cam,
				true,
				{
					max_height_distance = particle_box_settings.roof_safety_height,
					min_size = particle_box_settings.roof_safety_size
				}
			)
		end
	else  -- studio
		local created_box, created_particle_emitter = create_box_in_pv_instance(cam)
		box = created_box
		particle_emitter = created_particle_emitter

		conn = SeemsGUL.pv_instance_follows_pv_instance(
			box,
			cam,
			true,
			{
				max_height_distance = particle_box_settings.roof_safety_height,
				min_size = particle_box_settings.roof_safety_size
			}
		)
	end

	return conn, box, particle_emitter
end

--[[
	@brief Adds an atmosphere if not done already. Used by SeemsWeather.
	
	@return atmosphere The roblox atmosphere-instance.
]]
function SeemsWeather.upsert_atmosphere(): Atmosphere
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")

	if not atmosphere then
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Parent = Lighting
	end

	return atmosphere :: Atmosphere
end

--[[
	@brief Adds a ColorCorrectionEffect if not done already. Used by SeemsWeather.
	
	@return ColorCorrectionEffect The roblox ColorCorrectionEffect-instance.
]]
function SeemsWeather.upsert_colorcorrection(): ColorCorrectionEffect
	local ColorCorrectionEffect = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")

	if not ColorCorrectionEffect then
		ColorCorrectionEffect = Instance.new("ColorCorrectionEffect")
		ColorCorrectionEffect.Parent = Lighting
	end

	return ColorCorrectionEffect :: ColorCorrectionEffect
end

--[[
	@brief Adds a DepthOfFieldEffect if not done already. Used by SeemsWeather.
	
	@return DepthOfFieldEffect The roblox DepthOfFieldEffect-instance.
]]
function SeemsWeather.upsert_depth_of_field(): DepthOfFieldEffect
	local DepthOfFieldEffect = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")

	if not DepthOfFieldEffect then
		DepthOfFieldEffect = Instance.new("DepthOfFieldEffect")
		DepthOfFieldEffect.Parent = Lighting
	end

	return DepthOfFieldEffect :: DepthOfFieldEffect
end

--[[
	@brief Adds a BloomEffect if not done already. Used by SeemsWeather.
	
	@return BloomEffect The roblox BloomEffect-instance.
]]
function SeemsWeather.upsert_bloom(): BloomEffect
	local BloomEffect = Lighting:FindFirstChildOfClass("BloomEffect")

	if not BloomEffect then
		BloomEffect = Instance.new("BloomEffect")
		BloomEffect.Parent = Lighting
	end

	return BloomEffect :: BloomEffect
end

--[[
	@brief Adds a SunRaysEffect if not done already. Used by SeemsWeather.
	
	@return SunRaysEffect The roblox SunRaysEffect-instance.
]]
function SeemsWeather.upsert_sunrays(): SunRaysEffect
	local SunRaysEffect = Lighting:FindFirstChildOfClass("SunRaysEffect")

	if not SunRaysEffect then
		SunRaysEffect = Instance.new("SunRaysEffect")
		SunRaysEffect.Parent = Lighting
	end

	return SunRaysEffect :: SunRaysEffect
end

--[[
	@brief Adds a Sky if not done already. Used by SeemsWeather.
	
	@return Sky The roblox Sky-instance.
]]
function SeemsWeather.upsert_sky(): Sky
	local Sky = Lighting:FindFirstChildOfClass("Sky")

	if not Sky then
		Sky = Instance.new("Sky")
		Sky.Parent = Lighting
	end

	return Sky :: Sky
end

--[[
	@brief Returns the full days passed since the Unix-Timestamp
	
	@param unix The unix-timestamp. Example: workspace:GetServerTimeNow()
	
	@return integer, number Returns the full_days_since_unix (integer) and exact_days (exact_days has decimals)
]]
function SeemsWeather.get_passed_days_since_unix(unix: number)
	local seconds_per_day = 86400
	--local now = workspace:GetServerTimeNow()

	local full_days_since_unix = math.floor(unix / seconds_per_day) -- full days (integer). remember unix start: 01.01.1970 00:00 UTC
	local exact_days = unix / seconds_per_day   -- exact days (with decimals)               

	return full_days_since_unix, exact_days
end

--[[
	@brief Returns the amount of seconds a day has (86400).
	
	@return number @brief
]]
function SeemsWeather.get_day_in_seconds()
	local minutes = 24 * 60
	local seconds = minutes * 60
	
	return seconds
end

--[[
	@brief Returns the amount of seconds of the clock_time.
	
	@param clock_time The clock_time to get the amount of seconds.
	
	@return number @brief
]]
function SeemsWeather.get_clock_time_in_seconds(clock_time: number)
	local minutes = clock_time * 60
	local seconds = minutes * 60
	
	return seconds
end

--[[
	@brief Returns the amount of hours by seconds.
	
	@param seconds The seconds to calculate into hours.
	
	@return number @brief
]]
function SeemsWeather.get_hours_by_seconds(seconds: number)
	local minutes = seconds / 60
	local hours = minutes / 60
	
	return hours
end

--[[
	@brief Returns the amount of seconds of hours.
	
	@param hours The hours to calculate into seconds.
	
	@return number @brief
]]
function SeemsWeather.get_seconds_by_hours(hours: number)
	local minutes = hours * 60
	local seconds = minutes * 60

	return seconds
end

--[[
	@brief Creates a day and night cycle with the DayNightCycle Table-Of-Content (short: TOC).
	
	@param day_night_cycle The DayNightCycle TOC.
	
	@return thread Returns the thread in which the while loop (and so the cycle) is in. The cycle can be cancelled by calling task.cancel(thread).
]]
function SeemsWeather.day_night_cycle(
	day_night_cycle: SeemsWeatherTypes.DayNightCycle
)	
	local total_cycle = day_night_cycle.DayDurationInSeconds + day_night_cycle.NightDurationInSeconds
	
	-- I just don't get how to add a fucking start time... Offset does not work, mapping, wrapping whatever doesn't work.
	local starting_time_in_seconds = SeemsWeather.get_seconds_by_hours(
		day_night_cycle.StartClockTime
	)

	warn("STARTING_TIME: "..tostring(starting_time_in_seconds))
	
	--local wrapped = SeemsMathUtils.wrap_to_range(
	--	starting_time_in_seconds,
	--	day_night_cycle.DayDurationInSeconds,
	--	day_night_cycle.NightDurationInSeconds
	--)

	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function(dt)
		--print("RunService running")
		
		local now = workspace:GetServerTimeNow() -- time the server started since UNIX-time in seconds (we use ServerTimeNow as we run the System on client)
		--now += starting_time_in_seconds
		
		--[[
		    without % total_cycle the system wouldn't work at all.
		    With module we make sure elapsedInCycle is always <= total_cycle
		    which is needed for SeemsWeather.get_clock_time_from_cycle.
		 	
		    Example:
		    total_cycle = 300
		    now = 1797951171.0280273
		    elapsedInCycle = 1797951171.0280273 % 300 = 171.02802729606628
		    See? We stay in the range of total_cycle. At a specific point
		    (so when we pass total_cycle), elapsedInCycle will start from 0
		    again.
		]]
		
		local elapsedInCycle = now % total_cycle
		Lighting.ClockTime = SeemsWeather.get_clock_time_from_cycle(
			day_night_cycle,
			elapsedInCycle
		)
		
		--warn("ClockTime: "..tostring(Lighting.ClockTime))
		--print("elapsed: "..tostring(elapsedInCycle))
	end)

	return conn
end

--[[
	@brief Applies particle_properties to a particle_emitter.
	
	@param particle_emitter The particle-emitter to apply the particle_properties to.
	@param particle_properties The particle_properties-TOC (where settings, etc. is stored).
	
	@return nothing
]]
function SeemsWeather.apply_particle_properties(
	particle_emitter: ParticleEmitter,
	particle_properties: SeemsWeatherTypes.particle_properties
)
	local particle_properties_properties = particle_properties.particle_properties

	-- Appearance & Textures
	particle_emitter.Color = particle_properties_properties.Color
	particle_emitter.LightEmission = particle_properties_properties.LightEmission
	particle_emitter.LightInfluence = particle_properties_properties.LightInfluence
	particle_emitter.Size = particle_properties_properties.Size
	if particle_properties_properties.Squash ~= nil then
		particle_emitter.Squash = particle_properties_properties.Squash
	end
	particle_emitter.Texture = particle_properties_properties.Texture
	particle_emitter.Transparency = particle_properties_properties.Transparency
	particle_emitter.ZOffset = particle_properties_properties.ZOffset

	-- Emission & Timing
	particle_emitter.Enabled = particle_properties_properties.Enabled
	particle_emitter.Lifetime = particle_properties_properties.Lifetime
	particle_emitter.Rate = particle_properties_properties.Rate
	particle_emitter.TimeScale = particle_properties_properties.TimeScale

	-- Motion, Forces & Physics
	particle_emitter.Acceleration = particle_properties_properties.Acceleration
	particle_emitter.Drag = particle_properties_properties.Drag
	particle_emitter.LockedToPart = particle_properties_properties.LockedToPart
	particle_emitter.RotSpeed = particle_properties_properties.RotSpeed
	particle_emitter.Rotation = particle_properties_properties.Rotation
	particle_emitter.Speed = particle_properties_properties.Speed
	particle_emitter.SpreadAngle = particle_properties_properties.SpreadAngle
	particle_emitter.VelocityInheritance = particle_properties_properties.VelocityInheritance
	particle_emitter.ShapeInOut = particle_properties_properties.ShapeInOut
	
	-- Orientation & Flipbook
	particle_emitter.EmissionDirection = particle_properties_properties.EmissionDirection
	particle_emitter.Orientation = particle_properties_properties.Orientation

	if particle_properties_properties.FlipbookFramerate ~= nil then
		particle_emitter.FlipbookFramerate = particle_properties_properties.FlipbookFramerate
	end
	if particle_properties_properties.FlipbookIncompatible ~= nil then
		particle_emitter.FlipbookIncompatible = particle_properties_properties.FlipbookIncompatible
	end
	if particle_properties_properties.FlipbookLayout ~= nil then
		particle_emitter.FlipbookLayout = particle_properties_properties.FlipbookLayout
	end
	if particle_properties_properties.FlipbookMode ~= nil then
		particle_emitter.FlipbookMode = particle_properties_properties.FlipbookMode
	end
	if particle_properties_properties.FlipbookStartRandom ~= nil then
		particle_emitter.FlipbookStartRandom = particle_properties_properties.FlipbookStartRandom
	end
end

--[[
	@brief Animates to a weather (from an existing weather).
	
	@param weather The weather (dict) with its properties.
	
	@return array An array in which all tweens are stored.
]]
function SeemsWeather.animate_to_weather(weather: SeemsWeatherTypes.weather): {Tween}

	-- we get all the instances already to organize it better
	local clouds = SeemsWeather.upsert_dynamic_clouds()
	local sky = SeemsWeather.upsert_sky()
	local atmosphere = SeemsWeather.upsert_atmosphere()
	local colorcorrection = SeemsWeather.upsert_colorcorrection()
	local depth_of_field = SeemsWeather.upsert_depth_of_field()
	local bloom = SeemsWeather.upsert_bloom()
	local sunrays = SeemsWeather.upsert_sunrays()

	-- aswell as for the infos (we don't need to get the info in every loop again, it's more organized declaring it here anyways)
	local clouds_properties_info = weather.clouds_properties.info
	local sky_properties_info = weather.sky_properties.info
	local bloom_properties_info = weather.bloom_properties.info
	local sunrays_properties_info = weather.sunrays_properties.info
	local atmosphere_properties_info = weather.atmosphere_properties.info
	local depth_of_field_properties_info = weather.depth_of_field_properties.info
	local colorcorrection_properties_info = weather.colorcorrection_properties.info
	
	-- states
	local destroyed_all_particle_boxes = false -- state for one-time destruction of old-boxes (from old weather)
	local all_tweens = {} -- stores all the tweens

	-- CLOUDS
	for property_name, property_value in pairs(weather.clouds_properties) do
		--warn("key: "..tostring(property_name).." value: "..tostring(property_value))
		
		if property_name == "info" then
			continue
		end
		
		-- tweenable properties
		if property_name == "Density" 
			or property_name == "Cover"
			or property_name == "Color" 
		then
			
			local goal = {[property_name] = property_value}

			local tween = TS:Create(clouds, clouds_properties_info, goal)
			tween:Play()

			table.insert(all_tweens, tween)
		end
	end

	-- SKY
	for property_name, property_value in pairs(weather.sky_properties) do
		if property_name == "info" then
			continue
		end
		
		-- we skip those properties as they are not the ones that are shown in roblox studio somewhy, but still get used by ReflectionService:GetPropertiesOfClass
		if property_name == "SkyboxBk" 
			or property_name == "SkyboxDn"
			or property_name == "SkyboxFt"
			or property_name == "SkyboxLf"
			or property_name == "SkyboxRt"
			or property_name == "SkyboxUp"
			or property_name == "SunTextureId"
			or property_name == "MoonTextureId"
			
			-- skip those too as they are put into the table too.
			or property_name == "className" -- somewhy "className" is also in the table (not only "ClassName") 
			or property_name == "ClassName"
			or property_name == "Parent"
			or property_name == "Archivable"
			or property_name == "Name"
			or property_name == "UniqueId"
			or property_name == "Capabilities"
		then
			continue
		end
		
		-- tweens do not work here, we set them manually immediately
		if
			property_name == "SkyboxBackContent"
			or property_name == "SkyboxDownContent"
			or property_name == "SkyboxFrontContent"
			or property_name == "SkyboxLeftContent"
			or property_name == "SkyboxRightContent"
			or property_name == "SkyboxUpContent"
			or property_name == "SunTextureContent"
			or property_name == "MoonTextureContent"
			or property_name == "CelestialBodiesShown"
		then
			if property_name == "SkyboxBackContent" then
				sky.SkyboxBackContent = property_value
			elseif property_name == "SkyboxDownContent" then
				sky.SkyboxDownContent = property_value
			elseif property_name == "SkyboxFrontContent" then
				sky.SkyboxFrontContent = property_value
			elseif property_name == "SkyboxLeftContent" then
				sky.SkyboxLeftContent = property_value
			elseif property_name == "SkyboxRightContent" then
				sky.SkyboxRightContent = property_value
			elseif property_name == "SkyboxUpContent" then
				sky.SkyboxUpContent = property_value
			elseif property_name == "SunTextureContent" then
				sky.SunTextureContent = property_value
			elseif property_name == "MoonTextureContent" then
				sky.MoonTextureContent = property_value
			elseif property_name == "CelestialBodiesShown" then
				sky.CelestialBodiesShown = property_value
			end
			
			continue
		else
			local goal = {[property_name] = property_value}
			
			local tween = TS:Create(sky, sky_properties_info, goal)
			tween:Play()

			table.insert(all_tweens, tween)
		end		
	end

	-- BLOOM
	for property_name, property_value in pairs(weather.bloom_properties) do
		if property_name == "info" then
			continue
		end
		
		-- tweenable properties
		if property_name == "Intensity"
			or property_name == "Size"
			or property_name == "Threshold"
		then
			local goal = {[property_name] = property_value}

			local tween = TS:Create(bloom, bloom_properties_info, goal)
			tween:Play()

			table.insert(all_tweens, tween)
		end
	end

	-- SUNRAYS
	for property_name, property_value in pairs(weather.sunrays_properties) do
		if property_name == "info" then
			continue
		end
		
		-- tweenable properties
		if property_name == "Intensity" or property_name == "Spread" then
			local goal = {[property_name] = property_value}

			local tween = TS:Create(sunrays, sunrays_properties_info, goal)
			tween:Play()

			table.insert(all_tweens, tween)
		end
	end

	-- ATMOSPHERE
	for property_name, property_value in pairs(weather.atmosphere_properties) do
		if property_name == "info" then
			continue
		end
		
		-- tweens do not work here, we set them manually immediately
		if property_name == "Enabled" then
			if property_value == false then
				atmosphere:Destroy()
			end
			
			continue
		end
		
		-- tweenable properties
		if property_name == "Color"
			or property_name == "Decay"
			or property_name == "Glare" 
			or property_name == "Haze"
			or property_name == "Density"
		then
			local goal = {[property_name] = property_value}

			local tween = TS:Create(atmosphere, atmosphere_properties_info, goal)
			tween:Play()

			table.insert(all_tweens, tween)
		end
	end

	-- DEPTH-OF-FIELD
	for property_name, property_value in pairs(weather.depth_of_field_properties) do
		if property_name == "info" then
			continue
		end
		
		-- tweenable properties
		if property_name == "FarIntensity"
			or property_name == "FocusDistance"
			or property_name == "InFocusRadius"
			or property_name == "NearIntensity"
		then
			local goal = {[property_name] = property_value}

			local tween = TS:Create(depth_of_field, atmosphere_properties_info, goal)
			tween:Play()

			table.insert(all_tweens, tween)
		end
	end

	-- COLOR-CORRECTION
	for property_name, property_value in pairs(weather.colorcorrection_properties) do
		if property_name == "info" then
			continue
		end
		
		-- tweenable properties
		if property_name == "Brightness"
			or property_name == "Contrast"
			or property_name == "Saturation"
			or property_name == "TintColor"
		then
			local goal = {[property_name] = property_value}

			local tween = TS:Create(colorcorrection, atmosphere_properties_info, goal)
			tween:Play()

			table.insert(all_tweens, tween)
		end
	end
	
	-- PARTICLES (If given)
	if weather.particles then
		--warn("particles exist")
		if SeemsDoors.count_dict(weather.particles) == 0 then -- if no particles, still delete all old particles as e.g. fog-particles should not be in clear-sky
			--warn("particles 0")
			-- we create a particle_box for every particle in weather.particles as they can vary in size (and others)
			if RunService:IsStudio() then
				local cam = workspace.Camera

				-- destroy all OLD particle-boxes ONCE (as we are in a loop and create several more probably)
				if not destroyed_all_particle_boxes then
					-- disables particles and destroys parent (box)
					SeemsGUL.disable_all_particles_and_destroy_parent_in_debris(cam, maximum_particle_lifetime)
				end

			else -- means we are on client-side
				local plr = Players.LocalPlayer :: Player
				local char = plr.Character or plr.CharacterAdded:Wait()
				local cam = workspace.CurrentCamera :: Camera

				-- destroy all OLD particle-boxes ONCE (as we are in a loop and create several more probably)
				if not destroyed_all_particle_boxes then

					-- disables particles and destroys parent (box)
					SeemsGUL.disable_all_particles_and_destroy_parent_in_debris(cam, maximum_particle_lifetime)
				end
			end
		else 
			for particle_name, particle_values in pairs(weather.particles) do
				--warn("looped")
				-- we create a particle_box for every particle in weather.particles as they can vary in size (and others)
				if RunService:IsStudio() then
					local cam = workspace.Camera

					-- destroy all OLD particle-boxes ONCE (as we are in a loop and create several more probably)
					if not destroyed_all_particle_boxes then
						-- disables particles and destroys parent (box)
						SeemsGUL.disable_all_particles_and_destroy_parent_in_debris(cam, maximum_particle_lifetime)

						destroyed_all_particle_boxes = true
					end

					local conn, box, particle_emitter = SeemsWeather.create_particle_box(
						particle_values.settings,
						nil -- as we are in studio. Read more in SeemsWeather.upsert_particle_box.
					)
					
					--warn("created box")
					
					--warn("val")
					--warn(particle_values)
					SeemsWeather.apply_particle_properties(particle_emitter, particle_values)
				else -- means we are on client-side
					local plr = Players.LocalPlayer :: Player
					local char = plr.Character or plr.CharacterAdded:Wait()
					local cam = workspace.CurrentCamera :: Camera

					-- destroy all OLD particle-boxes ONCE (as we are in a loop and create several more probably)
					if not destroyed_all_particle_boxes then

						-- disables particles and destroys parent (box)
						SeemsGUL.disable_all_particles_and_destroy_parent_in_debris(cam, maximum_particle_lifetime)

						destroyed_all_particle_boxes = true
					end

					local conn, box, particle_emitter = SeemsWeather.create_particle_box(
						particle_values.settings,
						char -- as we are in studio. Read more in SeemsWeather.upsert_particle_box.
					)

					SeemsWeather.apply_particle_properties(particle_emitter, particle_values)
				end
			end
		end
	else 
		--warn("particles don't exist")
	end

	return all_tweens
end

--[[
	@brief Gets all the tween-infos of the weather (clouds_properties_info etc.), used by SeemsWeatherServer to play the next weather after the longest tween-info ended.
	
	@param weather The weather (dict) with its properties.
	
	@return array An array in which all tweens are stored.
]]
function SeemsWeather.get_weather_tween_infos(weather: SeemsWeatherTypes.weather): {TweenInfo}

	-- aswell as for the infos (we don't need to get the info in every loop again, it's more organized declaring it here anyways)
	local clouds_properties_info = weather.clouds_properties.info
	local sky_properties_info = weather.sky_properties.info
	local bloom_properties_info = weather.bloom_properties.info
	local sunrays_properties_info = weather.sunrays_properties.info
	local atmosphere_properties_info = weather.atmosphere_properties.info
	local depth_of_field_properties_info = weather.depth_of_field_properties.info
	local colorcorrection_properties_info = weather.colorcorrection_properties.info

	local all_tween_infos = { -- data
		clouds_properties_info,
		sky_properties_info,
		bloom_properties_info,
		sunrays_properties_info,
		atmosphere_properties_info,
		depth_of_field_properties_info,
		colorcorrection_properties_info
	} 

	return all_tween_infos
end

--[[
	@brief Creates or returns the SeemsWeather folder in replicated-storage.
	
	@return Folder Returns the created or found folder.
]]
function SeemsWeather.upsert_SeemsWeather_folder()
	local folder_name = "SeemsWeather"
	
	local possible_folder = replicated:FindFirstChild(folder_name)
	
	if not possible_folder then
		local new_folder = Instance.new("Folder")
		new_folder.Name = folder_name
		new_folder.Parent = replicated
		
		possible_folder = new_folder
	end
	
	return possible_folder
end

--[[
	@brief Constructs a particle-box by particle-properties.
	
	@param particle_properties The particle-properties used to construct the box.
	
	@return RBXScriptConnection, Part, ParticleEmitter Returns the result of SeemsWeather.create_particle_box: Connection, Box, Particle-Emitter.
]]
function SeemsWeather.construct_particle_box_by_particle_properties(particle_properties: SeemsWeatherTypes.particle_properties)
	local conn, box, particle_emitter = SeemsWeather.create_particle_box(
		particle_properties.settings,
		nil -- as we are in studio. Read more in SeemsWeather.upsert_particle_box.
	)

	SeemsWeather.apply_particle_properties(particle_emitter, particle_properties)
	
	return conn, box, particle_emitter	
end

--[[
	@brief Creates a random-weather-cycle.
	
	@param weather_toc the Weather-TOC (Table-Of-Content).
	
	@return thread Returns the thread (where the while loop is in). You can cancel the loop by calling task.cancel(thread).
]]
function SeemsWeather.random_weather_cycle(
	weather_toc: SeemsWeatherTypes.weather_toc
): thread
	local thread = task.spawn(function()
		while true do
			local random_picked_weather, random_picked_key = SeemsDoors.pick_random_value_from_dict(weather_toc)

			if random_picked_weather then
				--warn("[SeemsWeather] Current-Weather: "..tostring(random_picked_key))

				local all_tweens = SeemsWeather.animate_to_weather(random_picked_weather)
				local longest_tween = SeemsDoors.get_longest_tween_by_duration_from_array(all_tweens)

				if longest_tween then
					
					longest_tween.Completed:Wait()
					
					--warn("[SeemsWeather] longest_tween completed. waiting")

					local random_stay_duration = math.random(
						random_picked_weather.min_duration,
						random_picked_weather.max_duration
					)

					task.wait(random_stay_duration)

					--warn("[SeemsWeather] waiting completed")
				end
			end
		end
	end)

	return thread
end

return SeemsWeather
