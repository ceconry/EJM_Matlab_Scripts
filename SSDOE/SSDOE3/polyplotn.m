function polyplotn(mdl,XminVals,XmaxVals)
%polyplotn makes contour plots of polyfitn model
%   Detailed explanation goes here

numgenPoints = 1000;

modelVarNum = length(mdl.VarNames);

if length(XminVals)~=length(XmaxVals)
    disp 'plotModel num input variables inconsistent between minVals and maxVals';
end
if modelVarNum~=length(XminVals)
    disp 'plotModel num input variables inconsistent between mdl and minVals';
end

for i = 1:modelVarNum
    XgenLvls(:,i) = linspace(XminVals(i),XmaxVals(i),numgenPoints)';
end

ContVars = nchoosek(1:modelVarNum,2);
numContours = height(ContVars);

% Get generic OP matrix to modify


for i = 1:numContours
    tempContVars = ContVars(i,:);
    XgenConttemp = genTreatments(XminVals(tempContVars),XmaxVals(tempContVars),numgenPoints);
    numTreatments = length(XgenConttemp);
    
    XgenContOPs = [];
    for j = 1:modelVarNum
        XgenContOPs = [XgenContOPs,mean([XminVals(j),XmaxVals(j)])*ones(numTreatments,1)];
    end
    XgenCont = XgenContOPs;
    XgenCont(:,tempContVars) = XgenConttemp;
    
    depthPredCont = polyvaln(mdl,XgenCont);
    XFF = fullfact([numgenPoints,numgenPoints]);

    yCont = [];
    for j = 1:numTreatments
        yCont(XFF(j,2),XFF(j,1)) = depthPredCont(j);
    end
    
    figure('Name','Contour plot');
    contourf(XgenLvls(:,tempContVars(1)),XgenLvls(:,tempContVars(2)),yCont,'ShowText','on');
    xlabel(mdl.VarNames(tempContVars(1)))
    ylabel(mdl.VarNames(tempContVars(2)))
end

end

