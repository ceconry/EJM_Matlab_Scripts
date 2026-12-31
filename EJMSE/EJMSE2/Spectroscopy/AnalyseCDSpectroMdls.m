clear; clc; close all; % resets Venv

% read in mdls from .mat files and compare them
% intended to compare models of wavelength vs pixels of spectroscopic image

% matFiles = dir("**/*.mat"); % list all .mat files in current folder and subfolders

%% Load the mdls
% just get .mat files from specific folder
mdlFolderName = "CDSpectroMdl";
matFiles = dir(mdlFolderName + "/*.mat");

for i = 1:length(matFiles)
    specMdl(i) = load(matFiles(i).folder + "\" + matFiles(i).name);
end

%% acquire the full dataset and categorise

% identify the fluorescent lamp
% identify the peaks

% get the full dataset then categorise based on which mdl/img the data came from

totDat = [];
for i = 1:length(specMdl)
    trainDat{i} = specMdl(i).LambdaMdl.Variables;
    trainDat{i}.Category = ones(height(trainDat{i}),1)*i;
    totDat = [totDat;trainDat{i}];
end

%% retrain models

totMdl = fitlm([totDat.x1,totDat.Category],totDat.y,"CategoricalVars",2,"VarNames",["Pxls","ImageId","Wavelength (nm)"]);
anova(totMdl)


%% compare the mdls
%{
mdlPairCombi = nchoosek(1:length(specMdl),2);

for i = 1:height(mdlPairCombi)
    mdlId = mdlPairCombi(i,:);
    
end

%}