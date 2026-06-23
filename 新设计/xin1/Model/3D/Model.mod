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

'@ define brick: component1:FR4

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "FR4" 
     .Component "component1" 
     .Material "FR-4 (lossy)" 
     .Xrange "0", "40" 
     .Yrange "0", "40" 
     .Zrange "0", "z0" 
     .Create
End With

'@ define curve polygon: curve1:polygon1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Polygon 
     .Reset 
     .Name "polygon1" 
     .Curve "curve1" 
     .Point "8", "18" 
     .LineTo "22", "22" 
     .LineTo "12", "28" 
     .LineTo "8", "18" 
     .Create 
End With

'@ define extrudeprofile: component1:solid1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With ExtrudeCurve
     .Reset 
     .Name "solid1" 
     .Component "component1" 
     .Material "FR-4 (lossy)" 
     .Thickness "0.0" 
     .Twistangle "0.0" 
     .Taperangle "0.0" 
     .DeleteProfile "True" 
     .Curve "curve1:polygon1" 
     .Create
End With

'@ delete shape: component1:solid1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Delete "component1:solid1"

'@ define curve 3dpolygon: curve1:`

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Polygon3D 
     .Reset 
     .Version 10 
     .Name "`" 
     .Curve "curve1" 
     .Point "0", "0", "0" 
     .Point "10", "10", "10" 
     .Point "4", "7", "8" 
     .Create 
End With

'@ delete curve: curve1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Curve.DeleteCurve "curve1"

'@ define brick: component1:zuoxia

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "zuoxia" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "0", "40/2-3.6/2" 
     .Yrange "0", "25" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ paste structure data: 1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With SAT 
     .Reset 
     .FileName "*1.cby" 
     .SubProjectScaleFactor "0.001" 
     .ImportToActiveCoordinateSystem "True" 
     .ScaleToUnit "True" 
     .Curves "False" 
     .Read 
End With

'@ delete shape: component1:zuoxia_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Delete "component1:zuoxia_1"

'@ define brick: component1:youxia

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "youxia" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "20+1.8", "40" 
     .Yrange "0", "25" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ define brick: component1:szhuzi

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "szhuzi" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "20-1.5", "20+1.5" 
     .Yrange "0", "25" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ define curve polygon: curve1:polygon1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Polygon 
     .Reset 
     .Name "polygon1" 
     .Curve "curve1" 
     .Point "20-1.5", "25" 
     .LineTo "20+1.5", "25" 
     .LineTo "20+17/2", "25+13" 
     .LineTo "20-17/2", "25+13" 
     .LineTo "20-1.5", "25" 
     .Create 
End With

'@ define extrudeprofile: component1:solid1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With ExtrudeCurve
     .Reset 
     .Name "solid1" 
     .Component "component1" 
     .Material "PEC" 
     .Thickness "0.035" 
     .Twistangle "0.0" 
     .Taperangle "0.0" 
     .DeleteProfile "True" 
     .Curve "curve1:polygon1" 
     .Create
End With

'@ pick face

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickFaceFromId "component1:szhuzi", "5"

'@ paste structure data: 2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With SAT 
     .Reset 
     .FileName "*2.cby" 
     .SubProjectScaleFactor "0.001" 
     .ImportToActiveCoordinateSystem "True" 
     .ScaleToUnit "True" 
     .Curves "False" 
     .Read 
End With

'@ delete shape: component1:solid1_1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Delete "component1:solid1_1"

'@ delete shape: component1:solid1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Delete "component1:solid1"

'@ define curve 3dpolygon: curve1:3dpolygon1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Polygon3D 
     .Reset 
     .Version 10 
     .Name "3dpolygon1" 
     .Curve "curve1" 
     .Point "20-1.5", "25", "z0" 
     .Point "20+1.5", "25", "z0" 
     .Point "20+17/2", "25+13", "z0" 
     .Point "20-17/2", "25+13", "z0" 
     .Point "20-1.5", "25", "z0" 
     .Create 
End With

'@ define curve 3dpolygon: curve1:3dpolygon2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Polygon3D 
     .Reset 
     .Version 10 
     .Name "3dpolygon2" 
     .Curve "curve1" 
     .Point "20-1.5", "25", "z1" 
     .Point "20+1.5", "25", "z1" 
     .Point "20+17/2", "25+13", "z1" 
     .Point "20-17/2", "25+13", "z1" 
     .Point "20-1.5", "25", "z1" 
     .Create 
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
     .AddCurve "curve1:3dpolygon1" 
     .AddCurve "curve1:3dpolygon2" 
     .Create 
End With

'@ define brick: component1:zhengu1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "zhengu1" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "20+2+d1", "20+1.5+d1-6.4" 
     .Yrange "25+3.5", "25+4" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ boolean subtract shapes: component1:solid1, component1:zhengu1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:solid1", "component1:zhengu1"

'@ define brick: component1:zhengu2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "zhengu2" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "20-3-d2", "20-1.5-d2+10.2" 
     .Yrange "25+7.5", "25+8" 
     .Zrange "z0", "z1" 
     .Create
End With

'@ boolean subtract shapes: component1:solid1, component1:zhengu2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:solid1", "component1:zhengu2"

'@ define curve 3dpolygon: curve1:3dpolygon1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Polygon3D 
     .Reset 
     .Version 10 
     .Name "3dpolygon1" 
     .Curve "curve1" 
     .Point "20-1.5-63/13", "34", "0" 
     .Point "20+1.5+63/13", "34", "0" 
     .Point "20+1.5+d1", "28.5", "0" 
     .Point "20-1.5-d1", "28.5", "0" 
     .Point "20-1.5-63/13", "34", "0" 
     .Create 
End With

'@ define curve 3dpolygon: curve1:3dpolygon2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Polygon3D 
     .Reset 
     .Version 10 
     .Name "3dpolygon2" 
     .Curve "curve1" 
     .Point "20-1.5-63/13", "34", "-0.035" 
     .Point "20+1.5+63/13", "34", "-0.035" 
     .Point "20+1.5+d1", "28.5", "-0.035" 
     .Point "020-1.5-d1", "28.5", "-0.035" 
     .Point "20-1.5-63/13", "34", "-0.035" 
     .Create 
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
     .AddCurve "curve1:3dpolygon2" 
     .AddCurve "curve1:3dpolygon1" 
     .Create 
End With

'@ define brick: component1:shang1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "shang1" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "20-1.5-52.5/13+8.5", "20-1.5-52.5/13-1" 
     .Yrange "28.5+4", "28.5+4.5" 
     .Zrange "0", "z3" 
     .Create
End With

'@ define brick: component1:shang2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "shang2" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "20+1.5+42/13+1", "20+1.5+42/13-7.5" 
     .Yrange "28.5+2.5", "28.5+3" 
     .Zrange "0", "z3" 
     .Create
End With

'@ define brick: component1:shang3

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Brick
     .Reset 
     .Name "shang3" 
     .Component "component1" 
     .Material "PEC" 
     .Xrange "20-1.5-63/26+6.5", "20-1.5-63/26-1" 
     .Yrange "28.5+1", "28.5+1.5" 
     .Zrange "0", "z3" 
     .Create
End With

'@ boolean subtract shapes: component1:solid2, component1:shang1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:solid2", "component1:shang1"

'@ boolean subtract shapes: component1:solid2, component1:shang2

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:solid2", "component1:shang2"

'@ boolean subtract shapes: component1:solid2, component1:shang3

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.Subtract "component1:solid2", "component1:shang3"

'@ pick face

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Pick.PickFaceFromId "component1:szhuzi", "3"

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
     .Xrange "18.5", "21.5"
     .Yrange "0", "0"
     .Zrange "1.6", "1.635"
     .XrangeAdd "3*3", "3*3"
     .YrangeAdd "0.0", "0.0"
     .ZrangeAdd "1.635", "4*1.6"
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

'@ modify port: 1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Port 
     .Reset 
     .LoadContentForModify "1" 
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
     .Xrange "18.5", "21.5"
     .Yrange "0", "0"
     .Zrange "1.5", "1.535"
     .XrangeAdd "3*3", "3*3"
     .YrangeAdd "0.0", "0.0"
     .ZrangeAdd "4*1.5", "4*1.5"
     .SingleEnded "False"
     .Shield "none"
     .WaveguideMonitor "False"
     .Modify 
End With

'@ modify port: 1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Port 
     .Reset 
     .LoadContentForModify "1" 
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
     .Xrange "18.5", "21.5"
     .Yrange "0", "0"
     .Zrange "1.5", "1.535"
     .XrangeAdd "3*4", "3*4"
     .YrangeAdd "0.0", "0.0"
     .ZrangeAdd "4*1.5", "4*1.5"
     .SingleEnded "False"
     .Shield "none"
     .WaveguideMonitor "False"
     .Modify 
End With

'@ change material and color: component1:solid2 to: PEC

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Solid.SetUseIndividualColor "component1:solid2", 1
Solid.ChangeIndividualColor "component1:solid2", "255", "255", "128"

'@ modify port: 1

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
With Port 
     .Reset 
     .LoadContentForModify "1" 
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
     .Xrange "18.5", "21.5"
     .Yrange "0", "0"
     .Zrange "1.5", "1.535"
     .XrangeAdd "3*3", "3*3"
     .YrangeAdd "0.0", "0.0"
     .ZrangeAdd "4*1.5", "4*1.5"
     .SingleEnded "False"
     .Shield "none"
     .WaveguideMonitor "False"
     .Modify 
End With

'@ switch working plane

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Plot.DrawWorkplane "false"

'@ switch bounding box

'[VERSION]2021.1|30.0.1|20201110[/VERSION]
Plot.DrawBox "False"

