clc;
close all;
clear all;

rootDir         = getRootProjectDirectory();
projectFolders  = getProjectFolders(rootDir);

addpath(projectFolders.aurora610A);
addpath(projectFolders.common);
addpath(projectFolders.postprocessing);
addpath(projectFolders.experiments);

experimentsToProcess = {'20261202_610A'};
verbose=1;

%$
% Check the completeness and integrity (sha256) of the data set.
%$

%%
% IRCOBI 2027 plots
%%
cs = getPaulTolColourSchemes('vibrant');

figH=[];
plotSettings.position=[];
plotSettings.settings=[];
plotSettings.lineColors = [cs.blue;cs.red];

[figH,plotSettings] = plotIrcobi2027Abstract(...
                    figH,plotSettings,...
                    experimentsToProcess{1},...
                    projectFolders);

%Add scaled versions of the stimulation voltage
figH = configPlotExporter(figH,...
                plotSettings.settings.pageWidthCm,...
                plotSettings.settings.pageHeightCm);

figure(figH);
print('-dpdf',fullfile(projectFolders.output610A_plots,...
                       'ircobi2027',['fig_ircobi2027.pdf']));     
saveas(figH,fullfile(projectFolders.output610A_plots,...
                       'ircobi2027',['fig_ircobi2027.fig']),'fig');
close(figH);

%
% Plot the time series data
%
for idxExp=1:1:length(experimentsToProcess)
  success = plotExperimentOverview610A(experimentsToProcess{idxExp}, ...
                                       projectFolders,...
                                       verbose);
end
%
% Extract the data needed to generate these plots
%

% 1 x 2
% 1. Fo pre/post
% 2. Lo pre/post

% 1 x 3
% 1. Passive-force-length pre/post
% 2. Active force-length pre/post
% 3. Force velocity pre/post

% 2 x 2
% Norm. to (active) So and Lo at 1 Lo pre.
% 1. Active storage vs. length : pre / post
% 2. Active loss vs. length    : pre / post
% 3. Passive storage pre/post : norm to 
% 4. Passive loss pre/post    :

% 1 x 2
% 1. So pre/post
% 2. Lo pre/post



