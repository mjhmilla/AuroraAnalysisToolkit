clc;
close all;
clear all;

rootDir         = getRootProjectDirectory();
projectFolders  = getProjectFolders(rootDir);

addpath(projectFolders.aurora610A);
addpath(projectFolders.common);
addpath(projectFolders.postprocessing);
addpath(projectFolders.experiments);

experimentsToProcess = {'20261202_610A_EDL'};
verbose=1;


for idxExp=1:1:length(experimentsToProcess)
  success = plotExperimentOverview610A(experimentsToProcess{idxExp}, ...
                                       projectFolders,...
                                       verbose);
end