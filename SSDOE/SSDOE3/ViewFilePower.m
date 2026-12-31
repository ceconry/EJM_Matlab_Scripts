clear;clc;close all;    % resets Matlab virtual environment

%% load data
% load data from .mat file
% load("TempVar.mat")
% tempData = CCData2;

% read data raw
% folderTarget = "CV2FF";
folderTarget = "PowerData\CC2FF";
tempData = struct;
tempData = readSSDOEIIIdata(folderTarget,tempData);
numFiles = length(tempData);

constVorC = "C";

%% plot the profiles

if constVorC == "C"
    colToPlot = 4; % column for power data current
elseif constVorC == "V"
    colToPlot = 3; % column for power data voltage
else
    error("Somehow constVorC is neither V or C")
end
    
exitMsg = "Type ""exit"" to end program: ";
figure('Name','power info');

for i = 1:numFiles
    
    yprofile = tempData(i).data(:,colToPlot);
    plot(yprofile)
    
    if constVorC == "C"
        ylabel('Current (A)');
    elseif constVorC == "V"
        ylabel('Voltage (V)');
    else
        error('constVorC has unexpected value');
    end
    
    profMsg = "Power data "+i;
    
    userMsg = input(profMsg+" --- "+exitMsg,'s');
    if userMsg~=""
        break
    end
    
    X = tempData(i).data(:,3:5);
    Vdat = X(:,1);
    Idat = X(:,2);
    Tdat = X(:,3);
    [E{i},P{i},Q{i},Iave{i}] = getEnergyAndPower(Vdat,Idat,Tdat,constVorC);
    
    sampleRate(i) = length(Tdat)/Tdat(end); % acquires file sample rate
    
    dIdat = diff(Idat); % get difference between I values
    stepID = [0;find(dIdat)]+1; % get the index of start of step
    IdatDS = Idat(stepID); % get the current downsampled to the step size
    
    dTdat = diff(Tdat); % get difference between T values
    TdatDS = diff(Tdat(stepID)); % get the time step beginnings
    avedtDatDS(i) = mean(TdatDS);
    effSampRate(i) = 1/avedtDatDS(i);
end

meanSampleRate = mean(sampleRate);

%% append split files for the CCFF power data
% the power data splits when it shouldn't for the CCFF data (noto typical)
isCCFF = true;

if isCCFF
    E{5} = [E{5},E{6}];
    E(6) = [];
    P{5} = [P{5},P{6}];
    P(6) = [];
    
    Q{5} = [Q{5},Q{6}];
    Q(6) = [];
    Iave{5} = [Iave{5},Iave{6}];
    Iave(6) = [];
end

%% Recompute energy transfer as per mm of track
% Consider that greater feed rate resulted in greater machining time due to
% accel times at either end of the track
getBetterE = true;

ToTperCol = [2,2,2,4,4,4,6,6,6]; % ToT per Col (only applies for SSODEIII)

if getBetterE
    for i = 1:length(P)
        for j = 1:length(P{i})
            tempPowDat = P{i}{j};
            if length(P{i}) == 1
                Epermm{i} = mean(tempPowDat)*ToTperCol(5);
            end
            Epermm{i}(j) = mean(tempPowDat)*ToTperCol(j);
        end
    end
end
% Values for Epermm look good, tracks with same ToT and constant current
% have the same energy transfer (with random error)

% Do the same for charge transfer

if constVorC == "C" && getBetterE
    for i = 1:length(Iave)
        for j = 1:length(Iave{i})
            tempIDat = Iave{i}(j);
            if length(Iave{i}) == 1 % must be the origin points then
                Qpermm{i} = tempIDat*ToTperCol(5);
            end
            Qpermm{i}(j) = tempIDat*ToTperCol(j);
        end
    end
end


