f='EICY1_LSU_EPACycles.mat'; 
assert(isfile(f), 'file missing or misnamed');

%size check

d= dir(f); mb= d.bytes/1e6;
assert(mb<500, 'too big: %.1f MB', mb);

w= whos('-file', f);
assert(all(ismember({w.name}, {'R', 'meta'})), 'unexpected vars');
S=load(f);

req= {'cycle', 't', 'spdTarget', 'spdSim', 'fuel', 'soc', 'vBatt', 'iBatt', 'engTorque', 'motTorque'};
missing= setdiff(req, fieldnames(S.R));
assert(isempty(missing), 'missing fields: %s', strjoin(missing, ', '));
assert(isequal({S.R.cycle}, S.meta.cycles), 'R cycles do not match meta.cycles');

for k = 1:numel(S.R)
    n = numel(S.R(k).t);
    assert(all(diff(S.R(k).t) > 0), 'Time not increasing in %s', S.R(k).cycle);
    for j = 2:numel(req)
        v = S.R(k).(req{j});
        assert(isnumeric(v) && isreal(v), '%s is not real numeric in %s', req{j}, S.R(k).cycle);
        assert(numel(v) == n && ~any(isnan(v(:))), 'Bad %s in %s', req{j}, S.R(k).cycle);
        if max(v) == min(v)
            warning('%s is constant in %s (wrong signal or not logged?)', req{j}, S.R(k).cycle);
        end %if
    end %inner for 
end %outer for 

%txt= evalc('disp(S)');
%assert(~contains(txt, {'Sinulink.', 'MW_Cherokee', '.slx'}), 'Possible OEM data');
%fprintf('PASS: %.1f MB, %d cycles, all signals present\n', mb, numel(S.R));

%eom
oemPatterns = {'.slx','.mdl','.sldd','Simulink.','MW_Cherokee'};   % add any OEM names/paths to flag
strs= collectStrings(S, 'S');
hit= cellfun(@(s) contains(s, oemPatterns), strs);
assert(~any(hit), 'Possible oem data in text %s', strjoin(strs(hit), '|'));

fprintf('PASS: %.1f MB, %d cycles, all signals present\n', mb, numel(S.R));

%local funcitons
function strs= collectStrings(x, path)
    strs={};
    if isstruct(x)
        for i=1:numel(x)
            for fn=fieldnames(x)'
                strs = [strs, collectStrings(x(i).(fn{1}), [path '.' fn{1}])]; %#ok<AGROW>
            end %inner for 

        end % outer for 
    elseif ischar(x)
        strs={x};
    elseif iscell(x)
        for i=1:numel(x)
            strs = [strs, collectStrings(x{i}, path)]; %#ok<AGROW>
        end %for 
    elseif isnumeric(x) || islogical(x)
        %fine
    else
        error('unexp class %s at %s', class(x), path);

    end %if 
end %fun end


%letjnetlbjentbljn