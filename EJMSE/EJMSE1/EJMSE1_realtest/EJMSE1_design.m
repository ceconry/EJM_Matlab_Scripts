clear; clc; close all; % resets Venv

% OFAT
% factStruct.name = ("Voltage"); % factor name
% factStruct.unit = ("V"); % factor units
% factStruct.min = 100; % lowest value
% factStruct.max = 300; % highest value
% factStruct.lvls = [100,200,300]; % list of factor levels

%% define factors
ndAvail = [0.0826,0.26,0.41,0.511,0.58,0.838,0.96,1.37,1.7]; % list of available nozzle diameters

flist(1).name = ("Nozzle diameter"); % factor name
flist(1).unit = ("mm"); % factor units
flist(1).min = ndAvail(6); % lowest value
flist(1).max = ndAvail(end); % highest value

% flist(2).name = ("Pump Power"); % factor name
% flist(2).unit = ("V"); % factor units
% flist(2).min = 1; % lowest value
% flist(2).max = 3; % highest value

flist(2).name = ("Flow rate"); % factor name
flist(2).unit = ("ml/min"); % factor units
flist(2).min = 900; % lowest value
flist(2).max = 1400; % highest value

flist(3).name = ("Voltage"); % factor name
flist(3).unit = ("V"); % factor units
flist(3).min = 100; % lowest value
flist(3).max = 300; % highest value

%% Generate DOE
numFac = 3;
ccdtype = ["circumscribed","inscribed","faced"];
dCC = ccdesign(numFac,'type',ccdtype(3)); % generate DOE

lvlLim = max(dCC,[],"all");
numExp = length(dCC); % number of experimental runs
numOrigin = numExp - nnz(any(dCC,2)); % number of origin points
randOrder = randperm(numExp); % randomly generate new order
dCCrand = dCC(randOrder,:); % randomised experimental order

dCCcat(1:8,:) = 1;
dCCcat(9:14,:) = 2;
dCCcat(15:24,:) = 0;
for i = 1:numExp
    switch dCCcat(i)
        case 1
            dCClbls(i,:) = "Full Factorial";
        case 2
            dCClbls(i,:) = "Axial point";
        case 0
            dCClbls(i,:) = "Origin point";
        otherwise
            error("Undefined category for dCCcat")
    end
end

dCCblock{1} = dCC(dCCcat==1,:);
dCCblock{2} = dCC(dCCcat==2,:);
dCCblock{3} = dCC(dCCcat==0,:);

for i = 1:3
    rngpermblock{i} = randperm(length(dCCblock{i}));
    dCCblockrand{i} = dCCblock{i}(rngpermblock{i},:);
end
% dCCblockrand = dCC;
% dCCblockrand(dCCcat==1,:) = dCCblock{1}(randperm(sum(dCCcat==1)),:);
% dCCblockrand(dCCcat==2,:) = dCCblock{2}(randperm(sum(dCCcat==2)),:);

% put lvl vals into dCC
dCCrescale = dCC./lvlLim;
dCCvals = dCCrescale;
for i = 1:3
    OPlvl = mean([flist(i).min,flist(i).max]);
    lvlRange = flist(i).max-flist(i).min;
    dCCvals(:,i) = dCCrescale(:,i).*(lvlRange/2) + OPlvl;
end

%% Find real nozzle diameters
ndTemp = dCCvals(:,1);
ndErr = abs(ndTemp(:)-ndAvail(:).'); % subtract ndAvail vals from each element in ndTemp
for i = 1:numExp
    [~,minIDnd(i)] = min(ndErr(i,:));
    ndMin(i) = ndErr(i,minIDnd(i)); % the min Err vals
%     ndTemp(i) = ndAvail(minIDnd(i)); % get the real nozzle diams
end
ndTemp = ndAvail(:,minIDnd); % get the real nozzle diams
dCCvals(:,1) = ndTemp(:);

% break up into randomised blocks
dCCvalsblock{1} = dCCvals(dCCcat==1,:);
dCCvalsblock{2} = dCCvals(dCCcat==2,:);
dCCvalsblock{3} = dCCvals(dCCcat==0,:);

for i = 1:3
    dCCvalsblockrand{i} = dCCvalsblock{i}(rngpermblock{i},:);
end

for i = 1:3
    facvals(:,i) = unique(dCCvals(:,i));
end

%% Estimate WGcrit

% XLNtesttbl = [0.838, 283;
%     0.838, 274;
%     0.96, 176;
%     0.96, 208.3];

% XLNtesttbl = [0.838, 283;
%     0.96, 245];

% XLNtesttbl = [0.838, 283;
%     0.96, 245;
%     1.37,116];

XLNtesttbl = [0.838, 283;
    0.96, 245;
    1.37,116
    1.7,137];

VstrengthMdl = polyfit(XLNtesttbl(:,1),XLNtesttbl(:,2),1); % breakdown strength (V/mm)

VstrengthPred(:,1) = polyval(VstrengthMdl,linspace(ndAvail(3),ndAvail(end)));

figure()
plot(linspace(ndAvail(3),ndAvail(end)),VstrengthPred')
grid on
xlabel("Nozzle diameter (mm)")
ylabel("Breakdown strength (V/mm)")
hold on
scatter(XLNtesttbl(:,1),XLNtesttbl(:,2))
hold off
% from graph it is evident that the breakdown strength does not hold a
% linear relationship with the nozzle diameter

VstrAvail = polyval(VstrengthMdl,ndAvail);
WGcritAvail = facvals(:,3)./VstrAvail; % WGcrit for each Vtarget
WGcritNorm = WGcritAvail./ndAvail;
WGcritTbl = table(ndAvail',WGcritAvail',WGcritNorm');
WGcritTbl.Properties.VariableNames = ["Nozzle internal diameter (mm)", "WGcrit (mm) for 100,200,300V","WGcrit/ND for 100,200,300V"];

ndPlot = linspace(ndAvail(3),ndAvail(end));
% ndPlot = linspace(0.5,1.1);
VstrPlot = polyval(VstrengthMdl,ndPlot);
WgcritPlot = facvals(:,3)./VstrPlot;
WgcrnormPlot = WgcritPlot./ndPlot;
% WgcrnormPlot = WgcritPlot./(ndPlot.^2*pi*0.25); 

figure()
plot(ndPlot,WgcrnormPlot(1,:))
grid on
xlabel("Nozzle diameter (mm)")
ylabel("Critical working gap ratio (WG/ND)")
hold on
plot(ndPlot,WgcrnormPlot(2,:))
plot(ndPlot,WgcrnormPlot(3,:))
hold off

%% Apply WG bounds

WGrange{1} = [0.4,1.0]; % WG range for Vmin
WGrange{2} = [0.6,2.0]; % WG range for Vmid
WGrange{3} = [1.0,3.0]; % WG range for Vmax

fullfacEx = fullfact([3,3]);

WGtbl(:,1) = facvals(fullfacEx(:,1),1);
WGtbl(:,2) = facvals(fullfacEx(:,2),3);

for i = 1:length(fullfacEx)
    WGtbl(i,3:4) = WGtbl(i,1)*WGrange{fullfacEx(i,2)};
end
% WGtbl 3rd col is WGmin (mm) and 4th col is WGmax(mm)

WGtbl = table(WGtbl(:,1),WGtbl(:,2),WGtbl(:,3),WGtbl(:,4));
WGtbl.Properties.VariableNames = ["Nozzle diameter (mm)", "Voltage (V)", "WGmin (mm)", "WGmax (mm)"];

% find array elements in nozzle diameter dCCvals that are closest to
% available nozzles https://uk.mathworks.com/matlabcentral/answers/637835-finding-elements-of-one-vector-that-are-closest-to-elements-of-another