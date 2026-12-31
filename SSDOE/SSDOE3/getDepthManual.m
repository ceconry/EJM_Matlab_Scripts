function depth = getDepthManual(profileMat)
%getDepthManual isolates individual profiles from a profile vector,
% where the values are the elevation in nm and the user specifies what is
% part of the grooves
%   profile - elevation array with grooves within. final value is total
%   scan length

ln=abs(profileMat(end)); % total profile length of scan in mm
tempprofile = profileMat(1:end-1); % elevation in nm
datDist = ln/(length(tempprofile)-1); % distance between each datapoint
X = 0:datDist:ln; % array of position of each datapoint
X=X';

%% Rotate profile to be approximately flat
% Get linear model for first and last datapoint
skewModel = fitlm([X(1),X(end)],[tempprofile(1),tempprofile(end)]);

ySkew = feval(skewModel,X);
tempprofile = tempprofile - ySkew;

%% Isolate grooves within profile


numDP = length(tempprofile);
Xid = 1:numDP;

% Plot profile for selecting groove edges
figure('Name','Select changepoints of grooves')
plot(Xid,tempprofile);

[grooveEdges,~] = ginput; % Acquire the index of changepoints
numEdges = length(grooveEdges);

while mod(numEdges,2) % while numEdges is an odd number
    % keep asking
    [grooveEdges,~] = ginput; % Acquire the index of changepoints
    numEdges = length(grooveEdges);
end
grooveEdges = round(grooveEdges);
grooveEdgestemp = [grooveEdges;numDP];

numSections = numEdges + 1;

previ = 0;
for i = 1:numSections
    sec = (previ+1):grooveEdgestemp(i);
    profSec{i} = tempprofile(sec);
    XSec{i} = X(sec);
    
    previ = grooveEdgestemp(i);
end

% Isolate surfaces
% for loop for accessing odd index
Xsurf = [];
profSurf = [];
for i = 1:2:numSections
    Xsurf = [Xsurf;XSec{i}];
    profSurf = [profSurf;profSec{i}];
end

% % Isolate grooves
% % for loop for accessing even index
% for i = 2:2:numSections
%     
% end

%% Plots for debugging
% showPlots = false;
% 
% if showPlots
%     figure('Name','Show change points on profile')
%     plot(X,tempprofile);
%     hold on
%     scatter(X(grooveEdges),tempprofile(grooveEdges));
%     hold off
% end

%% Fit curve to surface
% Quadratic model should do the job for slanted workpiece, but also
% concave/convex workpiece

workpieceSurf = fit(Xsurf,profSurf,'poly2');
ySurf = feval(workpieceSurf,X);
levProf = tempprofile - ySurf;


figure('Name','Show workpiece surface')
% plot(workpieceSurf,Xsurf,profSurf);
% plot(workpieceSurf,X,tempprofile);
plot(X,levProf);
hold on
scatter(X(grooveEdges),levProf(grooveEdges));
hold off

%% Get the depth

previ = 0;
for i = 1:numSections
    sec = previ+1:grooveEdgestemp(i);
    lvlProfSec{i} = tempprofile(sec) - ySurf(sec);
    
    previ = grooveEdgestemp(i);
end

% Get depth of grooves
j = 1;
for i = 2:2:numSections
    surfElev = mean([median(lvlProfSec{i-1}),median(lvlProfSec{i+1})]);
    depth(j) = min(lvlProfSec{i}) - surfElev;
    j=j+1;
end

end
