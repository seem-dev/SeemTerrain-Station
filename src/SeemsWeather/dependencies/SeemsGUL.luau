--!strict

--[[
    Copyright 2026 Seem

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Created by Seem | GitHub: https://github.com/seem-dev | Discord: On GitHub
]]

local dependencies = script.dependencies

local SeemsCoordinates = require(dependencies.SeemsCoordinates)

local Selection = game:GetService("Selection")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local SeemsGUL = {} -- Game Utility Library

-- recursively finds the item by name (the first item found) in the whole game.
function SeemsGUL.find_first_by_name(name: string): Instance?
	local foundItem = game:FindFirstChild(name, true)

	if foundItem then
		return foundItem
	end

	return nil
end

--[[
	Creates a temporary folder which is DESTROYED
	after 1 minute!
]]
function SeemsGUL.bind_temporary_folder(name: string?)
	local folder = Instance.new("Folder")
	folder.Parent = workspace
	
	folder.Name = name or "SeemsGUL_TEMP_FOLDER"
	
	Debris:AddItem(folder, 60)
	
	return folder
end

--[[
	Validates the Selection by type;
	
	1. Checks if the Selection is bigger than 0 (so something is selected)
	2. Checks if there is only 1 Selection (can't be multiple selections)
	3. Checks if the type of the Selection is the validatedType.
	3. Returns the selection if all validation-steps are correct.
	
	@param validatedType an array filled with types (strings) that are allowed.
]]
function SeemsGUL.get_validated_selection(
	validatedType: {string}
): string | Instance
	local currentSelection = Selection:Get()

	if #currentSelection > 0 then
		local firstSelecton = currentSelection[1]
		
		if table.find(validatedType, tostring(firstSelecton.ClassName)) then
			return firstSelecton
		else 
			return "Not allowed type: "..tostring(firstSelecton.ClassName)
		end
	else 
		return "Only 1 Selection is allowed."
	end
end

--[[
	@brief Weld-Constraints to parts with each other.
	
	@param part_0 The first part (weld-constraint stored in here).
	@param part_1 The second part.
	
	@return WeldConstraint Returns the created Weld-Constraint
]]
function SeemsGUL.weld_part_to_part(part_0: BasePart, part_1: BasePart)
	local weld_constraint = Instance.new("WeldConstraint")
	weld_constraint.Parent = part_0
	weld_constraint.Name = "SeemsGUL_WeldConstraint"
	weld_constraint.Enabled = true
	
	weld_constraint.Part0 = part_0
	weld_constraint.Part1 = part_1
	
	return weld_constraint
end

--[[
	@brief Makes a pv_instance follow another pv_instance by RunService.RenderStepped.
	ONLY Use in Client (as RenderStepped is used)
	
	@param pv_instance_that_follows The PVInstance that follows the pv_instance_being_followed.
	@param pv_instance_being_followed The PVInstance being followed by pv_instance_that_follows.
	
	@return RBXScriptConnection The Connection of the RunService.RenderStepped.
]]
function SeemsGUL.pv_instance_follows_pv_instance(
	pv_instance_that_follows: PVInstance, 
	pv_instance_being_followed: PVInstance,
	only_position: boolean?,
	follow_stop_options: { -- char is automatically used, so function MUST be called from client. 
		max_height_distance: number, -- the distance of the raycast; if the distance is bigger than max_height_distance, the pv_instance_that_follows stops following. Starts following again if the distance is bigger than max_height_distance.
		min_size: Vector3 -- only if not terrain: the pv_instance_that_follows also only stops (after stop_after_max_height_distance validation), if the hit PV-Instance-Bounding-Box-Size is bigger than min_size.
	}?
)
	-- check for studio or client
	local raycast_pv_instance: PVInstance
	if RunService:IsStudio() then
		raycast_pv_instance = workspace.Camera
	else 
		local plr = Players.LocalPlayer :: Player
		local char = plr.Character or plr.CharacterAdded:Wait()
		
		raycast_pv_instance = char
	end
	
	local function OffsetByHalfSize()				
		--warn("raycast_pv_instance: "..tostring(raycast_pv_instance))
		--warn("pv_instance_that_follows: "..tostring(pv_instance_that_follows))
		--warn("raycast_pv_instance:GetPivot: "..tostring(raycast_pv_instance:GetPivot()))
		--warn("pv_instance_that_follows:GetPivot: "..tostring(pv_instance_that_follows:GetPivot()))

		local size: Vector3
		if pv_instance_that_follows:IsA("Model") then
			local cf, _size = pv_instance_that_follows:GetBoundingBox()
			size = _size
		elseif pv_instance_that_follows:IsA("BasePart") then
			size = pv_instance_that_follows.Size
		end
		
		local half_Size = size / 2		
		local newCF = SeemsCoordinates.move_cframe_along_look_vector(pv_instance_being_followed:GetPivot(), -half_Size.X)
		local normalized_y_cf = SeemsCoordinates.get_y_normalized_cframe(newCF)
		
		--warn("direction: "..tostring(direction))
		--warn("half_Size: "..tostring(half_Size))
		--warn("double: "..tostring(double))
		pv_instance_that_follows:PivotTo(normalized_y_cf)
	end
	
	-- moves the pvinstances away (specific for SeemsWeather)
	local function MoveAway()
		pv_instance_that_follows:PivotTo(CFrame.new(Vector3.new(0, 10000, 0)))
	end
	
	local conn: RBXScriptConnection
	local canFollow = true -- default must be true as follow_stop_options is optional
	conn = RunService.RenderStepped:Connect(function(dt)

		-- only follow if allowed (controlled by follow_stop_options; see below)
		if canFollow then
			--print("following")

			if only_position ~= nil and only_position == true then
				-- create cframe with a new position but keep rotation of pv_instance_that_follows
				local only_position_cframe = SeemsCoordinates.assign_new_position_to_cframe(pv_instance_that_follows:GetPivot(), pv_instance_being_followed:GetPivot().Position)
				pv_instance_that_follows:PivotTo(only_position_cframe)
			elseif only_position == nil or (only_position ~= nil and only_position == false) then
				pv_instance_that_follows:PivotTo(pv_instance_being_followed:GetPivot())
			end
		else 
			--print("not following")
		end

		if follow_stop_options then
			local origin = raycast_pv_instance:GetPivot().Position
			local direction = Vector3.new(0, follow_stop_options.max_height_distance, 0)

			-- exclude pv_instance_that_follows, pv_instance_being_followed & char so they don't themselves
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {pv_instance_that_follows, pv_instance_being_followed, raycast_pv_instance}

			local raycast_result = workspace:Raycast(origin, direction, params)

			if raycast_result then

				if raycast_result.Distance <= follow_stop_options.max_height_distance then

					-- distance is too short, but we don't set canFollow = false yet. We want to check the size first too.

					if raycast_result.Instance.ClassName == "Terrain" then
						
						-- do it once and so before canFollow is set to false
						if canFollow then
							print("set")
							MoveAway()
							--OffsetByHalfSize()
						end
						
						-- as we can't check the size of the instance (as it's terrain) we just set the canFollow (already)
						canFollow = false
					else -- now check for size

						-- we check if the instance size is BIGGER than the min_size.
						if raycast_result.Instance:IsA("BasePart") then -- check for BasePart
							if raycast_result.Instance.Size.X > follow_stop_options.min_size.X
								and raycast_result.Instance.Size.Y > follow_stop_options.min_size.Y
								and raycast_result.Instance.Size.Z > follow_stop_options.min_size.Z
							then
								-- do it once and so before canFollow is set to false
								if canFollow then
									print("set")
									
									MoveAway()
									--OffsetByHalfSize()
								end
								
								--print("basepart size big enough. not following anymore.")
								canFollow = false
							end
						elseif raycast_result.Instance:IsA("Model") then -- check for model
							local cf, size = raycast_result.Instance:GetBoundingBox()

							if size.X > follow_stop_options.min_size.X
								and size.Y > follow_stop_options.min_size.Y
								and size.Z > follow_stop_options.min_size.Z
							then
								-- do it once and so before canFollow is set to false
								if canFollow then
									print("set")
									
									MoveAway()
									--OffsetByHalfSize()
								end
								
								--print("model size big enough. not following anymore.")
								canFollow = false
							end
						end
					end
				end
			else -- set back to true as there is no hit (no roof with the given follow_stop_options.max_height_distance)
				canFollow = true
			end
		end
	end)

	return conn
end

--[[
	@brief Destroys all instances with the exact given name.
	
	@param inst The instance to destroy instances with the given name.
	@param name The name of the instance(s).
	
	@return nothing
]]
function SeemsGUL.destroy_all_instances_with_name_in_instance(inst: Instance, name: string)
	for i, v in pairs(inst:GetDescendants()) do
		if v.Name == name then
			v:Destroy()
		end
	end
end

--[[
	@brief Disables all particles in an instance and destroys it after the given lifetime.
	
	@param particle_emitter The particle-emitter
	@param lifetime The lifetime of the particle emitter till it is destroyed
	
	@return nothing
]]
function SeemsGUL.disable_all_particles_and_destroy_in_debris(inst: Instance, lifetime: number)
	for i, v in pairs(inst:GetDescendants()) do
		if v:IsA("ParticleEmitter") then
			v.Enabled = false
			
			Debris:AddItem(v, lifetime)
		end
	end
end

--[[
	@brief Disables all particles in an instance and destroys its parent after the given lifetime.
	
	@param inst The instance in which the particle-emitters are disabled
	@param lifetime The lifetime of the parent of the particle-emitter till it is destroyed
	
	@return nothing
]]
function SeemsGUL.disable_all_particles_and_destroy_parent_in_debris(inst: Instance, lifetime: number)
	for i, v in pairs(inst:GetDescendants()) do
		if v:IsA("ParticleEmitter") then
			v.Enabled = false
			
			if v.Parent ~= nil then
				Debris:AddItem(v.Parent, lifetime)
			end
		end
	end
end

return SeemsGUL
