mdl = 'ConfiguredVirtualVehicleModel';
open_system(mdl);

%%

%Test 1 
in(1) = Simulink.SimulationInput(mdl); 
in(1) = setParamforManeuverAndDriver('ConfiguredVirtualVehicleModel','Drive Cycle', 'HWFET', 'Longitudinal Driver',1, in(1), 'MW_Cherokee',1);

%%

%Test 2 
in(2) = Simulink.SimulationInput(mdl); 
in(2) = setParamforManeuverAndDriver('ConfiguredVirtualVehicleModel','Drive Cycle', 'UDDS', 'Longitudinal Driver',2, in(2), 'MW_Cherokee',1);

%%

%Test 3 
in(3) = Simulink.SimulationInput(mdl); 
in(3) = setParamforManeuverAndDriver('ConfiguredVirtualVehicleModel','Drive Cycle', 'US06', 'Longitudinal Driver',3, in(3), 'MW_Cherokee',1);
simout = parsim(in, 'ShowSimulationManager', 'on');
save('simout.mat','simout','-v7.3');
