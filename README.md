# CherokeeModel

```
  ______           _____          _____     
 |  ____|         / ____|   /\   |  __ \    
 | |__   ___ ___ | |       /  \  | |__) |   
 |  __| / __/ _ \| |      / /\ \ |  _  /    
 | |___| (_| (_) | |____ / ____ \| | \ \    
 |______\___\___/ \_____/_/   _\_\_|  \_\   
  / ____| |                  | |            
 | |    | |__   ___ _ __ ___ | | _____  ___ 
 | |    | '_ \ / _ \ '__/ _ \| |/ / _ \/ _ \
 | |____| | | |  __/ | | (_) |   <  __/  __/
  \_____|_| |_|\___|_|  \___/|_|\_\___|\___|
                                                                                        
```

EcoCAR model of a 2026 Jeep Cherokee hybrid.

## Requirements to run

This repository is using the new TOML based MATLAB project definition introduced in **R2026b**, as well as the new plaintext versions of most of the SLDD files (`Environment.sldd` is still compressed due to file size limitations on some git forges). At a minimum, the following need to be installed for full functionality: 

 - MATLAB
 - Powertrain Blockset
 - Simscape (Only needed for simscape based variants)
 - Simulink
 - Simulink 3D Animation (only needed if using the 3d viewer)
 - Simulink Test (only needed for the demo test file, but suggested for future work)
 - Stateflow
 - Vehicle Dynamics Blockset 

## Continuous integration files

At the root of the repo is `buildfile.m`, which currently only contains some default tasks for checking code and running tests in the `./Tests` folder. this uses the [MATLAB buildtool](https://www.mathworks.com/help/matlab/matlab_prog/overview-of-matlab-build-tool.html) 

Included in the repo are both `.\.gitlab-ci.yml` and `.\.github\workflows\matlab-build.yml`. These each implement an example pipeline that automatically runs `buildtool test` in a CI environment. 

>[!NOTE]
> These will likely not run correctly as is in all environments. The gitlab example is configured with some specifics of the internal MathWorks git rules in mind. The actual command to run MATLAB will have to be changed for your environment. BOTH assume a valid runner is avalible for use. The github example is configured for a public runner on github: you will likely need to get a batch token to manage licensing the runner