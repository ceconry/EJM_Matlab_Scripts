function profile = getProfile(profileMat)
%getProfile isolates individual profiles from a profile vector,
%where the values are the elevation in mm
%   profileMat - is matrix where each column represents parallel profiles
%   or actually nvm it is a cell array
%   profile - is an elevation signal

numProfiles = width(profileMat);
% if there are n profiles then they should scan across n striations
% at least in this experiment arbitrarily
% therefore numStriations = numProfiles

%% go through all scans
for i = 1:numProfiles
    trprofile = transpose(profileMat{i});
    ln=abs(trprofile(end)); % total profile length of scan in mm
    trprofile = trprofile(1:end-1); % elevation in mm
    
    %% Isolate striations within profile
    
    lenprof = length(trprofile);
    numEdges = numProfiles*2;
    iBound = findchangepts(trprofile,'MaxNumChanges',numEdges);
    
    % fix issues with cutoff of profile at beginning or end
    % trprofile(round(mean([iBound(1),iBound(2)])))
    if length(iBound) < numEdges
        if trprofile(round(iBound(1)/2)) < trprofile(1) && trprofile(round(iBound(1)/2)) < trprofile(iBound(1))
            iBound = [1,iBound];
        end
        if trprofile(round(mean([iBound(end),lenprof]))) < trprofile(end) && trprofile(round(mean([iBound(end),lenprof]))) < trprofile(iBound(end))
            iBound = [iBound,lenprof];
        end
    end
    
    for j = 1:numProfiles
        jStriation = 2*j-1;
        profile{i,j} = trprofile(iBound(jStriation):iBound(jStriation+1));
    end
end
    
end