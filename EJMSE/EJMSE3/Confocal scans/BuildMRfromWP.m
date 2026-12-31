clear; clc; close all; % resets Venv

% builds a volumetric removal geometry from the width profile scans

%% read csv data

% read in the raw csv file
% assume that the scan is a length profile scan of a single groove

[filename,filepath] = uigetfile("*.csv","MultiSelect","on"); % read in multiple csv files
fileLoc = filepath+""+filename; % need to use +""+ to convert filepath to string then concatenate to cell array to make a string array

%% Identify track

TrackID = regexp(string(filename{1}),"Track(.+?)_","match");
TrackID = regexp(TrackID,"\d+?","match");

%% Parse data

scanDy = 1; % (mm) the distance between profile scans

% grooveLength = DistBetweenScans * (length(filename)-1);
% fencepost problem
% damn, I should have done 16 scans for 15mm length
% if I use each scan to represent the next 1mm then it's actually okay
gL = scanDy * length(filename); % (mm) total groove length

for sN = 1:length(fileLoc)
    
    % read as a table (nah)
%     rawTab = readtable(fileLoc);
    
    % reading as a matrix as there's no varnames anyways
    rawDat{sN} = readmatrix(fileLoc(sN));

%     tD(sN) = struct; % track data
    
%     scanID = rawDat(1:end-1,1); % the id of each scan datapoint
    tD(sN).zDat = rawDat{sN}(1:end-1,2); % elevation in nm
    tD(sN).zDatmum = tD(sN).zDat/1000; % elevation in microns (mu m)
    tD(sN).Lscan = abs(rawDat{sN}(end,2)); % the length of the scan in mm
    tD(sN).xDx = tD(sN).Lscan/(length(tD(sN).zDat)-1); % infer the xDiff
    tD(sN).xDat = (0:tD(sN).xDx:tD(sN).Lscan).';

end


figure
tl = tiledlayout("flow","TileSpacing","compact");
for sN = 1:length(tD)
    %% plot the scans
    axes(sN) = nexttile;
    
    plot(tD(sN).xDat,tD(sN).zDatmum)
    xlabel("X (mm)")
    ylabel("Z (\mu m)")
    title("Raw profile Scan: " + sN)
    
    %% isolate the grooves

    numCP = 3;
    CPstatMthd = "linear";
    grooveEdgeId = [];
    grooveEdgeId{sN} = findchangepts(tD(sN).zDatmum,'MaxNumChanges',numCP,"Statistic",CPstatMthd);
    
    hold on
    xline(tD(sN).xDat(grooveEdgeId{sN}),"--k","Edge")
    hold off
    
    safeEdgeId{sN}(1) = round(mean([1,grooveEdgeId{sN}(1)]));
    safeEdgeId{sN}(2) = round(mean([grooveEdgeId{sN}(end),length(tD(sN).zDatmum)]));

    % alternate safe edge in case of issues
%     safeEdgeId{sN}(2) = length(tD(sN).zDatmum) - safeEdgeId{sN}(1);
    
    hold on
    xline(tD(sN).xDat(safeEdgeId{sN}),"--r","sE")
    hold off
    
    %% isolate and model the original surface for detrending
    
    % isolate unmachined surface
    surfZDat = tD(sN).zDatmum;
%     surfZDat(grooveEdgeId{sN}(1):grooveEdgeId{sN}(end)) = nan;
    surfZDat(safeEdgeId{sN}(1):safeEdgeId{sN}(end)) = nan;
%     surfZDat = smoothdata(surfZDat);
    
    % model the unmachined surface
    mdlOrder = 3;
    surfMdl = polyfitn(tD(sN).xDat,surfZDat,mdlOrder);
    surfMdlZdat = polyvaln(surfMdl,tD(sN).xDat);
    
    % plot the model
    hold on 
    plot(tD(sN).xDat,surfMdlZdat)
    hold off
    
    % detrend the surface
    tD(sN).zDatDT = tD(sN).zDatmum - surfMdlZdat;
    
end
linkaxes(axes)
title(tl,"Track "+TrackID)

%% plot the detrended profiles

separateImgs = 2;

switch separateImgs
    case 2
        figure
        tl = tiledlayout("flow","TileSpacing","compact");
        for sN = 1:length(tD)
            axes(sN) = nexttile;

            xplot = tD(sN).xDat;
            yplot = tD(sN).zDatDT;
            yplotpos = (yplot + abs(yplot))/2;
            yplotneg = (yplot - abs(yplot))/2;
            
            area(xplot,yplotneg,"FaceColor","b")
            hold on
            area(xplot,yplotpos,"FaceColor","r")
            hold off
            xlabel("X (mm)")
            ylabel("Z (\mu m)")
            title("Detrended profile Scan: " + sN)
            grid on
        end
        linkaxes(axes)
        title(tl,"Track "+TrackID)
    case 1
        figure
        tl = tiledlayout("flow","TileSpacing","compact");
        for sN = 1:length(tD)
            axes(sN) = nexttile;
            
            plot(tD(sN).xDat,tD(sN).zDatDT)
            xlabel("X (mm)")
            ylabel("Z (\mu m)")
            title("Detrended profile Scan: " + sN)
            grid on
        end
        linkaxes(axes)
        title(tl,"Track "+TrackID)
    case 0
        figure
        hold on
        for sN = 1:length(tD)
            plot(tD(sN).xDat,tD(sN).zDatDT)
            xlabel("X (mm)")
            ylabel("Z (\mu m)")
            title("Detrended profile scans")
        end
        hold off
    otherwise
    error("Something went wrong with plotting the detrended profiles")
end
%% area under the curves

% numerical integration (trapezoidal)

for sN = 1:length(tD)
    areamum2(sN) = abs(trapz(tD(sN).xDat*10^3,tD(sN).zDatDT));
end
areamm2 = areamum2*10^(-3*2);

figure
bar(areamm2)
xlabel("Scan Number")
ylabel("Cross-section area (mm^2)")

hold on
yline(median(areamm2),"--k","Average")
hold off

title("Track "+TrackID)

grid on
axis ij

%% Volume of material removed

% extrapolate area for length scanDy, and get volume of cylinder
volmum3 = areamum2 * scanDy*10^3;
volmm3 = volmum3.*10^(-3*3);
volmum3tot = sum(volmum3);
volmm3tot = volmum3tot*10^(-3*3);

% interpolate area trapezoidally
% assume that the 16 scan would have been the same as scan 1

MODareamum2 = [areamum2,areamum2(1)];
for sN = 2:length(MODareamum2)
    MODvolmum3(sN-1) = mean([MODareamum2(sN-1),MODareamum2(sN)]) * scanDy*10^3;
end
MODvolmum3tot = sum(MODvolmum3);
MODvolmm3tot = MODvolmum3tot*10^(-3*3);

volmum3discrep = volmum3tot - MODvolmum3tot;
volmm3discrep = volmm3tot - MODvolmm3tot;

% for track 2 these are the same somehow
% for other tracks they are merely very similar
% MODareamum2(1) and MODareamum2(end) are the same
% if we assume that MODareamum2(2) and MODareamum2(end-1) are similar
% then volmum3tot should roughly equal MODvolmum3tot
% as the volume underestimation for the first volume
% and the volume overestimation for the last volume
% would also be very similar

% structify the interesting stuff into blocks (bD)
bD = table;
bD.areamm2 = areamm2(:);
bD.volmm3 = volmm3(:);

%% mass of track removed

MatDens = 0.00800134861766689; % (g/mm^3) material density
ECE = 0.000192930879697931; % (g/C) electrochemical equivalent

massRem = volmm3 * MatDens; % (g) mass removed per section
massRemtot = sum(massRem); % (g) total mass removed

%% downsample the profiles

% the signal has many datapoints
% meshgrid of it makes it far too big
% must downsample

% how many samples before z-data change on average?
for sN = 1:length(tD)
    dZdiff = diff(tD(sN).zDatmum);
    stepID = [0;find(dZdiff)]+1; % sample id for each step
    stepDiff(sN) = mean(diff(stepID)); % mean number of samples that are the same before changing value
    % stepDiffRat = length(tD(1).zDatmum)/length(stepID);
end
stepDiffAve = mean(stepDiff);

% what should the new sample rate be? twice the Nyquist?
% what is the Nyquist frequency of the raw signal?
% low pass filter then downsample?
% decimation is the combination of filter then downsample
decFac = round(stepDiffAve/2); % decimation factor

for sN = 1:length(tD)
    zDatDTDS{sN} = decimate(tD(sN).zDatDT,decFac);
    xDatDS{sN} = downsample(tD(sN).xDat,decFac);
end

%{
figure
tl = tiledlayout("flow","TileSpacing","compact");
for sN = 1:length(tD)
    axes(sN) = nexttile;
    
    plot(xDatDS{sN},zDatDTDS{sN})
    xlabel("X (mm)")
    ylabel("Z (\mu m)")
    title("Detrended and downsampled"+newline+"profile scan: " + sN)
end
linkaxes(axes)
title(tl,"Track "+TrackID)
%}

%% draw a surface plot

% already have profiles in the x-z plane
% need to extrapolate them into the y-plane, as in the volume measurements

figure
hold on
% yvec = linspace(0,1); % (mm) y-values
yvec = 0:1; % (mm) y-values
for sN = 1:length(tD)
%     [Xmesh,Ymesh,Zmesh] = meshgrid(xDatDS{sN},yvec,zDatDTDS{sN});
    [Xmesh,Ymesh] = meshgrid(xDatDS{sN},yvec);
    Zmesh = [zDatDTDS{sN},zDatDTDS{sN}]';
    surf(Xmesh,Ymesh,Zmesh,"FaceAlpha",0.5,"EdgeColor","none")

    yvec = yvec + 1;
end
hold off
title("Track "+TrackID)

%% Relate MR to power data

checkPower = input("Check effect of power? (y/n): ","s"); % are we checking the power effect?

if checkPower == "n"
    error("Don't want to check the power I see"+newline)
end

%% read power csv
[filename,filepath] = uigetfile("*.csv"); % select csv file
fileLoc = filepath+""+filename; % need to use +""+ to convert filepath to string then concatenate to cell array to make a string array

rawDat = readmatrix(fileLoc); % read in the csv file

% structify
eD = table; % electrical data
eD.timeDat = rawDat(:,1); % Time data column vector
eD.VDat = rawDat(:,2); % Voltage data column vector
eD.IDat = rawDat(:,3); % Current data column vector
eD.PDat = eD.VDat.*eD.IDat; % Power data column vector

machTime = eD.timeDat(end);

%% section the electrical signal and relate it to the measured volumes
numScan = length(tD);
secLen = ceil(length(eD.IDat) / numScan);% length of the sections

secIDs = cell(1,numScan);
for sN = 1:numScan
    
    switch sN
        case numScan
            secIDs{sN} = secLen*(sN-1) +1 : length(eD.IDat);
        otherwise
            secIDs{sN} = secLen*(sN-1) +1 : secLen*sN;
    end
end

for sN = 1:numScan
    Iave(sN) = mean(eD.IDat(secIDs{sN}));
    Vave(sN) = mean(eD.VDat(secIDs{sN}));
    Pave(sN) = Iave(sN) * Vave(sN);

    % charge per section?
%     Qtrns(sN) = trapz(eD.timeDat(secIDs{sN}),eD.IDat(secIDs{sN}));
    Qtrns(sN) = Iave(sN) * machTime/numScan;
end
bD.Iave = Iave(:);
bD.Vave = Vave(:);
bD.Pave = Pave(:);

bD.Qtrns = Qtrns(:);
bD.ECE = massRem(:)./bD.Qtrns;
bD.currEff = bD.ECE/ECE;

% when plotting the effects, omit the first and last block values
figure
tl = tiledlayout("flow","TileSpacing","compact");

% plot effects of current on removed volume
nexttile
scatter(bD.Iave(2:numScan-1),bD.volmm3(2:numScan-1),"red","+")
xlabel("Current (A)")
ylabel("Volume removed (mm^3)")
grid on

% plot effects of volume on removed volume
nexttile
scatter(bD.Vave(2:numScan-1),bD.volmm3(2:numScan-1),"red","+")
xlabel("Voltage (V)")
ylabel("Volume removed (mm^3)")
grid on

% plot effects of power on removed volume
nexttile
scatter(bD.Pave(2:numScan-1),bD.volmm3(2:numScan-1),"red","+")
xlabel("Power (W)")
ylabel("Volume removed (mm^3)")
grid on


%% particular figures of interest

% for DEmod1 or track 6, effect of voltage is of interest
figure
scatter(bD.Vave(2:numScan-1),bD.volmm3(2:numScan-1),"red","+")
xlabel("Voltage (V)")
ylabel("Volume removed (mm^3)")
title("Effect of voltage on volume removed per section, Track " +TrackID)

grid on
xlim padded
ylim padded

% label the text, slightly shifted upwards by 1% of the overall y-range
hold on 
text(bD.Vave(2:numScan-1),bD.volmm3(2:numScan-1) + (range(bD.volmm3(2:numScan-1))*0.01),string(2:numScan-1))
hold off

% for DEmod3 or track 8, effect of current is of interest
figure
scatter(bD.Iave(2:numScan-1),bD.volmm3(2:numScan-1),"red","+")
xlabel("Current (A)")
ylabel("Volume removed (mm^3)")
title("Effect of current on volume removed per section, Track " +TrackID)

grid on
xlim padded
ylim padded

% label the text, slightly shifted upwards by 1% of the overall y-range
hold on 
text(bD.Iave(2:numScan-1),bD.volmm3(2:numScan-1) + (range(bD.volmm3(2:numScan-1))*0.01),string(2:numScan-1))
% text(bD.Iave(2:numScan-1),bD.volmm3(2:numScan-1),string(2:numScan-1))
hold off

% for DEmod3 or track 8, effect of current on current efficiency is of interest
figure
scatter(bD.Iave(2:numScan-1),bD.currEff(2:numScan-1),"red","+")
xlabel("Current (A)")
ylabel("Current efficiency")
title("Effect of current on current efficiency per section, Track " +TrackID)

grid on
xlim padded
ylim padded

% label the text, slightly shifted upwards by 1% of the overall y-range
hold on 
text(bD.Iave(2:numScan-1),bD.currEff(2:numScan-1) + (range(bD.currEff(2:numScan-1))*0.01),string(2:numScan-1))
% text(bD.Iave(2:numScan-1),bD.currEff(2:numScan-1),string(2:numScan-1))
hold off

