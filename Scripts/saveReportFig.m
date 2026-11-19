function saveReportFig(fig, name, outDir)
%export fixed size/resolution, vector for report
if nargin<3 || isempty(outDir)
    here=fileparts(mfilename('fullpath'));
    outDir=fullfile(here, '..', 'results');
    %outDir='results';%exports graph to results folder
end
if ~exist(outDir, 'dir')
    error('savereportfig:noFolder', 'results folder not found: %s', outDir);
end

oldUnits=fig.Units;
oldPos = fig.Position;

fig.Units= 'inches';
fig.Position(3:4)=[6.5 4];

exportgraphics(fig, fullfile(outDir, [name '.pdf']), ...
    'ContentType', 'vector');
exportgraphics(fig, fullfile(outDir, [name '.png']), ...
    'Resolution', 300);

fig.Units=oldUnits;
fig.Position=oldPos;
end