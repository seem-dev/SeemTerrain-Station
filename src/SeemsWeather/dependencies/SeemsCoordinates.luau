--!strict

--[[
    Copyright 2026 Seem

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Created by Seem | GitHub: https://github.com/seem-dev | Discord: On GitHub
]]

local SeemCoordinates = {}

--[[
	Assigns a new position to the cframe (without changing rotation)
]]
function SeemCoordinates.assign_new_position_to_cframe(
	target_cframe: CFrame,
	new_position: Vector3
): CFrame
	local cleanedCFrame = target_cframe - target_cframe.Position
	
	local new_cframe = cleanedCFrame + new_position
	
	return new_cframe
end

--[[
	Assigns a new rotation to the cframe.
	A rotation can be built using SeemCoordinates rotation/angle functions 
	such as build_cframe_rotation.
	
	Returns the New CFrame
]]
function SeemCoordinates.assign_new_rotation_to_cframe(
	target_cframe: CFrame,
	new_rotation: CFrame
): CFrame
	local normalizedCFrame = SeemCoordinates.remove_rotation_cframe(target_cframe)

	local new_cframe = normalizedCFrame * new_rotation

	return new_cframe
end

-- ANGLES

--[[
	Constructs a CFrame with no position but a rotation (xyz is automatically converted to radians).
	Returns the Rotation CFrame
]]
function SeemCoordinates.build_cframe_rotation(x: number, y: number, z: number)
	local rotationCFrame = CFrame.Angles(
		math.rad(x),
		math.rad(y),
		math.rad(z)
	)
	
	return rotationCFrame
end

--[[
	Removes the rotation of the cframe.
	Returns the normalized CFrame
]]
function SeemCoordinates.remove_rotation_cframe(cf: CFrame)
	local normalizedCF = CFrame.new(cf.Position)
	
	return normalizedCF
end

-- Returns a CFrame (using .Angles) whose angles are randomly set (0-360)
function SeemCoordinates.get_random_angle_all()
	local cf = CFrame.Angles(
		math.rad(math.random(0, 360)),
		math.rad(math.random(0, 360)),
		math.rad(math.random(0, 360))
	)
	
	return cf
end

-- Returns a completely new CFrame (using .Angles) whose x angle is randomly set (0-360). Other Angles are 0.
function SeemCoordinates.get_random_angle_x()
	local cf = CFrame.Angles(
		math.rad(math.random(0, 360)),
		0,
		0
	)

	return cf
end

-- Returns a completely new CFrame (using .Angles) whose y angle is randomly set (0-360). Other Angles are 0.
function SeemCoordinates.get_random_angle_y()
	local cf = CFrame.Angles(
		0,
		math.rad(math.random(0, 360)),
		0
	)

	return cf
end

-- Returns a completely new CFrame (using .Angles) whose z angle is randomly set (0-360). Other Angles are 0. 
function SeemCoordinates.get_random_angle_z()
	local cf = CFrame.Angles(
		0,
		0,
		math.rad(math.random(0, 360))
	)

	return cf
end

-- OTHER ANGLES KEPT

--[[
	Returns a CFrame (using .Angles) whose x angle is randomly set (0-360)
	Other angles are kept.
]]
function SeemCoordinates.assign_new_random_rotation_x(cf: CFrame)
	local rx, ry, rz = cf:ToEulerAnglesXYZ()
	
	local cf = CFrame.Angles(
		math.rad(math.random(0, 360)),
		ry,
		rz
	)

	return cf
end

--[[
	Returns a CFrame (using .Angles) whose y angle is randomly set (0-360)
	Other angles are kept.
]]
function SeemCoordinates.assign_new_random_rotation_y(cf: CFrame)
	local rx, ry, rz = cf:ToEulerAnglesXYZ()

	local cf = CFrame.Angles(
		rx,
		math.rad(math.random(0, 360)),
		rz
	)

	return cf
end

--[[
	Returns a CFrame (using .Angles) whose z angle is randomly set (0-360)
	Other angles are kept.
]]
function SeemCoordinates.assign_new_random_rotation_z(cf: CFrame)
	local rx, ry, rz = cf:ToEulerAnglesXYZ()

	local cf = CFrame.Angles(
		rx,
		ry,
		math.rad(math.random(0, 360))
	)

	return cf
end

-- ROTATION

-- Makes the current CFrame look at a Vector3, losing its original rotation
function SeemCoordinates.cframe_look_at_vector3_no_rotation(cf: CFrame, lookAtVector: Vector3)
	local newCF = CFrame.lookAt(cf.Position, lookAtVector)
	
	return newCF
end

-- Makes the current CFrame look at a Vector3, keeping its original rotation (angles in radians)
function SeemCoordinates.cframe_look_at_vector3_with_rotation(cf: CFrame, lookAtVector: Vector3)
	local newCF = CFrame.lookAt(cf.Position, lookAtVector)
	
	local rx, ry, rz = cf:ToEulerAnglesXYZ() -- returns the rotation in radians
	local rotationKeptCFrame = newCF * CFrame.Angles(rx, ry, rz)

	return newCF
end

-- MOVE

-- Moves the cframe along its LookVector with the given distance and returns the new CFrame. Rotation is kept.
function SeemCoordinates.move_cframe_along_look_vector(cf: CFrame, distance: number)
	local movedCF = cf * CFrame.new(0, 0, -distance) -- remember: cframe is always relative (local). here: -z is "forward" in cframe
	
	return movedCF
end

-- Moves the cframe upwards with the given distance and returns the new CFrame. Rotation is kept.
function SeemCoordinates.move_cframe_upwards(cf: CFrame, distance: number)
	local movedCF = cf * CFrame.new(0, distance, 0)

	return movedCF
end

-- Moves the cframe upwards with the given distance and returns the new CFrame. Rotation is kept.
function SeemCoordinates.move_cframe_downwards(cf: CFrame, distance: number)
	local movedCF = cf * CFrame.new(0, -distance, 0) 

	return movedCF
end

-- ROBLOX ONLY

-- RAYCAST

--[[
	Simple and not-flexible raycast from the cf position downwards. Does not use any raycast-params.
	
	Returns the result position (if successfull) or the cframe position as fallback.
]]
function SeemCoordinates.raycast_cframe_downwards(cf: CFrame)
	local origin = cf.Position
	local direction = Vector3.new(0, -15000, 0)
	
	local result = workspace:Raycast(origin, direction)
	
	if result then
		return result.Position
	else 
		return cf.Position
	end
end

--[[
	Simple and not-flexible raycast from the cf position upwards. Does not use any raycast-params.
	
	Returns the result position (if successfull) or the cframe position as fallback.
]]
function SeemCoordinates.raycast_cframe_upwards(cf: CFrame)
	local origin = cf.Position
	local direction = Vector3.new(0, 15000, 0)

	local result = workspace:Raycast(origin, direction)
	
	if result then
		return result.Position
	else 
		return cf.Position
	end
end

-- Returns a random position in a circular form, also using raycast
function SeemCoordinates.get_random_position_raycast(char: Model, minDist: number, maxDist: number, yOffset: number?)
	local hrp = char:FindFirstChild("HumanoidRootPart", true) :: BasePart
	local cf = hrp.CFrame
	local pos = hrp.Position
	
	local randomAngle = SeemCoordinates.get_random_angle_y()
	
	local rotatedCF = cf * randomAngle
	local dist = math.random(minDist, maxDist)
	
	local movedCF = SeemCoordinates.move_cframe_along_look_vector(rotatedCF, dist)
	
	local resultPosition = SeemCoordinates.raycast_cframe_downwards(movedCF)
	
	if yOffset then
		resultPosition += Vector3.new(0, yOffset, 0)
	end
	
	return resultPosition
end

-- OBJECT ROTATION


--[[
	Assigns a random y rotation to the PVInstance.
	Returns the new cframe.
]]
function SeemCoordinates.assign_random_yrotation_to_PVInstance(
	object: PVInstance
): CFrame
	local cf = object:GetPivot()
	local yrotationCF = SeemCoordinates.assign_new_random_rotation_y(cf)
	
	local finalCF = SeemCoordinates.assign_new_rotation_to_cframe(cf, yrotationCF)
	
	object:PivotTo(finalCF)
	
	return finalCF
end

--[[
	@brief Gets the direction from the FIRST cf (cf1) to the SECOND cf (cf2)!
	
	@param cf1 The FIRST cframe.
	@param cf2 The SECOND cframe.
	
	@return Vector3 Returns the direction from cf1 to cf2
]]
function SeemCoordinates.get_look_vector_of_cframes(cf1: CFrame, cf2: CFrame): Vector3
	local direction = (cf2.Position - cf1.Position).Unit
	
	warn("cf1: "..tostring(cf1))
	warn("cf2: "..tostring(cf2))
	warn("DIR: "..tostring(direction))
	
	return direction
end

--[[
	@brief Creates a new CFrame looking from the FIRST cf (cf1) to the SECOND cf (cf2)!
	
	@param cf1 The FIRST cframe.
	@param cf2 The SECOND cframe.
	
	@return Vector3 Returns the direction from cf1 to cf2
]]
function SeemCoordinates.get_look_new_look_at_of_cframes(cf1: CFrame, cf2: CFrame): CFrame
	local lookAt = CFrame.lookAt(cf1.Position, cf2.Position)

	return lookAt
end

--[[
	@brief Creates a new CFrame with its position from the given
	CFrame but only copying x and z rotation and not y (yaw).
]]
function SeemCoordinates.get_y_normalized_cframe(cf: CFrame): CFrame
	-- y: left/right (yaw)
	-- x: upwards/downwards (pitch)
	-- z: rotating sideways (around own axis) (roll)
	local _, x, z = cf:ToEulerAnglesYXZ() -- same as ToOrientation
	
	-- idk why use YXZ instead of XYZ, it just works
	
	local normalized_y = CFrame.new() * CFrame.fromOrientation(0, x, z) + cf.Position
	
	return normalized_y	
end

return SeemCoordinates
