function Xgen = genTreatments(minVals,maxVals,numElems)
%genTreatments generate full factorial between min and max
%   Detailed explanation goes here

if length(minVals)~=length(maxVals)
    error('Inconsistent number of variables between minVals and maxVals')
end

numVars = length(minVals);

XMdlLvlSize = ones(1,numVars)*numElems;
XFF = fullfact(XMdlLvlSize);

for i = 1:numVars
    XMdlLvlTemp(:,i) = linspace(minVals(i),maxVals(i),numElems);
    Xgen(:,i) = XMdlLvlTemp(XFF(:,i),i);
end

end

