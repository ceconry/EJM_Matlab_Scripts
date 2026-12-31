clear; clc; close all; % resets Venv

% read in the cleaned csv data of the current and voltage from the power supply
% processes data and computes various electrical stats
    % meanI
    % meanV
    % meanP
% Plots the data

%% input nozzle data
nozzleID = 1.768; % by default
% nozzleID = input("Nozzle internal diameter (mm)?: "); % nozzle internal diameter in mm

nozzleAmm2 = 0.5*pi*(nozzleID/2)^2; % nozzle area in mm^2
nozzleAcm2 = 0.5*pi*(nozzleID/20)^2; % nozzle area in cm^2
nozzleAm2 = 0.5*pi*(nozzleID/2000)^2; % nozzle area in m^2

%% read csv data

[filename,filepath] = uigetfile("*.csv");
% rawDat = csvread(filename);
rawDat = readmatrix(filepath+"/"+filename);
rawDat(1,:) = []; % remove column titles

machTimeRaw = max(rawDat(:,1)); % total machining time

% first sample is erroneous?
% voltage sampled before current
% samplerate is low enough that the current is certainly not that constant
% voltage and current values may be out of synch and produce improbable wattage
% eliminating first roughly 10 "samples" should fix. (or one full real sample)
fullSample = 12;
rawDat(1:fullSample,:) = [];

% remove the last sample?
% useful for graphs, not for on-time
rawDat(end-fullSample:end,:) = [];


if width(rawDat)>3
    isRaw = true;
else
    isRaw = false;
end

numDat = height(rawDat);

if isRaw
    rawDat(:,1:2) = []; % eliminate date and time columns
    rawDat = rawDat(rawDat(:,2)~=0,:);
    numDat = height(rawDat);

    timeDat = zeros([numDat,1]);
    for i = 2:numDat
        timeDat(i) = timeDat(i-1) + rawDat(i,3)-rawDat(i-1,3);
    end

    rawDat = [timeDat,rawDat(:,1:2)];
end

timeDat = rawDat(:,1); % Time data column vector
VDat = rawDat(:,2); % Voltage data column vector
IDat = rawDat(:,3); % Current data column vector
PDat = VDat.*IDat; % Power data column vector

%% downsample the data
% get downsampled current
dIDat = diff(IDat); % current change (dI) values in Amps
stepID = [0;find(dIDat)]+1; % sample id for each step
IDatDS = IDat(stepID); % downsampled current, one value per step
%     medIDiff(i) = median(dIDat(dIDat~=0)); % median I diff
medIDiff = median(nonzeros(dIDat)); % median I diff

% get downsampled voltage? hard to tell as it is CV mode

% get downsampled time
timeDatDS = timeDat(stepID);
dtDat = diff(timeDat); % time change (dt) values in seconds
dtDatDS = diff(timeDat(stepID)); % time change (dt) values in seconds for downsampled signal

% get samplerate
sampleRate = numDat/timeDat(numDat); % sample rate (Hz)
sampleRateDS = median(1./dtDatDS);

% find current diff
dIDatDS = diff(IDatDS);
% IerrMed = median(dIDatDS); % already computed as medIDiff

%% compute responses
% get current density
JDatmm2 = IDat/nozzleAmm2; % Current density in A/mm^2
JDatcm2 = IDat/nozzleAcm2; % Current density in A/cm^2
JDatm2 = IDat/nozzleAm2; % Current density in A/m^2

% get peak values
IMax = max(IDat); % max current
Jmm2Max = max(JDatmm2); % max current density

% compute total charge transfer
aveI = mean(IDat); % average current
machTime = max(timeDat); % total machining time
% Qtrans = aveI*machTime; % Charge transfer in Coulombs
Qtransfer = trapz(timeDat,IDat); % Charge transfer in Coulombs
% use this instead of average current as the time steps are not all equal

% compute energy transfer
aveV = mean(VDat);
aveP = mean(PDat);
Pmax = max(PDat);
Etransfer = trapz(timeDat,PDat); % energy transfer in joules

% compute jet resistance
RDat = VDat./IDat; % jet resistance in Ohms

% Calculate errors based on datasheet values
Verr = VDat*(0.05/100) + 75/1000; % +/- error in V
Ierr = IDat*(0.1/100) + 15.6/1000; % +/- error in A
meanIerr = mean(Ierr); % mean error in A

IerrDS = Ierr(stepID) + medIDiff; % the downsampled current error

%% Graph figures

j = 1;

% figure(j)
% j=j+1;

figure
tl = tiledlayout("flow","TileSpacing","compact");

nexttile
plot(timeDat, VDat)
title("Voltage signal")
xlabel("Time (s)")
ylabel("Voltage (V)")
ylim padded

nexttile
plot(timeDat, IDat)
title("Current signal")
xlabel("Time (s)")
ylabel("Current (A)")
ylim padded

nexttile
plot(timeDat, PDat)
title("Power signal")
xlabel("Time (s)")
ylabel("Power (W)")
ylim padded

nexttile
plot(timeDat, RDat)
title("Jet resistance signal")
xlabel("Time (s)")
ylabel("Resistance (\Omega)")
ylim padded

%% get all the values of interest into a single struct

signalProperties.meanI = aveI;
signalProperties.stdI = std(IDat);
signalProperties.meanV = aveV;
signalProperties.stdV = std(VDat);
signalProperties.meanP = aveP;
signalProperties.Qtransfer = Qtransfer;
signalProperties.Etransfer = Etransfer;
signalProperties.machTime = machTime;
signalProperties.machTimeRaw = machTimeRaw;
signalProperties.sampleRate = sampleRate;
signalProperties.sampleRateDS = sampleRateDS;

%% Arc voltage
% isolate arc occurence by whenever the voltage dips below the mode
% get the mean voltage for each occurence

arcOccur = 1; % 1 if the current limit is only reached during arcing

if arcOccur
    VdiffThresh = 2; % (V) number of volts off of mode
    Vmode = mode(VDat);

    figure
    plot(timeDat, VDat)
    title("Voltage signal")
    xlabel("Time (s)")
    ylabel("Voltage (V)")
    ylim padded

    hold on
    yline(Vmode - VdiffThresh,":k", "Arc cutoff threshold")
    hold off
    

    arcId = find(VDat - Vmode <-5);
    arcIdJump = findchangepts(arcId);
    figure
    plot(arcId)
    % arcIdBrackets=[arcId(1),arcId(arcIdJump-1),arcId(arcIdJump),arcId(end)];
    arcIdBrackets=[1,arcIdJump-1,arcIdJump,length(arcId)];
    arcIdBrackets = sort(arcIdBrackets);
    hold on
    xline(arcIdBrackets,":k")
    hold off

    for i = 2:2:length(arcIdBrackets)
        currArcId = arcId(arcIdBrackets(i-1):arcIdBrackets(i));
        arcVave(round(i/2)) = mean(VDat(currArcId));
        arcVstd(round(i/2)) = std(VDat(currArcId));
        arcVstderr(round(i/2)) = arcVstd(round(i/2))/sqrt(length(VDat(currArcId)));
    end

end

%% Interpolate the downsampled spark current

interpSampleRate = 100;
% interpT = 0:1/interpSampleRate:timeDat(end);
interpT = 0:1/interpSampleRate:timeDat(stepID(end));
interpI = interp1(timeDat(stepID),IDatDS,interpT,'pchip');
interpI_spl = interp1(timeDat(stepID),IDatDS,interpT,'spline');
interpI_mak = interp1(timeDat(stepID),IDatDS,interpT,'makima');
interpI_fft = interpft(IDatDS,length(interpT));

% figure(j)
% j=j+1;
figure
scatter(timeDat(stepID), IDatDS, 10)
title("Downsampled and interpolated spark pass current")
xlabel("Time (s)")
ylabel("Current (A)")
hold on
plot(interpT, interpI)
plot(interpT, interpI_spl)
plot(interpT, interpI_mak)
plot(interpT, interpI_fft)
hold off
legend("datapoints","pchip","spline","makima","fft",'Location','best')

% pchip -> v. good
% makima -> v. good
% spline -> poor
% fft -> v. poor


% sparkT = input("Input time at which spark occurs using voltage drop (s): "); %spark onset time
% identThresh = 0.001; % threshold in seconds
% sparkID = find(abs(timeDat - sparkT) < identThresh);
% sparkID = 249; % 249 for first spark or 510 for second
% sparkI = IDat(sparkID); % current pre-spark
% sparkWG = WGDat(sparkID); % spark working gap in mm
% sparkWGalt = WGmeas(sparkID); % spark working gap in mm using the resistivity
% sparkDS = median(VDat{1})/sparkWG; % dielectric strength (V/mm)
% sparkDSalt = median(VDat{1})/sparkWGalt; % dielectric strength (V/mm)

%% Eliminate sparks

isSpark = isoutlier(IDatDS,'movmedian',length(IDatDS)/2);
isSpark(1) = 0; % in case first value is low
[~,IDsparkstart]=max(logical(isSpark),[],1);
IDatDSspark = IDatDS(isSpark);
timeDatspark = timeDatDS(isSpark);

IDatDSnospark = IDatDS(1:IDsparkstart-1);
timeDatnospark = timeDatDS(1:IDsparkstart-1);

hold on
scatter(timeDatspark, IDatDSspark, 50,'red', 'x')
hold off

%{
% figure(j)
% j=j+1;
figure
scatter(timeDatnospark, IDatDSnospark, 10)
title("Downsampled and interpolated spark pass current")
xlabel("Time (s)")
ylabel("Current (A)")
%}
%% Identify critical parameters

if ~isempty(IDatDSnospark)
    Icrit = IDatDSnospark(end); % (A) 
    IMax = max(IDatDSnospark); % (A)
else
    Icrit = IDatDS(end); % (A)
    IMax = max(IDatDS);
end
Jcrit = Icrit/nozzleAmm2; % (A/mm^2)

%% identify arc transition for constant I, lowering WG (DEmod4)

arcTransitionType = 2;

switch arcTransitionType

    case 1 % identify arc transition by change in slope

        figure 
        plot(timeDat, VDat)
        title("Voltage slope")
        xlabel("Time (s)")
        ylabel("Voltage (V)")
        
        % what is a lower bound on proportion of arcing to no arcing?
        arcProp = 0.3;
        noArcProp = 0.4;
        arcIDmin = 1:round(length(timeDat)*arcProp);
        noarcIDmin = length(timeDat)-round(length(timeDat)*noArcProp):length(timeDat);
        
        % just doing it by eye
        arcIDmin = round(length(timeDat)*0.1):round(length(timeDat)*0.4);
        noarcIDmin = round(length(timeDat)*0.5):round(length(timeDat)*0.7);
        
        VslopeArc = fitlm(timeDat(arcIDmin),VDat(arcIDmin));
        VslopeAD = fitlm(timeDat(noarcIDmin),VDat(noarcIDmin));
        YArcLine = predict(VslopeArc,[timeDat(1);timeDat(end)]);
        YADLine = predict(VslopeAD,[timeDat(1);timeDat(end)]);
        
        % x intersect is the ratio of y-intercept and slopes
        timearcEnd = (VslopeAD.Coefficients.Estimate(1)-VslopeArc.Coefficients.Estimate(1))/...
            (VslopeArc.Coefficients.Estimate(2)-VslopeAD.Coefficients.Estimate(2));
        timearcEndErr = ((VslopeAD.Coefficients.SE(1) + VslopeArc.Coefficients.SE(1))/...
            (VslopeAD.Coefficients.Estimate(1)-VslopeArc.Coefficients.Estimate(1))+...
            (VslopeAD.Coefficients.SE(2) + VslopeArc.Coefficients.SE(2))/...
            (VslopeArc.Coefficients.Estimate(2)-VslopeAD.Coefficients.Estimate(2)))*...
            timearcEnd;
        
        arcEndProp = timearcEnd/ timeDat(end);
        
        hold on 
        plot([timeDat(1);timeDat(end)],YArcLine,"--")
        plot([timeDat(1);timeDat(end)],YADLine,"--")
        xline(timearcEnd,"--k","Arc end = " + string(round(timearcEnd,2)) + "s")
        hold off
        
    case 2 % identify arc transition by distance above linear model
        
        smoothVDat = smoothdata(VDat,"gaussian","SmoothingFactor",0.03);

        figure 
        plot(timeDat, smoothVDat)
        title("Voltage slope")
        xlabel("Time (s)")
        ylabel("Voltage (V)")
        
        % train the linear model
        VmdlLin = fitlm(timeDat,smoothVDat);
        YrespLin = predict(VmdlLin,timeDat);
        
%         YaboveLine = find(VDat,VmdlLin.Residuals>0); % find id of V above the line
        [~,arcEndId] = max(table2array(VmdlLin.Residuals));
        arcEndId = arcEndId(1);
        timearcEnd = timeDat(arcEndId);
        
        hold on
        plot(timeDat,YrespLin,"--")
        xline(timearcEnd,"--k","Arc end = " + string(round(timearcEnd,2)) + "s")
%         stem(timearcEnd, smoothVDat(arcEndId),'LineStyle','--','Marker','x')
        scatter(timearcEnd, smoothVDat(arcEndId),100,"red",'Marker','x')
        hold off
        
    otherwise
        disp("Not getting the arc transition")
end
