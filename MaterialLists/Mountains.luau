local Types = require(script.Parent.extensions.Types) -- use for newer versions so all types are in one file

--[[
	Mountains - SeemTerrainGen-1 Map-Config

	Created by Seem for devs.
	--
	I hope to see you on the discord!!

	Discord: Latest link always on socials.
	Socials:
	X (Twitter): https://x.com/Seem657593
	Youtube: https://www.youtube.com/@Seem-dev
	Tiktok: https://www.tiktok.com/@seem44014
	
	--
	Scroll down for Base-Settings (below Helper Functions)!
]]

-- HELPER FUNCTIONS

-- Gets the Bottom-Left-Position of a BasePart
function GetBottomLeftPositionOfPart(part: BasePart)
	local BottomLeftPosition = nil;

	BottomLeftPosition = part.Position - Vector3.new(
		part.Size.X / 2,
		0,
		part.Size.Z / 2
	);

	return BottomLeftPosition;
end

-- BASE SETTINGS
local POSITION = GetBottomLeftPositionOfPart(workspace.Baseplate)
local SIZE = Vector3.new(1000, 0, 1000)
local SEED = 2
local WATER_HEIGHT = 20

-- MAIN (MATERIALLIST)
local MaterialList: Types.MaterialsList = {
	
	extensions = {
		FastGen = {
			chunks = 25
		},

		CustomExtensions = { 
			SeaLevelExt = {
				Enabled = true,
				SeaLevel = WATER_HEIGHT, -- height of the water (from upper surface; like from a part) in world-axis.
				ExtraWater = 800, -- means: Borders + ExtraWater; Water will be filled to only the positions (not the terrain), so you need to add a little extra.
				Thickness = 20, -- simpyly the thickness of the sea
				BallRadius = 5, -- the thickness of the terrain-balls
				-- Higher = more "fluffed"
				-- lower = less "fluffed"
				-- a low ballradius, e.g. 2, will result in bad resolutin (connections)
			}
		}
	},
	
	BatchingEnabled = true,
	BatchTime = 0.02,
	BatchWait = 0.03,

	WaitDuration = 0.03,
	Steps = 2.5,
	BallRadius = 8,
	CenterPosition = POSITION,
	Size = SIZE,
	Seed = SEED,

	InstDistributionScale = 0.8,
	InstDistributionSeed = 242143,
	InstDistributionLength = 1,

	InstancingSteps = 30,
	InstancingSeed = 249,

	instNoiseScale = 0.8,
	instNoiseLength = 300,
	instNoiseSeed = 29434,
	InstIgnoreWater = true,

	Falloff = {
		Enabled = true,
		Start = 0,
		Strength = 1,
		Interpolation = "smoothstep",
		CornerRadius = 300,
		FalloffRadius = nil,
		FallOffAxis = "XZ",
		Reversed = false
	},

	Thickness = {
		ThicknessNumber = 1,
		Direction = "down",
		Steps = 1,
		Power = 5
	},

	MaterialNoiseScale = 0.00001,
	MaterialNoiseStrength = 1,
	MaterialNoiseSeed = 2,

	-- Dynamic Parameter Blending
	Amplitudes = {300},
	NoiseScales = {0.0008},
	Powers = {1},

	lacunarities = {2},
	gains = {0.5},

	RandomOctaveSeed = false,
	Octaves = 15,
	OctaveStartAmp = 1,
	
	-- ridged
	method = "rigged",
	weight = 0.9,
	sharpness = 1, -- below 0 will say: "Extents can not be empty"
	offset = 0.3,

	MaterialsList = {
		{
			BiomeName = "Mountains",
			Threshold = 1,
			FallbackMaterial = Enum.Material.CrackedLava,

			Layers = {
				["-1000 to 53"] = {
					SameMaterialLevelNoiseScale = 0.8,
					SameMaterialLevelNoiseLength = 1,
					SameMaterialLevelNoiseSeed = 3123,

					InnerMaterialNoiseScale = 0.01,
					InnerMaterialNoiseSeed = 123,
					InnerMaterialNoiseStrength = 1,

					List = {
						{
							Threshold = 0.1,
							Material = Enum.Material.Mud
						},
						{
							Threshold = 0.6,
							Material = Enum.Material.Grass,
							Instancing = {
								{
									Threshold = 1,
									Instances = {

										{
											Threshold = 0.5,
											Instance = workspace.Oak,
											MaxSlope = 30, -- 10
											MaxHeight = 53, -- 30
											Offset = -2,
											FaceNormal = false,

											MinRandomRotations = {
												x = -5,
												y = -360,
												z = -5
											},

											MaxRandomRotations = {
												x = 5,
												y = 360,
												z = 5
											},

											MinRandomScale = 0.8,
											MaxRandomScale = 1.2
										},
										{
											Threshold = 0.5,
											Instance = workspace.spruce,
											MaxSlope = 30, -- 10
											MaxHeight = 53, -- 30
											Offset = -1,
											FaceNormal = false,

											MinRandomRotations = {
												x = -5,
												y = -360,
												z = -5
											},

											MaxRandomRotations = {
												x = 5,
												y = 360,
												z = 5
											},

											MinRandomScale = 0.8,
											MaxRandomScale = 1.2
										}
									}
								}
							}
						},
						{
							Threshold = 0.7,
							Material = Enum.Material.LeafyGrass
						},
						{
							Threshold = 0.8,
							Material = Enum.Material.Rock
						},
						{
							Threshold = 1.0,
							Material = Enum.Material.Grass,
						}
					}

				},
				["53 to 139"] = {
					SameMaterialLevelNoiseScale = 0.8,
					SameMaterialLevelNoiseLength = 1,
					SameMaterialLevelNoiseSeed = 3123,

					InnerMaterialNoiseScale = 0.03,
					InnerMaterialNoiseSeed = 123,
					InnerMaterialNoiseStrength = 1,

					-- it's not like you are going to know each other till your death.

					List = {
						{
							Threshold = 0.3,
							Material = Enum.Material.Grass,
							Instancing = {
								{
									Threshold = 1,
									Instances = {

										{
											Threshold = 0.5,
											Instance = workspace.Oak,
											MaxSlope = 30, -- 10
											MaxHeight = 53, -- 30
											Offset = -2,
											FaceNormal = false,

											MinRandomRotations = {
												x = -5,
												y = -360,
												z = -5
											},

											MaxRandomRotations = {
												x = 5,
												y = 360,
												z = 5
											},

											MinRandomScale = 0.8,
											MaxRandomScale = 1.2
										},
										{
											Threshold = 0.5,
											Instance = workspace.spruce,
											MaxSlope = 30, -- 10
											MaxHeight = 53, -- 30
											Offset = -1,
											FaceNormal = false,

											MinRandomRotations = {
												x = -5,
												y = -360,
												z = -5
											},

											MaxRandomRotations = {
												x = 5,
												y = 360,
												z = 5
											},

											MinRandomScale = 0.8,
											MaxRandomScale = 1.2
										}
									}
								}
							}
						},
						{
							Threshold = 0.4,
							Material = Enum.Material.LeafyGrass,
						},
						{
							Threshold = .8,
							Material = Enum.Material.Rock
						},
						{
							Threshold = 1,
							Material = Enum.Material.Mud
						}
					}

				},
				["139 to 167"] = {
					SameMaterialLevelNoiseScale = 0.8,
					SameMaterialLevelNoiseLength = 1,
					SameMaterialLevelNoiseSeed = 3123,

					InnerMaterialNoiseScale = 0.03,
					InnerMaterialNoiseSeed = 123,
					InnerMaterialNoiseStrength = 1,

					-- it's not like you are going to know each other till your death.

					List = {
						{
							Threshold = 0.3,
							Material = Enum.Material.Snow,
						},
						{
							Threshold = 0.4,
							Material = Enum.Material.LeafyGrass,
						},
						{
							Threshold = .8,
							Material = Enum.Material.Rock
						},
						{
							Threshold = 1,
							Material = Enum.Material.Snow
						}
					}

				},
				["167 to 1000"] = {
					SameMaterialLevelNoiseScale = 0.8,
					SameMaterialLevelNoiseLength = 1,
					SameMaterialLevelNoiseSeed = 3123,

					InnerMaterialNoiseScale = 0.03,
					InnerMaterialNoiseSeed = 123,
					InnerMaterialNoiseStrength = 1,


					List = {
						{
							Threshold = 0.8,
							Material = Enum.Material.Snow,
						},
						{
							Threshold = 1,
							Material = Enum.Material.Rock,
						}
					}

				},

			},

			LayerNoiseScale = 0.8,
			LayerNoiseLength = 30,

			BiomNoiseLength = 20,
			BiomNoiseScale = 0.8,
		},


	}
}

return MaterialList
