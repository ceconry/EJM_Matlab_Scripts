clear;clc;close all;    % resets Matlab virtual environment

%% read files
folderTarget = "CC2FF";
tempData = struct;
tempData = readSSDOEIIIdata(folderTarget,tempData);
numFiles = length(tempData);

%% plot the scans

% exitMsg = "Type ""exit"" to end program: ";
% f1 = figure('Name','Profiles along main axis of striation');
for i = 10:numFiles
    
    yprofile = tempData(i).data(:,2);
    rawProfile = yprofile;
    
    ymax = max(yprofile); % get max value to zero elevation
    ln=abs(yprofile(end)); % total profile length of scan in mm
    yprofile = yprofile(1:end-1)-ymax; % zeroed elevation in nm
    yprofile = yprofile/1000; % zeroed elevation in microns
    xStriation = 0:ln/(length(yprofile)-1):ln;
    
    %{
    figure(f1)
    plot(xStriation,yprofile)
    ylabel('Surface elevation (microns)');
    xlabel('Displacement (mm)');
    
    profMsg = "Transverse profile "+i;
    userMsg = input(profMsg+" --- "+exitMsg,'s');
    if userMsg~=""
        break
    end
    %}
    
    % Smooth?
    windowLength = 250; % number of samples
    rawProfile = filloutliers(rawProfile(1:end-1),'linear','movmean',windowLength*2);
    rawProfile = [rawProfile;ln];
%     rawProfile = smoothdata(rawProfile,'gaussian',windowLength);
    
    %% Get roughness
%     grooveDepths{i} = getDepthManual(rawProfile)/1000; % Groove depths in microns
    [grooveRa{i},grooveRz{i}] = getRoughnessManual(rawProfile);
    for j=1:length(grooveRa{i})
        fprintf('Groove %0.0f Ra: %f microns\n',j,grooveRa{i}(j))
        fprintf('Groove %0.0f Rz: %f microns\n',j,grooveRz{i}(j))
    end
end
