clear;clc;close all;    % resets Matlab virtual environment

%% load data
% load data from .mat file
% load("TempVar.mat")
% tempData = CCData2;

% read data raw
folderTarget = "CC1";
% folderTarget = "PowerData\CC2FF";
tempData = struct;
tempData = readSSDOEIIIdata(folderTarget,tempData);
numFiles = length(tempData);

%% plot the profiles

colToPlot = 2; % column for confocal data
% colToPlot = 3; % column for power data voltage
% colToPlot = 4; % column for power data current

exitMsg = "Type ""exit"" to end program: ";
figure('Name','Profiles along main axis of striation');
for i = 1:numFiles
    
    tiledlayout(1,2,'TileSpacing','tight','Padding','tight');
    
    nexttile
    yprofile = tempData(i).data(:,colToPlot);
    ymax = max(yprofile); % get max value to zero elevation
    ln=abs(yprofile(end)); % total profile length of scan in mm
    yprofile = yprofile(1:end-1)-ymax; % zeroed elevation in nm
    yprofile = yprofile/1000; % zeroed elevation in microns
    xStriation = 0:ln/(length(yprofile)-1):ln;
    plot(xStriation,yprofile)
    ylabel('Surface elevation (microns)');
    xlabel('Displacement (mm)');
    
    nexttile
    windowLength = 300; % number of samples
    yprofile = filloutliers(yprofile,'spline','movmedian',windowLength*2);
    yprofile = smoothdata(yprofile,'gaussian',windowLength);
    plot(xStriation,yprofile)
    ylabel('Surface elevation (microns)');
    xlabel('Displacement (mm)');
    
    profMsg = "Transverse profile "+i;
    
    userMsg = input(profMsg+" --- "+exitMsg,'s');
    if userMsg~=""
        break
    end
end
