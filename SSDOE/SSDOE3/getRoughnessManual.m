function [Ra,Rz] = getRoughnessManual(profileMat)
% getRoughnessManual isolates individual profiles from a profile vector,
% where the values are the elevation in nm and the user specifies what is
% part of the grooves
%   profileMat - elevation array with grooves within in imcrons. final 
%                value is total scan length

% get library
addpath("Surface roughness Matlab\B51005_Open profile Gaussian filter library");

ln=abs(profileMat(end)); % total profile length of scan in mm
mprofile = profileMat(1:end-1)./1000; % full measured profile in microns
n = length(mprofile); % number of datapoints
dx = ln/(n-1); % distance between each datapoint
X = 0:dx:ln; % array of position of each datapoint
X=X';


%% Rotate profile to be approximately flat
% Get linear model for first and last datapoint
skewModel = fitlm([X(1),X(end)],[mprofile(1),mprofile(end)]);

ySkew = feval(skewModel,X);
mprofile = mprofile - ySkew;

%% Select groove centre
proffig = figure('Name','Select changepoints of grooves');
plot(1:n,mprofile);

[grooveMids,~] = ginput; % Acquire the index of changepoints
grooveMids = round(grooveMids);
numGrooves = length(grooveMids);

%% Sample length
% Ra: 0.006 to 0.02 microns     then lr = 0.08 and ln = 0.4 mm
% Ra: 0.02 to 0.1 microns     then lr = 0.25 and ln = 1.25 mm
% Ra: 0.1 to 2 microns     then lr = 0.8 and ln = 4 mm
% Ra: 2 to 10 microns     then lr = 2.5 and ln = 12.5 mm
% Ra: 10 to 80 microns     then lr = 8 and ln = 40 mm

lr = 0.8; %% mm sample length
ln = 4; % mm evaluation length
lcFrac = round(ln/lr); % number of sections to split profile

n = round(ln/dx); % new eval length sample size
nmp = round(n/2);

%% Isolate section of profile for calculation

padding = 'constant'; % padding for gaussian filter
for i = 1:numGrooves
    mp = grooveMids(i);
    scanRange = (mp-nmp):(mp+nmp);

    pprofile = mprofile(scanRange); % measured profile in nm
    n = length(pprofile); % number of datapoints
    ln = (n-1)*dx;
    X = 0:dx:ln; % array of position of each datapoint
    X=X';
    
    % plot region of interest
    figure(proffig)
    hold on
    plot(scanRange,pprofile);
    hold off
    
%% Apply profile filter
% Open profile filter for linear scans
% Closed profile filter for scans measured around a cylinder
    
    wprofile = gfltlin(pprofile',dx,lr,padding)';
    rprofile = pprofile - wprofile;
    
%     gfig = figure('Name','Plot of region of interest');
%     hold on
%     plot(pprofile)
%     plot(wprofile)
%     plot(rprofile)
%     hold off
    
%% Compute roughness
    % ----- Ra Calculation -----
    diff = rprofile - mean(rprofile); % should be the absolute value of the discrepancy from the mean
    Ra(i) = mean(abs(diff));
    
    % ----- Rz Calculation -----
    for j=1:lcFrac
        jBound = round(n*(j-1)/lcFrac+1):round(n*j/lcFrac);
        Rzi(j) = peak2peak(rprofile(jBound));
    end
    Rz(i)=mean(Rzi);

end

% close(proffig);
end
