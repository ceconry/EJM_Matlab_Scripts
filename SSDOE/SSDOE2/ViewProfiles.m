clear;clc;close all;    % resets Matlab virtual environment

%% load data
load("ImpVar.mat")
run("DataMatrix.m")
numFiles = length(roughnessData);

%% acquire metadata of profiles
XvarName(1,:) = ["As\_received","HCV","Big nozzle","High flow","F1000","HWG"];
XvarName(2,:) = ["Milled","LCV","Small nozzle","Low flow","F100","LWG"];
numVar = length(XvarName);
numScan = length(X);

for i = 1:numVar
    Xstr(X(:,i)==0,i)=XvarName(2,i);
    Xstr(X(:,i)==1,i)=XvarName(1,i);
    if i==2
        Xstr(X(:,i)==2,i)="LCC";
        Xstr(X(:,i)==3,i)="HCC";
    end
end

Xtitle = Xstr(:,1);
for i = 2:numVar
    Xtitle = Xtitle+", "+Xstr(:,i);
end 

%% plot the profiles
figure('Name','Profiles along main axis of striation');

exitMsg = "Type ""exit"" to end program: ";

ymax = 0;

Xtitle = Xstr(:,1)+", "+Xstr(:,2)+", "+Xstr(:,3)+", "+Xstr(:,4)+", "+Xstr(:,5)+", "+Xstr(:,6);

% plot parallel profiles
for i = 1:numScan
    numProfiles = 3;
%     iStartFile = 3*i-2;
    iStartFile = numProfiles*(i-1)+1;
    tiledlayout(1,2,'TileSpacing','tight','Padding','tight');
    
    nexttile
    for j = 1:numProfiles
        yprofile = roughnessData(iStartFile+j-1).data(:,2);
        ymax = max(yprofile); % get max value to zero elevation
        ln=abs(yprofile(end)); % total profile length of scan in mm
        yprofile = yprofile(1:end-1)-ymax; % zeroed elevation in mm
        xStriation = 0:ln/(length(yprofile)-1):ln;
        plot(xStriation,yprofile)
        ylabel('Surface elevation (mm)');
        xlabel('Displacement (mm)');
        hold on
    end
    title("Raw profile: " + Xtitle(i))
    legend("1","2","3")
    hold off
    
    nexttile
    for j = 1:numProfiles
        yprofile = roughnessData(iStartFile+j-1).processeddata;
        ymax = max(yprofile); % get max value to zero elevation
        yprofile = yprofile-ymax; % zeroed elevation in mm
        xStriation = 0:ln/(length(yprofile)-1):ln;
        plot(xStriation,yprofile)
        ylabel('Surface elevation (mm)');
        xlabel('Displacement (mm)');
        hold on
    end
    title("Filtered profile: " + Xtitle(i))
    legend("1","2","3")
    hold off
    
    profMsg = "Roughness profile "+i;
    
    userMsg = input(profMsg+" --- "+exitMsg,'s');
    if userMsg~=""
        break
%     else
%         cla
    end
end

% plot perpendicular profiles

% numScan coincidentally the same, otherwise use length(profileData)
numProfiles = 4;
numScan = length(profileData)/numProfiles;
for i = 1:numScan
%     iStartFile = 3*i-2;
    iStartFile = numProfiles*(i-1)+1;
    tiledlayout(1,2,'TileSpacing','tight','Padding','tight');
    
    nexttile
    for j = 1:numProfiles
        yprofile = profileData(iStartFile+j-1).data(:,2);
        ymax = max(yprofile); % get max value to zero elevation
        ln=abs(yprofile(end)); % total profile length of scan in mm
        yprofile = yprofile(1:end-1)-ymax; % zeroed elevation in mm
        xStriation = 0:ln/(length(yprofile)-1):ln;
        plot(xStriation,yprofile)
        ylabel('Surface elevation (mm)');
        xlabel('Displacement (mm)');
        hold on
    end
%     title("Raw profile: " + Xtitle(i))
    legend("1","2","3","4")
    hold off
    
    nexttile
    for j = 1:numProfiles
        yprofile = profileData(iStartFile+j-1).data(:,2);
        yprofile = yprofile(1:end-1);
        % takes massive amounts of time
        yprofile = smoothdata(yprofile,'gaussian',250); % test
%         yprofile = filloutliers(yprofile,'linear','movmedian',1500);
        yprofile = filloutliers(yprofile,'linear','median',1500);
        
        ymax = max(yprofile); % get max value to zero elevation
        yprofile = yprofile-ymax; % zeroed elevation in mm
        xStriation = 0:ln/(length(yprofile)-1):ln;
        plot(xStriation,yprofile)
        ylabel('Surface elevation (mm)');
        xlabel('Displacement (mm)');
        hold on
    end
%     title("Filtered profile: " + Xtitle(i))
    legend("1","2","3","4")
    hold off
    
    profMsg = "Transverse profile "+i;
    
    userMsg = input(profMsg+" --- "+exitMsg,'s');
    if userMsg~=""
        break
%     else
%         cla
    end
end