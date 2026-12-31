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

numFiles = length(roughnessData);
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
H_CV = depthData(X(:,2)>1);
H_CC = depthData(X(:,2)<=1);

deltaY_CV = deltaY(X(:,2)>1,:);
deltaY_CC = deltaY(X(:,2)<=1,:);
deltaYnorm_CV = deltaYnorm(X(:,2)>1,:);
deltaYnorm_CC = deltaYnorm(X(:,2)<=1,:);

% Xmean = flip(ff2n(numVar),1);

%% store all data into a table

Xvarnames = ["Workpiece type","Power supply","Nozzle inner diameter","Flow rate","Feed rate","Working gap"];
Yvarnames = ["Ra (um)","Rz (um)","Depth (mm)"];

datTab = array2table([X,Y,depthData],"VariableNames",[Xvarnames,Yvarnames]);
datTabCompat = array2table([X_CC,Y_CC,H_CC;X_CV,Y_CV,H_CV],"VariableNames",[Xvarnames,Yvarnames]);

%% cleanup Ra and Rz

CPVcell = {roughnessData.CPV};
CPVlength = zeros(length(CPVcell)/3,1);
for i = 1:numFiles/3
    iStartFile = 3*i-2;
    CPVlength(i) = length(CPVcell{iStartFile});
end
CPVomit = CPVlength ~= 8;

RaClean = Ra(~CPVomit,:);
RzClean = Rz(~CPVomit,:);
Ra_CV = RaClean(X(:,2)>1);
Ra_CC = RaClean(X(:,2)<=1);
Rz_CV = RzClean(X(:,2)>1);
Rz_CC = RzClean(X(:,2)<=1);
depth_CV = depth(X(:,2)>1);
depth_CC = depth(X(:,2)<=1);
