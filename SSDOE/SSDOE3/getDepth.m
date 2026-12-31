function depth = getDepth(profileMat,numDepths)
%getDepth isolates individual profiles from a profile vector,
% where the values are the elevation in nm
%   profile - elevation array with grooves within. final value is total
%   scan length

ln=abs(profileMat(end)); % total profile length of scan in microns
tempprofile = profileMat(1:end-1); % elevation in microns
datDist = ln/(length(tempprofile)-1); % distance between each datapoint
X = 0:datDist:ln; % array of position of each datapoint
X=X';

%% Rotate profile to be approximately flat
% Get linear model for first and last datapoint
skewModel = fitlm([X(1),X(end)],[tempprofile(1),tempprofile(end)]);

ySkew = feval(skewModel,X);
tempprofile = tempprofile - ySkew;

%% Isolate grooves within profile

grooveEdges = findchangepts(profileMat,'MaxNumChanges',2*numDepths,'MinDistance',200);

% shift groove points so that they occur on surface rather than halfway
% down the height of the groove
for i = 1:2:2*numDepths
    grooveWidth = grooveEdges(i+1)-grooveEdges(i); % more like half the groove width
    grooveShift = round(grooveWidth/2); % samples to shift groove edge
    grooveEdges(i) = grooveEdges(i)-grooveShift;
    grooveEdges(i+1) = grooveEdges(i+1)+grooveShift;
end

grooveEdgestemp = [grooveEdges;length(tempprofile)];

numSections = 2*numDepths+1;
previ = 0;
for i = 1:numSections
    sec = previ+1:grooveEdgestemp(i);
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
showPlots = true;

if showPlots
    figure('Name','Show change points on profile')
    plot(X,tempprofile);
    hold on
    scatter(X(grooveEdges),tempprofile(grooveEdges));
    hold off
end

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

%% Get the depth

previ = 0;
for i = 1:numSections
    sec = previ+1:grooveEdgestemp(i);
    lvlProfSec{i} = tempprofile(sec) - ySurf(sec);
    
    previ = grooveEdgestemp(i);
end

% 
% % Isolate surfaces
% % for loop for accessing odd index
% lvlProfSurf = [];
% for i = 1:2:numSections
%     lvlProfSurf = [lvlProfSurf;lvlProfSec{i}];
% end
% 
% % Isolate grooves
% % for loop for accessing even index
% Xgroove = [];
% lvlProfGroove = [];
% for i = 2:2:numSections
%     Xgroove = [Xgroove;XSec{i}];
%     lvlProfGroove = [lvlProfGroove;lvlProfSec{i}];
% end

% Get depth of grooves
j = 1;
for i = 2:2:numSections
    surfElev = mean([median(lvlProfSec{i-1}),median(lvlProfSec{i+1})]);
    depth(j) = min(lvlProfSec{i}) - surfElev;
    j=j+1;
end

end
