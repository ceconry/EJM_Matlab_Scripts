function surfaceRoughness = getSurfaceRoughness(xData,zData,ln)
%getSurfaceRoughness gets the surface roughness from a profile vector
%   zData - is a column vector of a profile, the zData in microns
%   xData - is a column vector of the xData in mm
%   ln - is the evaluation length in mm
%   surfaceRoughness - is a struct containing various surface roughness values

% values are computed in accordance with EN ISO 21920

%% prep for computation
% debugging
% xData = grooveXDat - grooveXDat(1);
% zData = grooveZDat_detrend;
% ln = 4;

 % force column vectors
xData = xData(:);
zData = zData(:);

% zero the first x value
if xData(1) ~= 0
    xData = xData - xData(1);
end

% get Gaussian filter library
addpath("B51005_Open profile Gaussian filter library");

% compute profile parameters
lcFrac=5; % the fraction of the evaluation length ln
lc=ln/lcFrac; % cut-off wavelength to distinguish roughness from waviness
% lc is anywhere from 1/5 to 1/10 of max relevant wavelength

nData = length(zData); % number of datapoints
lProfile = xData(end);
dxData = lProfile /(nData-1); % distance between datapoints in mm
% dx = mean(diff(xData)); % gives the same actually nvm
lProfileEst = dxData*(nData-1);

% check that ln is longer than lProfile
if ln>lProfile
    error("eval length (ln) is greater than the profile length\n")
end

%% isolate a profile of length ln

lnId = round(ln/dxData); % num ids that make up ln

midId = round(nData/2); % midpoint of profile
startId = midId - round(lnId/2); % start of measurement profile
% endId = midId + round(lnId/2); % end of measurement profile
endId = startId + lnId; % end of measurement profile

lnEst = (endId-startId)*dxData; % validate that this equals ln

rawProfileX = xData(startId:endId) - xData(startId);
rawProfileZ = zData(startId:endId);

n = length(rawProfileZ);
dx = ln /(n-1);

%% generate the primary profile
% DSP low pass filter to attenuate very low wavelength information

% common lc for the roughness profile is 0.8mm and corresponds with
ls = 0.0025; % (mm) common cutoff wavelength for the pprofile

%{
padding = 'constant';
pprofile = gfltlin(rawProfileZ,dx,ls,padding);

% pprofile = highpass(rawProfileZ,1/dx,1/ls);

figure
plot(rawProfileX,rawProfileZ)
xlabel("X (mm)")
ylabel("Z (\mu m)")
title("Profile being analysed")

hold on
plot(rawProfileX,pprofile)
hold off
%}
pprofile = rawProfileZ(:); % because ls was shorter than dx, rather than a multiple of it
pprofile = pprofile'; % force row vector

%% Generate the roughness profile
% DSP high pass filter to cutoff any wavelengths above the cutoff
% wavelength lc which is equal to ln/5

% actually just subtract the low pass filtered profile

%% Isolate waviness

padding = 'constant';
wprofile = gfltlin(pprofile,dx,lc,padding);
% wprofile = gfltlin(zData,dxData,lc,padding); % debug
rprofile = pprofile - wprofile;


figure
plot(rawProfileX,pprofile)
xlabel("X (mm)")
ylabel("Z (\mu m)")
title("Profile being analysed")

hold on
plot(rawProfileX,wprofile)
plot(rawProfileX,rprofile)
hold off
%}

%% Ra calculation

diff = rprofile - mean(rprofile); % should be the absolute value of the discrepancy from the mean
Ra = mean(abs(diff));

%% Rq calculation

Rq = rms(diff);

%% Rz calculation

%{
for j=1:lcFrac
    jBound = round(n*(j-1)/lcFrac+1):round(n*j/lcFrac);
    [pks,pkloc]=findpeaks(rprofile(jBound),'MinPeakDistance',100);
    invrprofile=rprofile*-1;
    [dips,diploc]=findpeaks(invrprofile(jBound),'MinPeakDistance',100);
    
    [~, ind1] = sort(pks,'descend');
    [~, ind2] = sort(dips,'descend');
    maxVal=pks(ind1(1));
    minVal=dips(ind2(1));
    
    Rzi(j) = maxVal+minVal;
end
Rz=mean(Rzi);

for j=1:lcFrac
    jBound = round(n*(j-1)/lcFrac+1):round(n*j/lcFrac);
    maxVal=abs(max(rprofile(jBound)));
    minVal=abs(min(rprofile(jBound)));
    Rzi(j) = maxVal+minVal;
end
Rz=mean(Rzi);
%}

for j=1:lcFrac
    jBound = round(n*(j-1)/lcFrac+1):round(n*j/lcFrac);
    % maxVal=max(rprofile(jBound));
    % minVal=min(rprofile(jBound));
    % Rzi(j) = maxVal-minVal;
    Rzi(j) = peak2peak(rprofile(jBound));
end
Rz=mean(Rzi);

%% save the variables into a struct

surfaceRoughness.Ra = Ra;
surfaceRoughness.Rq = Rq;
surfaceRoughness.Rz = Rz;

end
