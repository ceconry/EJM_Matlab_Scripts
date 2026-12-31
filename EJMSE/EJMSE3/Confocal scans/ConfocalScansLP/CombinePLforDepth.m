clear; clc; close all; % resets Venv

% combine and process three scans into a single one, and then detrend

%% read csv data

% read in the raw csv file
% assume that the scan is a length profile scan of a single groove

[filename,filepath] = uigetfile("*.csv","MultiSelect","on"); % read in multiple csv files
fileLoc = filepath+""+filename; % need to use +""+ to convert filepath to string then concatenate to cell array to make a string array

for i = 1:length(fileLoc)
    rawDat = readmatrix(fileLoc(i));
    rawProfile{i} = rawDat(:,2);
end

%% combine the scans

for i = 1:length(rawProfile)
    Lscan(i) = abs(rawProfile{i}(end)); % the length of the scan in mm
%     rawProfile{i} = rawProfile{i}(1:end-1); % don't actually need this
    numEl(i) = length(rawProfile{i}-1);
end

if std(Lscan) ~=0
    error("Different length scans included, cannot combine")
end

newProf = [];
for i = 1:length(rawProfile)
    newProf(:,i) = rawProfile{i}(1:min(numEl));
end

zDat = mean(newProf,2); % elevation in nm
zDatmum = zDat/1000; % elevation in microns (mu m)
Lscan = mean(Lscan); % length of the scan in mm
xDx = Lscan/(length(zDat)-1); % gap between the scans
xDat(:,1) = 0:xDx:Lscan; % x position of scans

%% slightly smooth the track?
testSmooth = false;
if testSmooth
    test = smoothdata(zDat,"movmedian","SmoothingFactor",0.01);
    figure
    plot(xDat,zDat)
    hold on
    plot(xDat,test)
    hold off
end 

zDat = smoothdata(zDat,"gaussian","SmoothingFactor",0.01);
zDatmum = zDat/1000;

%% plot the scan and get original surface for detrending

figure
plot(xDat,zDatmum)
xlabel("X (mm)")
ylabel("Z (\mu m)")
title("The raw elevation profile")

numGrooves = 1; % how many grooves are in the signal

origSurfMethod = 1;

switch origSurfMethod
    case 1 % isolate untouched surface and groove with findchangepoints

        % isolate groove
        
        grooveEdgeId = findchangepts(zDatmum,'MaxNumChanges',numGrooves*4,"Statistic","linear");
        
        hold on
        xline(xDat(grooveEdgeId),"--k","Edge")
        hold off
        
        % isolate machined surface

        grooveId = grooveEdgeId(2):grooveEdgeId(3);

        grooveXDat = xDat(grooveId);
        grooveZDat = zDatmum(grooveId);
        grooveBufferLength = 0.5; % (mm) 
        grooveBufferEl = round(grooveBufferLength/xDx);
        grooveEdgeIdInner = [grooveBufferEl,length(grooveZDat)-grooveBufferEl];
        grooveId = grooveEdgeIdInner(1):grooveEdgeIdInner(2);
%         try
%             grooveEdgeIdInner = findchangepts(grooveZDat,'MaxNumChanges',2,"Statistic","mean");
%             grooveId = grooveEdgeIdInner(1):grooveEdgeIdInner(2);
%         catch
%             disp("Couldn't find two nice changepoints for the inner groove edge")
%         end
% 
        grooveXDat = grooveXDat(grooveId);
        grooveZDat = grooveZDat(grooveId);

        grooveLength = range(grooveXDat);

        hold on
        xline(xDat(grooveEdgeIdInner+grooveEdgeId(2)),"--r","Inner groove edge")
        hold off
        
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
        
        % isolate groove

        grooveEdgeId = findchangepts(zDatmum,'MaxNumChanges',numGrooves*2,"Statistic","mean");
        
        hold on
        xline(xDat(grooveEdgeId),"--k","Edge")
        hold off
        
        grooveEdgeXWidth = 2.5; %(mm)
        grooveEdgeIdWidth = round(grooveEdgeXWidth/xDx);
        grooveId = grooveEdgeId(1)+round(grooveEdgeIdWidth/2):grooveEdgeId(2)-round(grooveEdgeIdWidth/2);
        
        hold on
        xline(xDat([grooveId(1),grooveId(end)]),"--r","Inner groove edge")
        hold off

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
        
        grooveEdgeXWidth = 3.5; %(mm)
        grooveEdgeIdWidth = round(grooveEdgeXWidth/xDx);
        grooveId = grooveEdgeId(1)+round(grooveEdgeIdWidth/2):grooveEdgeId(2)-round(grooveEdgeIdWidth/2);
        
        hold on
        xline(xDat([grooveId(1),grooveId(end)]),"--r","Inner groove edge")
        hold off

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
hold on
yline(0,'r--')
hold off

figure
plot(grooveXDat,grooveZDat_detrend)
xlabel("X (mm)")
ylabel("Z (\mu m)")
title("The detrended groove")

grooveStats.aveDepth = mean(abs(grooveZDat_detrend)); % (microns) the average depth in microns
grooveStats.stdDepth = std(abs(grooveZDat_detrend)); % (microns) the standard deviation

%% identify the track number

RegExpToUse = "(?<=Track)(\d+)";
[trackNumIDstart,trackNumIDend] = regexp(filename{1},RegExpToUse);

% isolate the track number
trackNum = str2double(filename{1}(trackNumIDstart:trackNumIDend));

%% store the profile in a mat file

saveFileName = "processedPL.mat";

% whos("-file",saveFileName)


load('processedPL.mat', 'savePL')
savePL(trackNum).zDat_um = zDat_detrend;
savePL(trackNum).aveDepth = grooveStats.aveDepth;
savePL(trackNum).stdDepth = grooveStats.stdDepth;
save(saveFileName,"savePL")
% save(saveFileName,"savePL","-append")
