% file read by ProcessConfocalScanCSV.m

%% get the surface roughness (bootleg)

% get the surface roughness using detrended signal

sampleRange = round(length(grooveXDat)/2);
sampleRangeHalf = round(sampleRange/2);
sampleRangeId = [sampleRange-sampleRangeHalf,sampleRange+sampleRangeHalf];

grooveZDat_sample = grooveZDat(sampleRangeId(1):sampleRangeId(end));
grooveXDat_sample = grooveXDat(sampleRangeId(1):sampleRangeId(end));

% breakpoints in the trend (don't need endpoints)
numBP = 4; % number of breakpoints (add 1 to include the initial point due to fencepost error)
numSec = numBP+1; % number of sampling regions (added the 1)
% bpLoc = 1:round(length(grooveZDat_sample)/(numSec)):length(grooveZDat_sample); % includes endpoints? omit later
bpLoc = 1:length(grooveZDat_sample)/(numSec):length(grooveZDat_sample); % includes endpoints, omit later

if length(bpLoc)~=numSec+1
    bpLoc = [bpLoc,length(grooveZDat_sample)];  
end

% ************ doesn't always include the proper end value *************

grooveZDat_detrendedgroove = detrend(grooveZDat_sample,3,bpLoc(2:end-1),"omitnan","SamplePoints",grooveXDat_sample);
% grooveZDat_detrendedgroove = detrend(grooveZDat_sample,3,1:2:length(grooveZDat_sample),"omitnan","SamplePoints",grooveXDat_sample);

figure
plot(grooveXDat_sample,grooveZDat_detrendedgroove)
xlabel("X (mm)")
ylabel("Z (\mu m)")
title("The detrended groove profile, particularly scan")

% Ra is the mean absolute deviation
Ra = mad(grooveZDat_detrendedgroove); % Ra in microns

% Rz is the mean elevation range across multiple sampling regions (will use
% same as breakpoints (+1 for fencepost error)

for i = 1:numSec
    grooveSample = grooveZDat_detrendedgroove(bpLoc(i):bpLoc(i+1));
    Rzi(i) = range(grooveSample);
end

Rz = mean(Rzi);
