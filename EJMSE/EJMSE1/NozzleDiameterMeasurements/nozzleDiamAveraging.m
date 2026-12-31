clear; clc; close all; % resets Venv

%% read csv data

% read in nozzle internal diameters and perform a weighted average
[filename,filepath] = uigetfile("*.csv");
rawDat = readmatrix(filepath+"/"+filename);

% sort rows in ascending order
diDat = sort(rawDat,2);

meanDi = mean(diDat,2);

%% weighted average using Pascal's triangle?
% used by Pixar: https://www.youtube.com/watch?v=mX0NB9IyYpU
% no actually, use a descending rank based weighting

% power function for weights
weightDat = diDat.^2;

% descending rank based weighting
% assuming values are in ascending order, and larger values better
% represent the true values
% rank is simply the array index
weightDat = ones(size(diDat));
for i = 1 : height(weightDat)
    weightDat(i,:) = 1:width(weightDat);
end

% apply weights
weightedDat = diDat .* weightDat; % xi * wi

weightNumerator = sum(weightedDat,2);
weightDenominator = sum(weightDat,2);

weightEffects = weightDat./weightDenominator;
weightedMean = weightNumerator./weightDenominator;