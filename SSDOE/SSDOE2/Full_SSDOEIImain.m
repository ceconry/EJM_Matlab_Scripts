clear;clc;close all;    % resets Matlab virtual environment

% the original file

tic; % start timer
%% Read all csv files in Roughness data and categorise

% read roughness data
folderTarget = "Roughness data";
roughnessData = struct;
roughnessData = readSSDOEIIdata(folderTarget,roughnessData);


numFiles = length(roughnessData);

% preprocess profiles
for i = 1:numFiles
    tempData = roughnessData(i).data(:,2);
    roughnessData(i).processeddata(:,2) = medfilt1(tempData,1);
end

% plot all of the profiles along main axis of striation
figure('Name','All profiles along main axis of striation');
ylabel('Surface elevation (mm)');
xlabel('Displacement (mm)');
% title('Interaction plot for CV Ra')
hold on
for i = 1:numFiles
    yprofile = roughnessData(i).data(:,2);
    ymax = max(yprofile);
    ln=abs(yprofile(end)); % total profile length of scan in mm
    yprofile = yprofile(1:end-1)-ymax; % elevation in mm
    xStriation = 0:ln/(length(yprofile)-1):ln;
    plot(xStriation,yprofile)
    pause
end
hold off

% process roughness data
for i = 1:numFiles/3
    iStartFile = 3*i-2;
    for j = 1:3
        % isolate the elevation, second column is actual data
        % first column is just machine internal data index
        currElev{j} = roughnessData(iStartFile+j-1).data(:,2);
%         testSignal = currElev{j};
    end
    
    % acquire roughness
    roughness(i) = getSurfaceRoughness(currElev);
    
    % save roughness
    roughnessData(iStartFile).Ra = roughness(i).Ra(1);
    roughnessData(iStartFile+1).Ra = roughness(i).Ra(2);
    roughnessData(iStartFile+2).Ra = roughness(i).Ra(3);
    
    roughnessData(iStartFile).Rz = roughness(i).Rz(1);
    roughnessData(iStartFile+1).Rz = roughness(i).Rz(2);
    roughnessData(iStartFile+2).Rz = roughness(i).Rz(3);
    
    % get mean profile roughness
    RaMean(i,1) = mean(roughness(i).Ra);
    RzMean(i,1) = mean(roughness(i).Rz);
%     [~, roughnessPSD{i}]=psd_1D(currElev,10^-6,'y'); % ignore all this
end

%% Read all csv files in Profile data and categorise

% read profile data
folderTarget = "Profile data";
profileData = struct;
profileData = readSSDOEIIdata(folderTarget,profileData);

numProfiles = 4; % number of profiles per group, each group has 4 lines
numScans = length(profileData);
% for i = 1:numFiles/numProfiles
%     iStartFile = numProfiles*i-numProfiles+1;
%     
%     for j=1:numProfiles
%         % isolate the elevation, second column is actual data
%         % first column is just machine internal data index
%         currProf{j} = profileData(iStartFile+j-1).data(:,2);
%     end
%     profile{i} = getProfile(currProf);
% end

% plot all of the profiles perpendicular to main axis of striation

figure('Name','All profiles perpendicular to main axis of striation');
ylabel('Surface elevation (mm)');
xlabel('Displacement (mm)');
% title('Interaction plot for CV Ra')
hold on
for i = 1:numScans
    yprofile = profileData(i).data(:,2);
    ymax = max(yprofile);
    ln=abs(yprofile(end)); % total profile length of scan in mm
    yprofile = yprofile(1:end-1)-ymax; % elevation in mm
    xScan = 0:ln/(length(yprofile)-1):ln;
    plot(xScan,yprofile)
end
hold off

%% save (or load) the data
% load("ImpVar.mat")
% save("ImpVar.mat","roughnessData","RaMean","profileData")

%% Get the data matrix

% Plan:
% - isolate input variables from .CPV vector as booleans
% - swap workpiece type for initial roughness
% - use actual values for the next input variables

% Legend
% **********Input vars (X)*************
% Workpiece type - 1 for As_received or 0 for Milled
% Power supply - 3 for HCC or 2 for LCC 1 for HCV or 0 for LCV
% Nozzle size - 1 for Big nozzle or 0 for Small nozzle
% Flow rate - 1 for High flow or 0 for Low flow
% Feed rate - 1 for F1000 or 0 for F100
% Number of passes - 1 for 100P or 0 for 10P
% Working gap - 1 for HWG or 0 for LWG
numVar = 7;

% **********Output vars (Y)*************
% Ra roughness in microns
% Rz roughness in microns
numResp = 2;

strChecker = ["As_received","HCV","Big nozzle","High flow","F1000","100P","HWG"];
for i = 1:numFiles/3
    iStartFile = 3*i-2;
    
    CPVdat = roughnessData(iStartFile).CPV;
    
    % check to see if it isn't control measurement
    if length(CPVdat)-1==numVar
        
        % Assign value to each input variable
        for j = 1:numVar
%             X(i,j)=CPVdat(j);
            X(i,j)=(double(CPVdat(j)==strChecker(j)));
        end
        if CPVdat(2)=="HCC"
            X(i,2) = 3;
        elseif CPVdat(2)=="LCC"
            X(i,2) = 2;
        end
        
        % Assign value to output variable
        Y(i,1) = RaMean(i);
        Y(i,2) = RzMean(i);
    else
        if length(CPVdat)-1<numVar
            X(i,1)=(double(CPVdat(1)==strChecker(1)));
            if X(i,1)
                initRough(1,:)=[X(i,1),RaMean(i),RzMean(i)];
            else
                initRough(2,:)=[X(i,1),RaMean(i),RzMean(i)];
            end
        end
        
        % if not regular data then set values to NaN
        X(i,1:numVar)=NaN;
        Y(i,1:numResp)=NaN;
        
    end
end

X(any(isnan(X),2),:) = []; % eliminate rows with NaN
Y(any(isnan(Y),2),:) = []; % eliminate rows with NaN

% as machining time is constant, number of passes is same as feedrate
X(:,6)=[]; % eliminate number of passes
numVar = width(X); % new number of input variables

% get values for change in roughness (deltaRoughness) rather than roughness
deltaY=Y;
deltaYnorm=Y;
tempDeltaY=initRough(1,2:3)-Y(X(:,1)==1,:);
deltaY(X(:,1)==1,:)=tempDeltaY;
deltaYnorm(X(:,1)==1,:)=tempDeltaY./initRough(1,2:3);
tempDeltaY=initRough(2,2:3)-Y(X(:,1)~=1,:);
deltaY(X(:,1)~=1,:)=tempDeltaY;
deltaYnorm(X(:,1)~=1,:)=tempDeltaY./initRough(2,2:3);

% separate into two constant voltage and constant current (just assume
% different systems entirely)
X_CV = X(X(:,2)>1,:);
X_CV(:,2) = X_CV(:,2)-2;
X_CC = X(X(:,2)<=1,:);
Y_CV = Y(X(:,2)>1,:);
Y_CC = Y(X(:,2)<=1,:);
deltaY_CV = deltaY(X(:,2)>1,:);
deltaY_CC = deltaY(X(:,2)<=1,:);
deltaYnorm_CV = deltaYnorm(X(:,2)>1,:);
deltaYnorm_CC = deltaYnorm(X(:,2)<=1,:);

% Xmean = flip(ff2n(numVar),1);

% row one is mean values where column equals 0
% row two is mean values where column equals 1

for i=1:numVar
    % need separate for Ra and Rz
    
    Y_CVmeanRa(1,i) = mean(Y_CV(X_CV(:,i)==0,1));
    Y_CVmeanRa(2,i) = mean(Y_CV(X_CV(:,i)==1,1));
    
    Y_CVmeanRz(1,i) = mean(Y_CV(X_CV(:,i)==0,2));
    Y_CVmeanRz(2,i) = mean(Y_CV(X_CV(:,i)==1,2));
    
    Y_CCmeanRa(1,i) = mean(Y_CC(X_CC(:,i)==0,1));
    Y_CCmeanRa(2,i) = mean(Y_CC(X_CC(:,i)==1,1));
    
    Y_CCmeanRz(1,i) = mean(Y_CC(X_CC(:,i)==0,2));
    Y_CCmeanRz(2,i) = mean(Y_CC(X_CC(:,i)==1,2));
    
    deltaY_CVmeanRa(1,i) = mean(deltaY_CV(X_CV(:,i)==0,1));
    deltaY_CVmeanRa(2,i) = mean(deltaY_CV(X_CV(:,i)==1,1));
    
    deltaY_CVmeanRz(1,i) = mean(deltaY_CV(X_CV(:,i)==0,2));
    deltaY_CVmeanRz(2,i) = mean(deltaY_CV(X_CV(:,i)==1,2));
    
    deltaY_CCmeanRa(1,i) = mean(deltaY_CC(X_CC(:,i)==0,1));
    deltaY_CCmeanRa(2,i) = mean(deltaY_CC(X_CC(:,i)==1,1));
    
    deltaY_CCmeanRz(1,i) = mean(deltaY_CC(X_CC(:,i)==0,2));
    deltaY_CCmeanRz(2,i) = mean(deltaY_CC(X_CC(:,i)==1,2));
    
    deltaYnorm_CVmeanRa(1,i) = mean(deltaY_CV(X_CV(:,i)==0,1));
    deltaYnorm_CVmeanRa(2,i) = mean(deltaY_CV(X_CV(:,i)==1,1));
    
    deltaYnorm_CVmeanRz(1,i) = mean(deltaY_CV(X_CV(:,i)==0,2));
    deltaYnorm_CVmeanRz(2,i) = mean(deltaY_CV(X_CV(:,i)==1,2));
    
    deltaYnorm_CCmeanRa(1,i) = mean(deltaY_CC(X_CC(:,i)==0,1));
    deltaYnorm_CCmeanRa(2,i) = mean(deltaY_CC(X_CC(:,i)==1,1));
    
    deltaYnorm_CCmeanRz(1,i) = mean(deltaY_CC(X_CC(:,i)==0,2));
    deltaYnorm_CCmeanRz(2,i) = mean(deltaY_CC(X_CC(:,i)==1,2));
end

%% Plot data

% list variable names
Xvarnames = ["Workpiece type","Power supply","Nozzle inner diameter","Flow rate","Feed rate","Number of passes","Working gap"];
Xvarnames(:,6)=[]; % eliminate number of passes

% interaction plot
figure('Name','Interaction plot for CV Ra');
interactionplot(Y_CV(:,1),X_CV,'varnames',Xvarnames)
ylabel('Surface Ra (microns)');
title('Interaction plot for CV Ra')
figure('Name','Interaction plot for CV Rz');
interactionplot(Y_CV(:,2),X_CV,'varnames',Xvarnames)
ylabel('Surface Rz (microns)');
title('Interaction plot for CV Rz')
figure('Name','Interaction plot for CC Ra');
interactionplot(Y_CC(:,1),X_CC,'varnames',Xvarnames)
ylabel('Surface Ra (microns)');
title('Interaction plot for CC Ra')
figure('Name','Interaction plot for CC Rz');
interactionplot(Y_CC(:,2),X_CC,'varnames',Xvarnames)
ylabel('Surface Rz (microns)');
title('Interaction plot for CC Rz')

figure('Name','Interaction plot for change in CV Ra');
interactionplot(deltaY_CV(:,1),X_CV,'varnames',Xvarnames)
ylabel('Reduction of Surface Ra (microns)');
title('Interaction plot for change in CV Ra')
figure('Name','Interaction plot for change in CV Rz');
interactionplot(deltaY_CV(:,2),X_CV,'varnames',Xvarnames)
ylabel('Reduction of Surface Rz (microns)');
title('Interaction plot for change in CV Rz')
figure('Name','Interaction plot for change in CC Ra');
interactionplot(deltaY_CC(:,1),X_CC,'varnames',Xvarnames)
ylabel('Reduction of Surface Ra (microns)');
title('Interaction plot for change in CC Ra')
figure('Name','Interaction plot for change in CC Rz');
interactionplot(deltaY_CC(:,2),X_CC,'varnames',Xvarnames)
ylabel('Reduction of Surface Rz (microns)');
title('Interaction plot for change in CC Rz')

figure('Name','Interaction plot for normalised change in CV Ra');
interactionplot(deltaYnorm_CV(:,1),X_CV,'varnames',Xvarnames)
ylabel('Normalised reduction of Surface Ra (microns)');
title('Interaction plot for normalised change in CV Ra')
figure('Name','Interaction plot for normalised change in CV Rz');
interactionplot(deltaYnorm_CV(:,2),X_CV,'varnames',Xvarnames)
ylabel('Normalised reduction of Surface Rz (microns)');
title('Interaction plot for normalised change in CV Rz')
figure('Name','Interaction plot for normalised change in CC Ra');
interactionplot(deltaYnorm_CC(:,1),X_CC,'varnames',Xvarnames)
ylabel('Normalised reduction of Surface Ra (microns)');
title('Interaction plot for normalised change in CC Ra')
figure('Name','Interaction plot for normalised change in CC Rz');
interactionplot(deltaYnorm_CC(:,2),X_CC,'varnames',Xvarnames)
ylabel('Normalised reduction of Surface Rz (microns)');
title('Interaction plot for normalised change in CC Rz')

% main effects plot
figure('Name','Main effects plot for CV Ra');
maineffectsplot(Y_CV(:,1),X_CV,'varnames',Xvarnames)
ylabel('Surface Ra (microns)');
title('Main effects plot for CV Ra')
figure('Name','Main effects plot for CV Rz');
maineffectsplot(Y_CV(:,2),X_CV,'varnames',Xvarnames)
ylabel('Surface Rz (microns)');
title('Main effects plot for CV Rz')
figure('Name','Main effects plot for CC Ra');
maineffectsplot(Y_CC(:,1),X_CC,'varnames',Xvarnames)
ylabel('Surface Ra (microns)');
title('Main effects plot for CC Ra')
figure('Name','Main effects plot for CC Rz');
maineffectsplot(Y_CC(:,2),X_CC,'varnames',Xvarnames)
ylabel('Surface Rz (microns)');
title('Main effects plot for CC Rz')

figure('Name','Main effects plot for change in CV Ra');
maineffectsplot(deltaY_CV(:,1),X_CV,'varnames',Xvarnames)
ylabel('Reduction of Surface Ra (microns)');
title('Main effects plot for change in CV Ra')
figure('Name','Main effects plot for change in CC Rz');
maineffectsplot(deltaY_CV(:,2),X_CV,'varnames',Xvarnames)
ylabel('Reduction of Surface Rz (microns)');
title('Main effects plot for change in CV Rz')
figure('Name','Main effects plot for change in CC Ra');
maineffectsplot(deltaY_CC(:,1),X_CC,'varnames',Xvarnames)
ylabel('Reduction of Surface Ra (microns)');
title('Main effects plot for change in CC Ra')
figure('Name','Main effects plot for change in CC Rz');
maineffectsplot(deltaY_CC(:,2),X_CC,'varnames',Xvarnames)
ylabel('Reduction of Surface Rz (microns)');
title('Main effects plot for change in CC Rz')

% scatter plot matrix
% might wanna change it so it uses other scatter stuff

% Plot data using surface roughness
figure('Name','Scatter plot matrices using surface roughness');
hold on
subplot(2,2,1);
[~,axCVRa]=plotmatrix(X_CV,Y_CV(:,1));
ylabel('Surface Ra (microns)');
for i=1:numVar
    axCVRa(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CV Ra')

subplot(2,2,2);
[~,axCVRz]=plotmatrix(X_CV,Y_CV(:,2));
ylabel('Surface Rz (microns)');
for i=1:numVar
    axCVRz(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CV Rz')

subplot(2,2,3);
[~,axCCRa]=plotmatrix(X_CC,Y_CC(:,1));
ylabel('Surface Ra (microns)');
for i=1:numVar
    axCCRa(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CC Ra')

subplot(2,2,4);
[~,axCCRz]=plotmatrix(X_CC,Y_CC(:,2));
ylabel('Surface Rz (microns)');
for i=1:numVar
    axCCRz(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CC Rz')

hold off

% *******************************************************************


% Plot data using change in surface roughness
figure('Name','Scatter plot matrices using change in surface roughness');
hold on
subplot(2,2,1);
[~,axCVRa]=plotmatrix(X_CV,deltaY_CV(:,1));
ylabel('Reduction of Surface Ra (microns)');
for i=1:numVar
    axCVRa(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CV Ra')

subplot(2,2,2);
[~,axCVRz]=plotmatrix(X_CV,deltaY_CV(:,2));
ylabel('Reduction of Surface Rz (microns)');
for i=1:numVar
    axCVRz(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CV Rz')

subplot(2,2,3);
[~,axCCRa]=plotmatrix(X_CC,deltaY_CC(:,1));
ylabel('Reduction of Surface Ra (microns)');
for i=1:numVar
    axCCRa(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CC Ra')

subplot(2,2,4);
[~,axCCRz]=plotmatrix(X_CC,deltaY_CC(:,2));
ylabel('Reduction of Surface Rz (microns)');
for i=1:numVar
    axCCRz(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CC Rz')

hold off
% ********************************************************************

% Bar graph of the averages

% generate data categories based on the variable names
XgraphDat = categorical(Xvarnames);
XgraphDat = reordercats(XgraphDat,Xvarnames);

figure('Name','Bar graph of average surface roughness');

subplot(2,2,1);
YgraphDat = Y_CVmeanRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Surface Ra (microns)');
title('Bar plot for average CV Ra')

subplot(2,2,2);
YgraphDat = Y_CVmeanRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Surface Rz (microns)');
title('Bar plot for average CV Rz')

subplot(2,2,3);
YgraphDat = Y_CCmeanRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Surface Ra (microns)');
title('Bar plot for average CC Ra')

subplot(2,2,4);
YgraphDat = Y_CCmeanRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Surface Rz (microns)');
title('Bar plot for average CC Rz')

% ********************************************************************

figure('Name','Bar graph of average change in surface roughness');

legend("0","1")

subplot(2,2,1);
YgraphDat = deltaY_CVmeanRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Reduction of Surface Ra (microns)');
title('Bar plot for average change in CV Ra')

subplot(2,2,2);
YgraphDat = deltaY_CVmeanRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Reduction of Surface Rz (microns)');
title('Bar plot for average change in CV Rz')

subplot(2,2,3);
YgraphDat = deltaY_CCmeanRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Reduction of Surface Ra (microns)');
title('Bar plot for average change in CC Ra')

subplot(2,2,4);
YgraphDat = deltaY_CCmeanRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Reduction of Surface Rz (microns)');
title('Bar plot for average change in CC Rz')

%% Use real values and appropriate units

% general template
XvarStr = ["Initial Ra","Initial Rz","Power supply","Nozzle inner diameter","Flow rate","Feed rate","Number of passes","Working gap"];
XvarStr(:,6+1)=[]; % eliminate number of passes
numVarval=length(XvarStr);
Xunits = ["microns","microns","N/A","mm","ml/min","mm/min","N/A","mm"];
Xunits(:,6+1)=[]; % eliminate number of passes
strRa = string(initRough(1,2));
strRz = string(initRough(1,3));
Xmin = [strRa,strRz,"N/A","0.58","0.2","100","10","0.35"];
Xmin(:,6+1)=[]; % eliminate number of passes
strRa = string(initRough(2,2));
strRz = string(initRough(2,3));
Xmax = [strRa,strRz,"N/A","0.838","0.5","1000","100","0.6"];
Xmax(:,6+1)=[]; % eliminate number of passes
Xvalues = table(XvarStr',Xunits',Xmin',Xmax');

% CV Xvalues
XvarStr_CV=XvarStr;Xunits_CV=Xunits;Xmin_CV=Xmin;Xmax_CV=Xmax;
XvarStr_CV(3) = "Constant Voltage";
Xunits_CV(3) = "V";
Xmin_CV(3) = "20";
Xmax_CV(3) = "100";
XCVvalues = table(XvarStr_CV',Xunits_CV',Xmin_CV',Xmax_CV');

% CC Xvalues
XvarStr_CC=XvarStr;Xunits_CC=Xunits;Xmin_CC=Xmin;Xmax_CC=Xmax;
XvarStr_CC(3) = "Constant Current";
Xunits_CC(3) = "A";
Xmin_CC(3) = "0.25";
Xmax_CC(3) = "1";
XCCvalues = table(XvarStr_CC',Xunits_CC',Xmin_CC',Xmax_CC');

% Apply values to input matrix

Xval_CV = X_CV;
Xval_CC = X_CC;

% tricky because converting first variable into two values

i = 1;
Xval_CV(X_CV(:,1)==0,i)=Xmin_CV(i);
Xval_CV(X_CV(:,1)==1,i)=Xmax_CV(i);
Xval_CC(X_CC(:,1)==0,i)=Xmin_CC(i);
Xval_CC(X_CC(:,1)==1,i)=Xmin_CC(i);
i = 2;
Xval_CV(X_CV(:,1)==0,i)=Xmin_CV(i);
Xval_CV(X_CV(:,1)==1,i)=Xmax_CV(i);
Xval_CC(X_CC(:,1)==0,i)=Xmin_CC(i);
Xval_CC(X_CC(:,1)==1,i)=Xmin_CC(i);
for i = 3:numVarval
    Xval_CV(X_CV(:,i-1)==0,i)=Xmin_CV(i);
    Xval_CV(X_CV(:,i-1)==1,i)=Xmax_CV(i);
    Xval_CC(X_CC(:,i-1)==0,i)=Xmin_CC(i);
    Xval_CC(X_CC(:,i-1)==1,i)=Xmin_CC(i);
end

%% Use data matrix

% - Generate a linear model
% - Make conclusions based on model

% For problem of constant current vs constant voltage
% - use separate models?


% Train linear models using normalised values
CVmodelRa = fitlm(X_CV,Y_CV(:,1));
CVmodelRz = fitlm(X_CV,Y_CV(:,2));
CCmodelRa = fitlm(X_CC,Y_CC(:,1));
CCmodelRz = fitlm(X_CC,Y_CC(:,2));

% Train linear models using real values
CVvalmodelRa = fitlm(Xval_CV,Y_CV(:,1));
CVvalmodelRz = fitlm(Xval_CV,Y_CV(:,2));
CCvalmodelRa = fitlm(Xval_CC,Y_CC(:,1));
CCvalmodelRz = fitlm(Xval_CC,Y_CC(:,2));

% yCVRaPred = predict(CVmodelRa,X_CV);

% ******************* Plot the models ********************

figure('Name','Plot of linear models');

subplot(2,2,1);
plot(CVmodelRa)
% ylabel('Reduction of Surface Ra (microns)');
title('Linear model for CV Ra')

subplot(2,2,2);
plot(CVmodelRz)
% ylabel('Reduction of Surface Rz (microns)');
title('Linear model for CV Rz')

subplot(2,2,3);
plot(CCmodelRa)
% ylabel('Reduction of Surface Ra (microns)');
title('Linear model for CC Ra')

subplot(2,2,4);
plot(CCmodelRz)
% ylabel('Reduction of Surface Rz (microns)');
title('Linear model for CC Rz')


%% End timing
codeTime = toc; % end timer
fprintf("This code took %.1f mins to complete.\n", codeTime/60);

% took three minutes to run whole thing easily