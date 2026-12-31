function surfaceRoughness = getSurfaceRoughness(profileMat)
%getSurfaceRoughness gets the surface roughness from a profile vector,
%where the values are the elevation in nm
%   profileMat - is matrix where each column represents parallel profiles
%   or actually nvm it is a cell array
%   surfaceRoughness - is a struct containing various surface roughness
%   values that quantify the surface microgeometry

numProfiles = width(profileMat);

% get library
addpath("Surface roughness Matlab\B51005_Open profile Gaussian filter library");

for i = 1:numProfiles
    zData = transpose(profileMat{i});
    ln = 4; % the evaluation length of the calculations
    lProfile=abs(zData(end)); % total profile length of scan in mm

    % check that ln is longer than lProfile
    if ln>lProfile
        error("eval length (ln) is greater than the profile length\n")
    end

    lcFrac=5; % the fraction of the evaluation length ln
    lc=ln/lcFrac; % cut-off wavelength to distinguish roughness from waviness
    % lc is anywhere from 1/5 to 1/10 of max relevant wavelength

    zData = zData(1:end-1); % elevation in nm
    
    % n = length(pprofile);
    % dx = ln /(n-1); % distance between datapoints in mm

    nData = length(zData);
    dxData = lProfile /(nData-1);
    %% Isolate striation within profile
    
%     mid = round(n/2);
%     valRange = round(n/6);
%     pprofile = pprofile(mid-valRange:mid+valRange);
    
    iBound = findchangepts(zData,'MaxNumChanges',2);
    if length(iBound)<2
        iBound = [1,nData];
    end
    % Redefine profile to region of interest
    pprofile = zData(iBound(1):iBound(2));

    n = length(pprofile);
    lProfile=n*dxData; % scan length mm

    if ln>lProfile
        %there's no grooves, just use the original signal
        pprofile = zData;

        n = length(pprofile);
        lProfile=n*dxData; % scan length mm
    end

    if ln<lProfile
    %% Isolate the evaluation profile

    lnId = round(ln/dxData); % num ids that make up ln

    midId = round(n/2); % midpoint of profile
    startId = midId - round(lnId/2); % start of measurement profile
    % endId = midId + round(lnId/2); % end of measurement profile
    endId = startId + lnId; % end of measurement profile
    
    % lnEst = (endId-startId)*dxData; % validate that this equals ln
    
    % xprofile = xData(startId:endId) - xData(startId);
    pprofile = pprofile(startId:endId);
    
    n = length(pprofile);
    dx = ln /(n-1);
    end
    %% Isolate waviness

    pprofile = pprofile/1000; % elevation in microns

    padding = 'constant';
    wprofile = gfltlin(pprofile,dx,lc,padding);
    rprofile = pprofile - wprofile;
    
    %{
    figure
    plot(pprofile)
    ylabel("Z (\mu{}m)")
    title("Profile being analysed")
    
    hold on
    plot(wprofile)
    plot(rprofile)
    hold off
    %}

    %% Ra calculation
    % ----- Ra Calculation -----
    % diff = abs(rprofile) - mean(rprofile);
    % Ra(i) = (1/n)*sum(diff);
    diff = rprofile - mean(rprofile); % should be the absolute value of the discrepancy from the mean
    Ra(i) = mean(abs(diff));

    %% Rz calculation
    
    % ----- Rz Calculation -----
    
    for j=1:lcFrac
        jBound = round(n*(j-1)/lcFrac+1):round(n*j/lcFrac);
        % maxVal=max(rprofile(jBound));
        % minVal=min(rprofile(jBound));
        % Rzi(j) = maxVal-minVal;
        Rzi(j) = peak2peak(rprofile(jBound));
    end
    Rz(i)=mean(Rzi);

    % old way (inefficient)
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
    Rz(i)=mean(Rzi);
    %}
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