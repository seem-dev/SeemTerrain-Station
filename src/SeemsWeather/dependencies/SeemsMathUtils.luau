--!strict

--[[
    Copyright 2026 Seem

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Created by Seem | GitHub: https://github.com/seem-dev | Discord: On GitHub
]]

local SeemsMathUtils = {}

function SeemsMathUtils.GetGridPos(pos: Vector3, grid: number)
	local a = pos / grid
	local b = Vector3.new(
		math.round(a.X),
		math.round(a.Y),
		math.round(a.Z)
	)
	local c = b * grid

	return c
end

--[[
	@brief Wraps a number to another space using modulo.
	
	@param value The number to wrap into another space.
	@param min_value The minimum number of the space.
	@param max_value The maximum number of the space.
	
	@return The wrapped number.
]]
function SeemsMathUtils.wrap_to_range(value: number, min_value: number, max_value: number): number
	local span = max_value - min_value
	if span == 0 then
		return min_value
	end
	return min_value + ((value - min_value) % span)
end

function SeemsMathUtils.GetGridNum(num: number, grid: number)
	local a = num / grid
	local b = math.round(a)
	local c = b * grid

	return c
end

--[[
	@brief Calculates the remaining_time of a distance and a duration.
	
	@param total_duration The total_duration it takes to complete the total_distance.
	@param total_distance The total_distance to get the remaining_time of.
	@param already_covered_distance The already_covered_distance realtive to the total_distance (e.g. total_distance: 10, already_covered_distance: 7)

	@return number The remaining_time.
]]
function SeemsMathUtils.get_remaining_time(
	total_duration: number,
	total_distance: number,
	already_covered_distance: number
): number
	local remaining_time = (total_duration / total_distance) * (total_distance - already_covered_distance)
	
	return remaining_time	
end

--[[
	@brief Calculates the forward-distance (how many steps are left till target: always positive never back/negative).
	
	Example:
	current = 6,
	target = 13
	max = 24
		
	dist = (13 - 6 + 24) = 7 + 24 = 31
	mod = 31 % 24 = 7
	
	@param current The current number (current-distance)
	@param target The target number (target-distance)
	@param max The maximum number achievable (the whole distance)
	
	@return number Returns the remaining forward-distance.
]]
function SeemsMathUtils.get_forward_distance(
	current: number,
	target: number,
	max: number
)
	--[[
		Example:
		current = 13,
		target = 6
		max = 24
		
		dist = (6 - 13 + 24) = -7 + 24 = 17
		
		works. but now:
		current = 6,
		target = 13
		max = 24
		
		dist = (13 - 6 + 24) = 7 + 24 = 31 -> we exceeded the max. we solve it:
		mod = 31 % 24 = 7
		
		Could also be done with if statements instead of modulo, but modulo
		is just cleaner.
	]]
	
	local dist = (target - current + max)
	local mod = dist % max
	
	return mod
end

--[[
	Rounds the number (math.round) to the given decimals and returns the number.
]]
function SeemsMathUtils.round_to_decimal(num: number, decimals: number)
	local factor = 10 ^ decimals
	return math.round(num * factor) / factor
end

--[[
	Rounds the number up (math.ceil) to the given decimals and returns the number.
]]
function SeemsMathUtils.round_up_to_decimal(num: number, decimals: number)
	local factor = 10 ^ decimals
	return math.ceil(num * factor) / factor
end

--[[
	Rounds the number down (math.floor) to the given decimals and returns the number.
]]
function SeemsMathUtils.round_down_to_decimal(num: number, decimals: number)
	local factor = 10 ^ decimals
	return math.floor(num * factor) / factor
end

--[[
	Returns the number as a string only using a given amount of decimals.
	
	The number is NOT rounded! Use round functions to round the number first.
]]
function SeemsMathUtils.num_to_string_with_decimal_amount(num: number, decimals: number)
	return string.format("%.2f", num)
end

--[[
	Constructs the xyz (numbers) to a specific string. Example:
	Vector3(1, 3, 5)
]]
function SeemsMathUtils.construct_numbers_to_vector3_string(x: number, y: number, z: number)
	local str = "Vector3("..tostring(x)..", "..tostring(y)..", "..tostring(z)..")"
	
	return str	
end

--[[
	Returns a specific amount of decimals of a number.
	Example:
	number: 0.24, digits: 2
	Result: 24
]]
function SeemsMathUtils.get_fixed_decimals(number: number, digits: number)
	
	local fraction = math.abs(number) % 1
	
	return math.floor(fraction * (10 ^ digits) + 0.000001)
end

--[[
	Returns all decimals of the given number other than SeemsMathUtils.get_fixed_decimals
	which gives a specific amount of decimals (where you can also fill the number with zeros dependant on the amount of decimals actually existing)
	
	Example:
	number: 0.345
	Result: 345
]]
function SeemsMathUtils.get_decimals(number: number)
	local str = tostring(number)
	
	local decimalsStr = string.match(str, "%.(%d+)")

	if decimalsStr then
		return tonumber(decimalsStr)
	end
	return 0 -- if it's an integer
end

--[[
	Adds a given amount of zeros to 1 (as exponent).
	Example:
	zeros: 3
	Result: 1000
]]
function SeemsMathUtils.get_power_of_ten_by_zeros(zeros: number)
	return 10 ^ zeros
end

--[[
	Returns a random number between two numbers.
	
	Also handles custom behaviour, when minNumber is lower than 1
	or/and maxNumber is lower than 1, meaning the functions will always
	give a random number between the correct distance.
]]
function SeemsMathUtils.get_random_number(minNumber: number, maxNumber: number)
	local randomNum = math.random(minNumber, maxNumber)
	
	if minNumber < 1 then
		if maxNumber < 1 then
			local minSpeedDecimals = SeemsMathUtils.get_decimals(minNumber)
			local maxSpeedDecimals = SeemsMathUtils.get_decimals(maxNumber)

			randomNum = math.random(minSpeedDecimals, maxSpeedDecimals) / 10

			--warn("d1: "..tostring(minSpeedDecimals))
			--warn("d2: "..tostring(maxSpeedDecimals))
			--warn("speed: "..tostring(randomNum))
		else 
			randomNum = math.random() * maxNumber
		end
	end
	
	return randomNum
end

--[[
	Instead of hardly clamping the num to a targetNum , this exponential function
	smoothly gets near to targetNum and away from it.
	
	smoothness: closer to 1 means slower/smoother
]]
function SeemsMathUtils.exponential_decay(num: number, targetNum: number, smoothness: number)
	local smoothedNum = targetNum + (num - targetNum) * smoothness
	
	return smoothedNum
end

return SeemsMathUtils
