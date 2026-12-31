clear; clc; close all; % resets Venv

% takes in an image and can be used to measure the pixel distance in the image
% a scale can be taken from the image itself or a file

%% Get pixel scale

scaleFromImg = true;
% get the scale from an image
% otherwise get it from a file

if scaleFromImg
    % image must be png or jpg
    [filename,filepath] = uigetfile(["*.png";"*.jpg"]); % read in jpg or png
    % for indexed images (.tif), need to convert into an RGB image as well
    
    imgFileLoc = filepath+"/"+filename;
    
    % note that imread can be used to read urls also
    rawImg = imread(imgFileLoc); % import the raw image file
    DblImg = double(rawImg); % convert from uint to double (for math)
    gsImg = im2gray(rawImg); % gray-scale image

    imshow(rawImg)
    imDistObj = imdistline;
    
    numPxlScl = 561; % number of pixels making the scale length
    numMcrnScl = 1000; % number of microns making the scale length
    pxlScale = numMcrnScl/numPxlScl; % number of microns per pixel
else

    [filename,filepath] = uigetfile("*.csv"); % read in filename and filepath
    pxlScaleFileLoc = filepath+"/"+filename;
    
    rawDat = readmatrix(pxlScaleFileLoc);
    
    % obj setting
    % 1 = 5x, 2 = 10x, 3 = 20x, 4 = 50x, 5 = 100x
    objSetting = 1; 
    pxlScale = rawDat(objSetting,2); % microns per pxl
end


%% return pixel distance in microns
distPxl = 2000; % distance measured in pxls
distMicron = distPxl * pxlScale; % distance measured in microns

imgSizeMicron = size(gsImg) .* pxlScale; % image size in microns
