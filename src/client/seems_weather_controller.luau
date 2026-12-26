--!strict

--[[
	SeemsWeather Client Script.
		Day- and Night-Cycle are using server-time-clock, making the cycle
		the same for every client.
		
		Weather-Cycle listens to the Events created by SeemsWeather (in the SeemTerrain Plugin)
		and runs the weather corresponding to the name of the Event.
		This server-client connection makes the weather for each client the same and with best
		performance.
]]

--=======================================
-- SERVICES
--=======================================
local replicated = game:GetService("ReplicatedStorage")

--=======================================
-- FOLDERS
--=======================================
local folder = replicated:WaitForChild("SeemsWeather")

--=======================================
-- EVENTS
--=======================================
local day_night_cycle_settings_event = folder:WaitForChild("day_night_cycle_settings_event") :: RemoteFunction

--=======================================
-- MAIN MODULES
--=======================================
local SeemsWeather = require(script:WaitForChild("SeemsWeather"))
local SeemsWeatherTypes = require(script:WaitForChild("SeemsWeather"):WaitForChild("SeemsWeatherTypes"))
local exported_weather = require(script:WaitForChild("exported_weather")) -- automatically created by SeemsWeather

--=======================================
-- CONNECTIONS
--=======================================

-- we listen to the events and animate to that weather (fires by server "seems_weather_controller_server")
if folder then
	for weather_name, weather_event in pairs(folder:GetChildren()) do
		if weather_event:IsA("RemoteEvent") then
			weather_event.OnClientEvent:Connect(function()
				-- we get the weather by the 
				local weather = exported_weather[weather_event.Name]

				if weather then
					SeemsWeather.animate_to_weather(weather, weather_event.Name)
				end
			end)
		end
	end
end

local data = day_night_cycle_settings_event:InvokeServer() :: SeemsWeatherTypes.DayNightCycle?

if data then
	local thread = SeemsWeather.day_night_cycle(
		data
	)
end
