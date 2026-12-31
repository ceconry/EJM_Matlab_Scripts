clear; clc; close all; % resets Venv

% simple script to generate a data summary and figures directly
% from the main datasheet

%% Read the main datasheet

readDatasheet = false;
savename = "datasummary.mat";

if readDatasheet
    currPath = pwd;
    datasheetName = "EJMSE3 datasheet.ods";
    fileLoc = currPath+"/"+datasheetName;

    sheetName = "Machining vals";
    rawTab = readtable(fileLoc,"ReadRowNames",true,"VariableNamingRule","preserve",...
        "Sheet",sheetName,"Range","1:28");
    sheetName = "Machining vals errors";
    rawTabErr = readtable(fileLoc,"ReadRowNames",true,"VariableNamingRule","preserve",...
        "Sheet",sheetName,"Range","1:28");

    % save the data into mat files

    save(savename,"rawTab","rawTabErr");
else
    load(savename);
end

%% Isolate process variables

% **List of process variables**
% 1-Mach time (s)
% 2-Mean voltage (V)
% 3-Mean current (A)
% 4-Charge transfer (C)
% 5-Mean power (W)
% 6-Energy transfer (J)
% 7-Mean WG (mm)
% 8-Mean conductivity (mS/cm)
% 9-Arc ratio

XvarId = [15,6,25,26,32,33,36,40,53];
XTab = rawTab(:,XvarId);

%% Isolate response variables

% **List of response variables**
% 1-Mass removed (g)
% 2-Ave MRR (g/s)
% 3-Current efficiency
% 4-Specific mass removal (g/C)
% 5-Mean removal depth (um)
% 6-Nozzle damage
% 7-Surface marring
% 8-Discharge
% 9-Ra (um)
% 10-Rq (um)
% 11-Rz (um)

YvarId = [18,19,31,28,24,45,47,54,41,42,43];
YTab = rawTab(:,YvarId);

% YTab = convertvars(YTab,[7,8],'logical');

%% Constant working gap no arc vs arc (no nzl dmg)

% labelled scatter plot
grooveIdWG = [13;14;17;19;20;24;25;26;27];
% grooveIdWG = [5;7;10;13;14;17;19;20;24;25;26;27]; % includes old pump grooves
% grooveId = [5;7;10;11;12;13;14;17;19;20;24;25;26;27]; % includes ADmod1+FP

% scatter arc vs mass per unit charge
figure
xid = 9; % arc ratio
yid = 4; % ave M/Q
% scatter(XTab.(xid),YTab.(yid),"+");
xplot = table2array(XTab(grooveIdWG,xid));
yplot = table2array(YTab(grooveIdWG,yid));
scatter(xplot,yplot,"+");
xlabel(XTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))
axis padded

hold on
text(xplot, yplot + (range(yplot)*0.01), XTab.Properties.RowNames(grooveIdWG),"FontSize",7)
hold off

% bar chart with error bars
% https://uk.mathworks.com/matlabcentral/answers/496289-error-bars-in-bar-plot-with-categories?s_tid=ta_ans_results

% bar chart (+error bars) arc vs mass per unit charge
figure
xBar = [0,1];
yBarMean = [mean(yplot(xplot==xBar(1))),mean(yplot(xplot==xBar(2)))];
bar(xBar,yBarMean)
xlabel(XTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))

yBarSTD = [std(yplot(xplot==xBar(1))),std(yplot(xplot==xBar(2)))];
hold on
errorbar(xBar,yBarMean,yBarSTD,'.r')
hold off

%% Surface discharge effects vs mass/charge

% scatter surface marring vs mass per unit charge
figure
xid = 7; % Surf marr?
yid = 4; % ave M/Q
% scatter(XTab.(xid),YTab.(yid),"+");
xplot = table2array(YTab(grooveIdWG,xid));
yplot = table2array(YTab(grooveIdWG,yid));
scatter(xplot,yplot,"+");
xlabel(YTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))
axis padded

hold on
text(xplot, yplot + (range(yplot)*0.01), YTab.Properties.RowNames(grooveIdWG),"FontSize",7)
hold off

% bar chart (+error) surface marring vs mass per unit charge
figure
xBar = [0,1];
yBarMean = [mean(yplot(xplot==xBar(1))),mean(yplot(xplot==xBar(2)))];
bar(xBar,yBarMean)
xlabel(YTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))

yBarSTD = [std(yplot(xplot==xBar(1))),std(yplot(xplot==xBar(2)))];
hold on
errorbar(xBar,yBarMean,yBarSTD,'.r')
hold off

%% WG vs M/Q

% scatter WG vs mass per unit charge
figure
xid = 7; % ave WG
yid = 4; % ave M/Q
zid = 8; % discharge type
errid = 24;

xplot = table2array(XTab(grooveIdWG,xid));
yplot = table2array(YTab(grooveIdWG,yid));
zplot = table2array(YTab(grooveIdWG,zid));
errplot = table2array(rawTabErr(grooveIdWG,errid));
[zunique,~,ic] = unique(zplot);
markerOrder = {'^' ; 'v' ; 'x' ; '<' ; '>' ; 'o' ; 'square'};
% markerOrder = {'A' ; 'G' ; 'N'};
markerPlot = cell2mat(markerOrder(ic)); % convert to char array (not necessary)
% markerPlot = string(markerOrder(ic)); % convert to string array (not necessary)

% scatter(xplot,yplot,'+');
% text(xplot, yplot, markerPlot,'Interpreter','none')
% gscatter(xplot,yplot,markerPlot,'Interpreter','none')
gscatter(xplot,yplot,zplot,'rgb','^vx')
xlabel(XTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))
axis padded

hold on
text(xplot + (range(xplot)*0.01), yplot + (range(yplot)*0.01), XTab.Properties.RowNames(grooveIdWG),"FontSize",7,'Interpreter','none')
% errorbar(xplot,yplot,errplot,'.k')
errorbar(xplot,yplot,errplot,Color = 'k',LineStyle='none',DisplayName='Error bars')
hold off

%% power vs M/Q

% scatter WG vs mass per unit charge
figure
xid = 5; % ave power
yid = 4; % ave M/Q
zid = 8; % discharge type
errid = 24;

xplot = table2array(XTab(grooveIdWG,xid));
yplot = table2array(YTab(grooveIdWG,yid));
zplot = table2array(YTab(grooveIdWG,zid));
errplot = table2array(rawTabErr(grooveIdWG,errid));
[zunique,~,ic] = unique(zplot);
markerOrder = {'^' ; 'v' ; 'x' ; '<' ; '>' ; 'o' ; 'square'};
% markerOrder = {'A' ; 'G' ; 'N'};
markerPlot = cell2mat(markerOrder(ic)); % convert to char array (not necessary)

gscatter(xplot,yplot,zplot,'rgb','^vx')
xlabel(XTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))
axis padded

hold on
text(xplot + (range(xplot)*0.01), yplot + (range(yplot)*0.01), XTab.Properties.RowNames(grooveIdWG),"FontSize",7,'Interpreter','none')
errorbar(xplot,yplot,errplot,Color = 'k',LineStyle='none',DisplayName='Error bars')
hold off

%% wg vs power

grooveId = [13;14;17;19;20;24;25;26;27]; % constant WG, new pump
% grooveId = [5;7;10;11;12;13;14;17;19;20;24;25;26;27]; % includes ADmod1+FP

% scatter Working Gap vs power
figure
xid = 7; % WG
yid = 5; % Power
zid = 8; % discharge type

xplot = table2array(XTab(grooveId,xid));
yplot = table2array(XTab(grooveId,yid));
zplot = table2array(YTab(grooveId,zid));

gscatter(xplot,yplot,zplot,'rgb','^vx')
xlabel(XTab.Properties.VariableNames(xid))
ylabel(XTab.Properties.VariableNames(yid))
axis padded

hold on
text(xplot, yplot + (range(yplot)*0.01), XTab.Properties.RowNames(grooveId),"FontSize",7)
hold off

%% Mass vs machined depth

% MRR vs depth scatter plot (just constant WG no nzl dmg grooves)
figure
xid = 2;
yid = 5;
% scatter(XTab.(xid),YTab.(yid),"+");
xplot = table2array(YTab(grooveIdWG,xid));
yplot = table2array(YTab(grooveIdWG,yid));

xerrid = 11;
yerrid = 19;
xerrplot = table2array(rawTabErr(grooveIdWG,xerrid));
yerrplot = table2array(rawTabErr(grooveIdWG,yerrid));

scatter(xplot,yplot,15,"o"); % 36 is default size
xlabel(YTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))
axis padded

hold on
% text(xplot + (range(xplot)*0.01), yplot + (range(yplot)*0.01), XTab.Properties.RowNames(grooveIdWG),"FontSize",7,'Interpreter','none')
text(xplot + (range(xplot)*0.02), yplot + (range(yplot)*0.02), string(table2array(XTab(grooveIdWG,7)))+"mm","FontSize",7,'Interpreter','none')

tempLinMdl = fitlm(xplot,yplot,"Intercept",false);
% plot([0,max(xplot)],[0,predict(tempLinMdl,max(xplot))],"--")
plot([min(xplot),max(xplot)],[predict(tempLinMdl,min(xplot)),predict(tempLinMdl,max(xplot))],"--")

errorbar(xplot,yplot,yerrplot,yerrplot,xerrplot,xerrplot,Color = 'k',LineStyle='none',...
    CapSize=3,LineWidth=0.3,DisplayName='Error bars')
hold off

%{
% MRR vs depth scatter plot (all grooves)
grooveId = 1:height(YTab);

figure
xid = 2;
yid = 5;
% scatter(XTab.(xid),YTab.(yid),"+");
xplot = table2array(YTab(grooveId,xid));
yplot = table2array(YTab(grooveId,yid));

xerrid = 11;
yerrid = 19;
xerrplot = table2array(rawTabErr(grooveId,xerrid));
yerrplot = table2array(rawTabErr(grooveId,yerrid));

scatter(xplot,yplot,15,"o"); % 36 is default size
xlabel(YTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))
axis padded
hold on
text(xplot + (range(xplot)*0.01), yplot + (range(yplot)*0.01), XTab.Properties.RowNames(grooveId),"FontSize",7,'Interpreter','none')

% plot line
tempLinMdl = fitlm(xplot,yplot,"Intercept",false);
plot([0,max(xplot)],[0,predict(tempLinMdl,max(xplot))],"--")

% plot errorbars
errorbar(xplot,yplot,yerrplot,yerrplot,xerrplot,xerrplot,Color = 'k',LineStyle='none',...
    CapSize=3,LineWidth=0.3,DisplayName='Error bars')
hold off
%}

%% Roughness

grooveIdSR = [13;14;17;19;20;24;25;26;27]; % the arc grooves

% *****want to compare the roughness to the working gap used*****

%{
figure
tiledlayout('flow','TileSpacing','Compact');

% scatter Working Gap vs Roughness
xid = 7; % WG
rid = 9; % Roughness
for i = 1:3
    nexttile
    yid = rid+i-1;
    xplot = table2array(XTab(grooveIdSR,xid));
    yplot = table2array(YTab(grooveIdSR,yid));
    scatter(xplot,yplot,"+");
    xlabel(XTab.Properties.VariableNames(xid))
    ylabel(YTab.Properties.VariableNames(yid))
    axis padded

    hold on
    text(xplot, yplot + (range(yplot)*0.01), YTab.Properties.RowNames(grooveIdSR),"FontSize",7)
    hold off
end
%}

% plot with errorbars as well as colours
% scatter Working Gap vs Roughness
figure
tiledlayout('flow','TileSpacing','Compact');
xid = 7; % WG
rid = 9; % Roughness
zid = 8; % discharge type
temperrid = 32;
markerOrder = {'^' ; 'v' ; 'x' ; '<' ; '>' ; 'o' ; 'square'};

for i = 1:3
    nexttile

    % load the data
    yid = rid+i-1;
    errid = temperrid+i-1;
    xplot = table2array(XTab(grooveIdSR,xid));
    yplot = table2array(YTab(grooveIdSR,yid));
    zplot = table2array(YTab(grooveIdSR,zid));
    errplot = table2array(rawTabErr(grooveIdSR,errid));
    [zunique,~,ic] = unique(zplot);

    % plot the data
    gscatter(xplot,yplot,zplot,'rgb','^vx')
    xlabel(XTab.Properties.VariableNames(xid))
    ylabel(YTab.Properties.VariableNames(yid))
    axis padded

    hold on
    % label datapoints
    text(xplot, yplot + (range(yplot)*0.01), YTab.Properties.RowNames(grooveIdSR),"FontSize",7)
    % draw errorbars
    errorbar(xplot,yplot,errplot,Color = 'k',LineStyle='none',DisplayName='Error bars')
    hold off
end


% *****scatter mean power vs Roughness*****
figure
tiledlayout('flow','TileSpacing','Compact');
xid = 5; % power
rid = 9; % Roughness
zid = 8; % discharge type
temperrid = 32;
markerOrder = {'^' ; 'v' ; 'x' ; '<' ; '>' ; 'o' ; 'square'};

for i = 1:3
    nexttile

    % load the data
    yid = rid+i-1;
    errid = temperrid+i-1;
    xplot = table2array(XTab(grooveIdSR,xid));
    yplot = table2array(YTab(grooveIdSR,yid));
    zplot = table2array(YTab(grooveIdSR,zid));
    errplot = table2array(rawTabErr(grooveIdSR,errid));
    [zunique,~,ic] = unique(zplot);

    % plot the data
    gscatter(xplot,yplot,zplot,'rgb','^vx')
    xlabel(XTab.Properties.VariableNames(xid))
    ylabel(YTab.Properties.VariableNames(yid))
    axis padded

    hold on
    % label datapoints
    text(xplot, yplot + (range(yplot)*0.01), YTab.Properties.RowNames(grooveIdSR),"FontSize",7)
    % draw errorbars
    errorbar(xplot,yplot,errplot,Color = 'k',LineStyle='none',DisplayName='Error bars')
    hold off
end

% *****bar chart (+error) surface marring vs roughness*****

xid = 7; % Discharge
rid = 9; % Roughness
xBar = [0,1];

figure
tiledlayout('flow','TileSpacing','Compact');

for i =1:3
    nexttile

    % load the data
    yid = rid+i-1;
    xplot = table2array(YTab(grooveIdSR,xid));
    yplot = table2array(YTab(grooveIdSR,yid));
    yBarMean = [mean(yplot(xplot==xBar(1))),mean(yplot(xplot==xBar(2)))];
    bar(xBar,yBarMean)
    xlabel(YTab.Properties.VariableNames(xid))
    ylabel(YTab.Properties.VariableNames(yid))

    yBarSTD = [std(yplot(xplot==xBar(1))),std(yplot(xplot==xBar(2)))];
    hold on
    errorbar(xBar,yBarMean,yBarSTD,'.r')
    hold off
end

% *****scatter M/Q vs Roughness*****
figure
tiledlayout('flow','TileSpacing','Compact');
xid = 4; % M/Q
rid = 9; % Roughness
zid = 8; % discharge type
temperrid = 32;
errxid = 24;
markerOrder = {'^' ; 'v' ; 'x' ; '<' ; '>' ; 'o' ; 'square'};

for i = 1:3
    nexttile

    % load the data
    yid = rid+i-1;
    erryid = temperrid+i-1;
    xplot = table2array(YTab(grooveIdSR,xid));
    yplot = table2array(YTab(grooveIdSR,yid));
    zplot = table2array(YTab(grooveIdSR,zid));
    errxplot = table2array(rawTabErr(grooveIdSR,errxid));
    erryplot = table2array(rawTabErr(grooveIdSR,erryid));
    [zunique,~,ic] = unique(zplot);

    % plot the data
    gscatter(xplot,yplot,zplot,'rgb','^vx')
    xlabel(YTab.Properties.VariableNames(xid))
    ylabel(YTab.Properties.VariableNames(yid))
    axis padded

    hold on
    % label datapoints
    text(xplot, yplot + (range(yplot)*0.01), YTab.Properties.RowNames(grooveIdSR),"FontSize",7)
    % draw errorbars
    % errorbar(xplot,yplot,errplot,Color = 'k',LineStyle='none',DisplayName='Error bars')
    errorbar(xplot,yplot,erryplot,erryplot,errxplot,errxplot,Color = 'k',LineStyle='none',DisplayName='Error bars')
    hold off
end

%% Rz only

grooveIdSR = [13;14;17;19;20;24;25;26;27]; % the arc grooves


% scatter Working Gap vs Roughness
figure
xid = 7; % WG
rid = 9; % Roughness
zid = 8; % discharge type
temperrid = 32;
markerOrder = {'^' ; 'v' ; 'x' ; '<' ; '>' ; 'o' ; 'square'};

% load the data
yid = rid+2;
errid = temperrid+2;
xplot = table2array(XTab(grooveIdSR,xid));
yplot = table2array(YTab(grooveIdSR,yid));
zplot = table2array(YTab(grooveIdSR,zid));
errplot = table2array(rawTabErr(grooveIdSR,errid));
[zunique,~,ic] = unique(zplot);

% plot the data
gscatter(xplot,yplot,zplot,'rgb','^vx')
xlabel(XTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))
axis padded

hold on
% label datapoints
text(xplot, yplot + (range(yplot)*0.01), YTab.Properties.RowNames(grooveIdSR),"FontSize",7)
% draw errorbars
errorbar(xplot,yplot,errplot,Color = 'k',LineStyle='none',DisplayName='Error bars')
hold off


% *****scatter mean power vs Roughness*****
figure
xid = 5; % power
rid = 9; % Roughness
zid = 8; % discharge type
temperrid = 32;
markerOrder = {'^' ; 'v' ; 'x' ; '<' ; '>' ; 'o' ; 'square'};

% load the data
yid = rid+2;
errid = temperrid+2;
xplot = table2array(XTab(grooveIdSR,xid));
yplot = table2array(YTab(grooveIdSR,yid));
zplot = table2array(YTab(grooveIdSR,zid));
errplot = table2array(rawTabErr(grooveIdSR,errid));
[zunique,~,ic] = unique(zplot);

% plot the data
gscatter(xplot,yplot,zplot,'rgb','^vx')
xlabel(XTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))
axis padded

hold on
% label datapoints
text(xplot, yplot + (range(yplot)*0.01), YTab.Properties.RowNames(grooveIdSR),"FontSize",7)
% draw errorbars
errorbar(xplot,yplot,errplot,Color = 'k',LineStyle='none',DisplayName='Error bars')
hold off

% *****bar chart (+error) surface marring vs roughness*****

xid = 7; % Discharge
rid = 9; % Roughness
xBar = [0,1];

figure

% load the data
yid = rid+2;
xplot = table2array(YTab(grooveIdSR,xid));
yplot = table2array(YTab(grooveIdSR,yid));
yBarMean = [mean(yplot(xplot==xBar(1))),mean(yplot(xplot==xBar(2)))];
bar(xBar,yBarMean)
xlabel(YTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))

yBarSTD = [std(yplot(xplot==xBar(1))),std(yplot(xplot==xBar(2)))];
hold on
errorbar(xBar,yBarMean,yBarSTD,'.r')
hold off

% *****scatter M/Q vs Roughness*****
figure
xid = 4; % M/Q
rid = 9; % Roughness
zid = 8; % discharge type
temperrid = 32;
errxid = 24;
markerOrder = {'^' ; 'v' ; 'x' ; '<' ; '>' ; 'o' ; 'square'};

% load the data
yid = rid+2;
erryid = temperrid+2;
xplot = table2array(YTab(grooveIdSR,xid));
yplot = table2array(YTab(grooveIdSR,yid));
zplot = table2array(YTab(grooveIdSR,zid));
errxplot = table2array(rawTabErr(grooveIdSR,errxid));
erryplot = table2array(rawTabErr(grooveIdSR,erryid));
[zunique,~,ic] = unique(zplot);

% plot the data
gscatter(xplot,yplot,zplot,'rgb','^vx')
xlabel(YTab.Properties.VariableNames(xid))
ylabel(YTab.Properties.VariableNames(yid))
axis padded

hold on
% label datapoints
text(xplot, yplot + (range(yplot)*0.01), YTab.Properties.RowNames(grooveIdSR),"FontSize",7)
% draw errorbars
% errorbar(xplot,yplot,errplot,Color = 'k',LineStyle='none',DisplayName='Error bars')
errorbar(xplot,yplot,erryplot,erryplot,errxplot,errxplot,Color = 'k',LineStyle='none',DisplayName='Error bars')
hold off

%% Read all of the profiles

load(currPath+"\ConfocalScansLP\processedPL.mat")
% loads savePL

%% Plot ADmod1

grooveId = [5;10;19;20];

Lscan = 22; % length of the scan in mm
depthCutoff = -5; % (microns) the depth at which we consider the groove as having started
trackLength = 15; % (mm) the length of the the toolpath

% markerStyleOrder = {'^' ; 'v' ; '<' ; '>' ; 'o' ; '+' ; 'x' ; '*'};
markerStyleOrder = {'o' ; '+' ; 'x' ; '*'; 'square'; 'diamond'};

figure
hold on
for i = 1:length(grooveId)
    profileL = savePL(grooveId(i)).zDat_um;

    xDx = Lscan/(length(profileL)-1); % gap between the scans
    xDat=[];
    xDat(:,1) = 0:xDx:Lscan; % x position of scans

    % isolate and centre on groove. Doesn't work for one of the profiles
    profileGrooveId = find(profileL<depthCutoff);
    profileLGroove = profileL(profileGrooveId(1):profileGrooveId(end));
    profileGrooveMidId = round(mean(profileGrooveId(1):profileGrooveId(end)));
    trackLengthId = round(trackLength/xDx); % the length of the toolpath in id
    profileTrackStartId = profileGrooveMidId - round(trackLengthId/2);
    xDat = xDat - xDx*profileTrackStartId;

    plot(xDat,profileL,Marker=markerStyleOrder(i),MarkerSize=5,MarkerIndices=1:round(length(profileL)/20):length(profileL));

end
xlabel("X (mm)")
ylabel("Z (\mu m)")

% lineStyleOrder = {'--' ; ':' ; '-.'};
lineStyleOrder = {'--' ; '-' ; '-.'};
colorOrder = linspecer(6);
% set(gca(),'LineStyleOrder',lineStyleOrder,'ColorOrder',colorOrder,'NextPlot','replacechildren')
set(gca(),'ColorOrder',colorOrder,'NextPlot','replacechildren')
xline(0,":k")
xline(trackLength,":k")
legend(rawTab.Properties.RowNames(grooveId),"Location","north")
hold off

%% Plot DEmod2

grooveId = [7;13;14;17;24;25;26;27];

Lscan = 22; % length of the scan in mm
depthCutoff = -5; % (microns) the depth at which we consider the groove as having started
trackLength = 15; % (mm) the length of the the toolpath

% markerStyleOrder = {'o' ; '+' ; 'x' ; '*'};
% markerStyleOrder = {'^' ; 'v' ; '<' ; '>' ; 'o' ; '+' ; 'x' ; '*'};
markerStyleOrder = {'o' ; '+' ; 'x' ; '*'; 'square'; 'diamond'; 'pentagram'; 'hexagram'};

figure
hold on
for i = 1:length(grooveId)
    profileL = savePL(grooveId(i)).zDat_um;

    xDx = Lscan/(length(profileL)-1); % gap between the scans
    xDat=[];
    xDat(:,1) = 0:xDx:Lscan; % x position of scans

    % isolate groove id
    profileGrooveId = find(profileL<depthCutoff); % all datapoints below depthCutoff
    profileGrooveIdDiff = diff(profileGrooveId);
    profileGrooveIdDiffDiscrep = find(profileGrooveIdDiff~=1);
    if profileGrooveIdDiffDiscrep
        profileGrooveIdDiffDiscrep = [0;profileGrooveIdDiffDiscrep;length(profileGrooveId)];
        profileGrooveIdDiffDiscrepDiff = diff(profileGrooveIdDiffDiscrep);
        for j = 1:length(profileGrooveIdDiffDiscrepDiff)
            profileGrooveIdTemp{j} = profileGrooveIdDiffDiscrep(j)+1:profileGrooveIdDiffDiscrep(j+1);
        end
        [~,profileGrooveIdTempLongest] = max(profileGrooveIdDiffDiscrepDiff);
        profileGrooveId = profileGrooveId(cell2mat(profileGrooveIdTemp(profileGrooveIdTempLongest)));
    end

    % use isolated groove id
    % profileLGroove = profileL(profileGrooveId(1):profileGrooveId(end));
    profileLGroove = profileL(profileGrooveId);

    % start centreing the groove
    profileGrooveMidId = round(mean(profileGrooveId(1):profileGrooveId(end)));
    trackLengthId = round(trackLength/xDx); % the length of the toolpath in id
    profileTrackStartId = profileGrooveMidId - round(trackLengthId/2); % shift half the length of toolpath from centre
    xDat = xDat - xDx*profileTrackStartId; % position data beginning from x0

    plot(xDat,profileL,Marker=markerStyleOrder(i),MarkerSize=5,MarkerIndices=1:round(length(profileL)/20):length(profileL));
end
xlabel("X (mm)")
ylabel("Z (\mu m)")

% lineStyleOrder = {'--' ; ':' ; '-.'};
lineStyleOrder = {'--' ; '-' ; '-.'};
colorOrder = linspecer(8,'qualitative');
% set(gca(),'LineStyleOrder',lineStyleOrder,'ColorOrder',colorOrder,'NextPlot','replacechildren')
set(gca(),'ColorOrder',colorOrder,'NextPlot','replacechildren')
xline(0,":k")
xline(trackLength,":k")
legend(rawTab.Properties.RowNames(grooveId),"Location","north","Interpreter","none")

hold off

%% Plot lowering WG arc grooves

grooveId = [15;16;18;21;22;23];

Lscan = 22; % length of the scan in mm
depthCutoff = -5; % (microns) the depth at which we consider the groove as having started
trackLength = 15; % (mm) the length of the the toolpath

% markerStyleOrder = {'o' ; '+' ; 'x' ; '*'};
% markerStyleOrder = {'^' ; 'v' ; '<' ; '>' ; 'o' ; '+' ; 'x' ; '*'};
markerStyleOrder = {'o' ; '+' ; 'x' ; '*'; 'square'; 'diamond'};

figure
hold on
for i = 1:length(grooveId)
    profileL = savePL(grooveId(i)).zDat_um;

    xDx = Lscan/(length(profileL)-1); % gap between the scans
    xDat=[];
    xDat(:,1) = 0:xDx:Lscan; % x position of scans

    % isolate groove id
    profileGrooveId = find(profileL<depthCutoff); % all datapoints below depthCutoff
    profileGrooveIdDiff = diff(profileGrooveId);
    profileGrooveIdDiffDiscrep = find(profileGrooveIdDiff~=1);
    if profileGrooveIdDiffDiscrep
        profileGrooveIdDiffDiscrep = [0;profileGrooveIdDiffDiscrep;length(profileGrooveId)];
        profileGrooveIdDiffDiscrepDiff = diff(profileGrooveIdDiffDiscrep);
        for j = 1:length(profileGrooveIdDiffDiscrepDiff)
            profileGrooveIdTemp{j} = profileGrooveIdDiffDiscrep(j)+1:profileGrooveIdDiffDiscrep(j+1);
        end
        [~,profileGrooveIdTempLongest] = max(profileGrooveIdDiffDiscrepDiff);
        profileGrooveId = profileGrooveId(cell2mat(profileGrooveIdTemp(profileGrooveIdTempLongest)));
    end

    % use isolated groove id
    % profileLGroove = profileL(profileGrooveId(1):profileGrooveId(end));
    profileLGroove = profileL(profileGrooveId);

    % start centreing the groove
    profileGrooveMidId = round(mean(profileGrooveId(1):profileGrooveId(end)));
    trackLengthId = round(trackLength/xDx); % the length of the toolpath in id
    profileTrackStartId = profileGrooveMidId - round(trackLengthId/2); % shift half the length of toolpath from centre
    xDat = xDat - xDx*profileTrackStartId; % position data beginning from x0

    plot(xDat,profileL,Marker=markerStyleOrder(i),MarkerSize=5,MarkerIndices=1:round(length(profileL)/20):length(profileL));
end
xlabel("X (mm)")
ylabel("Z (\mu m)")

% lineStyleOrder = {'--' ; ':' ; '-.'};
lineStyleOrder = {'--' ; '-' ; '-.'};
colorOrder = linspecer(8,'qualitative');
% set(gca(),'LineStyleOrder',lineStyleOrder,'ColorOrder',colorOrder,'NextPlot','replacechildren')
set(gca(),'ColorOrder',colorOrder,'NextPlot','replacechildren')
legend(rawTab.Properties.RowNames(grooveId),"Location","north","Interpreter","none")

hold off

%% Plot all of the constant WG and current groove profiles against eachother
% omit the old pump ones as well

Lscan = 22; % length of the scan in mm
depthCutoff = -5; % (microns) the depth at which we consider the groove as having started
trackLength = 15; % (mm) the length of the the toolpath

figure
hold on
for i = 1:length(grooveIdWG)
    profileL = savePL(grooveIdWG(i)).zDat_um;

    xDx = Lscan/(length(profileL)-1); % gap between the scans
    xDat=[];
    xDat(:,1) = 0:xDx:Lscan; % x position of scans

    % isolate and centre on groove. Doesn't work for one of the profiles
    profileGrooveId = find(profileL<depthCutoff);
    profileLGroove = profileL(profileGrooveId(1):profileGrooveId(end));
    profileGrooveMidId = round(mean(profileGrooveId(1):profileGrooveId(end)));
    trackLengthId = round(trackLength/xDx); % the length of the toolpath in id
    profileTrackStartId = profileGrooveMidId - round(trackLengthId/2);
    xDat = xDat - xDx*profileTrackStartId;

    plot(xDat,profileL,'LineWidth',2);
end
xlabel("X (mm)")
ylabel("Z (\mu m)")

% lineStyleOrder = {'--' ; ':' ; '-.'};
lineStyleOrder = {'--' ; '-' ; '-.' ; ':' };
colorOrder = linspecer(6);
set(gca(),'LineStyleOrder',lineStyleOrder,'ColorOrder',colorOrder,'NextPlot','replacechildren')
legend(rawTab.Properties.RowNames(grooveIdWG),"Location","southeast")

hold off

%% Plot all of the DEmod4 grooves with minpoints

% isolating groove ends

grooveIdDEmod4 = [15,16,18];

Lscan = 22; % length of the scan in mm
depthCutoff = -5; % (microns) the depth at which we consider the groove as having started
trackLength = 15; % (mm) the length of the the toolpath

% get all of the value below the cutoff depth, this is the isolated groove

figure
hold on

% lineStyleOrder = {'--' ; ':' ; '-.'};
lineStyleOrder = {'-' ; '--' ; '-.'};
colorOrder = linspecer(6);

for i = 1:length(grooveIdDEmod4)
    profileL = savePL(grooveIdDEmod4(i)).zDat_um;
    profileL = smoothdata(profileL,"gaussian","SmoothingFactor",0.03);

    xDx = Lscan/(length(profileL)-1); % gap between the scans
    xDat=[];
    xDat(:,1) = 0:xDx:Lscan; % x position of scans

    profileGrooveId = find(profileL<depthCutoff);
    profileLGroove = profileL(profileGrooveId(1):profileGrooveId(end));
    profileGrooveMidId = round(mean(profileGrooveId(1):profileGrooveId(end)));
    trackLengthId = round(trackLength/xDx); % the length of the toolpath in id
    profileTrackStartId = profileGrooveMidId - round(trackLengthId/2);
    xDat = xDat - xDx*profileTrackStartId;

    [profileBottom, profileBottomId] = min(profileL);
    profileMin(i,1) = profileBottom;
    profileMin(i,2) = xDat(profileBottomId);

%     plot(xDat,profileL,'LineWidth',2);
    plot(xDat,profileL,'LineWidth',2,'LineStyle',lineStyleOrder(i),'Color',colorOrder(i,:));
end
xlabel("X (mm)")
ylabel("Z (\mu m)")

% set(gca(),'LineStyleOrder',lineStyleOrder,'ColorOrder',colorOrder,'LineStyleCyclingMethod','NextPlot','replacechildren')

grooveLeg = rawTab.Properties.RowNames(grooveIdDEmod4);
grooveLeg(4:10) = {""}; % get rid of all of the xlines from the legend (4:10 is arbitrarily larger than needed)

xline(xDat(profileTrackStartId),"--k","Toolpath start")
xline(xDat(profileTrackStartId+trackLengthId),"--k","Toolpath end")
for i = 1:length(grooveIdDEmod4)
    xline(profileMin(i,2),"--k","Min Point " + grooveLeg{i} + " @ x = " + string(round(profileMin(i,2),2)) + "mm",...
        'LineStyle',lineStyleOrder(i),'Color',colorOrder(i,:),'LineWidth',1)
end

legend(rawTab.Properties.RowNames(grooveIdDEmod4),"Location","southeast")

hold off

%% DEmod4a x0 analysis

% what machined depth is at x0 compared to the groove bottom?
% is distance from x0 to groove start and distance to groove bottom the same?

depthCutoff = -1;

figure
hold on
for i = 1:length(grooveIdDEmod4)
    profileL = savePL(grooveIdDEmod4(i)).zDat_um;

    xDx = Lscan/(length(profileL)-1); % gap between the scans
    xDat=[];
    xDat(:,1) = 0:xDx:Lscan; % x position of scans

    % isolate and centre on groove. Doesn't work for one of the profiles
    profileGrooveId = find(profileL<depthCutoff);
    profileLGroove = profileL(profileGrooveId(1):profileGrooveId(end));
    profileGrooveMidId = round(mean(profileGrooveId(1):profileGrooveId(end)));
    trackLengthId = round(trackLength/xDx); % the length of the toolpath in id
    profileTrackStartId = profileGrooveMidId - round(trackLengthId/2);
    xDat = xDat - xDx*profileTrackStartId;
    xGrooveStart = xDat(profileGrooveId(1));
    xGrooveBottom = abs(xGrooveStart);
    x0(i) = xGrooveBottom;

    plot(xDat,profileL,'LineWidth',2,'LineStyle',lineStyleOrder(i),'Color',colorOrder(i,:));
end
xlabel("X (mm)")
ylabel("Z (\mu m)")

xGrooveStart = 0-mean(x0);
xGrooveBottom = abs(xGrooveStart);

xline(xGrooveStart,"--g","Outer groove start","LabelVerticalAlignment","bottom")
xline(0,"--r","Toolpath start","LabelVerticalAlignment","bottom")
xline(xGrooveBottom,"--b","Inner groove start","LabelVerticalAlignment","bottom")

xline(trackLength + xGrooveStart,"--b","Inner groove end","LabelVerticalAlignment","bottom")
xline(trackLength,"--r","Toolpath end","LabelVerticalAlignment","bottom")
xline(trackLength + xGrooveBottom,"--g","Outer groove end","LabelVerticalAlignment","bottom")

% xlinVal = [xGrooveStart,0,xGrooveBottom,...
%     trackLength + xGrooveStart,trackLength,trackLength + xGrooveBottom];
% xlinLbl = {"Outer groove start","Toolpath start","Inner groove start",...
%     "Inner groove end","Toolpath end","Outer groove end"};
% xline(xlinVal,"--k",xlinLbl,"LabelVerticalAlignment","bottom")
% xline(xlinVal,"--k",xlinLbl,"LabelVerticalAlignment","bottom","Color",{"green","red","blue","blue","red","green"})

% legend(rawTab.Properties.RowNames(grooveIdDEmod4),"Location","southeast")
legend(rawTab.Properties.RowNames(grooveIdDEmod4),'Orientation','horizontal','Location','southoutside')

hold off

%% DEmod4 determine arc to glow transition

% load the data
DEmod4sheetName = "DEmod4 ArcToGlow";
DEmod4TransitionTab = readtable(fileLoc,"VariableNamingRule","preserve",...
    "Sheet",DEmod4sheetName,"Range","A:D");

% isolate the ids of all of the grooves

grooveDataSep = find(isnan(table2array(DEmod4TransitionTab(:,2)))); % find the NaN id (they acts as groove separators)
grooveDataSep = [grooveDataSep; height(DEmod4TransitionTab)+1];

DEmod4GrooveId{1} = 1:grooveDataSep(1)-1;
for i = 2:length(grooveDataSep)
    DEmod4GrooveId{i} = grooveDataSep(i-1)+1 : grooveDataSep(i)-1;
end

% save the relevant data into variables
DEmod4ArcToGlow = [];
for i = 1:length(grooveDataSep)
    DEmod4ArcToGlow(i).GrooveName = table2array(DEmod4TransitionTab(DEmod4GrooveId{i}(1),1));
    DEmod4ArcToGlow(i).QueriedTime = table2array(DEmod4TransitionTab(DEmod4GrooveId{i},3));
    DEmod4ArcToGlow(i).Arc = table2array(DEmod4TransitionTab(DEmod4GrooveId{i},4));
end

% plot the data
figure
tl = tiledlayout("flow","TileSpacing","compact");
for i = 1:length(grooveDataSep)
    axes(i) = nexttile;
    scatter(DEmod4ArcToGlow(i).QueriedTime,DEmod4ArcToGlow(i).Arc,25,"red","x")
    xlabel("Time (s)")
    ylabel("Arcing")
end
linkaxes(axes)

% Apply logistic model to the data

for i = 1:length(DEmod4ArcToGlow)
    % train model
    DE4ATGLogMdl{i} = fitmnr(DEmod4ArcToGlow(i).QueriedTime,DEmod4ArcToGlow(i).Arc);

    % use coeffs to find transition point
    coeffs = DE4ATGLogMdl{i}.Coefficients.Value;
    tATGthresh(i) = -coeffs(1) / coeffs(2); % the time of the threshold

    % use coeffs to get confidence interval
    probTarget = 0.05;
    tATGbound(1,i) = -(log(1/probTarget-1)+coeffs(1))/coeffs(2);
    probTarget = 0.95;
    tATGbound(2,i) = -(log(1/probTarget-1)+coeffs(1))/coeffs(2);

    tATGthreshErr(i) = mean([abs(tATGbound(1,i)-tATGthresh(i)),abs(tATGbound(2,i)-tATGthresh(i))]);

    % use SE of the coeffs to get the error
    % coeffsErr = DE4ATGLogMdl{i}.Coefficients.SE;
    % tATGthreshErr(i) = (abs(coeffsErr(1)/coeffs(1)) + abs(coeffsErr(2)/coeffs(2)))*tATGthresh(i);
    % tATGthreshErr(i) = sqrt((coeffsErr(1)/coeffs(1))^2 + (coeffsErr(2)/coeffs(2))^2)*tATGthresh(i);
    % ciMDL{i} = coefCI(DE4ATGLogMdl{i}); % 95% confidence interval for coefficients
    % plotSlice(DE4ATGLogMdl{i})
end


%% Load DEmod4 response data (transitions)

DEmod4sheetName = "DEmod4 arcstop";
DEmod4Tab = readtable(fileLoc,"ReadRowNames",true,"VariableNamingRule","preserve",...
    "Sheet",DEmod4sheetName,"Range","1:4");

DEmod4ThreshId = [13,14,20,22,25,26,31,32,37,38];
DEmod4ThreshTab = DEmod4Tab(:,DEmod4ThreshId);

DEmod4WGId = 47:56;
DEmod4WGTab = DEmod4Tab(:,DEmod4WGId);

%% DEmod4 plot thresholds

markerOrder = {'x' ; '^' ; '<' ; '>' ; 'v' ; 'o' ; 'square'};

figure
hold on

for i = 1:2:length(DEmod4ThreshId)
%     for j = 1:height(DEmod4ThreshTab)
%         errorbar(table2array(DEmod4ThreshTab(i,j)),table2array(DEmod4ThreshTab(i+1,j)));
%     end
    % errorbar(table2array(DEmod4ThreshTab(1:height(DEmod4ThreshTab),i)),table2array(DEmod4ThreshTab(1:height(DEmod4ThreshTab),i+1)),'vertical','LineStyle',lineStyleOrder((i+1)/2),'Color',colorOrder((i+1)/2,:),'LineWidth',1);
    errorbar(table2array(DEmod4ThreshTab(1:height(DEmod4ThreshTab),i)),table2array(DEmod4ThreshTab(1:height(DEmod4ThreshTab),i+1)),'vertical','Marker',markerOrder((i+1)/2),'LineWidth',1);
end

lineStyleOrder = {'--' ; '-.' ; ':' ; '-'};
colorOrder = linspecer(length(DEmod4ThreshId)/2);

set(gca, 'XTick', 1:height(DEmod4ThreshTab), 'XTickLabel', DEmod4ThreshTab.Properties.RowNames)
xlim('padded')
ylim('padded')
ylabel("x arc stop (mm)")
varNames = ["x_{shineStart}","x_{minDepth}","x_{VslopeChange}","x_{glowStop}","x_{arcToGlow}"];
% legend(DEmod4ThreshTab.Properties.VariableNames(1:2:length(DEmod4ThreshId)))
set(gca,'LineStyleOrder',lineStyleOrder,'ColorOrder',colorOrder,'NextPlot','replacechildren')
lgd = legend(varNames,'Orientation','horizontal','Location','southoutside');
lgd.Direction = "reverse";
hold off

%% DEmod4 plot WG thresholds

markerOrder = {'x' ; '^' ; '<' ; '>' ; 'v' ; 'o' ; 'square'};

figure
hold on

for i = 1:2:length(DEmod4ThreshId)
    errorbar(table2array(DEmod4WGTab(1:height(DEmod4WGTab),i)),table2array(DEmod4WGTab(1:height(DEmod4WGTab),i+1)),'vertical','Marker',markerOrder((i+1)/2),'LineWidth',1);
end

lineStyleOrder = {'--' ; '-.' ; ':' ; '-'};
colorOrder = linspecer(length(DEmod4WGId)/2);

set(gca, 'XTick', 1:height(DEmod4WGTab), 'XTickLabel', DEmod4WGTab.Properties.RowNames)
xlim('padded')
ylim('padded')
ylabel("Threshold working gap (mm)")
varNames = ["WG_{shineStart}","WG_{glowStop}","WG_{VslopeChange}","WG_{arcToGlow}","WG_{minDepth}"];

set(gca,'LineStyleOrder',lineStyleOrder,'ColorOrder',colorOrder,'NextPlot','replacechildren')
lgd = legend(varNames,'Orientation','horizontal','Location','southoutside');
lgd.Direction = "reverse";
hold off

% just use a summary of the data

DEmod4WGTabSum = DEmod4WGTab;
DEmod4WGTabSum.Properties.RowNames = ["Mean","Stdev","Stderr"];
DEmod4WGTabSum(1,:) = mean(DEmod4WGTab,1);
DEmod4WGTabSum(2,:) = std(DEmod4WGTab,0,1);
DEmod4WGTabSum(3,:) = std(DEmod4WGTab,0,1);
DEmod4WGTabSum(3,:) = DEmod4WGTabSum(3,:) ./ sqrt(height(DEmod4WGTab));
DEmod4WGTabSum = removevars(DEmod4WGTabSum,2:2:width(DEmod4WGTab));

figure
hold on

errorbar(table2array(DEmod4WGTabSum(1,:)),table2array(DEmod4WGTabSum(3,:)),'vertical','Marker','x','LineWidth',1,'LineStyle','none');

varNames = ["WG_{shineStart}","WG_{glowStop}","WG_{VslopeChange}","WG_{arcToGlow}","WG_{minDepth}"];
set(gca, 'XTick', 1:width(DEmod4WGTabSum), 'XTickLabel', varNames)
xlim('padded')
ylim('padded')
ylabel("Threshold working gap (mm)")

hold off

%% Plot DEmod4 with thresholds

grooveId = [15;16;18];

Lscan = 22; % length of the scan in mm
depthCutoff = -5; % (microns) the depth at which we consider the groove as having started
trackLength = 15; % (mm) the length of the the toolpath

% markerStyleOrder = {'o' ; '+' ; 'x' ; '*'};
markerStyleOrder = {'^' ; 'v' ; '<' ; '>' ; 'o' ; '+' ; 'x' ; '*'};

figure
hold on
for i = 1:length(grooveId)
    profileL = savePL(grooveId(i)).zDat_um;

    xDx = Lscan/(length(profileL)-1); % gap between the scans
    xDat=[];
    xDat(:,1) = 0:xDx:Lscan; % x position of scans

    % isolate groove id
    profileGrooveId = find(profileL<depthCutoff); % all datapoints below depthCutoff
    profileGrooveIdDiff = diff(profileGrooveId);
    profileGrooveIdDiffDiscrep = find(profileGrooveIdDiff~=1);
    if profileGrooveIdDiffDiscrep
        profileGrooveIdDiffDiscrep = [0;profileGrooveIdDiffDiscrep;length(profileGrooveId)];
        profileGrooveIdDiffDiscrepDiff = diff(profileGrooveIdDiffDiscrep);
        for j = 1:length(profileGrooveIdDiffDiscrepDiff)
            profileGrooveIdTemp{j} = profileGrooveIdDiffDiscrep(j)+1:profileGrooveIdDiffDiscrep(j+1);
        end
        [~,profileGrooveIdTempLongest] = max(profileGrooveIdDiffDiscrepDiff);
        profileGrooveId = profileGrooveId(cell2mat(profileGrooveIdTemp(profileGrooveIdTempLongest)));
    end

    % use isolated groove id
    % profileLGroove = profileL(profileGrooveId(1):profileGrooveId(end));
    profileLGroove = profileL(profileGrooveId);

    % start centering the groove
    profileGrooveMidId = round(mean(profileGrooveId(1):profileGrooveId(end)));
    trackLengthId = round(trackLength/xDx); % the length of the toolpath in id
    profileTrackStartId = profileGrooveMidId - round(trackLengthId/2); % shift half the length of toolpath from centre
    xDat = xDat - xDx*profileTrackStartId; % position data beginning from x0

    % plot the groove
    plot(xDat,profileL,Marker=markerStyleOrder(i),MarkerSize=5,MarkerIndices=1:round(length(profileL)/50):length(profileL));

    % plot the arc thresholds
    xatg = table2array(DEmod4ThreshTab(i,9));
    xatgerr = table2array(DEmod4ThreshTab(i,10));
    [~,yatgid] = min(abs(xDat-xatg));
    yatg = profileL(yatgid);
    xgs = table2array(DEmod4ThreshTab(i,7));
    xgserr = table2array(DEmod4ThreshTab(i,8));
    [~,ygsid] = min(abs(xDat-xgs));
    ygs = profileL(ygsid);

    xline(xatg,"--r","Arc to glow")
    % xline([xatg-xatgerr,xatg+xatgerr],":")
    %
    xline(xgs,"-.g","Glow stop")
    % xline([xgs-xgserr,xgs+xgserr],":")

    % scatter(xatg,yatg,100,"red",Marker=markerStyleOrder(i))
    scatter(xatg,yatg,100,"black","x")
    errorbar(xatg,yatg,xatgerr,"Horizontal",Color = 'k',LineStyle='none',...
    CapSize=3,LineWidth=0.3,DisplayName='Arc to glow error')

    % scatter(xgs,ygs,100,"green",Marker=markerStyleOrder(i))
    scatter(xgs,ygs,100,"black","x")
    errorbar(xgs,ygs,xgserr,"Horizontal",Color = 'k',LineStyle='none',...
    CapSize=3,LineWidth=0.3,DisplayName='Arc to glow error')
end
xlabel("X (mm)")
ylabel("Z (\mu m)")

% lineStyleOrder = {'--' ; ':' ; '-.'};
% lineStyleOrder = {'--' ; '-' ; '-.'};
% colorOrder = linspecer(8,'qualitative');
% set(gca(),'LineStyleOrder',lineStyleOrder,'ColorOrder',colorOrder,'NextPlot','replacechildren')
% set(gca(),'ColorOrder',colorOrder,'NextPlot','replacechildren')


% legend(rawTab.Properties.RowNames(grooveId),"Location","north","Interpreter","none")

hold off

%% Plot DEmod4 with thresholds (individually)

grooveId = [15;16;18];

Lscan = 22; % length of the scan in mm
depthCutoff = -5; % (microns) the depth at which we consider the groove as having started
trackLength = 15; % (mm) the length of the the toolpath

% markerStyleOrder = {'o' ; '+' ; 'x' ; '*'};
markerStyleOrder = {'^' ; 'v' ; '<' ; '>' ; 'o' ; '+' ; 'x' ; '*'};

figure
tiledlayout("vertical","TileSpacing","tight")
% hold on
for i = 1:length(grooveId)
    nexttile
    hold on
    profileL = savePL(grooveId(i)).zDat_um;

    xDx = Lscan/(length(profileL)-1); % gap between the scans
    xDat=[];
    xDat(:,1) = 0:xDx:Lscan; % x position of scans

    % isolate groove id
    profileGrooveId = find(profileL<depthCutoff); % all datapoints below depthCutoff
    profileGrooveIdDiff = diff(profileGrooveId);
    profileGrooveIdDiffDiscrep = find(profileGrooveIdDiff~=1);
    if profileGrooveIdDiffDiscrep
        profileGrooveIdDiffDiscrep = [0;profileGrooveIdDiffDiscrep;length(profileGrooveId)];
        profileGrooveIdDiffDiscrepDiff = diff(profileGrooveIdDiffDiscrep);
        for j = 1:length(profileGrooveIdDiffDiscrepDiff)
            profileGrooveIdTemp{j} = profileGrooveIdDiffDiscrep(j)+1:profileGrooveIdDiffDiscrep(j+1);
        end
        [~,profileGrooveIdTempLongest] = max(profileGrooveIdDiffDiscrepDiff);
        profileGrooveId = profileGrooveId(cell2mat(profileGrooveIdTemp(profileGrooveIdTempLongest)));
    end

    % use isolated groove id
    % profileLGroove = profileL(profileGrooveId(1):profileGrooveId(end));
    profileLGroove = profileL(profileGrooveId);

    % start centering the groove
    profileGrooveMidId = round(mean(profileGrooveId(1):profileGrooveId(end)));
    trackLengthId = round(trackLength/xDx); % the length of the toolpath in id
    profileTrackStartId = profileGrooveMidId - round(trackLengthId/2); % shift half the length of toolpath from centre
    xDat = xDat - xDx*profileTrackStartId; % position data beginning from x0

    % plot the groove
    % plot(xDat,profileL,Marker=markerStyleOrder(i),MarkerSize=5,MarkerIndices=1:round(length(profileL)/50):length(profileL))
    plot(xDat,profileL)

    % plot the arc thresholds
    xatg = table2array(DEmod4ThreshTab(i,9));
    xatgerr = table2array(DEmod4ThreshTab(i,10));
    [~,yatgid] = min(abs(xDat-xatg));
    yatg = profileL(yatgid);
    xgs = table2array(DEmod4ThreshTab(i,7));
    xgserr = table2array(DEmod4ThreshTab(i,8));
    [~,ygsid] = min(abs(xDat-xgs));
    ygs = profileL(ygsid);

    xline(0,":k")

    xline(xatg,"--r","Arc to glow")
    xline([xatg-xatgerr,xatg+xatgerr],":")

    xline(xgs,"--g","Glow stop")
    xline([xgs-xgserr,xgs+xgserr],":")

    xlabel("X (mm)")
    ylabel("Z (\mu m)")

    xline(trackLength,":k")

    title(rawTab.Properties.RowNames(grooveId(i)))

    hold off
end

%% Load DEmod5 response data (transitions)

DEmod5sheetName = "DEmod5 arctimes";
DEmod5Tab = readtable(fileLoc,"ReadRowNames",true,"VariableNamingRule","preserve",...
    "Sheet",DEmod5sheetName,"Range","1:4");

DEmod5ArcId = 11:14;
DEmod5ArcTab = DEmod5Tab(:,DEmod5ArcId);

%% Plot DEmod5 with thresholds (individually)

grooveId = [21;22;23];

Lscan = 22; % length of the scan in mm
depthCutoff = -5; % (microns) the depth at which we consider the groove as having started
trackLength = 15; % (mm) the length of the the toolpath

% markerStyleOrder = {'o' ; '+' ; 'x' ; '*'};
markerStyleOrder = {'^' ; 'v' ; '<' ; '>' ; 'o' ; '+' ; 'x' ; '*'};

figure
tiledlayout("vertical","TileSpacing","tight")
% hold on
for i = 1:length(grooveId)
    nexttile
    hold on
    profileL = savePL(grooveId(i)).zDat_um;

    xDx = Lscan/(length(profileL)-1); % gap between the scans
    xDat=[];
    xDat(:,1) = 0:xDx:Lscan; % x position of scans

    % isolate groove id
    profileGrooveId = find(profileL<depthCutoff); % all datapoints below depthCutoff
    profileGrooveIdDiff = diff(profileGrooveId);
    profileGrooveIdDiffDiscrep = find(profileGrooveIdDiff~=1);
    if profileGrooveIdDiffDiscrep
        profileGrooveIdDiffDiscrep = [0;profileGrooveIdDiffDiscrep;length(profileGrooveId)];
        profileGrooveIdDiffDiscrepDiff = diff(profileGrooveIdDiffDiscrep);
        for j = 1:length(profileGrooveIdDiffDiscrepDiff)
            profileGrooveIdTemp{j} = profileGrooveIdDiffDiscrep(j)+1:profileGrooveIdDiffDiscrep(j+1);
        end
        [~,profileGrooveIdTempLongest] = max(profileGrooveIdDiffDiscrepDiff);
        profileGrooveId = profileGrooveId(cell2mat(profileGrooveIdTemp(profileGrooveIdTempLongest)));
    end

    % use isolated groove id
    % profileLGroove = profileL(profileGrooveId(1):profileGrooveId(end));
    profileLGroove = profileL(profileGrooveId);

    % start centering the groove
    profileGrooveMidId = round(mean(profileGrooveId(1):profileGrooveId(end)));
    trackLengthId = round(trackLength/xDx); % the length of the toolpath in id
    profileTrackStartId = profileGrooveMidId - round(trackLengthId/2); % shift half the length of toolpath from centre
    xDat = xDat - xDx*profileTrackStartId; % position data beginning from x0

    % plot the groove
    % plot(xDat,profileL,Marker=markerStyleOrder(i),MarkerSize=5,MarkerIndices=1:round(length(profileL)/50):length(profileL))
    plot(xDat,profileL)

    % plot where arc occurs
    % can use fill or a really thick slightly transparent xline

    yl = ylim;
    yl(2) = 0;
    yl(1) = yl(1)*1.1;

    for j = 2:2:width(DEmod5ArcTab)
        xarcstart = table2array(DEmod5ArcTab(i,j-1));
        xarcstop = table2array(DEmod5ArcTab(i,j));

        % fillvertices = combvec(yl,[xarcstart,xarcstop]);
        fillvertices = [xarcstart,xarcstop,xarcstop,xarcstart;...
            yl(1),yl(1),yl(2),yl(2)];
        fill(fillvertices(1,:),fillvertices(2,:),'r',FaceAlpha=0.2,EdgeAlpha=0)
    end
    % ylim("manual")

    % plot the arc thresholds
    xatg = table2array(DEmod4ThreshTab(i,9));
    xatgerr = table2array(DEmod4ThreshTab(i,10));
    [~,yatgid] = min(abs(xDat-xatg));
    yatg = profileL(yatgid);
    xgs = table2array(DEmod4ThreshTab(i,7));
    xgserr = table2array(DEmod4ThreshTab(i,8));
    [~,ygsid] = min(abs(xDat-xgs));
    ygs = profileL(ygsid);

    xline(0,":k") % toolpath start
    xline(trackLength,":k") % toolpath end

    xlabel("X (mm)")
    ylabel("Z (\mu m)")

    title(rawTab.Properties.RowNames(grooveId(i)))

    hold off
end

legend("Profile","Arcing",'Location','southoutside','Orientation','horizontal')

%% save all of the combined profiles as images

saveCMBPLimg = false;

if saveCMBPLimg
%     savePLscan = ones(length(savePL),1) * Lscan;
%     savePLscan(4) = 20;
%     savePLscan(9) = 15;
%
% for i = 1:length(savePL)
%     savePL(i).Lscan = savePLscan(i);
% end

figure

imgSaveFolder = currPath+"\ConfocalScansLP\CombinedPLFig\"

for i = 1:length(savePL)
    profileL = savePL(i).zDat_um;

    Lscan = savePL(i).Lscan;
    xDx = Lscan/(length(profileL)-1); % gap between the scans
    xDat=[];
    xDat(:,1) = 0:xDx:Lscan; % x position of scans

    plot(xDat,profileL,'LineWidth',1);
    xlabel("X (mm)")
    ylabel("Z (\mu m)")
    title("The detrended elevation profile")
    imgFileName = "EJMSE3_Track" + i + "_CMBPL.png";

    saveas(gcf,imgSaveFolder + imgFileName)
end

end
