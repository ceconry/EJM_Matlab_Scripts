clear; clc; close all; % resets Venv

%% Read in image

% image must be png or jpg
[filename,filepath] = uigetfile(["*.png";"*.jpg"]); % read in filename and filepath
% for indexed images (.tif), need to convert into an RGB image as well

% note that imread can be used to read urls also
rawImg = imread(filepath+"/"+filename); % import the raw image file
rawImg = imresize(rawImg,[1080,1920]); % resize the image to 1920x1080p
DblImg = double(rawImg); % convert from uint to double (for math)

%% Plot the image

% based on "Matlab identifying round objects" tutorial

% plot the raw image
figure
tl = tiledlayout("flow","TileSpacing","tight");
nexttile
imshow(rawImg)
title("The raw image")

% make the image Grayscale

gsImg = im2gray(rawImg); % gray-scale image
nexttile
imshow(gsImg)
title("The gray-scale image")

% make the image binarized black or white

binarizeMthd = 4;

switch binarizeMthd

    case 1
        % compute based on the gray thresh
        % bwImg = imbinarize(gsImg); % black or white image
        grayLvl = graythresh(gsImg); % calculate grayscale global threshold
        bwImg = imbinarize(gsImg,grayLvl*0.5); % black or white image

    case 2
        % compute based on otsuthresh instead (using numBins)
        numBins = 16;
        [binCounts,~] = imhist(rawImg,numBins);
        otsuLvl = otsuthresh(binCounts);
        bwImg = imbinarize(gsImg,otsuLvl*0.5); % black or white image

    case 3
        % compute using a fixed global threshold
        bwImg = imbinarize(gsImg,0.35); % black or white image
    case 4
        % compute using an adaptive threshold
        bwImg = imbinarize(gsImg,"adaptive",Sensitivity = 1);
    otherwise
        error("Invalid binarizing method")
end

bwImgInv = ~bwImg; % inverted so the pits are white

nexttile
imshow(bwImgInv)
title("The black or white image")

% Remove non-pits from the image

% remove objects with fewer than this number of pixels
minObjPxl = 100;
bwImgPits = bwareaopen(bwImgInv,minObjPxl);

nexttile
imshow(bwImgPits)
title("The black or white image, but only the pits")

% remove gaps in pits
pxr = 3;
SEobj = strel("disk",pxr); % define a structuring element disk of px radius pxr
bwImgFinal = imclose(bwImgPits,SEobj);

% fill any holes in pits
bwImgFinal = imfill(bwImgFinal,"holes"); % fill any holes in the pits

nexttile
imshow(bwImgFinal)
title("The black or white image, but with cleaned pits")

% Obtain object boundaries
[BoundPxls,BoundLbls] = bwboundaries(bwImgFinal,"noholes");

numPits = length(BoundPxls); % number of objects including the scalebar unfortunately

nexttile
imshow(label2rgb(BoundLbls,@prism,[.5,.5,.5]))
hold on
for i = 1:numPits
    tempBoundPxls = BoundPxls{i};
    plot(tempBoundPxls(:,2),tempBoundPxls(:,1),"k",LineWidth=0.5)
    pitPxls(i) = length(tempBoundPxls); % how many pxls in this pit
end
title("The objects in different colours with highlighted boundaries")
hold off

% print number of pits
disp("The number of pits are: " + numPits)

% print pxl area of pits
ttlPxls = height(bwImgFinal)*width(bwImgFinal);
% pitAreaRatio = sum(pitPxls)/ttlPxls;
% doesn't work, because these are just the pxls for the pit boundaries

pitAreaRatio = sum(bwImgFinal,"all")/ttlPxls;
disp("The ratio of area taken up by pits is: " + pitAreaRatio)