--!strict

--[[
    Copyright 2026 Seem

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Created by Seem | GitHub: https://github.com/seem-dev | Discord: On GitHub
]]

local SeemsDoors = {}

--[[
	@brief Picks a random value from a dictionary.
	
	@param dict The dictionary to pick a random value from. 
	
	@return V, K Returns the random-picked-value and its key.
]]
function SeemsDoors.pick_random_value_from_dict<K, V>(dict: {[K]: V}): (V?, K?)
	local keys: {K} = {}

	for key in dict do
		table.insert(keys, key)
	end

	if #keys == 0 then
		return nil, nil
	end

	local random_index = math.random(1, #keys)
	local random_key = keys[random_index]

	return dict[random_key], random_key
end

--[[
	@brief Counts how many entries the dictionary has.

	@param dict The dictionary that should be counted.
	
	@return integer The amount of entries the dictionary has.
]]
function SeemsDoors.count_dict(dict: {[any]: any})
	local count = 0
	
	for i, v in pairs(dict) do
		count += 1
	end
	
	return count
end

--[[
	@brief Picks a random value from an array.
	
	@param array The array to pick a random value from. 
	
	@return any Returns the random-picked-value.
]]
function SeemsDoors.pick_random_value_from_array<array>(array)
	local total_objects = #array
	local random_index = math.random(1, total_objects)

	-- we don't check if it's nil, because maybe nil is wanted
	return array[random_index]
end

--[[
	@brief Returns the tween with the biggest duration out of all tweens in the array.
	
	@param array The array to get the tween with the biggest duration from.
	
	@return Tween? Returns the tween with the biggest duration (number).
]]
function SeemsDoors.get_longest_tween_by_duration_from_array(array: {Tween}): Tween?
	local longest_duration_tween: Tween
	
	if #array == 0 then
		return nil
	else 
		longest_duration_tween = array[1]
	end
	
	for i, tween in pairs(array) do
		if tween.TweenInfo.Time > longest_duration_tween.TweenInfo.Time then
			longest_duration_tween = tween
		end
	end
	
	return longest_duration_tween
end

--[[
	@brief Returns the tween-info with the biggest duration out of all tween-infos in the array.
	
	@param array The array to get the tween-info with the biggest duration from.
	
	@return TweenInfo? Returns the tween-info with the biggest duration (number).
]]
function SeemsDoors.get_longest_tween_info_by_duration_from_array(array: {TweenInfo}): TweenInfo?
	local longest_duration_tween: TweenInfo

	if #array == 0 then
		return nil
	else 
		longest_duration_tween = array[1]
	end

	for i, tween_info in pairs(array) do
		if tween_info.Time > longest_duration_tween.Time then
			longest_duration_tween = tween_info
		end
	end

	return longest_duration_tween
end

--[[
	@brief Finds the first value of the given class in a dictionary.
	
	@param dict The dictionary in which is searched for.
	@param class_name The ClassName to be searched for.
	
	@return Instance? Returns the instances (of class_name) if found, otherwise nil.
]]
function SeemsDoors.find_first_value_of_class_in_dict(dict, class_name: string): Instance?
	for i, v in pairs(dict) do
		if typeof(v) == "Instance" then
			if v.ClassName == class_name then
				return v
			end
		end
	end
	
	return nil
end

return SeemsDoors
