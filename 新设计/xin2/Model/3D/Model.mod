'# MWS Version: Version 2021.1 - Nov 10 2020 - ACIS 30.0.1 -

'# length = mm
'# frequency = GHz
'# time = ns
'# frequency range: fmin = 0.4 fmax = 7
'# created = '[VERSION]2021.1|30.0.1|20201110[/VERSION]


'@ use template: 毕设.cfg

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

'@ define material: FR-4 (lossy)

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Material
     .Reset
     .Name "FR-4 (lossy)"
     .Folder ""
.FrqType "all"
.Type "Normal"
.SetMaterialUnit "GHz", "mm"
.Epsilon "4.3"
.Mu "1.0"
.Kappa "0.0"
.TanD "0.025"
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
.ThermalConductivity "0.3"
.SetActiveMaterial "all"
.Colour "0.94", "0.82", "0.76"
.Wireframe "False"
.Transparency "0"
.Create
End With

'@ new component: component1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Component.New "component1"

'@ define brick: component1:fr4

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "fr4" 
     .Component "component1" 
     .Material "FR-4 (lossy)" 
     .Xrange "0", "25" 
     .Yrange "0", "31" 
     .Zrange "0", "z0" 
     .Create
End With

'@ define brick: component1:di

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "di" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "0", "25" 
     .Yrange "0", "9.3" 
     .Zrange "0", "z3" 
     .Create
End With

'@ define brick: component1:solid1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "solid1" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "25/2-2", "25/2+2" 
     .Yrange "9-4.7", "9" 
     .Zrange "0", "z3" 
     .Create
End With

'@ rename block: component1:solid1 to: component1:diU

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Rename "component1:solid1", "diU"

'@ define brick: component1:ju

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "ju" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "25/2-1.5", "25/2+1.5" 
     .Yrange "0", "12.7+0.64" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ define brick: component1:szuoxia1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "szuoxia1" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "w-1.5", "w-w1" 
     .Yrange "0", "1.41" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ transform: mirror component1:szuoxia1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "component1:szuoxia1" 
     .Origin "Free" 
     .Center "w", "0", "0" 
     .PlaneNormal "1", "0", "0" 
     .MultipleObjects "True" 
     .GroupObjects "False" 
     .Repetitions "3" 
     .MultipleSelection "False" 
     .Destination "" 
     .Material "" 
     .Transform "Shape", "Mirror" 
End With

'@ change material and color: component1:szuoxia1_1 to: PEC

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.SetUseIndividualColor "component1:szuoxia1_1", 1
Solid.ChangeIndividualColor "component1:szuoxia1_1", "255", "0", "0"

'@ delete shape: component1:szuoxia1_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Delete "component1:szuoxia1_1"

'@ change material and color: component1:szuoxia1_2 to: PEC

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.SetUseIndividualColor "component1:szuoxia1_2", 1
Solid.ChangeIndividualColor "component1:szuoxia1_2", "255", "0", "0"

'@ delete shape: component1:szuoxia1_2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Delete "component1:szuoxia1_2"

'@ define brick: component1:zuo2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "zuo2" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "w-1.5", "w-1.5+0.5" 
     .Yrange "9.3-2.1/2", "9.3+2.1/2" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ define brick: component1:zuo2_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "zuo2_1" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "w-1.5", "w-1.5+0.5" 
     .Yrange "9.3-2.1/2", "9.3+2.1/2" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ transform: translate component1:zuo2_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "component1:zuo2_1" 
     .Vector "2.5", "0", "0" 
     .UsePickedPoints "False" 
     .InvertPickedPoints "False" 
     .MultipleObjects "False" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Destination "" 
     .Material "" 
     .Transform "Shape", "Translate" 
End With

'@ boolean subtract shapes: component1:ju, component1:szuoxia1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:ju", "component1:szuoxia1"

'@ boolean subtract shapes: component1:ju, component1:szuoxia1_3

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:ju", "component1:szuoxia1_3"

'@ boolean subtract shapes: component1:ju, component1:zuo2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:ju", "component1:zuo2"

'@ boolean subtract shapes: component1:ju, component1:zuo2_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:ju", "component1:zuo2_1"

'@ define torus: component1:waiyuan

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Torus 
     .Reset 
     .Name "waiyuan" 
     .Component "component1" 
     .Material "PEC" 
     .OuterRadius "9" 
     .InnerRadius "9-0.22" 
     .Axis "z" 
     .Xcenter "w" 
     .Ycenter "12.7+9" 
     .Zcenter "1.6" 
     .Segments "0" 
     .Create 
End With

'@ delete shape: component1:waiyuan

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Delete "component1:waiyuan"

'@ define curve circle: curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Circle
     .Reset 
     .Name "circle1" 
     .Curve "curve1" 
     .Radius "9" 
     .Xcenter "w" 
     .Ycenter "9+12.7" 
     .Segments "0" 
     .Create
End With

'@ transform curve: translate curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "curve1:circle1" 
     .Vector "0", "0", "1.6" 
     .UsePickedPoints "False" 
     .InvertPickedPoints "False" 
     .MultipleObjects "False" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Transform "Curve", "Translate" 
End With

'@ transform curve: translate curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "curve1:circle1" 
     .Vector "0", "0", "0.035" 
     .UsePickedPoints "False" 
     .InvertPickedPoints "False" 
     .MultipleObjects "True" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Destination "" 
     .Transform "Curve", "Translate" 
End With

'@ define curveloft: component1:huan

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With LoftCurves
     .Reset 
     .Name "huan" 
     .Component "component1" 
     .Material "PEC" 
     .Solid "True" 
     .MinimizeTwist "True" 
     .DeleteCurves "True" 
     .AddCurve "curve1:circle1" 
     .AddCurve "curve1:circle1_1" 
     .Create 
End With

'@ define curve circle: curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Circle
     .Reset 
     .Name "circle1" 
     .Curve "curve1" 
     .Radius "9-0.22" 
     .Xcenter "w" 
     .Ycenter "12.7+9" 
     .Segments "0" 
     .Create
End With

'@ transform curve: translate curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "curve1:circle1" 
     .Vector "0", "0", "1.6" 
     .UsePickedPoints "False" 
     .InvertPickedPoints "False" 
     .MultipleObjects "False" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Transform "Curve", "Translate" 
End With

'@ transform curve: translate curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "curve1:circle1" 
     .Vector "0", "0", "0.035" 
     .UsePickedPoints "False" 
     .InvertPickedPoints "False" 
     .MultipleObjects "True" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Destination "" 
     .Transform "Curve", "Translate" 
End With

'@ define curveloft: component1:huan1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With LoftCurves
     .Reset 
     .Name "huan1" 
     .Component "component1" 
     .Material "PEC" 
     .Solid "True" 
     .MinimizeTwist "True" 
     .DeleteCurves "True" 
     .AddCurve "curve1:circle1" 
     .AddCurve "curve1:circle1_1" 
     .Create 
End With

'@ boolean subtract shapes: component1:huan, component1:huan1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:huan", "component1:huan1"

'@ define curve circle: curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Circle
     .Reset 
     .Name "circle1" 
     .Curve "curve1" 
     .Radius "8.36" 
     .Xcenter "w" 
     .Ycenter "12.7+9" 
     .Segments "0" 
     .Create
End With

'@ transform curve: translate curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "curve1:circle1" 
     .Vector "0", "0", "1.6" 
     .UsePickedPoints "False" 
     .InvertPickedPoints "False" 
     .MultipleObjects "False" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Transform "Curve", "Translate" 
End With

'@ transform curve: translate curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "curve1:circle1" 
     .Vector "0", "0", "0.035" 
     .UsePickedPoints "False" 
     .InvertPickedPoints "False" 
     .MultipleObjects "True" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Destination "" 
     .Transform "Curve", "Translate" 
End With

'@ define curveloft: component1:solid1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With LoftCurves
     .Reset 
     .Name "solid1" 
     .Component "component1" 
     .Material "PEC" 
     .Solid "True" 
     .MinimizeTwist "True" 
     .DeleteCurves "True" 
     .AddCurve "curve1:circle1_1" 
     .AddCurve "curve1:circle1" 
     .Create 
End With

'@ define curve circle: curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Circle
     .Reset 
     .Name "circle1" 
     .Curve "curve1" 
     .Radius "8.36-2.5" 
     .Xcenter "w" 
     .Ycenter "12.7+9" 
     .Segments "0" 
     .Create
End With

'@ transform curve: translate curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "curve1:circle1" 
     .Vector "0", "0", "1.6" 
     .UsePickedPoints "False" 
     .InvertPickedPoints "False" 
     .MultipleObjects "False" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Transform "Curve", "Translate" 
End With

'@ transform curve: translate curve1:circle1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Transform 
     .Reset 
     .Name "curve1:circle1" 
     .Vector "0", "0", "00.35" 
     .UsePickedPoints "False" 
     .InvertPickedPoints "False" 
     .MultipleObjects "True" 
     .GroupObjects "False" 
     .Repetitions "1" 
     .MultipleSelection "False" 
     .Destination "" 
     .Transform "Curve", "Translate" 
End With

'@ define curveloft: component1:solid2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With LoftCurves
     .Reset 
     .Name "solid2" 
     .Component "component1" 
     .Material "PEC" 
     .Solid "True" 
     .MinimizeTwist "True" 
     .DeleteCurves "True" 
     .AddCurve "curve1:circle1" 
     .AddCurve "curve1:circle1_1" 
     .Create 
End With

'@ boolean subtract shapes: component1:solid1, component1:solid2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:solid1", "component1:solid2"

'@ define brick: component1:gou

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "gou" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "w", "w+8.36" 
     .Yrange "12.7+9+0.6", "12.7+9-0.6" 
     .Zrange "1.6", "1.635" 
     .Create
End With

'@ boolean subtract shapes: component1:solid1, component1:gou

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:solid1", "component1:gou"

'@ boolean add shapes: component1:huan, component1:ju

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Add "component1:huan", "component1:ju"

'@ pick face

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickFaceFromId "component1:huan", "32"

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
     .Xrange "11.18", "13.82"
     .Yrange "0", "0"
     .Zrange "1.6", "1.635"
     .XrangeAdd "9", "9"
     .YrangeAdd "0.0", "0.0"
     .ZrangeAdd "2*1.6", "4*1.6"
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

'@ boolean subtract shapes: component1:di, component1:diU

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:di", "component1:diU"

'@ define material colour: FR-4 (lossy)

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Material 
     .Name "FR-4 (lossy)"
     .Folder ""
     .Colour "1", "0.501961", "0.501961" 
     .Wireframe "False" 
     .Reflection "False" 
     .Allowoutline "True" 
     .Transparentoutline "False" 
     .Transparency "0" 
     .ChangeColour 
End With

'@ pick edge

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickEdgeFromId "component1:huan", "75", "50"

'@ define distance dimension

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Dimension
    .Reset
    .CreationType "picks"
    .SetType "Distance"
    .SetID "0"
    .SetOrientation "Smart Mode"
    .SetDistance "30.855806"
    .SetViewVector "0.328431", "0.027792", "-0.944119"
    .SetConnectedElement1 "component1:huan"
    .SetConnectedElement2 "component1:huan"
    .Create
End With

Pick.ClearAllPicks

'@ delete dimension 0

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Dimension
    .RemoveDimension "0"
End With

'@ pick edge

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickEdgeFromId "component1:huan", "75", "50"

'@ define distance dimension

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Dimension
    .Reset
    .CreationType "picks"
    .SetType "Distance"
    .SetID "1"
    .SetOrientation "Smart Mode"
    .SetDistance "23.913073"
    .SetViewVector "0.336740", "0.016877", "-0.941446"
    .SetConnectedElement1 "component1:huan"
    .SetConnectedElement2 "component1:huan"
    .Create
End With

Pick.ClearAllPicks

'@ change dimension 1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Dimension
    .Reset
    .SetID "1"
    .SetDistance "23.913073"
    .SetOrientation "Smart Mode"
    .SetViewVector "-0.000000", "-0.000027", "-1.000000"
    .Modify
End With

'@ change dimension 1 label

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Dimension
    .Reset
    .SetID "1"
    .SetLabelPattern "%v %e"
    .Modify
End With

'@ add dimension image 系统图

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Dimension
    .Reset
    .ImageName "系统图"
    .ImagePath "系统图.png"
    .ImageScale 1.000000
    .AddImage
End With

'@ change dimension 1 label

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Dimension
    .Reset
    .SetID "1"
    .SetLabelPattern "%v[系统图]"
    .Modify
End With

'@ change dimension 1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Dimension
    .Reset
    .SetID "1"
    .SetDistance "23.913073"
    .SetOrientation "Smart Mode"
    .SetViewVector "-0.000000", "0.003460", "-0.999994"
    .Modify
End With

'@ change dimension 1 label

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Dimension
    .Reset
    .SetID "1"
    .SetLabelPattern "6.840"
    .Modify
End With

'@ switch working plane

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Plot.DrawWorkplane "false"

'@ switch bounding box

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Plot.DrawBox "False"

'@ delete dimension 1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Dimension
    .RemoveDimension "1"
End With

