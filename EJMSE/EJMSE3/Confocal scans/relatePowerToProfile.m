% file read by ProcessConfocalScanCSV.m
% code that loads in the corresponding electrical signals and
% combines and compares it with the profile data


%% get the power signals and relate to the depth

Ltoolpath = 15; % mm, length of the toolpath

midGrooveId = round(length(grooveZDat_detrend)/2);
grooveXDatMidZeroed = grooveXDat-grooveXDat(midGrooveId);

% read and process the power data
[filename,filepath] = uigetfile("*.csv");
rawDat = readmatrix(filepath+"/"+filename);

timeDat = rawDat(:,1); % Time data column vector
VDat = rawDat(:,2); % (V) Voltage data column vector
IDat = rawDat(:,3); % (A) Current data column vector

VDat = filloutliers(VDat,"linear","median");

PDat = VDat.*IDat; % (W) Power data column vector
RDat = VDat./IDat; % (Ohm) Resistance data column vector


xDxPow = Ltoolpath/(length(timeDat)-1);
xDatPow(:,1) = 0:xDxPow:Ltoolpath;

% plot the signals
figure
tl = tiledlayout("flow","TileSpacing","compact");

nexttile
plot(xDatPow, VDat)
title("Voltage signal")
xlabel("x position (mm)")
ylabel("Voltage (V)")

nexttile
plot(xDatPow, IDat)
title("Current signal")
xlabel("x position (mm)")
ylabel("Current (A)")

nexttile
plot(xDatPow, PDat)
title("Power signal")
xlabel("x position (mm)")
ylabel("Power (W)")

nexttile
plot(xDatPow, RDat)
title("Jet resistance signal")
xlabel("x position (mm)")
ylabel("Resistance (\Omega)")

%% Identify arc halt/commencement if at constant current

voltageSlopeCheck = false;

if voltageSlopeCheck
    figure 
    plot(xDatPow, VDat)
    title("Voltage signal")
    xlabel("x position (mm)")
    ylabel("Voltage (V)")
    
    arcProp = 0.3;
    noArcProp = 0.5;
    VslopeArc = fitlm(xDatPow(1:round(length(xDatPow)*arcProp)),VDat(1:round(length(xDatPow)*arcProp)));
    VslopeAD = fitlm(xDatPow(end-round(length(xDatPow)*noArcProp):end),VDat(end-round(length(xDatPow)*noArcProp):end));
    YArcLine = predict(VslopeArc,[xDatPow(1);xDatPow(end)]);
    YADLine = predict(VslopeAD,[xDatPow(1);xDatPow(end)]);
    
    % x intersect is the ratio of y-intercept and slopes
    XarcEnd = (VslopeAD.Coefficients.Estimate(1)-VslopeArc.Coefficients.Estimate(1))/...
    (VslopeArc.Coefficients.Estimate(2)-VslopeAD.Coefficients.Estimate(2));
    
    arcEndProp = XarcEnd/ xDatPow(end);
    
    hold on 
    plot([xDatPow(1);xDatPow(end)],YArcLine)
    plot([xDatPow(1);xDatPow(end)],YADLine)
    xline(XarcEnd,"--k","Arc end")
    hold off
end

%% compare the current and depth signals

midGrooveIdPow = round(length(xDatPow)/2);
xDatPowMidZeroed = xDatPow - xDatPow(midGrooveIdPow);

% find arc positions if they occurred 
timeArcEnd = 12.5; % (s) for when the arc ends
[~,timeArcEndId] = min(abs(timeDat-timeArcEnd)); % the index of the arc end
XarcEnd = xDatPow(timeArcEndId); % (mm) where the arc ends
% timeDatArcId = 1:timeArcEndId;

figure
tl = tiledlayout("flow","TileSpacing","compact");

% graph depth and current together
nexttile
yyaxis left
plot(xDatPowMidZeroed, IDat)
title("Current vs depth")
xlabel("x position (mm)")
ylabel("Current (A)")

yyaxis right
plot(grooveXDatMidZeroed, grooveZDat_detrend)
ylabel("z elevation (\mu m)")

% graph the end of the arc
hold on
xline(xDatPowMidZeroed(timeArcEndId),"--k","Arc end")
hold off

% graph depth and power together
nexttile
yyaxis left
plot(xDatPowMidZeroed, PDat)
title("Power vs depth")
xlabel("x position (mm)")
ylabel("Power (W)")

yyaxis right
plot(grooveXDatMidZeroed, grooveZDat_detrend)
ylabel("z elevation (\mu m)")

% graph the end of the arc
hold on
xline(xDatPowMidZeroed(timeArcEndId),"--k","Arc end")
hold off
