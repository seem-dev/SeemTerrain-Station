--[[
    Copyright 2026 Seem

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Created by Seem | GitHub: https://github.com/seem-dev | Discord: On GitHub
]]

export type atmosphere_properties = {
	info: TweenInfo, -- the TweenInfo for the animation (duration, etc.): So from the existing weather's atmosphere to tween to this weather's atmosphere.
	
	Density: number, -- how dense the atmospheric haze is (0-1).
	Offset: number, -- vertical offset of the atmospheric effect (0-1).
	Color: Color3, -- main tint color of the atmosphere.
	Decay: Color3, -- color the atmosphere decays into at the horizon.
	Glare: number, -- glare intensity around the sun (0-10).
	Haze: number, -- overall haze strength (0-10).
	Enabled: boolean?, -- optional toggle if managed by a wrapper/tween system.
	
	[string]: any? -- to get rid of this stupid "Expected this to be '{+ [K]: V +}' but got ..."
}

export type colorcorrection_properties = {
	info: TweenInfo, -- the TweenInfo for the animation (duration, etc.): So from the existing weather's colorcorrection to tween to this weather's colorcorrection.
	
	Brightness: number, -- overall brightness adjustment.
	Contrast: number, -- contrast adjustment between darks and lights.
	Saturation: number, -- color saturation (-1 = grayscale, 0 = neutral).
	TintColor: Color3, -- color tint multiplied over the screen.
	Enabled: boolean, -- whether the ColorCorrectionEffect is active.
	
	[string]: any? -- to get rid of this stupid "Expected this to be '{+ [K]: V +}' but got ..."
}

export type sunrays_properties = {
	info: TweenInfo, -- the TweenInfo for the animation (duration, etc.): So from the existing weather's sunrays to tween to this weather's sunrays.
	
	Intensity: number, -- brightness/strength of the god rays (0-1).
	Spread: number, -- how wide the rays spread from the sun (0-1).
	Enabled: boolean, -- whether the SunRaysEffect is active.
	
	[string]: any? -- to get rid of this stupid "Expected this to be '{+ [K]: V +}' but got ..."
}

export type depth_of_field_properties = {
	info: TweenInfo, -- the TweenInfo for the animation (duration, etc.): So from the existing weather's depth-of-field to tween to this weather's depth-of-field.
	
	FarIntensity: number, -- blur strength for objects far from focus (0-1).
	FocusDistance: number, -- distance in studs from the camera that stays in focus.
	InFocusRadius: number, -- radius around focusDistance that remains sharp.
	NearIntensity: number, -- blur strength for objects close to the camera (0-1).
	Enabled: boolean, -- whether the DepthOfFieldEffect is active.
	
	[string]: any? -- to get rid of this stupid "Expected this to be '{+ [K]: V +}' but got ..."
}

export type bloom_properties = {
	info: TweenInfo, -- the TweenInfo for the animation (duration, etc.): So from the existing weather's bloom to tween to this weather's bloom.
	
	Intensity: number, -- overall strength of the glow effect.
	Size: number, -- radius/spread of the bloom (0-56).
	Threshold: number, -- brightness threshold required to trigger bloom.
	Enabled: boolean, -- whether the BloomEffect is active.
	
	[string]: any? -- to get rid of this stupid "Expected this to be '{+ [K]: V +}' but got ..."
}

export type sky_properties = {
	info: TweenInfo, -- the TweenInfo for the animation (duration, etc.): So from the existing weather's sky to tween to this weather's sky.
	
	CelestialBodiesShown: boolean, -- whether sun and moon are rendered. No tween (immediately set).
	MoonAngularSize: number, -- angular diameter of the moon in degrees.
	MoonTextureId: string, -- asset id for the moon texture. No tween (immediately set).
	SunAngularSize: number, -- angular diameter of the sun in degrees.
	SunTextureId: string, -- asset id for the sun texture. No tween (immediately set).
	StarCount: number, -- number of stars rendered at night (0-11000).
	SkyboxBk: string, -- back face texture asset id. No tween (immediately set).
	SkyboxDn: string, -- bottom face texture asset id. No tween (immediately set).
	SkyboxFt: string, -- front face texture asset id. No tween (immediately set).
	SkyboxLf: string, -- left face texture asset id. No tween (immediately set).
	SkyboxRt: string, -- right face texture asset id. No tween (immediately set).
	SkyboxUp: string, -- top face texture asset id. No tween (immediately set).
	SkyboxOrientation: Vector3, -- rotation offset of the skybox in degrees.
	
	[string]: any? -- to get rid of this stupid "Expected this to be '{+ [K]: V +}' but got ..."
}

export type clouds_properties = {
	info: TweenInfo, -- the TweenInfo for the animation (duration, etc.): So from the existing weather's clouds to tween to this weather's clouds.
	
	Cover: number, -- how much the dynamic clouds should cover the world (higher = more covered). 0-1!
	Density: number, -- how dense the dynamic clouds should be (higher = denser). 0-1!
	Color: Color3, -- the color of the dynamic clouds.
	Enabled: boolean, -- wether dynamic clouds are enabled or not
	
	[string]: any? -- to get rid of this stupid "Expected this to be '{+ [K]: V +}' but got ..."
}

export type particle_properties = {
	
	settings: settings, -- particle settings like box-size, method and other
	
	particle_properties: {
		-- Appearance & Textures
		Color: ColorSequence, -- color gradient over the particle's lifetime.
		LightEmission: number, -- additive glow strength relative to background (0-1).
		LightInfluence: number, -- how much world lighting affects the particle (0-1).
		Size: NumberSequence, -- size in studs over the particle's lifetime.
		Squash: NumberSequence?, -- stretch/squash deformation over lifetime (-3 to 3, if used).
		Texture: string, -- asset id for the particle sprite texture.
		Transparency: NumberSequence, -- transparency over lifetime (0 = opaque, 1 = invisible).
		ZOffset: number, -- depth sorting offset in studs.

		-- Emission & Timing
		Enabled: boolean, -- whether the emitter is actively spawning particles.
		Lifetime: NumberRange, -- min/max lifetime of each particle in seconds.
		Rate: number, -- particles spawned per second.
		TimeScale: number, -- playback speed multiplier for the emitter.

		-- Motion, Forces & Physics
		Acceleration: Vector3, -- constant acceleration vector in studs/s^2.
		Drag: number, -- air resistance slowing particles down.
		LockedToPart: boolean, -- whether particles move with the parent part/attachment.
		RotSpeed: NumberRange, -- min/max rotation speed in degrees/sec.
		Rotation: NumberRange, -- min/max initial rotation angle in degrees.
		Speed: NumberRange, -- min/max initial launch speed in studs/s.
		SpreadAngle: Vector2, -- cone spread in degrees (X = yaw/horizontal, Y = pitch/vertical).
		VelocityInheritance: number, -- fraction of parent velocity added on spawn (0-1).
		ShapeInOut: Enum.ParticleEmitterShapeInOut,

		-- Orientation & Flipbook
		EmissionDirection: Enum.NormalId, -- face/axis direction particles emit along.
		Orientation: Enum.ParticleOrientation, -- facing mode (FacingCamera, VelocityParallel, VelocityPerpendicular).
		FlipbookFramerate: NumberRange?, -- animation fps for flipbook spritesheets.
		FlipbookIncompatible: string?, -- legacy compatibility flag if applicable.
		FlipbookLayout: Enum.ParticleFlipbookLayout?, -- grid layout (None, Grid4x4, Grid8x8, etc.).
		FlipbookMode: Enum.ParticleFlipbookMode?, -- playback mode (Loop, PingPong, OneShot).
		FlipbookStartRandom: boolean?, -- whether flipbook starts on a random frame.
	}
}

export type weather = {
	-- A random duration will be picked out of this range for the duration till the next weather is applied.
	min_duration: number, -- how long the weather can minimum endure.
	max_duration: number, -- how long the weather can maximum endure.
	
	clouds_properties: clouds_properties, -- clouds_properties to animate
	sky_properties: sky_properties, -- sky_properties to animate
	atmosphere_properties: atmosphere_properties, -- atmosphere_properties to animate
	colorcorrection_properties: colorcorrection_properties, -- colorcorrection_properties to animate
	sunrays_properties: sunrays_properties, -- sunrays_properties to animate
	depth_of_field_properties: depth_of_field_properties, -- depth_of_field_properties to animate
	bloom_properties: bloom_properties, -- bloom_properties to animate
	
	particles: {[string]: particle_properties}	
}

export type weather_toc = {
	[string]: weather
}

export type DayNightCycle = {
	StartClockTime: number, -- Initial Clock-Time (does not work currently)
	DayStartClockTime: number, -- when the day starts (and DayDurationInSeconds is used)
	NightStartClockTime: number, -- when the night starts (and NightDurationInSeconds is used)
	DayDurationInSeconds: number, -- the duration of the day in seconds. For convertion in minutes: 60*n
	NightDurationInSeconds: number -- the duration of the night in seconds. For convertion in minutes: 60*n	
}

export type settings = {
	method: "3d_following_particles", -- the method of the particles.
	box_size: Vector3, -- the box_size of the particle-box following the player's CENTER-position.
	roof_safety_height: number, -- the distance between the CENTER of a players-character and a roof (detected using raycast) to particles disappear (e.g. walking into a house when it's raining).
	roof_safety_size: Vector3, -- the size of the roof to particles disappear (e.g. when a player walks into a house). The roof (example: of the house) must have a bounding-box size of roof_safety_size.
	particle_box_distribution_method: "attachment" | "volume" -- wether the particles should be parented to an attachment (meaning particles only spawn on this exact attachment) in the box or directly in the box (using/spawning in its whole volume)
}

local SeemsWeatherTypes = {}

return SeemsWeatherTypes
