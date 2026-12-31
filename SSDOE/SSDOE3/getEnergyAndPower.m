function [E,P,Q,Iave] = getEnergyAndPower(Vraw, Iraw, Traw, ConstantTarget)
% getEnergyAndPower returns the energy consumed and the power array for
% each track
%   Vraw - is the raw voltage data
%   Iraw - is the raw current data
%   Traw - is the raw time data
%   ConstantTarget - tells function whether it is constant voltage or
%   current

%% Basic setup of variables
% convert to column vectors
Vraw = Vraw(:);
Iraw = Iraw(:);
Traw = Traw(:);

% get an overarching matrix
datMat = [Vraw,Iraw,Traw];

%% Isolate tracks

if ConstantTarget(1) == "V"
    prim = 1;
    sec = 2;
elseif ConstantTarget(1) == "C"
    prim = 2;
    sec = 1;
else
    error("Unknown whether ConstantTarget is for Voltage or Current")
end

% Assume target voltage/current is same within each file
% Assume median represents this value

tempDat = datMat(:,prim);
target = median(tempDat);

% changeId = findchangepts(tempDat);
[isChangeId,secMean] = ischange(tempDat,"Threshold",0.25);
changeId = find(isChangeId);
changeId = [0;changeId;length(tempDat)];

%% Eliminate datapoints too different from target (median value)

j = 1;
shiftId = 1;
for i = 1:length(changeId)-1
    tempIds = changeId(i)+shiftId:changeId(i+1)-shiftId;
    tempSec = tempDat(tempIds);
    tempErr = tempSec - target;
    tempErrRat = tempErr./target;
    
    
    tempIds = tempIds(abs(tempErrRat)<0.1);
    tempSec = tempDat(tempIds);
    tempErr = tempSec - target;
    tempErrRat = tempErr./target;
    
    
    rmse = rms(tempErrRat);
    % rmse less than 1%?
    if rmse<0.01
        machSecId{j} = tempIds;
%         primSec{j} = tempSec;
        j = j+1;
    end
end

for j=1:length(machSecId)
    VSec{j}=Vraw(machSecId{j});
    ISec{j}=Iraw(machSecId{j});
    TSec{j}=Traw(machSecId{j});
end

%% Compute energy and power consumption
% P=V*I=V*Q/t=E/t
% E=V*Q   Q=E/V

for j=1:length(machSecId)
    P{j} = VSec{j}.*ISec{j};
    E(j) = mean(P{j})*(TSec{j}(end) - TSec{j}(1));
    Q(j) = mean(ISec{j})*(TSec{j}(end) - TSec{j}(1));
    Iave(j) = median(ISec{j});
end

end
