function depth = getDepth(profileMat)
%getProfile isolates individual profiles from a width profile vector,
%where the values are the elevation in nm
%   profileMat - is matrix where each column represents parallel profiles
%   or actually nvm it is a cell array
%   surfaceRoughness - is a struct containing various surface roughness
%   values that quantify the surface microgeometry

numProfiles = width(profileMat);
% if there are n profiles then they should scan across n striations
% at least in this experiment arbitrarily
% therefore numStriations = numProfiles

%% go through all scans
for i = 1:numProfiles
    % trprofile = transpose(profileMat{i});
    trprofile = profileMat{i};
    ln=abs(trprofile(end)); % total profile length of scan in mm
    trprofile = trprofile(1:end-1); % elevation signal in microns
    
    %% Isolate striations within profile
    
    % for just profile parameters, don't need noise (roughness), denoise
    
    % need groove width so groove depth is not filtered out
    % grooveWidth = 1000; % estimated groove width in samples
    
%     denoisedProfile = wdenoise(trprofile);
%     filtProfile = lowpass(trprofile,0.01);
%     filtProfile = smooth(trprofile,'rloess',grooveWidth);
    filtProfile = smoothdata(trprofile,'gaussian',250);
    
    % expected prominence, should be at least sixth the range of y values
    minPromProf = peak2peak(filtProfile)/10;
    
    % locate grooves within profile data, and max depth
%     [reldepths{i},depthLoc{i},grooveWidth{i},promProf{i}]=findpeaks((-filtProfile),'NPeaks',4,'MinPeakProminence',minPromProf);
%     [reldepths,depthLoc,grooveWidth,promProf]=findpeaks((-filtProfile),'SortStr','descend','NPeaks',5,'MinPeakProminence',minPromProf);
    
    
    % reldepths is depths, depthloc is groove index
    % grooveWidth is width at half prominence, promProf is prominence of groove
    % findpeaks((-filtProfile),'SortStr','descend','NPeaks',5,'MinPeakProminence',minPromProf,'Annotate','extents')
    [reldepths,depthLoc,grooveWidth,promProf]=findpeaks((-filtProfile),'SortStr','descend','NPeaks',5,'MinPeakProminence',minPromProf);
    reldepths=-reldepths; % convert from peak to valley, represents

    % isolate surface height
    profSamples = 1:length(trprofile);
    isNearSurface = abs(profSamples-depthLoc)>grooveWidth;
    isSurface=isNearSurface(1,:); % is the surface for the first groove
    for j=2:length(reldepths) % check if it is the surface for subsequent grooves
        isSurface= isSurface & isNearSurface(j,:);
    end
    isSurface=isSurface';
    % plot(trprofile(isSurface))
    % meanSurfaceElev = mean(filtProfile(isSurface));

    % generate linear model to detrend data
%     linearFit = fitlm(profSamples(isSurface),filtProfile(isSurface));
    % linearFit = fitlm(profSamples,trprofile,'Exclude',~isSurface);
    linearFit = fitlm(profSamples,filtProfile,'Exclude',~isSurface);
    % plot(linearFit)
%     fitEstProfile = predict(linearFit,profSamples);
    fitEstProfile = linearFit.Fitted;
    procProfile = filtProfile-fitEstProfile;

    % minPromProf = mean(promProf(1:4))/2; % min prominence is half the mean
    
    peakSep = sort(diff(sort(depthLoc)));
    peakSepTyp = 0.75*peakSep(end-1);

    % do it again with new profile
    % findpeaks((-procProfile),'SortStr','descend','NPeaks',5,'MinPeakProminence',minPromProf,'Annotate','extents')
    [reldepths,depthLoc,grooveWidth,promProf]=findpeaks((-procProfile),'SortStr','descend' ...
        ,'NPeaks',5,'MinPeakProminence',minPromProf,'WidthReference','halfheight','MinPeakDistance',peakSepTyp);
    reldepths=-reldepths; % convert from peak to valley, represents
    meanSurfaceElev = mean(procProfile(isSurface)); % should be zero
    
    % get rid of extra grooves (assume its the last one which is the smallest)
    % get rid of extra grooves (assume its the narrowest one)

    % findpeaks((-procProfile),'SortStr','descend','NPeaks',5 ...
    %     ,'MinPeakProminence',minPromProf,'WidthReference','halfheight' ...
    %     ,'MinPeakDistance',peakSepTyp,'Annotate','extents')
    % 
    if length(reldepths)<4    
        figure
        findpeaks((-procProfile),'SortStr','descend','NPeaks',5,'MinPeakProminence',minPromProf,'Annotate','extents')
        error("Not 4 grooves")
    elseif length(reldepths)>4
        % eliminate narrowest groove
        [~,idOutlier] = min(grooveWidth);
        reldepths(idOutlier)=[];
        depthLoc(idOutlier)=[];
        grooveWidth(idOutlier)=[];
        promProf(idOutlier)=[];

    end

    % sort all of the data
    [~,idSort] = sort(depthLoc);
    reldepths = reldepths(idSort);
    depthLoc = depthLoc(idSort);
    grooveWidth = grooveWidth(idSort);
    promProf = promProf(idSort);

    % compute actual machined depth
    % machinedDepths{i}=reldepths-meanSurfaceElev; 
    machinedDepths{i}=reldepths;
    
end

for i = 1:numProfiles
%     for j = 1:numProfiles
%         tempDepth(i,j) = machinedDepths{i}(j);
%     end
    tempDepth(:,i)=machinedDepths{i};
end

% each row is now a depth measurement, each column is a scan
depth.mean=mean(tempDepth,2)./1000; % converts to microns also
depth.stdev=std(tempDepth,0,2)./1000;
depth.stder=depth.stdev/sqrt(numProfiles);

end