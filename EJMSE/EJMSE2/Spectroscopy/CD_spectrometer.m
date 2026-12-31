clear; clc; close all; % resets Venv

% Simple spectroscope script
% imports image and converts to intensity vs wavelength

%% Read in image

% image must be png or jpg
% image must be horizontal with vertical spectral lines
% image must have the centre of the slit at the leftmost edge of the image
% this corresponds with violet end of spectrum on the left, and red to the right

[filename,filepath] = uigetfile(["*.jpg";"*.png"]); % read in jpg or png
% for indexed images (.tif), need to convert into an RGB image as well

% note that imread can be used to read urls also
rawSpectrumImg = imread(filepath+"/"+filename); % import the raw image file
DblSpectrumImg = double(rawSpectrumImg); % convert from uint to double (for math)

%% Preprocess data and plot images

% display raw image
specImg = figure;
image(rawSpectrumImg)
% imshow(rawSpectrumImg) % this one preserves the original pixel scale
% or maybe they both preserve image scale I dunno what I'm talking about

for i = 1:3
    colIntensity{i} = DblSpectrumImg(:,:,i); % separate colours of each pixel
end
totIntensity = colIntensity{1} + colIntensity{2} + colIntensity{3}; % sum overall pixel intensity (r + g + b)

% plot light intensities near centre

midRow = round(height(totIntensity)/2);
rangeFactor = 0.1; % percent of vertical pixels used above then below the middle
midRowRange = midRow-round(midRow*rangeFactor) : midRow+round(midRow*rangeFactor);
figure(specImg)
hold on
yline([min(midRowRange),max(midRowRange)],"--r",["Lower limit","Upper limit"],"LineWidth",2);
hold off
totIntensityMidRow = totIntensity(midRowRange,:,:);
meanIntensityMidRow = mean(totIntensityMidRow);

% totIntensityMidRow = totIntensity(midRow,:,:); % just use the middle row of pixels

intImg = figure;
plot(meanIntensityMidRow) % plot the mean intensity for the midRowRange

% take the colours from the images and approximate their wavelengths

%% Identify spectral peaks

% requires the leftmost pixel to be the origin, which is the centre of the slit

% for a fluorescent bulb, there should be five apparent peaks
% from left to right they are
% 1st line: blue @ 436.6 nm, 3rd line: green @ 542.4 nm, 5th line: red @ 611.6 nm


% easiest to simply omit the start of the signal, or redo the signal so 
% that the start of it is at some constant value.
startSignal = round(0.25*length(meanIntensityMidRow)); % how many pixels from left should be omitted
lightSignal = meanIntensityMidRow;
lightSignal(1:startSignal) = lightSignal(startSignal); % remove the starting pixels

% smooth the signal?
% lightSignal = smoothdata(lightSignal,"loess");

% get the peaks
peakDist = 10; % number of pixels between peaks
peakProm = range(lightSignal)/15;
[specPeaks,specPeaksId] = findpeaks(lightSignal,...
    "SortStr","descend",...
    "NPeaks",5,...
    "MinPeakDistance",peakDist,...
    "MinPeakProminence",peakProm); % find 6 most prominent peaks (first peak should be the slit itself)
% try annotate name-value pair?

% graph it
figure
findpeaks(lightSignal,...
    "SortStr","descend",...
    "NPeaks",5,...
    "MinPeakDistance",peakDist,...
    "MinPeakProminence",peakProm, ...
    "Annotate","Extents")

% note that the above are in descending order
% reorder to be in ascending pixel order (left to right)
specPeaksId = sort(specPeaksId(:));
specPeaks = meanIntensityMidRow(specPeaksId);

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
    peakLambda = [436.6,NaN,542.4,NaN,611.6];
else
    peakLambda = [436.6,NaN,542.4,611.6];
end


LambdaMdl = fitlm(specPeaksId,peakLambda);

% print out model
disp("y = " + LambdaMdl.Coefficients.Estimate(2) + " x + " + LambdaMdl.Coefficients.Estimate(1))
disp("RMSE = " + LambdaMdl.RMSE + " nm")

%% additional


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

