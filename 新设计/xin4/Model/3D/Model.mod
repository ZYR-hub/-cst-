'# MWS Version: Version 2021.1 - Nov 10 2020 - ACIS 30.0.1 -

'# length = mm
'# frequency = GHz
'# time = ns
'# frequency range: fmin = 0.4 fmax = 7
'# created = '[VERSION]2021.1|30.0.1|20201110[/VERSION]


'@ use template: ±œ…Ë.cfg

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
'set the units
With Units
    .Geometry "mm"
    .Frequency "GHz"
    .Voltage "V"
    .Resistance "Ohm"
    .Inductance "H"
    .TemperatureUnit  "Kelvin"
    .Time "ns"
    .Current "A"
    .Conductance "Siemens"
    .Capacitance "F"
End With

'----------------------------------------------------------------------------

'set the frequency range
Solver.FrequencyRange "0.4", "7"

'----------------------------------------------------------------------------

Plot.DrawBox True

With Background
     .Type "Normal"
     .Epsilon "1.0"
     .Mu "1.0"
     .XminSpace "0.0"
     .XmaxSpace "0.0"
     .YminSpace "0.0"
     .YmaxSpace "0.0"
     .ZminSpace "0.0"
     .ZmaxSpace "0.0"
End With

With Boundary
     .Xmin "expanded open"
     .Xmax "expanded open"
     .Ymin "expanded open"
     .Ymax "expanded open"
     .Zmin "expanded open"
     .Zmax "expanded open"
     .Xsymmetry "none"
     .Ysymmetry "none"
     .Zsymmetry "none"
End With

' optimize mesh settings for planar structures

With Mesh
     .MergeThinPECLayerFixpoints "True"
     .RatioLimit "20"
     .AutomeshRefineAtPecLines "True", "6"
     .FPBAAvoidNonRegUnite "True"
     .ConsiderSpaceForLowerMeshLimit "False"
     .MinimumStepNumber "5"
     .AnisotropicCurvatureRefinement "True"
     .AnisotropicCurvatureRefinementFSM "True"
End With

With MeshSettings
     .SetMeshType "Hex"
     .Set "RatioLimitGeometry", "20"
     .Set "EdgeRefinementOn", "1"
     .Set "EdgeRefinementRatio", "6"
End With

With MeshSettings
     .SetMeshType "HexTLM"
     .Set "RatioLimitGeometry", "20"
End With

With MeshSettings
     .SetMeshType "Tet"
     .Set "VolMeshGradation", "1.5"
     .Set "SrfMeshGradation", "1.5"
End With

' change mesh adaption scheme to energy
' 		(planar structures tend to store high energy
'     	 locally at edges rather than globally in volume)

MeshAdaption3D.SetAdaptionStrategy "Energy"

' switch on FD-TET setting for accurate farfields

FDSolver.ExtrudeOpenBC "True"

PostProcess1D.ActivateOperation "vswr", "true"
PostProcess1D.ActivateOperation "yz-matrices", "true"

With FarfieldPlot
	.ClearCuts ' lateral=phi, polar=theta
	.AddCut "lateral", "0", "1"
	.AddCut "lateral", "90", "1"
	.AddCut "polar", "90", "1"
End With

'----------------------------------------------------------------------------

With MeshSettings
     .SetMeshType "Tet"
     .Set "Version", 1%
End With

With Mesh
     .MeshType "Tetrahedral"
End With

'set the solver type
ChangeSolverType("HF Frequency Domain")

'----------------------------------------------------------------------------

'@ define material: Rogers RO4003C (lossy)

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Material
     .Reset
     .Name "Rogers RO4003C (lossy)"
     .Folder ""
.FrqType "all"
.Type "Normal"
.SetMaterialUnit "GHz", "mm"
.Epsilon "3.55"
.Mu "1.0"
.Kappa "0.0"
.TanD "0.0027"
.TanDFreq "10.0"
.TanDGiven "True"
.TanDModel "ConstTanD"
.KappaM "0.0"
.TanDM "0.0"
.TanDMFreq "0.0"
.TanDMGiven "False"
.TanDMModel "ConstKappa"
.DispModelEps "None"
.DispModelMu "None"
.DispersiveFittingSchemeEps "General 1st"
.DispersiveFittingSchemeMu "General 1st"
.UseGeneralDispersionEps "False"
.UseGeneralDispersionMu "False"
.Rho "0.0"
.ThermalType "Normal"
.ThermalConductivity "0.64"
.SetActiveMaterial "all"
.Colour "0.94", "0.82", "0.76"
.Wireframe "False"
.Transparency "0"
.Create
End With

'@ new component: component1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Component.New "component1"

'@ define brick: component1:solid1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "solid1" 
     .Component "component1" 
     .Material "Rogers RO4003C (lossy)" 
     .Xrange "0", "35" 
     .Yrange "0", "40" 
     .Zrange "0", "2" 
     .Create
End With

'@ define brick: component1:kuidian

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "kuidian" 
     .Component "component1" 
     .Material "Rogers RO4003C (lossy)" 
     .Xrange "x-2.75/2", "x+2.75/2" 
     .Yrange "0", "15" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ change material: component1:kuidian to: PEC

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.ChangeMaterial "component1:kuidian", "PEC"

'@ define brick: component1:xia

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "xia" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "x-9-2", "x+9+2" 
     .Yrange "15", "17" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ define brick: component1:zuo1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "zuo1" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "x-9-2", "x-9" 
     .Yrange "15", "15+8.6" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ transform: translate component1:zuo1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "component1:zuo1" 
     .Vector "18+2", "0", "0" 
     .UsePickedPoints "False" 
     .InvertPickedPoints "False" 
     .MultipleObjects "True" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Destination "" 
     .Material "" 
     .Transform "Shape", "Translate" 
End With

'@ define brick: component1:zuoshang

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "zuoshang" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "x-9-2", "x-9+3.5" 
     .Yrange "15+4.6+2", "15+4.64+4" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ define brick: component1:zuoshang_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "zuoshang_1" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "x-9-2", "x-9+3.5" 
     .Yrange "15+4.6+2", "15+4.64+4" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ transform: mirror component1:zuoshang_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "component1:zuoshang_1" 
     .Origin "Free" 
     .Center "35/2", "0", "0" 
     .PlaneNormal "1", "0", "0" 
     .MultipleObjects "False" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Transform "Shape", "Mirror" 
End With

'@ define brick: component1:zuoshu

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "zuoshu" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "x-4", "x-2" 
     .Yrange "17", "15+16+2" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ define brick: component1:zuoshang2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "zuoshang2" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "x-2", "x-2-6.4-2" 
     .Yrange "15+16", "15+16+2" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ boolean add shapes: component1:zuoshang2, component1:zuoshu

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Add "component1:zuoshang2", "component1:zuoshu"

'@ boolean add shapes: component1:zuo1, component1:xia

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Add "component1:zuo1", "component1:xia"

'@ boolean add shapes: component1:zuo1, component1:zuoshang

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Add "component1:zuo1", "component1:zuoshang"

'@ boolean add shapes: component1:zuo1, component1:zuo1_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Add "component1:zuo1", "component1:zuo1_1"

'@ boolean add shapes: component1:zuo1, component1:zuoshang_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Add "component1:zuo1", "component1:zuoshang_1"

'@ transform: mirror component1:zuoshang2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "component1:zuoshang2" 
     .Origin "Free" 
     .Center "x", "0", "0" 
     .PlaneNormal "1", "0", "0" 
     .MultipleObjects "True" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Destination "" 
     .Material "" 
     .Transform "Shape", "Mirror" 
End With

'@ boolean add shapes: component1:zuoshang2, component1:zuo1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Add "component1:zuoshang2", "component1:zuo1"

'@ boolean add shapes: component1:zuoshang2, component1:zuoshang2_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Add "component1:zuoshang2", "component1:zuoshang2_1"

'@ define brick: component1:di

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "di" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "0", "35" 
     .Yrange "0", "13" 
     .Zrange "0", "-0.035" 
     .Create
End With

'@ define brick: component1:cao1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "cao1" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "x-14-0.4", "x-14" 
     .Yrange "0.9", "12.9" 
     .Zrange "0", "-0.035" 
     .Create
End With

'@ define brick: component1:cao1_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "cao1_1" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "x-14-0.55", "x-14" 
     .Yrange "0.9", "12.9" 
     .Zrange "0", "-0.035" 
     .Create
End With

'@ transform: translate component1:cao1_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "component1:cao1_1" 
     .Vector "1", "0", "0" 
     .UsePickedPoints "False" 
     .InvertPickedPoints "False" 
     .MultipleObjects "False" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Transform "Shape", "Translate" 
End With

'@ transform: mirror component1:cao1_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "component1:cao1_1" 
     .Origin "Free" 
     .Center "x", "0", "0" 
     .PlaneNormal "1", "0", "0" 
     .MultipleObjects "True" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Destination "" 
     .Material "" 
     .Transform "Shape", "Mirror" 
End With

'@ transform: mirror component1:cao1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "component1:cao1" 
     .Origin "Free" 
     .Center "x", "0", "0" 
     .PlaneNormal "1", "0", "0" 
     .MultipleObjects "True" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Destination "" 
     .Material "" 
     .Transform "Shape", "Mirror" 
End With

'@ boolean subtract shapes: component1:di, component1:cao1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:di", "component1:cao1"

'@ boolean subtract shapes: component1:di, component1:cao1_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:di", "component1:cao1_1"

'@ boolean subtract shapes: component1:di, component1:cao1_1_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:di", "component1:cao1_1_1"

'@ boolean subtract shapes: component1:di, component1:cao1_2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:di", "component1:cao1_2"

'@ pick edge

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickEdgeFromId "component1:zuoshang2", "131", "76"

'@ chamfer edges of: component1:zuoshang2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.ChamferEdge "2", "45", "False", "68"

'@ pick edge

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickEdgeFromId "component1:zuoshang2", "24", "10"

'@ chamfer edges of: component1:zuoshang2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.ChamferEdge "2", "45", "False", "12"

'@ pick edge

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickEdgeFromId "component1:zuoshang2", "65", "37"

'@ chamfer edges of: component1:zuoshang2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.ChamferEdge "2", "45", "False", "49"

'@ pick edge

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickEdgeFromId "component1:zuoshang2", "41", "21"

'@ chamfer edges of: component1:zuoshang2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.ChamferEdge "2", "45", "False", "20"

'@ pick edge

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickEdgeFromId "component1:zuoshang2", "76", "43"

'@ chamfer edges of: component1:zuoshang2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.ChamferEdge "2", "45", "False", "78"

'@ pick edge

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickEdgeFromId "component1:zuoshang2", "87", "54"

'@ chamfer edges of: component1:zuoshang2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.ChamferEdge "2", "45", "False", "42"

'@ pick face

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickFaceFromId "component1:kuidian", "3"

'@ define port: 1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Port 
     .Reset 
     .PortNumber "1" 
     .Label ""
     .Folder ""
     .NumberOfModes "1"
     .AdjustPolarization "False"
     .PolarizationAngle "0.0"
     .ReferencePlaneDistance "0"
     .TextSize "50"
     .TextMaxLimit "0"
     .Coordinates "Picks"
     .Orientation "positive"
     .PortOnBound "False"
     .ClipPickedPortToBound "False"
     .Xrange "16.125", "18.875"
     .Yrange "0", "0"
     .Zrange "2", "2.035"
     .XrangeAdd "2.75*3", "2.75*3"
     .YrangeAdd "0.0", "0.0"
     .ZrangeAdd "2.035", "4*2"
     .SingleEnded "False"
     .WaveguideMonitor "False"
     .Create 
End With

'@ define frequency domain solver parameters

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Mesh.SetCreator "High Frequency" 

With FDSolver
     .Reset 
     .SetMethod "Tetrahedral", "General purpose" 
     .OrderTet "Second" 
     .OrderSrf "First" 
     .Stimulation "All", "All" 
     .ResetExcitationList 
     .AutoNormImpedance "False" 
     .NormingImpedance "50" 
     .ModesOnly "False" 
     .ConsiderPortLossesTet "True" 
     .SetShieldAllPorts "False" 
     .AccuracyHex "1e-6" 
     .AccuracyTet "1e-4" 
     .AccuracySrf "1e-3" 
     .LimitIterations "False" 
     .MaxIterations "0" 
     .SetCalcBlockExcitationsInParallel "True", "True", "" 
     .StoreAllResults "False" 
     .StoreResultsInCache "False" 
     .UseHelmholtzEquation "True" 
     .LowFrequencyStabilization "True" 
     .Type "Auto" 
     .MeshAdaptionHex "False" 
     .MeshAdaptionTet "True" 
     .AcceleratedRestart "True" 
     .FreqDistAdaptMode "Distributed" 
     .NewIterativeSolver "True" 
     .TDCompatibleMaterials "False" 
     .ExtrudeOpenBC "True" 
     .SetOpenBCTypeHex "Default" 
     .SetOpenBCTypeTet "Default" 
     .AddMonitorSamples "True" 
     .CalcPowerLoss "True" 
     .CalcPowerLossPerComponent "False" 
     .StoreSolutionCoefficients "True" 
     .UseDoublePrecision "False" 
     .UseDoublePrecision_ML "True" 
     .MixedOrderSrf "False" 
     .MixedOrderTet "False" 
     .PreconditionerAccuracyIntEq "0.15" 
     .MLFMMAccuracy "Default" 
     .MinMLFMMBoxSize "0.3" 
     .UseCFIEForCPECIntEq "True" 
     .UseFastRCSSweepIntEq "false" 
     .UseSensitivityAnalysis "False" 
     .RemoveAllStopCriteria "Hex"
     .AddStopCriterion "All S-Parameters", "0.01", "2", "Hex", "True"
     .AddStopCriterion "Reflection S-Parameters", "0.01", "2", "Hex", "False"
     .AddStopCriterion "Transmission S-Parameters", "0.01", "2", "Hex", "False"
     .RemoveAllStopCriteria "Tet"
     .AddStopCriterion "All S-Parameters", "0.01", "2", "Tet", "True"
     .AddStopCriterion "Reflection S-Parameters", "0.01", "2", "Tet", "False"
     .AddStopCriterion "Transmission S-Parameters", "0.01", "2", "Tet", "False"
     .AddStopCriterion "All Probes", "0.05", "2", "Tet", "True"
     .RemoveAllStopCriteria "Srf"
     .AddStopCriterion "All S-Parameters", "0.01", "2", "Srf", "True"
     .AddStopCriterion "Reflection S-Parameters", "0.01", "2", "Srf", "False"
     .AddStopCriterion "Transmission S-Parameters", "0.01", "2", "Srf", "False"
     .SweepMinimumSamples "3" 
     .SetNumberOfResultDataSamples "1001" 
     .SetResultDataSamplingMode "Automatic" 
     .SweepWeightEvanescent "1.0" 
     .AccuracyROM "1e-4" 
     .AddSampleInterval "", "", "1", "Automatic", "True" 
     .AddSampleInterval "", "", "", "Automatic", "False" 
     .MPIParallelization "False"
     .UseDistributedComputing "False"
     .NetworkComputingStrategy "RunRemote"
     .NetworkComputingJobCount "3"
     .UseParallelization "True"
     .MaxCPUs "1024"
     .MaximumNumberOfCPUDevices "2"
End With

With IESolver
     .Reset 
     .UseFastFrequencySweep "True" 
     .UseIEGroundPlane "False" 
     .SetRealGroundMaterialName "" 
     .CalcFarFieldInRealGround "False" 
     .RealGroundModelType "Auto" 
     .PreconditionerType "Auto" 
     .ExtendThinWireModelByWireNubs "False" 
     .ExtraPreconditioning "False" 
End With

With IESolver
     .SetFMMFFCalcStopLevel "0" 
     .SetFMMFFCalcNumInterpPoints "6" 
     .UseFMMFarfieldCalc "True" 
     .SetCFIEAlpha "0.500000" 
     .LowFrequencyStabilization "False" 
     .LowFrequencyStabilizationML "True" 
     .Multilayer "False" 
     .SetiMoMACC_I "0.0001" 
     .SetiMoMACC_M "0.0001" 
     .DeembedExternalPorts "True" 
     .SetOpenBC_XY "True" 
     .OldRCSSweepDefintion "False" 
     .SetRCSOptimizationProperties "True", "100", "0.00001" 
     .SetAccuracySetting "Custom" 
     .CalculateSParaforFieldsources "True" 
     .ModeTrackingCMA "True" 
     .NumberOfModesCMA "3" 
     .StartFrequencyCMA "-1.0" 
     .SetAccuracySettingCMA "Default" 
     .FrequencySamplesCMA "0" 
     .SetMemSettingCMA "Auto" 
     .CalculateModalWeightingCoefficientsCMA "True" 
End With

