clear; clc; close all; % resets Venv

%% read in data

[filename,filepath] = uigetfile("*.csv"); % read in jpg or png
fileLoc = filepath+"/"+filename;

rawTab = readtable(fileLoc,"ReadRowNames",true,"VariableNamingRule","preserve");

%% Graph data

figure
tl = tiledlayout("flow","TileSpacing","compact");

trackNames = rawTab.TrackName;
trackNames = string(trackNames);
trackNamesCat = categorical(trackNames);
trackNamesCat = reordercats(trackNamesCat,trackNames);

yNames = ["# of pits","Pit density (pits/mm^2)","Pit area ratio"];

j=1;
for i = 1:3:9
    graphTab = rawTab(:,i:i+2);
    graphMat = table2array(graphTab);
    
    nexttile
    bar(trackNamesCat,graphMat)

    ylabel(yNames(j))
    j = j+1;

%     legend(graphTab.Properties.VariableNames,"Location","best")
    legend(["Start","Mid","End"],"Location","best")
end
