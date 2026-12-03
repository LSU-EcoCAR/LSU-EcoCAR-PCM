clear; clc;

if isempty(which("VirtualDynoTemplate.sldd"))
    error("Open the CherokeeModel project before running cycles.")
end

%%config

%old code created a bunch of warnings
%here = fileparts(mfilename('fullpath'));
%modelDir= fullfile(fileparts(here), 'System', 'MW_Cherokee');
%assert(isfolder(modelDir), 'Model folder not found: %s', modelDir);
%ddpath(genpath(modelDir));

cfg.model ='ConfiguredVirtualVehicleModel';

cfg.outFile = 'EICY1_LSU_EPACycles.mat'; 
cfg.cycles ={'UDDS', 'HWFET', 'US06'};
%cfg.cycles ={'UDDS'};
cfg.cycleBlock = 'ConfiguredVirtualVehicleModel/Scenarios/Reference Generator/Drive Cycle/Drive Cycle Source';
cfg.cycleParam ='cycleVar';
cfg.cycleMap=struct('UDDS', 'FTP72', 'HWFET', 'HWFET', 'US06', 'US06');


%old code ---------
%cfg.cycleVar= 'CycleName'; %fix var your model uses
%cfg.cycleVar='CycleName'; %change name later
% ---------

cfg.stopTime= struct('UDDS', 1369, 'HWFET', 765, 'US06', 600); %seconds for each model


cfg.dt =0.1; 
cfg.maxMB =500; %size limit
cfg.safeMB =450; %downsize if needed


%logged signals
tv= 'Trace Velocity, Target, Actual (mph)';
sig.spdTarget={tv, 1, 0.44704};
sig.spdSim={tv, 2, 0.44704};
sig.fuel= {'FuelVolFlow', 1,1};

%Sg= evalin('base', 'PlntEngFuelSg');
%sig.fuel={'FuelVolFlow', 1, Sg*1000*1000};

sig.soc= {'<BattSoc>', 1, 1};
sig.vBatt={'<BattVolt>',1,1};
sig.iBatt={'<BattCurr>',1,1};
sig.engTorque={'<EngTrq>',1,1};
sig.em1Torque={'<EMTrq>',1,1}; %eng 1
sig.em2Torque={'<EMTrq>',2,1}; %eng2 
%sig.motTorque={'<EMTrq>',1,1};
fuelIsRate= true;

%assert(~contains(sig.fuel{1}, '<FUEL'),...
 %   'set sig.fuel to name of logged fuel signal');

%setup
assert(~isempty(which(cfg.model)), 'model %s not on path', cfg.model);
load_system(cfg.model);

%%run
fields = fieldnames(sig);
R = repmat(struct(), 1, numel(cfg.cycles));

for k = 1:numel(cfg.cycles)
    fprintf('Cycle %d/%d: %s ... ', k, numel(cfg.cycles), cfg.cycles{k});

    in = Simulink.SimulationInput(cfg.model);
    assert(isfield(cfg.cycleMap, cfg.cycles{k}), 'no dropdown mapping for %s', cfg.cycles{k});
    in=in.setBlockParameter(cfg.cycleBlock, cfg.cycleParam, cfg.cycleMap.(cfg.cycles{k}));
   % in = in.setVariable(cfg.cycleVar, cfg.cycles{k});
    assert(isfield(cfg.stopTime, cfg.cycles{k}), 'no stop time defined for %s', cfg.cycles{k} );

    in=in.setModelParameter('StopTime', num2str(cfg.stopTime.(cfg.cycles{k})));
    in = in.setModelParameter('SignalLogging', 'on', 'SignalLoggingName', 'logsout');
    out = sim(in);
    L = out.logsout;

    tsRef = getSig(L, sig.spdTarget{1}, sig.spdTarget{2});
    fprintf('(peak target %.1f mph, ends %.0f s', max(tsRef.Data), tsRef.Time(end));
    tEnd  = tsRef.Time(end);
    tc    = (0:cfg.dt:tEnd)';

    R(k).cycle = cfg.cycles{k};
    R(k).t     = tc;

    for j = 1:numel(fields)
        name = fields{j};
        spec = sig.(name);
        ts   = getSig(L, spec{1}, spec{2});
        data = squeeze(ts.Data) * spec{3};
        if strcmp(name, 'fuel') && fuelIsRate
            data = cumtrapz(ts.Time, data);     % rate -> cumulative
        end
        ts = timeseries(data(:), ts.Time);
        R(k).(name) = squeeze(resample(ts, tc).Data);
        R(k).(name) = R(k).(name)(:);
    end

    fprintf('done (%d samples)\n', numel(tc));
end

%%meta data

meta.matlabVersion =version;
meta.date= datestr(now, 'yyyy-mm-dd');
meta.cycles= cfg.cycles;
meta.dt= cfg.dt;
meta.units = struct('t','s','spdTarget','m/s','spdSim','m/s', ...
    'fuel','m^3 (cumulative)','soc','%','vBatt','V','iBatt','A', ...
    'engTorque','N*m','em1Torque','N*m','em2Torque','N*m');


meta.fuelNote='cumulative fuel volume, integrated from FuelVolFlow(logged in m^3/s)';
%save 
save(cfg.outFile, 'R', 'meta', '-v7.3');


%confirm units match signals
%assert(~isempty(which(cfg.model)), 'model %s not on path', cfg.model);
%load_system(cfg.model);

%save

%save(cfg.outFile, 'R', 'meta', '-v7.3');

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
%fprintf('Saved %s (%.1f MB)\n', cfg.outFile, mb, factor);
fprintf('Saved %s (%.1f MB, downsample factor %d)\n', cfg.outFile, mb, factor);


%loacl functions
function ts= getSig(L, name,col);

el= L.get(name);
if isempty(el)
    error('Signal "%s" not found in logsout. available: %s', ...
        name, strjoin(L.getElementNames, ','));
end% if end
if isa(el, 'Simulink.SimulationData.Dataset')
    el=el{1};
end%if end
ts= el.Values;
if nargin > 2
    d=squeeze(ts.Data);
    ts=timeseries(d(:,col), ts.Time);
end%if end
end %funct end


%idrnbelrjnbelrbjnerlbjn

