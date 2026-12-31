%% Read all csv files in Roughness data and categorise

% read roughness data
folderTarget = "Roughness data";
roughnessData = struct;
roughnessData = readSSDOEIIdata(folderTarget,roughnessData);

numFiles = length(roughnessData);

% eliminate spikes in profiles - process data
for i = 1:numFiles
    tempData = roughnessData(i).data(:,2);
    ln=abs(tempData(end)); % length of track
    tempData = tempData(1:end-1);
    
    % filter out outliers
%     roughnessData(i).processeddata = medfilt1(tempData,3);
    roughnessData(i).filtereddata = filloutliers(tempData,'linear','movmedian',1500);
    
%     % X values for linear model
%     xStriation = 0:ln/(length(tempData)-1):ln;
%     % fit linear model to filtered data
%     linearFit = fitlm(xStriation,roughnessData(i).filtereddata);
%     roughnessData(i).processeddata = linearFit.Residuals{:,1};

    % detrend removes best straight-fit line from data
    roughnessData(i).processeddata = detrend(roughnessData(i).filtereddata);
end

% plot all of the profiles along main axis of striation
figure('Name','All profiles along main axis of striation');
ylabel('Surface elevation (mm)');
xlabel('Displacement (mm)');
% title('Interaction plot for CV Ra')
hold on
for i = 1:numFiles
    yprofile = roughnessData(i).data(:,2);
    ymax = max(yprofile);
    ln=abs(yprofile(end)); % total profile length of scan in mm
    yprofile = yprofile(1:end-1)-ymax; % elevation in mm
    xStriation = 0:ln/(length(yprofile)-1):ln;
    plot(xStriation,yprofile)
%     pause
end
hold off

% process roughness data
for i = 1:numFiles/3
    iStartFile = 3*i-2;
    for j = 1:3
        % isolate the elevation, second column is actual data
        % first column is just machine internal data index
        currElev{j} = roughnessData(iStartFile+j-1).data(:,2);
%         testSignal = currElev{j};
    end
    
    % acquire roughness
    roughness(i) = getSurfaceRoughness(currElev);
    
    % save roughness
    roughnessData(iStartFile).Ra = roughness(i).Ra(1);
    roughnessData(iStartFile+1).Ra = roughness(i).Ra(2);
    roughnessData(iStartFile+2).Ra = roughness(i).Ra(3);
    
    roughnessData(iStartFile).Rz = roughness(i).Rz(1);
    roughnessData(iStartFile+1).Rz = roughness(i).Rz(2);
    roughnessData(iStartFile+2).Rz = roughness(i).Rz(3);

end

for i = 1:numFiles/3
    % get mean profile roughness
    RaMean(i,1) = mean(roughness(i).Ra);
    RzMean(i,1) = mean(roughness(i).Rz);
%     [~, roughnessPSD{i}]=psd_1D(currElev,10^-6,'y'); % ignore all this

    Ra(i,1).mean = mean(roughness(i).Ra);
    Ra(i,1).stdev = std(roughness(i).Ra);
    Ra(i,1).stder = Ra(i,1).stdev/sqrt(3);

    Rz(i,1).mean = mean(roughness(i).Rz);
    Rz(i,1).stdev = std(roughness(i).Rz);
    Rz(i,1).stder = Rz(i,1).stdev/sqrt(3);
end

%% Read all csv files in Profile data and categorise

% read profile data
folderTarget = "Profile data";
profileData = struct;
profileData = readSSDOEIIdata(folderTarget,profileData);

numProfiles = 4; % number of profiles per group, each group has 4 lines
% for i = 1:numFiles/numProfiles
%     iStartFile = numProfiles*i-numProfiles+1;
%     
%     for j=1:numProfiles
%         % isolate the elevation, second column is actual data
%         % first column is just machine internal data index
%         currProf{j} = profileData(iStartFile+j-1).data(:,2);
%     end
%     profile{i} = getProfile(currProf);
% end

numScans = length(profileData);

% eliminate spikes in profiles - process data
for i = 1:numScans
    tempData = profileData(i).data(:,2);
    ln=abs(tempData(end)); % length of track
    tempData = tempData(1:end-1);
    
    % filter out outliers
%     roughnessData(i).processeddata = medfilt1(tempData,3);
%     tempFilt = filloutliers(tempData,'linear','movmedian',1500);
    profileData(i).filtereddata = smoothdata(tempData,'gaussian',250);
    
    
    % X values for linear model
    xStriation = 0:ln/(length(tempData)-1):ln;
    
    % fit linear model to filtered data
%     linearFit = fitlm(xStriation,profileData(i).filtereddata);
%     profileData(i).processeddata = linearFit.Residuals{:,1};

    % detrend removes best straight-fit line from data
    profileData(i).processeddata = detrend(profileData(i).filtereddata);
end

% process profile data
% tic

depthData=[];
for i = 1:numScans/4
    iStartFile = 4*i-3;
    for j = 1:4
        % isolate the elevation, data second column is real data
        % where the first column is just machine internal data index
        currElev{j} = profileData(iStartFile+j-1).data(:,2);
    end
    
    tempDepth = getDepth(currElev);
    % depthData(iStartFile:iStartFile+3) = tempDepth([4,2,3,1]);
    
    % [depthData(iStartFile:iStartFile+3).mean] = deal(tempDepth.mean([4,2,3,1]));
    % [depthData(iStartFile:iStartFile+3).stdev] = deal(tempDepth.stdev([4,2,3,1]));
    % [depthData(iStartFile:iStartFile+3).stder] = deal(tempDepth.stder([4,2,3,1]));

    tempDpthMn = tempDepth.mean([4,2,3,1]);
    tempDpthStd = tempDepth.stdev([4,2,3,1]);
    tempDpthErr = tempDepth.stder([4,2,3,1]);

    for j = 1:4
        depth(iStartFile+j-1).mean = tempDpthMn(j);
        depth(iStartFile+j-1).stdev = tempDpthStd(j);
        depth(iStartFile+j-1).stder = tempDpthErr(j);
    end
end

depthData = [depth.mean]';
% depthData=depthData';

% toc
%{
% plot all of the profiles perpendicular to main axis of striation
figure('Name','All profiles perpendicular to main axis of striation');
ylabel('Surface elevation (mm)');
xlabel('Displacement (mm)');
% title('Interaction plot for CV Ra')
hold on
for i = 1:numScans
    yprofile = profileData(i).data(:,2);
    % yprofile = profileData(i).processeddata;
    ymax = max(yprofile);
    ln=abs(yprofile(end)); % total profile length of scan in mm
    yprofile = yprofile(1:end-1)-ymax; % elevation in mm
    xScan = 0:ln/(length(yprofile)-1):ln;
    plot(xScan,yprofile)
end
hold off
%}
%% load power data
%{
folderTarget = "Power Data";
powerData = struct;
powerData = readSSDOEIIdata(folderTarget,powerData);

% put data into cell array (quicker access)
% powerCell = {powerData.data};

i = 25;
% tempData = powerCell{i};
tempData = powerData(i).data;
VDat = tempData(:,3);
IDat = tempData(:,4);

figure
plot(VDat)

figure
plot(IDat)

meanVal = mean(brushedData);

meanVal1 = mean(brushedData1);
meanVal2 = mean(brushedData2);
meanVal3 = mean(brushedData3);
meanVal4 = mean(brushedData4);
meanVal5 = mean(brushedData5);
meanVal6 = mean(brushedData6);
meanVal7 = mean(brushedData7);
meanVal8 = mean(brushedData8);

% for i =1:length(powerData)
%     loopChck = input("Type anything to close program: ");
%     if loopChck ~= ""
%         break;
%     end
% end
% close all % close the images
%}
%% save (or load) the data
% load("ImpVar.mat")
save("ImpVar.mat","roughnessData","RaMean","RzMean","profileData","depthData","Ra","Rz","depth")
