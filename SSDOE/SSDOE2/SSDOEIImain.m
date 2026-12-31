clear;clc;close all;    % resets Matlab virtual environment

tic; % start timer

%% Process Data

% takes about three minutes
% run("DataProcess.m")

load("ImpVar.mat")

run("DataMatrix.m")

%% Data plot
run("DataPlot.m")

%% Data Model
run("DataModel.m")

%% End timing
codeTime = toc; % end timer
fprintf("This code took %.1f mins to complete.\n", codeTime/60);

% took three minutes to run whole thing easily
% takes about half a minute if just loading preprocessed data

%% Get additional info and graphs
run("SSDOEIItest.m")