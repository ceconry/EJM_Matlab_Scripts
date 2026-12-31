clear; clc; close all; % resets Venv

% Simple spectroscope script
% imports image and converts to intensity vs wavelength

% changed so that input image has entire slit to the left
% centre of image is to be found by findpeaks

%% Read in image

% image must be png or jpg
% image must be horizontal with vertical spectral lines
% image must have
% this corresponds with violet end of spectrum on the left, and red to the right

[filename,filepath] = uigetfile(["*.jpg";"*.png"]); % read in jpg or png
% for indexed images (.tif), need to convert into an RGB image as well

% note that imread can be used to read urls also
rawSpectrumImg = imread(filepath+"/"+filename); % import the raw image file
DblSpectrumImg = double(rawSpectrumImg); % convert from uint to double (for math)

%% Isolate intensity and plot images

% display raw image
% imshow(rawSpectrumImg) % this one preserves the original pixel scale
% or maybe they both preserve image scale I dunno what I'm talking about

specImg = figure;
image(rawSpectrumImg)

for i = 1:3
    colIntensity{i} = DblSpectrumImg(:,:,i); % separate colours of each pixel
end
totIntensity = colIntensity{1} + colIntensity{2} + colIntensity{3}; % sum overall pixel intensity (r + g + b)

% plot light intensities near centre

midRow = round(height(totIntensity)/2);
rangeFactor = 0.1; % fraction of vertical pixels used above then below the middle
midRowRange = midRow-round(midRow*rangeFactor) : midRow+round(midRow*rangeFactor);

% graph the midrange
figure(specImg)
hold on
yline([min(midRowRange),max(midRowRange)],"--w",["Upper limit","Lower limit"],...
    "LabelHorizontalAlignment","center","LineWidth",2);
hold off

totIntensityMidRow = totIntensity(midRowRange,:,:);
meanIntensityMidRow = mean(totIntensityMidRow);

totIntensityMiddle = totIntensity(midRow,:,:); % just use the middle row of pixels
% this might be better for cases where spectral lines are not perfectly vertical

intImg = figure;
plot(meanIntensityMidRow) % plot the mean intensity for the midRowRange

% take the colours from the images and approximate their wavelengths

%% Identify slit and isolate

lightSignal = meanIntensityMidRow;
% lightSignal = totIntensityMiddle;

% smooth factor
smoothFac = 0.1;
lightSignalSmooth = smoothdata(lightSignal,"loess","SmoothingFactor",smoothFac);

[~,slitCentre] = findpeaks(lightSignalSmooth,...
    "SortStr","descend",...
    "NPeaks",1)

% repeat but plot
figure
findpeaks(lightSignalSmooth,...
    "SortStr","descend",...
    "NPeaks",1, ...
    "Annotate","Extents")

figure(specImg)
hold on
xline(slitCentre,"k","Slit Centre","LineWidth",2,"LabelVerticalAlignment","middle");
hold off

% shorten the new signal
lightSignal = lightSignal(slitCentre:end);

%% Identify spectral peaks

% requires the leftmost pixel to be the origin, which is the centre of the slit

% for a fluorescent bulb, there should be five apparent peaks
% from left to right they are
% 1st line: blue @ 436.6 nm, 3rd line: green @ 542.4 nm, 5th line: red @ 611.6 nm


% easiest to simply omit the start of the signal, or redo the signal so 
% that the start of it is at some constant value.
startSignal = round(0.25*length(lightSignal)); % how many pixels from left should be omitted
lightSignal(1:startSignal) = lightSignal(startSignal); % remove the starting pixels

% smooth the signal? default smoothing factor is 0.25
lightSignalSmooth = smoothdata(lightSignal,"loess","SmoothingFactor",smoothFac);

% get the peaks
peakDist = 10; % number of pixels between peaks
peakProm = range(lightSignal)/15;
[~,specPeaksId] = findpeaks(lightSignalSmooth,...
    "SortStr","descend",...
    "NPeaks",5,...
    "MinPeakDistance",peakDist,...
    "MinPeakProminence",peakProm); % find 6 most prominent peaks (first peak should be the slit itself)
% try annotate name-value pair?

% graph it
figure
findpeaks(lightSignalSmooth,...
    "SortStr","descend",...
    "NPeaks",5,...
    "MinPeakDistance",peakDist,...
    "MinPeakProminence",peakProm, ...
    "Annotate","Extents")

% note that the above are in descending order
% reorder to be in ascending pixel order (left to right)
specPeaksId = sort(specPeaksId(:));

%{
figure(intImg)
hold on
scatter(specPeaksId,specPeaks,100,"red","x")
hold off
%}
%% Calibrate peaks by modelling

% note that the calibration is dependent on the camera being approximately
% the same distance from the slit and by using a constant image resolution
% the diffraction grating distance from the camera lens should be less of
% an issue

if length(specPeaksId) == 5
    peakLambda = [436.6,487.7,546.5,587.6,611.6];
else
    peakLambda = [436.6,487.7,546.5,611.6]; % assume that the fourth peak (yellow) is undetected
end

LambdaMdl = fitlm(specPeaksId,peakLambda);

% print model to console
disp("y = " + LambdaMdl.Coefficients.Estimate(2) + " x + " + LambdaMdl.Coefficients.Estimate(1))
disp("RMSE = " + LambdaMdl.RMSE + " nm")

%% save the model to a file based on img filename
[~,saveFileName,~] = fileparts(filename);
saveFolderName = "CDSpectroMdl";
saveFileName = saveFolderName + "/" + saveFileName + ".mat";
save(saveFileName,"LambdaMdl")

%% additional
%{

% LambdaPred = predict(LambdaMdl,specPeaksId);
% LambdaResi = LambdaPred([1,3,5]) - peakLambda([1,3,5])';

% total pixel range investigated should be double the mercury spectrum
pxlRange = mean(specPeaksId)-range(specPeaksId):mean(specPeaksId)+range(specPeaksId);

pxlRangeLambda = predict(LambdaMdl,pxlRange(:));

%{
figure
plot(pxlRange,pxlRangeLambda)
xlabel("Pixels from slit centre")
ylabel("Wavelength (nm)")
%}

pxlReso = range(pxlRangeLambda)/range(pxlRange); % number of nm per pixel (the resolution)
% note that true spectral resolution would be based on the width of the slit
% true spectral resolution would be the same as the pixel resolution if the slit were one pixel wide
% pixel width from the original image appears to be ~25 pxls which is
slitWidth = 25; % slit width in number of pixels
truePxlReso = pxlReso*slitWidth; % the true spectroscopic resolution

%}

test = nchoosek(1:4,3);