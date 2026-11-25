f=' results_your name.mat'; %change later
assert(isfile(f), 'file missing or misnamed');

%size check

d= dir(f); mb= d.bytes/1e6;
assert(mb<500, 'too big: %.1f MB', mb);

w= whos('-file', f);
assert(all(ismember({w.name}, {'R', "meta"})), 'unexpected vars');
S=load(f);

req= {'cycle', 't', 'sdpTarget', 'spdSim', 'fuel', 'soc', 'vBatt', 'iBatt', 'endTorque', 'motTorque'};
missing= setdiff(req, fieldnames(S.R));
assert(isempty(missing), 'missing fields: %s', strjoin(missing, ', '));

for k=1:numel(S.R)
    n=numel(S.R(k).t);
    for j =2:numel(req)
        v=S.R(k).(req{j});
        assert(numel(v)==n && ~any(isnan(v(:))), 'Bad %s in %s', red{j}, S.R(k).cycle);

    end%indide for 
end %outside for 

txt= evalc('disp(S)');
assert(~contains(txt, {'Sinulink.', 'MW_Cherokee', '.slx'}), 'Possible OEM data');
fprintf('PASS: %.1f MB, %d cycles, all signals present\n', mb, numel(S.R));