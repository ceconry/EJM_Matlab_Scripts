clear;clc;close all;    % resets Matlab virtual environment

%% read files
folderTarget = "CC2FF";
tempData = struct;
tempData = readSSDOEIIIdata(folderTarget,tempData);
numFiles = length(tempData);

%% plot the scans

exitMsg = "Type ""exit"" to end program: ";
f1 = figure('Name','Profiles along main axis of striation');
for i = 1:numFiles
    
    yprofile = tempData(i).data(:,2);
    rawProfile = yprofile;
    
    % Smooth?
    windowLength = 300; % number of samples
    rawProfile = filloutliers(rawProfile,'spline','movmedian',windowLength*2);
    rawProfile = smoothdata(rawProfile,'gaussian',windowLength);
    
    ymax = max(yprofile); % get max value to zero elevation
    ln=abs(yprofile(end)); % total profile length of scan in mm
    yprofile = yprofile(1:end-1)-ymax; % zeroed elevation in nm
    yprofile = yprofile/1000; % zeroed elevation in microns
    xStriation = 0:ln/(length(yprofile)-1):ln;
    
    figure(f1)
    plot(xStriation,yprofile)
    ylabel('Surface elevation (microns)');
    xlabel('Displacement (mm)');
    
    profMsg = "Transverse profile "+i;
    
    userMsg = input(profMsg+" --- "+exitMsg,'s');
    if userMsg~=""
        break
    end
    
    %% Get depth
%     numDepths = input('profMsg+" --- "+exitMsg\nHow many grooves are in this profile? ');
%     if ~numDepths
%         break
%     end
%     if numDepths<0
%         break
%     end

%     if numDepths
%         grooveDepths{i} = getDepth(rawProfile,numDepths)/1000; % Groove depths in microns
        grooveDepths{i} = getDepthManual(rawProfile)/1000; % Groove depths in microns

        for j=1:length(grooveDepths{i})
            fprintf('Groove %0.0f depth: %f microns\n',j,grooveDepths{i}(j))
        end
%     end
%     numDepths = 0;
end
