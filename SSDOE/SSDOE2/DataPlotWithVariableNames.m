%% Plot data

% list variable names
Xvarnames = ["Workpiece type","Power supply","Nozzle inner diameter","Flow rate","Feed rate","Number of passes","Working gap"];
Xvarnames(:,6)=[]; % eliminate number of passes


% interaction plots
% great for interaction between two parameters on output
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
tiledlayout(2,2,'TileSpacing','tight','Padding','tight');

nexttile
[~,axCVRa]=plotmatrix(X_CV,Y_CV(:,1));
ylabel('Surface Ra (microns)');
for i=1:numVar
    axCVRa(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CV Ra')

nexttile
[~,axCVRz]=plotmatrix(X_CV,Y_CV(:,2));
ylabel('Surface Rz (microns)');
for i=1:numVar
    axCVRz(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CV Rz')

nexttile
[~,axCCRa]=plotmatrix(X_CC,Y_CC(:,1));
ylabel('Surface Ra (microns)');
for i=1:numVar
    axCCRa(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CC Ra')

nexttile
[~,axCCRz]=plotmatrix(X_CC,Y_CC(:,2));
ylabel('Surface Rz (microns)');
for i=1:numVar
    axCCRz(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CC Rz')


% *******************************************************************


% Plot data using change in surface roughness
figure('Name','Scatter plot matrices using change in surface roughness');
tiledlayout(2,2,'TileSpacing','tight','Padding','tight');

nexttile
[~,axCVRa]=plotmatrix(X_CV,deltaY_CV(:,1));
ylabel('Reduction of Surface Ra (microns)');
for i=1:numVar
    axCVRa(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CV Ra')

nexttile
[~,axCVRz]=plotmatrix(X_CV,deltaY_CV(:,2));
ylabel('Reduction of Surface Rz (microns)');
for i=1:numVar
    axCVRz(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CV Rz')

nexttile
[~,axCCRa]=plotmatrix(X_CC,deltaY_CC(:,1));
ylabel('Reduction of Surface Ra (microns)');
for i=1:numVar
    axCCRa(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CC Ra')

nexttile
[~,axCCRz]=plotmatrix(X_CC,deltaY_CC(:,2));
ylabel('Reduction of Surface Rz (microns)');
for i=1:numVar
    axCCRz(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CC Rz')

% ********************************************************************

% Bar graph of the averages

% generate data categories based on the variable names
XgraphDat = categorical(Xvarnames);
XgraphDat = reordercats(XgraphDat,Xvarnames);

figure('Name','Bar graph of average surface roughness');
tiledlayout(2,2,'TileSpacing','tight','Padding','tight');

nexttile
YgraphDat = Y_CVmeanRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Surface Ra (microns)');
title('Bar plot for average CV Ra')

nexttile
YgraphDat = Y_CVmeanRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Surface Rz (microns)');
title('Bar plot for average CV Rz')

nexttile
YgraphDat = Y_CCmeanRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Surface Ra (microns)');
title('Bar plot for average CC Ra')

nexttile
YgraphDat = Y_CCmeanRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Surface Rz (microns)');
title('Bar plot for average CC Rz')

% ********************************************************************

figure('Name','Bar graph of average change in surface roughness');
tiledlayout(2,2,'TileSpacing','tight','Padding','tight');

nexttile
YgraphDat = deltaY_CVmeanRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Reduction of Surface Ra (microns)');
title('Bar plot for average change in CV Ra')

nexttile
YgraphDat = deltaY_CVmeanRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Reduction of Surface Rz (microns)');
title('Bar plot for average change in CV Rz')

nexttile
YgraphDat = deltaY_CCmeanRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Reduction of Surface Ra (microns)');
title('Bar plot for average change in CC Ra')

nexttile
YgraphDat = deltaY_CCmeanRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Reduction of Surface Rz (microns)');
title('Bar plot for average change in CC Rz')
