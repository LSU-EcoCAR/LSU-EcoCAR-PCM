function reportPlotStyle()
%apply shared report plot for all new figures
r=groot;

%font
set(r, 'defaultAxesFontName',   'Arial');
set(r, 'defaultAxesFontSize',   11);
set(r, 'defaultTextFontName',   'Arial');
set(r, 'defaultTextFontSize',   11);
set(r, 'defaultLegendFontSize', 10);
set(r, 'defaultAxesTitleFontSizeMultiplier', 1.1);
set(r, 'defaultAxesTitleFontWeight', 'bold');


%lines
set(r, 'defaultLineLineWidth',  1.5);
set(r, 'defaultLineMarkerSize', 6);
set(r, 'defaultAxesLineWidth',  0.75);


%axes
set(r, 'defaultAxesBox',       'on');
set(r, 'defaultAxesXGrid',     'on');
set(r, 'defaultAxesYGrid',     'on');
set(r, 'defaultAxesGridAlpha', 0.25);
set(r, 'defaultAxesTickDir',   'in');

%color order

set(r, 'defaultAxesColorOrder', [ ...
    0.000 0.447 0.698;   % blue
    0.835 0.369 0.000;   % red
    0.000 0.620 0.451;   % green
    0.800 0.475 0.655;   % pink
    0.941 0.894 0.259;   % yellow
    0.337 0.706 0.914;   % sky blue
    0.902 0.624 0.000]); % orange

%figure size and back ground
set(r, 'defaultFigureColor',    'w');
set(r, 'defaultFigurePosition', [100 100 640 420]);

%text interpreter
set(r, 'defaultTextInterpreter',           'tex');
set(r, 'defaultAxesTickLabelInterpreter',  'tex');
set(r, 'defaultLegendInterpreter',         'tex');
end