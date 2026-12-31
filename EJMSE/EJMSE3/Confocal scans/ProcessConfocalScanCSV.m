clear; clc; close all; % resets Venv

% isolates the groove and detrends for individual scans

%% read csv data

% read in the raw csv file
% assume that the scan is a length profile scan of a single groove

[filename,filepath] = uigetfile("*.csv"); % read in csv
fileLoc = filepath+"/"+filename;

rawDat = readmatrix(fileLoc);

zDat = rawDat(1:end-1,2); % elevation in nm
zDatmum = zDat/1000; % elevation in microns (mu m)
Lscan = abs(rawDat(end,2)); % the length of the scan in mm
xDx = Lscan/(length(zDat)-1);
xDat(:,1) = 0:xDx:Lscan;

%% plot the scan and get original surface for detrending

figure
plot(xDat,zDatmum)
xlabel("X (mm)")
ylabel("Z (\mu m)")
title("The raw elevation profile")

numGrooves = 1; % how many grooves are in the signal

origSurfMethod = 1;

switch origSurfMethod
    case 1 % isolate untouched surface and groove with findchangepoints only
        % findchangepoints finds the top and bottom of the groove edges

        % isolate groove
        
        grooveEdgeId = findchangepts(zDatmum,'MaxNumChanges',numGrooves*4,"Statistic","linear");
        
        hold on
        xline(xDat(grooveEdgeId),"--k","Edge")
        hold off
        
        grooveId = grooveEdgeId(2):grooveEdgeId(3);
        
        grooveXDat = xDat(grooveId);
        grooveZDat = zDatmum(grooveId);
        
        grooveLength = range(grooveXDat);
        
        % grooveEdgeIdInner = findchangepts(grooveZDat,'MaxNumChanges',2,"Statistic","linear");
        % grooveId = grooveEdgeIdInner(1):grooveEdgeIdInner(2);
        % 
        % grooveXDat = grooveXDat(grooveId);
        % grooveZDat = grooveZDat(grooveId);
        
        figure
        plot(grooveXDat,grooveZDat)
        xlabel("X (mm)")
        ylabel("Z (\mu m)")
        title("The isolated groove profile")
        
        % isolate untouched surface
        
        origSurfZDatsimple{1} = zDatmum(1:grooveEdgeId(1));
        origSurfZDatsimple{2} = zDatmum(grooveEdgeId(end):end);
        
        try
            grooveEdgeIdOuter(1) = findchangepts(origSurfZDatsimple{1},'MaxNumChanges',1,"Statistic","linear");
        catch
            grooveEdgeIdOuter(1) = round(grooveEdgeId(1)/2);
        end
        
        try
            grooveEdgeIdOuter(2) = grooveEdgeId(end) + findchangepts(origSurfZDatsimple{2},'MaxNumChanges',1,"Statistic","linear");
        catch
            grooveEdgeIdOuter(2) = round(mean([grooveEdgeId(end),length(zDatmum)]));
        end
        
        
        % origSurfZDatsimple{1} = origSurfZDatsimple{1}(1:findchangepts(zDatmum,'MaxNumChanges',1,"Statistic","linear"));
        % origSurfZDatsimple{2} = origSurfZDatsimple{2}(findchangepts(zDatmum,'MaxNumChanges',1,"Statistic","linear"):end);
        
        origSurfZDat = zDatmum;
        % origSurfZDat(grooveEdgeId(1):grooveEdgeId(end)) = nan;
        origSurfZDat(grooveEdgeIdOuter(1):grooveEdgeIdOuter(end)) = nan;

    case 2 % isolate untouched surface and groove by fixed value either side
        % findchangepoints finds the centre of the groove edges
        
        % isolate groove

        grooveEdgeId = findchangepts(zDatmum,'MaxNumChanges',numGrooves*2,"Statistic","mean");
        
        hold on
        xline(xDat(grooveEdgeId),"--k","Edge")
        hold off
        
        grooveEdgeXWidth = 2.5; %(mm)
        grooveEdgeIdWidth = round(grooveEdgeXWidth/xDx);
        grooveId = grooveEdgeId(1)+round(grooveEdgeIdWidth/2):grooveEdgeId(2)-round(grooveEdgeIdWidth/2);
        
        grooveXDat = xDat(grooveId);
        grooveZDat = zDatmum(grooveId);
        
        grooveLength = range(grooveXDat);
        
        figure
        plot(grooveXDat,grooveZDat)
        xlabel("X (mm)")
        ylabel("Z (\mu m)")
        title("The isolated groove profile")

        % isolate untouched surface

        origSurfZDat = zDatmum;
        % how many mm of length on either side of the groove should be used (0.7mm is good)
        origSurfLength = 1; % (mm) 
        origSurfSamples = round(origSurfLength/xDx); % number of samples to get to that length
        origSurfZDat(origSurfSamples:end-origSurfSamples)=nan;

        % cut off part of the scan?
%         origSurfZDat(end-round(origSurfSamples/2):end)=nan;

    case 3 % isolate untouched surface by hand
        
        % isolate groove

        grooveEdgeId = findchangepts(zDatmum,'MaxNumChanges',numGrooves*2,"Statistic","mean");
        
        hold on
        xline(xDat(grooveEdgeId),"--k","Edge")
        hold off
        
        grooveEdgeXWidth = 2.5; %(mm)
        grooveEdgeIdWidth = round(grooveEdgeXWidth/xDx);
        grooveId = grooveEdgeId(1)+round(grooveEdgeIdWidth/2):grooveEdgeId(2)-round(grooveEdgeIdWidth/2);
        
        grooveXDat = xDat(grooveId);
        grooveZDat = zDatmum(grooveId);
        
        grooveLength = range(grooveXDat);
        
        figure
        plot(grooveXDat,grooveZDat)
        xlabel("X (mm)")
        ylabel("Z (\mu m)")
        title("The isolated groove profile")

        % isolate untouched surface
        grooveEdgeXOuter(1) = 0.5; %(mm)
        grooveEdgeXOuter(2) = Lscan-3; %(mm)

        grooveEdgeIdOuter(1) = round(grooveEdgeXOuter(1)/xDx);
        grooveEdgeIdOuter(2) = round(grooveEdgeXOuter(2)/xDx);
        
        origSurfZDat = zDatmum;
        origSurfZDat(grooveEdgeIdOuter(1):grooveEdgeIdOuter(end)) = nan;
        origSurfZDat(end-round(round(1.5/xDx)):end)=nan;
end

figure
plot(xDat,origSurfZDat)
xlabel("X (mm)")
ylabel("Z (\mu m)")
title("The original surface profile")

%% rotate and zero the elevation signal (detrend)

polyOrder = 2;

% origSurfZDat_detrend = detrend(origSurfZDat,polyOrder,"omitnan","SamplePoints",xDat);
% this detrends but doesn't save the original polynomial

% detrend the original surface part
origSurfPolyMdl = polyfitn(xDat,origSurfZDat,polyOrder);
origSurfPolyZDat = polyvaln(origSurfPolyMdl,xDat);
origSurfZDat_detrend = origSurfZDat - origSurfPolyZDat;

hold on 
plot(xDat,origSurfPolyZDat)
hold off

% detrend the groove based on original surface
groovePolyZDat = polyvaln(origSurfPolyMdl,grooveXDat);
grooveZDat_detrend = grooveZDat - groovePolyZDat;

% overall detrended profile scan based on original surface
zDat_detrend = zDatmum - origSurfPolyZDat;

figure
plot(xDat,zDat_detrend)
xlabel("X (mm)")
ylabel("Z (\mu m)")
title("The detrended profile scan")

figure
plot(grooveXDat,grooveZDat_detrend)
xlabel("X (mm)")
ylabel("Z (\mu m)")
title("The detrended groove")

aveDepth = mean(grooveZDat_detrend); % (microns) the average depth in microns

%% isolate the toolpath

depthCutoff = -5; % (microns) the depth at which we consider the groove as having started
trackLength = 15; % (mm) the length of the the toolpath
trackLengthId = round(trackLength/xDx); % the length of the toolpath in id

profileL = smoothdata(zDat_detrend,"gaussian","SmoothingFactor",0.03);
profileGrooveId = find(profileL<depthCutoff); % groove is parts lower than depthCutoff
profileLGroove = profileL(profileGrooveId(1):profileGrooveId(end)); % the groove profile
profileGrooveMidId = round(mean(profileGrooveId(1):profileGrooveId(end))); % midpoint of groove
profileTrackStartId = profileGrooveMidId - round(trackLengthId/2); % toolpath startpoint
x0Dat = xDat - xDx*profileTrackStartId; % the x-pos with origin at toolpath start

[profileMin, profileMinId] = min(profileL);
profileMinPos = x0Dat(profileMinId);

figure
plot(x0Dat,profileL)
xlabel("X (mm)")
ylabel("Z (\mu m)")
title("The detrended profile scan")

hold on
xline(x0Dat(profileTrackStartId),"--k","Toolpath start")
xline(x0Dat(profileTrackStartId+trackLengthId),"--k","Toolpath end")
xline(profileMinPos,"--r","Min Point @ x = " + string(round(profileMinPos,2)) + "mm",'LineWidth',1)
hold off

% *****************************************
% return; % just end the program here for now
% *****************************************

% run("relatePowerToProfile.m") % code that loads in the electrical signals and
% aligns it with the profile

% run("computeSR.m") % code to compute the SR based on the provided profile

%% get the roughness

xData = grooveXDat - grooveXDat(1);
zData = grooveZDat_detrend;
ln = 4;
SR = getSurfaceRoughness(xData,zData,ln);

return

%% roughness from figure?

xData = brushedData(:,1);
xData = xData - xData(1);
zData = brushedData(:,2);
ln = 4;
SR = getSurfaceRoughness(xData,zData,ln);

%% pit depths

xData = brushedData(:,1);
xData = xData - xData(1);
zData = brushedData(:,2);

% xData = grooveXDat - grooveXDat(1);
% zData = grooveZDat_detrend;

% WzData = smoothdata(zData,"SmoothingFactor",0.75);
wprofile = gfltlin(zData',xData(end)/(length(xData)-1),xData(end)/5,'constant');
WzData = wprofile'
RzData = zData-WzData;

figure
plot(xData,zData)
xlabel("X (mm)")
ylabel("Z (\mu m)")

hold on
plot(xData,WzData)
% plot(xData,wprofile)
hold off

figure
plot(xData,RzData)
xlabel("X (mm)")
ylabel("Z (\mu m)")

pitThresh = 0.5; % everything below this is a pit

[pits,pitloc] = findpeaks(-RzData,"MinPeakHeight",pitThresh,"MinPeakProminence",pitThresh);

hold on
scatter(xData(pitloc),-pits)
hold off

meanPit = mean(pits);
maxPit = max(pits);
