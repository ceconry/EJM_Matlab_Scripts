function polyplot3(mdl,XminVals,XmaxVals)
%polyplot3 makes contour plots of polyfitn model
%   requires two inputs to model and one output

numgenPoints = 1000;

modelVarNum = length(mdl.VarNames);


if modelVarNum~=2
    error('two many variables for a contour plot');
end

if length(XminVals)~=length(XmaxVals)
    error('polyplotn num input variables inconsistent between minVals and maxVals');
end
if modelVarNum~=length(XminVals)
    error('polyplotn num input variables inconsistent between mdl and minVals');
end

for i = 1:modelVarNum
    XgenLvls(:,i) = linspace(XminVals(i),XmaxVals(i),numgenPoints)';
end

[Xspace{1},Xspace{2}] = meshgrid(XgenLvls(:,1),XgenLvls(:,1));
yspace = Xspace{1};

for i = 1:numgenPoints
    yspace(:,i) = polyvaln(mdl,[Xspace{1}(:,i),Xspace{2}(:,i)]);
end

figure('Name','Contour plot');
contourf(Xspace{1},Xspace{2},yspace,'ShowText','on');
xlabel(mdl.VarNames(tempContVars(1)))
ylabel(mdl.VarNames(tempContVars(2)))

end

