clear; clc;

if isempty(which("VirtualDynoTemplate.sldd"))
    error("Open the CherokeeModel project before running cycles.")
end

%%config

here = fileparts(mfilename('fullpath'));
modelDir= fullfile(fileparts(here), 'System', 'MW_Cherokee');
assert(isfolder(modelDir), 'Model folder not found: %s', modelDir);
addpath(genpath(modelDir));

cfg.model ='ConfiguredVirtualVehicleModel';

cfg.outFile = 'results_yourname.mat'; %fix name later
cfg.cycles ={'UDDS', 'HWFET', 'US06'};
cfg.cycleVar= 'CycleName'; %fix var your model usesj


cfg.dt =0.1; %stop time
cfg.maxMB =500; %size limit
cfg.safeMB =450; %downsize if needed

%logged signals
sig.spdTarget = 'VehSpdRef';
sig.spdSim= 'VehSpd';
sig.fuel= 'fuelCum'; %fuel
sig.soc ='BattSOC';
sig.vBatt ='BattVoltage';
sig.iBatt ='BattCurrent';
sig.engTorque= 'EngTrq';
sig.motTorque= 'MotTrq';
fuelIsRate= false; 

%%run
fields= fieldnames(sig);
R= repmat(struct(), 1, numel(cfg.cycles));

for k=1:numel(cfg.cycles)
    fprintf('Cycle %d%d: %s ... ', k, numel(cfg.cycles), cfg.cycles{k});
    in =Simulink.SimulationInput(cfg.model);
    in= in.setVariable(cfg.cycleVar, cfg.cycles{k});
    in=in.setModelParameter('SignalLogging', 'on', 'SignalLoggingName', 'logsout');
    out=sim(in);
    L=out.logsout;

    ts.Ref= getSig(L, sig.spdTarget);
    tEnd= tsRef.Time(end);
    tc=(0:cfg.dt:tEnd)';

    R(k).cycle= cfg.cycles{k};
    R(k).t  =tc;

    for j= 1:numel(fields)
        name= fields{j};
        ts= getSig(L, sig.(name));
        if strcmp(name, 'fuel') && fuelIsRate
            data= cumtrapz(ts.Time, squeeze(ts.Data));
            ts= timeseries(data, ts.Time);

        end %if stmt 
        R(k).(name)=squeeze(resample(ts, tc).Data);
        R(k).(name)= R(k).(name)(:);


    end%inside for loop
    fprintf('done (%d samples)\n', numel(tc));
end %outside for loop

%%meta data

meta.matlabVersion =version;
meta.date= datestr(now, 'yyyy-mm-dd');
meta.cycles= cfg.cycles;
meta.dt= cfh.dt;
meta.units         = struct('t','s','spdTarget','m/s','spdSim','m/s', ...
                             'fuel','g','soc','%','vBatt','V','iBatt','A', ...
                             'engTorque','N*m','motTorque','N*m'); 
%confirm units match signals
assert(~isempty(which(cfg.model)), 'model %s not on path', cfg.model);
load_system(cfg.model);

%save

save(cfg.outFile, 'R', 'meta', '-v7.3');

%size guard
d= dir(cfg.outFile);
mb= d.bytes/1e6;
factor=1;

while mb>cfg.safeMB && factor<100
    factor = factor *2;
    Rs=R;
     for k=1:numel(R)
         idx=1:factor:numel(R(k).t);
         for j=1:numel(fields)
             Rs(k).(fields{j})= R(k).(fields{j})(idx);

         end %iner for loop
         Rs(k).t= R(k).t(idx);
     end % outer for loop

     meta.dt=cfg.dt*factor;
     R= Rs;
     save(cfg.outFile, 'R', 'meta', '-v7.3');
     d= dir(cfg.outFile);
     mb= d.bytes/1e6;
end %while loop

assert(mb< cfg.maxMB, 'file is %.1f MB, over the %d MB limit', mb, cfg.maxMB);
fprintf('Saved %s (%.1f MB)\n', cfg.outFile, mb, factor);



%loacl functions
function ts= getSig(L, name);

el= L.get(name);
if isempty(el)
    error('Signal "%s" not found in logsout. available: %s', ...
        name, strjoin(L.getElementNames, ','));
end% if end
if isa(el, 'Simulink.SimulationData.Dataset')
    el=el{1};
end%if end
ts= el.Values
end %funct end