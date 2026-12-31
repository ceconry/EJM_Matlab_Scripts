clear; clc; close all; % resets Venv

% takes in a file from the XLN and converts it into a simple csv

%% Read in file

[filename,filepath] = uigetfile('*.*', 'Select a file');

% rawDat = readmatrix(filepath+"/"+filename); % takes in values as a matrix
rawDat = readtable(filepath+"/"+filename); % takes in values as a table

% rearrange table so that it's just time, voltage, current

simpleDat = rawDat(:,[5,3,4]);

%% Plot the raw signal first

figure
tl = tiledlayout("flow","TileSpacing","compact");

% plot voltage
nexttile
plot(simpleDat,1,2)
xlabel("Time elapsed (s)")
ylabel("Voltage (V)")

% plot current
nexttile
plot(simpleDat,1,3)
xlabel("Time elapsed (s)")
ylabel("Current (A)")


%% downsampling the signals

% most datapoints are duplicates
% each new real sample appears to be linked to greater deltaT
% eliminate them all


% never mind it wasn't all that linked after all
%{

% remove few "datapoints" at either end of the signal
% first sample in case of erroneous reading

numSamplesToRemove = 15;
dsDat = simpleDat(numSamplesToRemove:end-numSamplesToRemove,:);

deltaT = [0;diff(table2array(dsDat(:,1)))];
deltaTid = 1:length(deltaT);
signalSampleRate = 1/median(deltaT);

% plot the deltaT
figure
plot(deltaTid,deltaT);

deltaToutliers = isoutlier(deltaT,"median");

% plot the deltaT outliers
hold on 
scatter(deltaTid(deltaToutliers),deltaT(deltaToutliers),"x")
hold off 

% the dsData outliers
dsOutliers = table2array(dsDat(deltaToutliers,:));

% the downsampled sample rate
delta_deltaToutliers = [0;diff(dsOutliers(:,1))];
% delta_deltaTidoutliers = [0;diff(deltaTid(deltaToutliers)')];
sampleRateOutliers = 1/median(delta_deltaToutliers); % (Hz) the sample rate of the deltaT outliers

figure
tl = tiledlayout("flow","TileSpacing","compact");

% plot voltage
nexttile
plot(dsDat,1,2)
xlabel("Time elapsed (s)")
ylabel("Voltage (V)")

hold on
scatter(dsOutliers(:,1),dsOutliers(:,2),"+")
hold off

% plot current
nexttile
plot(dsDat,1,3)
xlabel("Time elapsed (s)")
ylabel("Current (A)")

hold on
scatter(dsOutliers(:,1),dsOutliers(:,3),"+")
hold off

% do the deltaT outliers line up well with the samples?
% not really, seems too low
%}

%% Isolate the machining part (when current begins and ends)

% remove first 10 "datapoints"
% first sample in case of erroneous reading

grooveDat = simpleDat(10:end,:);

% remove first and last cluster of zero current values
% approximate zero values (<0.1A)
grooveId = find(table2array(grooveDat(:,3))>0.1);
grooveDat = grooveDat(grooveId(1):grooveId(end),:);
% removes data from either end

% now isolate any brief machining stops during machining
grooveZeroId = find(table2array(grooveDat(:,3))>0.1);
% grooveZeroBool = table2array(grooveDat(:,3))>0.1;
% grooveDat = grooveDat(grooveZeroId,:);

% elapsed time data
deltaT = [0;diff(table2array(grooveDat(:,1)))];

% remove the machining stops
grooveDat = grooveDat(grooveZeroId,:);
deltaT = deltaT(grooveZeroId,:);
deltaTid = 1:length(deltaT);


% identify deltaT outlier
figure
plot(deltaTid,deltaT);

% the plot appears to show regular spikes in deltaT
% this appears to occur roughly at the sample rate

deltaToutliers = isoutlier(deltaT,"median");
% deltaToutliers = isoutlier(deltaT,"movmedian",round(length(deltaT)/5));

hold on 
scatter(deltaTid(deltaToutliers),deltaT(deltaToutliers),"x")
hold off 
%}

grooveElapsedTime=[];
grooveElapsedTime(1) = 0;
for i =2:length(deltaT)
    grooveElapsedTime(i,1) = grooveElapsedTime(i-1,1) + deltaT(i);
end

elapseName = string(grooveDat.Properties.VariableNames{1});
grooveDat(:,1) = array2table(grooveElapsedTime,"VariableNames",elapseName);


%% Replot new graph

figure
tl = tiledlayout("flow","TileSpacing","compact");


% plot voltage
nexttile
plot(grooveDat,1,2)
xlabel("Time elapsed (s)")
ylabel("Voltage (V)")

% plot current
nexttile
plot(grooveDat,1,3)
xlabel("Time elapsed (s)")
ylabel("Current (A)")

%% Save it as its own csv

writetable(grooveDat,filename+"cleaned.csv")
