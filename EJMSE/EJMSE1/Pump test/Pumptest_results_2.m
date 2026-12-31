clear; clc; close all; % resets Venv
% Flowrate test (ND vs PV)

%% Read data
% The nozzle diameter (ND) and pump voltage (PV) are varied

liqID = input("Liquid? 1 for H2O, 2 for NaCl: ");

liquidName = ["Water","Electrolyte"];

% values from https://www.omnicalculator.com/physics/water-viscosity
% values at around 20C
liqRho = [998.2,1143.26]; % liquid density (kg/m3)
liqMu = [1.0016*10^-3,1.0016*10^-3]; % liquid dynamic viscosity (Pa.s)
liqNu = liqMu./liqRho; % kinematic viscosity (m2/s)

[filename,filepath] = uigetfile("*.csv"); % find csv file
rawDat = readmatrix(filepath+"/"+filename);
numDat = length(rawDat);

%% Compute flow parameters

NDDat = rawDat(:,1); % Nozzle diameter (mm) data column vector
NADat =  pi/4*NDDat.^2; % Nozzle area (mm2) data column vector
PVDat = rawDat(:,2); % Pump voltage (V) data column vector
VdotDat = rawDat(:,3); % Vol flow rate (mL/min) data column vector
VdotErrDat = rawDat(:,4); % error in (mL/min)
VdotDatm3s = VdotDat/(60*10^6); % Vol flow rate (m3/s) data column vector

dhjVdotDat = 1.6*liqNu(liqID)^(-0.295)*1000*VdotDatm3s.^0.703; % hydraulic jump diameter (mm) according to Kuraan (Brechet and Neda)

vDat = VdotDatm3s./(NADat/10^6); % Flow velocity (m/s) data column vector
qDat = 0.5*liqRho(liqID)*vDat.^2; % dynamic pressure q (Pa)

ReDat = vDat.*(NDDat/1000)/liqNu(liqID); % Reynold number for flow in a pipe

dhjReDat = 0.074*(pi/8)^0.25*NDDat.^0.75.*ReDat.^0.75.*(vDat.^2/9.81).^(1/12); % hydraulic jump diameter (mm) according to Choo

IpDat = qDat.*VdotDatm3s; % Impingement power
IpDLDat = (pi/8)*vDat.^3.*(NDDat/1000).^2./(9.81^(1/3)*liqNu(liqID)^(7/3)); % dimensionless impingement power

dhjIpDLDat = 0.066*NDDat.*IpDLDat.^0.25; % hydraulic jump diameter (mm) from Choo

dhjDat = mean([dhjVdotDat,dhjIpDLDat],2); % mean hydraulic jump diameter (mm)

%% Plot data
contTitles = ["Flowrate (mL/min)","Flow velocity (m/s)","Flow dynamic pressure (kPa)","Jet Reynolds number",...
    "Impingement power (W)","Dimensionless impingement power","Hydraulic jump diameter (mm)"]; % titles for all of the contour plots

XDat = [NDDat,PVDat];
YDat = [VdotDat,vDat,qDat/1000,ReDat,IpDat,IpDLDat,dhjDat];

NDspace = linspace(min(NDDat),max(NDDat));
PVspace = linspace(min(PVDat),max(PVDat));
[Xspace{1},Xspace{2}] = meshgrid(NDspace,PVspace);

figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Interpolated contour plot for " + liquidName(liqID))

for j = 1:length(contTitles)
    ysurf = griddata(NDDat,PVDat,YDat(:,j),Xspace{1},Xspace{2});
%     ysurf = griddata(NDDat,PVDat,YDat(:,j),Xspace{1},Xspace{2},'cubic');
    % ysurf = griddatan(XDat,YDat(:,j),[NDspace(:),PVspace(:)]);
    % ysurf = reshape(ysurf,size(NDspace));
    
    nexttile
    % surf(NDspace,PVspace,ysurf);
    contourf(NDspace,PVspace,ysurf,'ShowText','on');
    xlabel('Nozzle diameter (mm)')
    ylabel('Pump voltage (V)')
    % zlabel(liquidName(liqID) + ": " + contTitles(j))
    title(liquidName(liqID) + ": " + contTitles(j))

    hold on
    scatter(NDDat,PVDat,50,"*","magenta")
    hold off
end
%% Model the system
mdlOrder = 2;

% flowrateMDL = polyfitn([NDDat,PVDat],VdotDat,1);
flowrateMDL = polyfitn([NDDat,PVDat],VdotDat,mdlOrder);
flowvelMDL = polyfitn([NDDat,PVDat],vDat,mdlOrder);
flowqMDL = polyfitn([NDDat,PVDat],qDat/1000,mdlOrder);
flowReMDL = polyfitn([NDDat,PVDat],ReDat,mdlOrder);
flowIpMDL = polyfitn([NDDat,PVDat],IpDat,mdlOrder);
flowIpDLMDL = polyfitn([NDDat,PVDat],IpDLDat,mdlOrder);
% dhjMDL = polyfitn([NDDat,PVDat],dhjDat,1);
dhjMDL = polyfitn([NDDat,PVDat],dhjDat,mdlOrder);

MDLlist = {flowrateMDL,flowvelMDL,flowqMDL,flowReMDL,flowIpMDL,flowIpDLMDL,dhjMDL}; % cell array of all models

XDatRange = [min(XDat,[],1); max(XDat,[],1)];
XDatlinspace(:,1) = linspace(XDatRange(1,1),XDatRange(2,1));
XDatlinspace(:,2) = linspace(XDatRange(1,2),XDatRange(2,2));

[Xgrid,Ygrid] = meshgrid(XDatlinspace(:,1),XDatlinspace(:,2));

figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Modelled (quadratic) contour plot for " + liquidName(liqID))

for j = 1:length(MDLlist)
    for i = 1:length(XDatlinspace)
        Zgrid(:,i) = polyvaln(MDLlist{j},[Xgrid(:,i),Ygrid(:,i)]);
    end

    nexttile
    contourf(Xgrid,Ygrid,Zgrid,'ShowText','on')
    xlabel("Nozzle diameter (mm)")
    ylabel("Pump Voltage (V)")
    title(liquidName(liqID) + ": " + contTitles(j))
    hold on
    scatter(NDDat,PVDat,50,"*","magenta")
    hold off

    AR2vals(j,liqID) = MDLlist{j}.AdjustedR2;
end

%% Model residuals

for i = 1:length(MDLlist)
    Ypred(:,i) = polyvaln(MDLlist{i},XDat);
end

Yres = Ypred - YDat;

% plot the residuals

% residuals distribution histogram
% are the residuals distributed normally?
figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Histogram of model residuals")
for i = 1:length(MDLlist)
    nexttile
    histogram(Yres(:,i),round(sqrt(numDat)))
    xlabel("Residual "+ contTitles(i))
end

% scatter plots
% response vs predictions
figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Response vs predictions")
for i = 1:length(MDLlist)
    nexttile
    scatter(YDat(:,i),Ypred(:,i),'x')
    xlabel(liquidName(liqID) + ": " + contTitles(i))
    ylabel("Predicted " + contTitles(i))

    % add a line for perfect match (resp == pred)
    respIspredLine = linspace(min(YDat(:,i)),max(YDat(:,i)));
    hold on
    plot(respIspredLine,respIspredLine)
    hold off
end

% residuals vs response
figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Residuals vs response")
for i = 1:length(MDLlist)
    nexttile
    scatter(Yres(:,i),YDat(:,i),'x')
    xlabel("Residual " + contTitles(i))
    ylabel(liquidName(liqID) + ": " + contTitles(i))
    xline(0,'--r')
end

% residuals vs predictions
figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Residuals vs predictions")
for i = 1:length(MDLlist)
    nexttile
    scatter(Yres(:,i),YDat(:,i),'x')
    xlabel("Residual " + contTitles(i))
    ylabel("Predicted " + contTitles(i))
    xline(0,'--r')
end


%% find pumpV for given nozzle and output

ndTarget = 1.768; % nozzle diameter target (mm)
yTarget = 800; % the target mdl output

tempMDL = flowrateMDL;

% Evaluate the model
nt = size(tempMDL.ModelTerms,1);
newCoeff = tempMDL.Coefficients;
for j = 1:nt
    newCoeff(j) = tempMDL.Coefficients(j).*ndTarget.^tempMDL.ModelTerms(j,1);
end

newModelterms = [2;1;0];
newModelcoeff = newModelterms;
for j = 1:3
%     newModelcoeff(j) = sum(tempMDL.Coefficients(tempMDL.ModelTerms(:,2)==newModelterms(j)));
     newModelcoeff(j) = sum(newCoeff(tempMDL.ModelTerms(:,2)==newModelterms(j)));

end

OptimPoly = newModelcoeff;
OptimPoly(3) = OptimPoly(3)-yTarget;
pvTarget = roots(OptimPoly); % find pv value that produces desired outcome 
pvTarget = pvTarget(pvTarget>min(PVDat) & pvTarget<max(PVDat)); % select values within PV range
