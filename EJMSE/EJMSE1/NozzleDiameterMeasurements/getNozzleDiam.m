clear; clc; close all; % resets Venv


%% input nozzle data
% vScan = input("Scan speed (mm/s): "); % scan speed (mm/s)
vScan = 0.25; % scan speed (mm/s)
%% read csv data

[filename,filepath] = uigetfile("*.csv");
rawDat = readmatrix(filepath+"/"+filename);

lScan = abs(rawDat(end,2)); % scan length (mm)
tScan = lScan/vScan; % scan time (s)

idDat = rawDat(1:end-1,1); % datapoint id
idDat = idDat - idDat(1,1); % datapoint id from zero

xDat = idDat*(lScan/idDat(end)); % x position data (mm)
xReso = mean(diff(xDat)); % x resolution (mm)
timeDat = idDat*(tScan/idDat(end)); % time data (s)
fScan = idDat(end)/tScan; % scan samplerate (Hz)

zDat = rawDat(1:end-1,2); % surface elevation (microns)

%% plot data

figure
plot(xDat,zDat)
xlabel("xPosition (mm)")
ylabel("Elevation (microns)")

% edge detection
% can use findchangepts but need to download signal processing toolbox

% nozzleLogic = zDat>0.5*min(zDat); % vector of when the tDat/xDat is recording the surface of the nozzle tip

edgeBounds = findchangepts(zDat,'MaxNumChanges',4); % find 4 edges

hold on
scatter(xDat(edgeBounds),zDat(edgeBounds),100,'red','x')
hold off

nozzleInDiam = xDat(edgeBounds(3))-xDat(edgeBounds(2)); % nozzle inner diameter (mm)
nozzleOutDiam = xDat(edgeBounds(4))-xDat(edgeBounds(1)); % nozzle outer diameter (mm)

disp("Nozzle inner diameter is: " + nozzleInDiam)
disp("Nozzle outer diameter is: " + nozzleOutDiam)