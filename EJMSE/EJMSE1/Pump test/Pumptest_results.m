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

[filename,filepath] = uigetfile("*.csv"); % find csv file
rawDat = readmatrix(filepath+"/"+filename);
numDat = length(rawDat);

% values from https://www.omnicalculator.com/physics/water-viscosity
% assuming T = 20C
waterRho = 998.2; % water density (kg/m3)
waterNu = 1.0034*10^-6; % kinematic viscosity (m2/s) of water @20C

NDDat = rawDat(:,1); % Nozzle diameter (mm) data column vector
NADat =  pi/4*NDDat.^2; % Nozzle area (mm2) data column vector
PVDat = rawDat(:,2); % Pump voltage (V) data column vector
VdotDat = rawDat(:,3); % Vol flow rate (mL/min) data column vector
VdotErrDat = rawDat(:,4); % error in (mL/min)
VdotDatm3s = VdotDat/(60*10^6); % Vol flow rate (m3/s) data column vector

dhjVdotDat = 1.6*waterNu^(-0.295)*1000*VdotDatm3s.^0.703; % hydraulic jump diameter (mm) according to Kuraan (Brechet and Neda)

vDat = VdotDatm3s./(NADat/10^6); % Flow velocity (m/s) data column vector
qDat = 0.5*waterRho*vDat.^2; % dynamic pressure q (Pa)

ReDat = vDat.*(NDDat/1000)/waterNu; % Reynold number for flow in a pipe

dhjReDat = 0.074*(pi/8)^0.25*NDDat.^0.75.*ReDat.^0.75.*(vDat.^2/9.81).^(1/12); % hydraulic jump diameter (mm) according to Choo
% dhjReDat = 1000*0.074*(pi/8)^0.25*(NDDat/1000).^-0.25.*ReDat.^0.75.*(vDat.^2/9.81).^(1/12); % hydraulic jump diameter (mm) according to Choo
% dhjReDat = 0.074*(pi/8)^0.25*NDDat.*(NDDat/1000).^-0.25.*ReDat.^0.75.*(vDat.^2/9.81).^(1/12); % hydraulic jump diameter (mm) according to Choo

IpDat = qDat.*VdotDatm3s; % Impingement power
IpDLDat = (pi/8)*vDat.^3.*(NDDat/1000).^2./(9.81^(1/3)*waterNu^(7/3)); % dimensionless impingement power

dhjIpDLDat = 0.066*NDDat.*IpDLDat.^0.25; % hydraulic jump diameter (mm) from Choo

dhjDat = mean([dhjVdotDat,dhjIpDLDat],2); % mean hydraulic jump diameter (mm)

%% Model the system
flowrateMDL = polyfitn([NDDat,PVDat],VdotDat,2);
flowvelMDL = polyfitn([NDDat,PVDat],vDat,2);
flowqMDL = polyfitn([NDDat,PVDat],qDat,2);
flowReMDL = polyfitn([NDDat,PVDat],ReDat,2);
flowIpMDL = polyfitn([NDDat,PVDat],IpDat,2);
flowIpDLMDL = polyfitn([NDDat,PVDat],IpDLDat,2);
dhjMDL = polyfitn([NDDat,PVDat],dhjDat,2);

NDContRange = linspace(min(NDDat),max(NDDat));
NDContRange = NDContRange(:);
PVmaxContRange = polyval(mdlQuad,NDContRange);

MDLlist = {flowrateMDL,flowvelMDL,flowqMDL,flowReMDL,flowIpMDL,flowIpDLMDL,dhjMDL}; % cell array of all models
for i = 1:length(MDLlist)
    polyplotn(MDLlist{i},[min(NDDat),min(PVDat)],[max(NDDat),max(PVDat)]);
    xlabel("Nozzle diameter (mm)")
    ylabel("Pump Voltage (V)")
    hold on
    scatter(NDDat,PVDat,50,"*","magenta")
    plot(NDContRange(PVmaxContRange<=5),PVmaxContRange(PVmaxContRange<=5))
    hold off
end

%% find pumpV for given nozzle and output

ndTarget = ndAvail(4); % nozzle diameter target (mm)
yTarget = 12000; % the target mdl output (Re)

tempMDL = flowReMDL;

% Evaluate the model
nt = size(tempMDL.ModelTerms,1);
yconst = -yTarget;
newCoeff = tempMDL.Coefficients;
for i = 1:nt
    newCoeff(i) = tempMDL.Coefficients(i).*ndTarget.^tempMDL.ModelTerms(i,1);
end

newModelterms = [2;1;0];
newModelcoeff = newModelterms;
for i = 1:3
    newModelcoeff(i) = sum(tempMDL.Coefficients(tempMDL.ModelTerms(:,2)==newModelterms(i)));
end

OptimPoly = newModelcoeff;
OptimPoly(3) = OptimPoly(3)-yTarget;
pvTarget = roots(OptimPoly); % find pv value that produces desired outcome 
pvTarget = pvTarget(pvTarget>min(PVDat) & pvTarget<max(PVDat)); % select values within PV range

%% Additional

% contour plot of interpolated values?
% figure
% contour(NDDat,PVDat,ReDat)
% xlabel("Nozzle diameter (mm)")
% ylabel("Pump Voltage (V)")
% hold on
% scatter(NDDat,PVDat,50,"*","magenta")
% plot(NDContRange(PVmaxContRange<=5),PVmaxContRange(PVmaxContRange<=5))
% hold off

%% Flow rate test for electrolyte

% Notes
% - Pump struggled at low nozzle diameter more for electrolyte than water
% - Pump outputted a greater mass and volumetric flow rate when flow was
% established

[filename,filepath] = uigetfile("*.csv"); % find csv file
rawDat = readmatrix(filepath+"/"+filename);
numDat = length(rawDat);

% values from https://www.omnicalculator.com/physics/water-viscosity
% assuming T = 20C
elecRho = 1143.3; % water density (kg/m3)
elecMu = 1.0016*10^-3; % dynamic viscosity
elecNu = elecMu/elecRho; % kinematic viscosity (m2/s) of water @20C

NDDat = rawDat(:,1); % Nozzle diameter (mm) data column vector
NADat =  pi/4*NDDat.^2; % Nozzle area (mm2) data column vector
PVDat = rawDat(:,2); % Pump voltage (V) data column vector
VdotDat = rawDat(:,3); % Vol flow rate (mL/min) data column vector
VdotErrDat = rawDat(:,4); % error in (mL/min)
VdotDatm3s = VdotDat/(60*10^6); % Vol flow rate (m3/s) data column vector

dhjVdotDat = 1.6*elecNu^(-0.295)*1000*VdotDatm3s.^0.703; % hydraulic jump diameter (mm) according to Kuraan (Brechet and Neda)

vDat = VdotDatm3s./(NADat/10^6); % Flow velocity (m/s) data column vector
qDat = 0.5*elecRho*vDat.^2; % dynamic pressure q (Pa)

ReDat = vDat.*(NDDat/1000)/elecNu; % Reynold number for flow in a pipe

dhjReDat = 0.074*(pi/8)^0.25*NDDat.^0.75.*ReDat.^0.75.*(vDat.^2/9.81).^(1/12); % hydraulic jump diameter (mm) according to Choo
% dhjReDat = 1000*0.074*(pi/8)^0.25*(NDDat/1000).^-0.25.*ReDat.^0.75.*(vDat.^2/9.81).^(1/12); % hydraulic jump diameter (mm) according to Choo
% dhjReDat = 0.074*(pi/8)^0.25*NDDat.*(NDDat/1000).^-0.25.*ReDat.^0.75.*(vDat.^2/9.81).^(1/12); % hydraulic jump diameter (mm) according to Choo

IpDat = qDat.*VdotDatm3s; % Impingement power
IpDLDat = (pi/8)*vDat.^3.*(NDDat/1000).^2./(9.81^(1/3)*elecNu^(7/3)); % dimensionless impingement power

dhjIpDLDat = 0.066*NDDat.*IpDLDat.^0.25; % hydraulic jump diameter (mm) from Choo

dhjDat = mean([dhjVdotDat,dhjIpDLDat],2); % mean hydraulic jump diameter (mm)

flowrateMDL = polyfitn([NDDat,PVDat],VdotDat,2);
