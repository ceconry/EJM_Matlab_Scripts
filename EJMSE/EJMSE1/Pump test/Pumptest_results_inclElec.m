clear; clc; close all; % resets Venv

ndAvail = [0.0826,0.26,0.41,0.511,0.58,0.838,0.96,1.37,1.7]; % list of available nozzle diameters

%% max pump voltage test
% multiple nozzle sizes tested before 
ndTested = ndAvail([1,3,6]); % (mm) nozzle diameters tested
PVmax = [1.5,1.8,3.6]; % (V) max pump voltage (knocking occurs)

figure
scatter(ndTested,PVmax,10)
xlabel("Nozzle diameter (mm)")
ylabel("Max pump voltage (V)")

mdlQuad = polyfit(ndTested,PVmax,2);
xEval = linspace(ndAvail(1),ndAvail(end));
yMdl = polyval(mdlQuad,xEval);
yEst = polyval(mdlQuad,ndAvail);

hold on
plot(xEval,yMdl)
scatter(ndAvail,yEst)
hold off

%% same but for nozzle area

% naAvail = pi/4*ndAvail.^2;
% naTested = naAvail([1,3,6]); % (mm) nozzle diameters tested
% 
% figure
% scatter(naTested,PVmax,10)
% xlabel("Nozzle area (mm^2)")
% ylabel("Max pump voltage (V)")
% 
% mdlQuad = polyfit(naTested,PVmax,2);
% xEval = linspace(naAvail(1),naAvail(end));
% yMdl = polyval(mdlQuad,xEval);
% yEst = polyval(mdlQuad,naAvail);
% 
% hold on
% plot(xEval,yMdl)
% scatter(naAvail,yEst)
% hold off

%% Flowrate test (ND vs PV)
% The nozzle diameter (ND) and pump voltage (PV) are varied
liquidName = ["Water","Electrolyte"];

% values from https://www.omnicalculator.com/physics/water-viscosity
% values at around 20C
liqRho = [998.2,1143.26]; % liquid density (kg/m3)
liqMu = [1.0016*10^-3,1.0016*10^-3]; % liquid dynamic viscosity (Pa.s)
liqNu = liqMu./liqRho; % kinematic viscosity (m2/s)

modelBool = false;

for i = 1:2
[filename,filepath] = uigetfile("*.csv"); % find csv file
rawDat{i} = readmatrix(filepath+"/"+filename);
numDat(i) = length(rawDat{i});

NDDat{i} = rawDat{i}(:,1); % Nozzle diameter (mm) data column vector
NADat{i} =  pi/4*NDDat{i}.^2; % Nozzle area (mm2) data column vector
PVDat{i} = rawDat{i}(:,2); % Pump voltage (V) data column vector
VdotDat{i} = rawDat{i}(:,3); % Vol flow rate (mL/min) data column vector
VdotErrDat{i} = rawDat{i}(:,4); % error in (mL/min)
VdotDatm3s{i} = VdotDat{i}/(60*10^6); % Vol flow rate (m3/s) data column vector

dhjVdotDat{i} = 1.6*liqNu(i)^(-0.295)*1000*VdotDatm3s{i}.^0.703; % hydraulic jump diameter (mm) according to Kuraan (Brechet and Neda)

vDat{i} = VdotDatm3s{i}./(NADat{i}/10^6); % Flow velocity (m/s) data column vector
qDat{i} = 0.5*liqRho(i)*vDat{i}.^2; % dynamic pressure q (Pa)

ReDat{i} = vDat{i}.*(NDDat{i}/1000)/liqNu(i); % Reynold number for flow in a pipe

dhjReDat{i} = 0.074*(pi/8)^0.25*NDDat{i}.^0.75.*ReDat{i}.^0.75.*(vDat{i}.^2/9.81).^(1/12); % hydraulic jump diameter (mm) according to Choo

IpDat{i} = qDat{i}.*VdotDatm3s{i}; % Impingement power
IpDLDat{i} = (pi/8)*vDat{i}.^3.*(NDDat{i}/1000).^2./(9.81^(1/3)*liqNu(i)^(7/3)); % dimensionless impingement power

dhjIpDLDat{i} = 0.066*NDDat{i}.*IpDLDat{i}.^0.25; % hydraulic jump diameter (mm) from Choo

dhjDat{i} = mean([dhjVdotDat{i},dhjIpDLDat{i}],2); % mean hydraulic jump diameter (mm)

%% Plot data
contTitles = ["Flowrate (mL/min)","Flow velocity (m/s)","Flow dynamic pressure (kPa)","Jet Reynolds number",...
    "Impingement power (W)","Dimensionless impingement power","Hydraulic jump diameter (mm)"]; % titles for all of the contour plots

% Plot all the data (interpolated)
if ~modelBool
XDat{i} = [NDDat{i},PVDat{i}];
YDat{i} = [VdotDat{i},vDat{i},qDat{i}/1000,ReDat{i},IpDat{i},IpDLDat{i},dhjDat{i}];

NDspace = linspace(min(NDDat{i}),max(NDDat{i}));
PVspace = linspace(min(PVDat{i}),max(PVDat{i}));
[Xspace{1},Xspace{2}] = meshgrid(NDspace,PVspace);


figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Interpolated contour plot for " + liquidName(i))

for j = 1:length(contTitles)
    ysurf = griddata(NDDat{i},PVDat{i},YDat{i}(:,j),Xspace{1},Xspace{2});
%     ysurf = griddata(NDDat{i},PVDat{i},YDat{i}(:,j),Xspace{1},Xspace{2},'cubic');
    % ysurf = griddatan(XDat{i},YDat{i}(:,j),[NDspace(:),PVspace(:)]);
    % ysurf = reshape(ysurf,size(NDspace));
    
    nexttile
    % surf(NDspace,PVspace,ysurf);
    contourf(NDspace,PVspace,ysurf,'ShowText','on');
    xlabel('Nozzle diameter (mm)')
    ylabel('Pump voltage (V)')
    % zlabel(liquidName(i) + ": " + contTitles(j))
    title(liquidName(i) + ": " + contTitles(j))

    hold on
    scatter(NDDat{i},PVDat{i},50,"*","magenta")
    hold off
end

else
%% Model the system
mdlOrder = 2;

flowrateMDL = polyfitn([NDDat{i},PVDat{i}],VdotDat{i},1);
flowvelMDL = polyfitn([NDDat{i},PVDat{i}],vDat{i},mdlOrder);
flowqMDL = polyfitn([NDDat{i},PVDat{i}],qDat{i}/1000,mdlOrder);
flowReMDL = polyfitn([NDDat{i},PVDat{i}],ReDat{i},mdlOrder);
flowIpMDL = polyfitn([NDDat{i},PVDat{i}],IpDat{i},mdlOrder);
flowIpDLMDL = polyfitn([NDDat{i},PVDat{i}],IpDLDat{i},mdlOrder);
dhjMDL = polyfitn([NDDat{i},PVDat{i}],dhjDat{i},1);

NDContRange = linspace(min(NDDat{i}),max(NDDat{i}));
NDContRange = NDContRange(:);
PVmaxContRange = polyval(mdlQuad,NDContRange);

MDLlist = {flowrateMDL,flowvelMDL,flowqMDL,flowReMDL,flowIpMDL,flowIpDLMDL,dhjMDL}; % cell array of all models

for j = 1:length(MDLlist)
    polyplotn(MDLlist{j},[min(NDDat{i}),min(PVDat{i})],[max(NDDat{i}),max(PVDat{i})]);
    xlabel("Nozzle diameter (mm)")
    ylabel("Pump Voltage (V)")
    title(liquidName(i) + ": " + contTitles(j))
    hold on
    scatter(NDDat{i},PVDat{i},50,"*","magenta")
    plot(NDContRange(PVmaxContRange<=5),PVmaxContRange(PVmaxContRange<=5))
    hold off

    AR2vals(j,i) = MDLlist{j}.AdjustedR2;
end

%% Model the pump flow characteristic (using datasheet graph)
% uses plotdigitizer.com

% (col1,col2) = (Vdot,P) in (ml/min,psi)
% PFEQ12Dat = [1171.2,7.547; 994.21,35.019; 492.3,117.13 ;215.6,161.96];
PFEQ12Dat = [1171.2,7.547; 215.6,161.96;...
    1168.0,7.698; 212.4,162.11;...
    1168.0,7.245; 212.4, 162.26;...
    1164.7,8.453; 222.0, 161.21];

% convert to Pa
PSItoPa = 6894.76; % (Pa/psi)
PFEQ12Dat(:,2) = PFEQ12Dat(:,2).*PSItoPa;

% gen equation for the line
% input flow rate and output is max pump pressure
PFline = polyfit(PFEQ12Dat(:,1),PFEQ12Dat(:,2),1);

maxPlinspace = polyval(PFline,linspace(min(VdotDat{i}),max(VdotDat{i})));
maxPDat = polyval(PFline,VdotDat{i});

% given the nozzle diameter, what is the maximum permissible PV (V)?

NDlinspace = linspace(min(NDDat{i}),max(NDDat{i}));
PVlinspace = linspace(min(PVDat{i}),max(PVDat{i}));
[NDspace,PVspace] = meshgrid(NDlinspace,PVlinspace);
% might need a for loop for each col for Vdotspace
Vdotspace = NDspace;
qspace = NDspace;
for j = 1:size(NDspace,2)
    Vdotspace(:,j) = polyvaln(flowrateMDL,[NDspace(:,j),PVspace(:,j)]); % Vdot surface (ml/min)
    for k = 1:size(NDspace,2)
        maxPspace(k,j) = polyval(PFline,Vdotspace(k,j))/1000; % maximum permissible P given Vdot (kPa)
    end
    qspace(:,j) = polyvaln(flowqMDL,[NDspace(:,j),PVspace(:,j)]); % P surface (kPa)
end
% maxPspace = polyvalm(PFline,Vdotspace)./1000; % maximum permissible P given Vdot (kPa)

% ysurf = griddata(NDlinspace,PVlinspace,Vdotspace,NDspace,PVspace);

maxPvsqdiff = maxPspace-qspace;
VdotspaceMax = Vdotspace;
VdotspaceMax(VdotspaceMax<0) = NaN;
VdotspaceMax(maxPvsqdiff<0) = NaN;

figure
contourf(NDspace,PVspace,VdotspaceMax,'ShowText','on');
xlabel('Nozzle diameter (mm)')
ylabel('Pump voltage (V)')
title("Vdot (mL/min) without values beyond threshold characteristic")

%% find pumpV for given nozzle and output

ndTarget = ndAvail(4); % nozzle diameter target (mm)
yTarget = 40; % the target mdl output

tempMDL = dhjMDL;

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
pvTarget{i} = roots(OptimPoly); % find pv value that produces desired outcome 
pvTarget{i} = pvTarget{i}(pvTarget{i}>min(PVDat{i}) & pvTarget{i}<max(PVDat{i})); % select values within PV range
end
end

%% Create overall model
mdlOrder = 1;

Xformdl = [[NDDat{1};NDDat{2}],[PVDat{1};PVDat{2}],[ones(numDat(1),1)*liqRho(1);ones(numDat(2),1)*liqRho(2)]];

yformdl = [VdotDat{1};VdotDat{2}];
fullflowrateMDL = polyfitn(Xformdl,yformdl,mdlOrder);

XtoPred = [0.965,1.9; 0.965,2.4; 0.965,3.0; ...
    1.372,1.6; 1.372,2.1; 1.372,2.7; ...
    1.702,1.3; 1.702,1.9; 1.702,2.4];

findflow = polyvaln(fullflowrateMDL,[XtoPred,ones(height(XtoPred),1)*liqRho(2)]);

fullMDL = fullflowrateMDL;

% yformdl = [ReDat{1};ReDat{2}];
% fullReMDL = polyfitn(Xformdl,yformdl,mdlOrder);
% fullMDL = fullReMDL;

if mdlOrder==2
    termsformdl = fullMDL.ModelTerms;
    termsformdl(8,:) = [];
%     termsformdl([3,6,8],:) = [];
    fullMDL = polyfitn(Xformdl,yformdl,termsformdl);
end
%% Find PV values for overall model
liqId = 2;

% ndTarget = ndAvail(end); % nozzle diameter target (mm)
ndTarget = 0.838; % nozzle diameter target (mm)
RhoTarget = liqRho(liqId); % density of fluid to be used (kg/m3)
yTarget = 1150; % the target mdl output (flowrate)
% yTarget = 35000; % the target mdl output (Re)

tempMDL = fullMDL;
nt = size(tempMDL.ModelTerms,1);
newCoeff = tempMDL.Coefficients;
for j = 1:nt
    newCoeff(j) = tempMDL.Coefficients(j).*(ndTarget^tempMDL.ModelTerms(j,1)*RhoTarget^tempMDL.ModelTerms(j,3));
end

newModelterms = [2;1;0];
newModelcoeff = newModelterms;
for j = 1:3
    newModelcoeff(j) = sum(newCoeff(tempMDL.ModelTerms(:,2)==newModelterms(j)));
end

OptimPoly = newModelcoeff;
OptimPoly(3) = OptimPoly(3)-yTarget;
pvTargetfull = roots(OptimPoly); % find pv value that produces desired outcome 
pvTargetfull = pvTargetfull(pvTargetfull>min(PVDat{liqId}) & pvTargetfull<max(PVDat{liqId})); % select values within PV range
