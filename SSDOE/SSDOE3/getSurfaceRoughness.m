function surfaceRoughness = getSurfaceRoughness(profileMat)
%getSurfaceRoughness gets the surface roughness from a profile vector,
%where the values are the elevation in nm
%   profileMat - is matrix where each column represents parallel profiles
%   or actually nvm it is a cell array
%   surfaceRoughness - is a struct containing various surface roughness
%   values that quantify the surface microgeometry

numProfiles = width(profileMat);
padding = 'constant';

% get library
addpath("Surface roughness Matlab\B51005_Open profile Gaussian filter library");

for i = 1:numProfiles
    pprofile = transpose(profileMat{i});
    ln=abs(pprofile(end)); % total profile length of scan in mm
    lcFrac=5; % the fraction of the evaluation length ln
    lc=ln/lcFrac; % cut-off wavelength to distinguish roughness from waviness
    % lc is anywhere from 1/5 to 1/10 of max relevant wavelength
    pprofile = pprofile(1:end-1); % elevation in mm
    
    n = length(pprofile);
    dx = ln /(n-1); % distance between datapoints in mm
    
    lnspec = 0;
    if lnspec
    %% Isolate section of specified length
    
    
    
    else
    %% Isolate striation within profile
    
%     mid = round(n/2);
%     valRange = round(n/6);
%     pprofile = pprofile(mid-valRange:mid+valRange);
    
    iBound = findchangepts(pprofile,'MaxNumChanges',2);
    bufRange = 2000;
    if length(iBound)<2
        iBound = [1,n];
    end
    % Redefine profile to region of interest
    pprofile = pprofile(iBound(1)+bufRange:iBound(2)-bufRange);
    n = length(pprofile);
    ln=n*dx; % scan length mm
    lc=ln/lcFrac; % cut-off wavelength to distinguish roughness from waviness
    pprofile = pprofile/1000; % elevation in microns
    end
    %% Isolate waviness
    wprofile = gfltlin(pprofile,dx,lc,padding);
    rprofile = pprofile - wprofile;
    %% Ra calculation
    % ----- Ra Calculation -----
    diff = abs(rprofile) - mean(rprofile);
    Ra(i) = (1/n)*sum(diff);
    %% Rz calculation
    
    % ----- Rz Calculation -----
    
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
    Rz(i)=mean(Rzi);
    
    % ----- RzJIS Calculation -----    
%     pks=findpeaks(rprofile,'MinPeakDistance',100);
%     invrprofile=rprofile*-1;
%     dips=findpeaks(invrprofile,'MinPeakDistance',100);
% 
%     [~, ind1] = sort(pks,'descend');
%     [~, ind2] = sort(dips,'descend');
%     maxVals=pks(ind1(1:5));
%     minVals=dips(ind2(1:5));
%     Rz(i)=mean(maxVals+minVals);
end

surfaceRoughness.Ra = Ra;
surfaceRoughness.Rz = Rz;

end

% function fprofile = filterProfile(profile)
% 
% end