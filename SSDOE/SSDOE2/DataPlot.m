% Plot data

%% ready the variables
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
    
    H_CVmean(1,i) = mean(H_CV(X_CV(:,i)==0));
    H_CVmean(2,i) = mean(H_CV(X_CV(:,i)==1));
    
    H_CCmean(1,i) = mean(H_CC(X_CC(:,i)==0));
    H_CCmean(2,i) = mean(H_CC(X_CC(:,i)==1));
    
    H_CVmedian(1,i) = median(H_CV(X_CV(:,i)==0));
    H_CVmedian(2,i) = median(H_CV(X_CV(:,i)==1));
    
    H_CCmedian(1,i) = median(H_CC(X_CC(:,i)==0));
    H_CCmedian(2,i) = median(H_CC(X_CC(:,i)==1));
    
    deltaY_CVmeanRa(1,i) = mean(deltaY_CV(X_CV(:,i)==0,1));
    deltaY_CVmeanRa(2,i) = mean(deltaY_CV(X_CV(:,i)==1,1));
    
    deltaY_CVmeanRz(1,i) = mean(deltaY_CV(X_CV(:,i)==0,2));
    deltaY_CVmeanRz(2,i) = mean(deltaY_CV(X_CV(:,i)==1,2));
    
    deltaY_CCmeanRa(1,i) = mean(deltaY_CC(X_CC(:,i)==0,1));
    deltaY_CCmeanRa(2,i) = mean(deltaY_CC(X_CC(:,i)==1,1));
    
    deltaY_CCmeanRz(1,i) = mean(deltaY_CC(X_CC(:,i)==0,2));
    deltaY_CCmeanRz(2,i) = mean(deltaY_CC(X_CC(:,i)==1,2));
    
    deltaYnorm_CVmeanRa(1,i) = mean(deltaYnorm_CV(X_CV(:,i)==0,1));
    deltaYnorm_CVmeanRa(2,i) = mean(deltaYnorm_CV(X_CV(:,i)==1,1));
    
    deltaYnorm_CVmeanRz(1,i) = mean(deltaYnorm_CV(X_CV(:,i)==0,2));
    deltaYnorm_CVmeanRz(2,i) = mean(deltaYnorm_CV(X_CV(:,i)==1,2));
    
    deltaYnorm_CCmeanRa(1,i) = mean(deltaYnorm_CC(X_CC(:,i)==0,1));
    deltaYnorm_CCmeanRa(2,i) = mean(deltaYnorm_CC(X_CC(:,i)==1,1));
    
    deltaYnorm_CCmeanRz(1,i) = mean(deltaYnorm_CC(X_CC(:,i)==0,2));
    deltaYnorm_CCmeanRz(2,i) = mean(deltaYnorm_CC(X_CC(:,i)==1,2));
    
    deltaYnorm_CVmedianRa(1,i) = median(deltaYnorm_CV(X_CV(:,i)==0,1));
    deltaYnorm_CVmedianRa(2,i) = median(deltaYnorm_CV(X_CV(:,i)==1,1));
    
    deltaYnorm_CVmedianRz(1,i) = median(deltaYnorm_CV(X_CV(:,i)==0,2));
    deltaYnorm_CVmedianRz(2,i) = median(deltaYnorm_CV(X_CV(:,i)==1,2));
    
    deltaYnorm_CCmedianRa(1,i) = median(deltaYnorm_CC(X_CC(:,i)==0,1));
    deltaYnorm_CCmedianRa(2,i) = median(deltaYnorm_CC(X_CC(:,i)==1,1));
    
    deltaYnorm_CCmedianRz(1,i) = median(deltaYnorm_CC(X_CC(:,i)==0,2));
    deltaYnorm_CCmedianRz(2,i) = median(deltaYnorm_CC(X_CC(:,i)==1,2));
end

% list variable names
Xvarnames = ["Workpiece type","Power supply","Nozzle inner diameter","Flow rate","Feed rate","Number of passes","Working gap"];
Xvarnames(:,6)=[]; % eliminate number of passes


%% interaction plots
% great for interaction between two parameters on output
figure('Name','Interaction plot for CV Ra');
interactionplot(Y_CV(:,1),X_CV)
title('Interaction plot for CV Ra')
figure('Name','Interaction plot for CV Rz');
interactionplot(Y_CV(:,2),X_CV)
title('Interaction plot for CV Rz')
figure('Name','Interaction plot for CC Ra');
interactionplot(Y_CC(:,1),X_CC)
title('Interaction plot for CC Ra')
figure('Name','Interaction plot for CC Rz');
interactionplot(Y_CC(:,2),X_CC)
title('Interaction plot for CC Rz')

figure('Name','Interaction plot for change in CV Ra');
interactionplot(deltaY_CV(:,1),X_CV)
title('Interaction plot for change in CV Ra')
figure('Name','Interaction plot for change in CV Rz');
interactionplot(deltaY_CV(:,2),X_CV)
title('Interaction plot for change in CV Rz')
figure('Name','Interaction plot for change in CC Ra');
interactionplot(deltaY_CC(:,1),X_CC)
title('Interaction plot for change in CC Ra')
figure('Name','Interaction plot for change in CC Rz');
interactionplot(deltaY_CC(:,2),X_CC)
title('Interaction plot for change in CC Rz')

figure('Name','Interaction plot for normalised change in CV Ra');
interactionplot(deltaYnorm_CV(:,1),X_CV)
title('Interaction plot for normalised change in CV Ra')
figure('Name','Interaction plot for normalised change in CV Rz');
interactionplot(deltaYnorm_CV(:,2),X_CV)
title('Interaction plot for normalised change in CV Rz')
figure('Name','Interaction plot for normalised change in CC Ra');
interactionplot(deltaYnorm_CC(:,1),X_CC)
title('Interaction plot for normalised change in CC Ra')
figure('Name','Interaction plot for normalised change in CC Rz');
interactionplot(deltaYnorm_CC(:,2),X_CC)
title('Interaction plot for normalised change in CC Rz')

%% main effects plot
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

%% scatter plot matrix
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

% Plot data using normalised change in surface roughness
figure('Name','Scatter plot matrices using normalised change in surface roughness');
tiledlayout(2,2,'TileSpacing','tight','Padding','tight');

nexttile
[~,axCVRa]=plotmatrix(X_CV,deltaYnorm_CV(:,1));
ylabel('Normalised reduction of Surface Ra (microns)');
for i=1:numVar
    axCVRa(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CV Ra')

nexttile
[~,axCVRz]=plotmatrix(X_CV,deltaYnorm_CV(:,2));
ylabel('Normalised reduction of Surface Rz (microns)');
for i=1:numVar
    axCVRz(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CV Rz')

nexttile
[~,axCCRa]=plotmatrix(X_CC,deltaYnorm_CC(:,1));
ylabel('Normalised reduction of Surface Ra (microns)');
for i=1:numVar
    axCCRa(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CC Ra')

nexttile
[~,axCCRz]=plotmatrix(X_CC,deltaYnorm_CC(:,2));
ylabel('Normalised reduction of Surface Rz (microns)');
for i=1:numVar
    axCCRz(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CC Rz')


figure('Name','Scatter plot matrices using machined depth');
tiledlayout(2,1,'TileSpacing','tight','Padding','tight');

nexttile
[~,axCVh]=plotmatrix(X_CV,H_CV);
ylabel('Machined depth (microns)');
for i=1:numVar
    axCVh(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CV depth')
nexttile
[~,axCCh]=plotmatrix(X_CC,H_CC);
ylabel('Machined depth (microns)');
for i=1:numVar
    axCCh(i).XLabel.String=Xvarnames(i);
end
title('Scatter plot matrix for CC depth')


% ********************************************************************

%% Bar graph of the averages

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

% ********************************************************************

figure('Name','Bar graph of mean normalised change in surface roughness');
tiledlayout(2,2,'TileSpacing','tight','Padding','tight');

nexttile
YgraphDat = deltaYnorm_CVmeanRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Normalised reduction of Surface Ra (microns)');
title('Bar plot for mean normalised change in CV Ra')

nexttile
YgraphDat = deltaYnorm_CVmeanRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Normalised reduction of Surface Rz (microns)');
title('Bar plot for mean normalised change in CV Rz')

nexttile
YgraphDat = deltaYnorm_CCmeanRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Normalised reduction of Surface Ra (microns)');
title('Bar plot for mean normalised change in CC Ra')

nexttile
YgraphDat = deltaYnorm_CCmeanRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Normalised reduction of Surface Rz (microns)');
title('Bar plot for mean normalised change in CC Rz')

% ********************************************************************

% figure('Name','Bar graph of median normalised change in surface roughness');
% tiledlayout(2,1,'TileSpacing','tight','Padding','tight');
% 
% nexttile
% YgraphDat = deltaYnorm_CVmedianRa';
% bar(XgraphDat,YgraphDat);
% legend("0","1")
% ylabel('Normalised reduction of Surface Ra (microns)');
% title('Bar plot for median normalised change in CV Ra')
% 
% nexttile
% YgraphDat = deltaYnorm_CCmedianRa';
% bar(XgraphDat,YgraphDat);
% legend("0","1")
% ylabel('Normalised reduction of Surface Ra (microns)');
% title('Bar plot for median normalised change in CC Ra')

figure('Name','Bar graph of median normalised change in surface roughness');
tiledlayout(2,2,'TileSpacing','tight','Padding','tight');

nexttile
YgraphDat = deltaYnorm_CVmedianRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Normalised reduction of Surface Ra (microns)');
title('Bar plot for median normalised change in CV Ra')

nexttile
YgraphDat = deltaYnorm_CVmedianRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Normalised reduction of Surface Rz (microns)');
title('Bar plot for median normalised change in CV Rz')

nexttile
YgraphDat = deltaYnorm_CCmedianRa';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Normalised reduction of Surface Ra (microns)');
title('Bar plot for median normalised change in CC Ra')

nexttile
YgraphDat = deltaYnorm_CCmedianRz';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Normalised reduction of Surface Rz (microns)');
title('Bar plot for median normalised change in CC Rz')

% ************************************************************************

figure('Name','Bar graph of mean machined depth');
tiledlayout(2,1,'TileSpacing','tight','Padding','tight');

nexttile
YgraphDat = H_CVmean';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Machined depth (microns)');
title('Bar plot for mean CV machined depth')

nexttile
YgraphDat = H_CCmean';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Machined depth (microns)');
title('Bar plot for mean CC machined depth')

% ************************************************************************

figure('Name','Bar graph of median machined depth');
tiledlayout(2,1,'TileSpacing','tight','Padding','tight');

nexttile
YgraphDat = H_CVmedian';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Machined depth (microns)');
title('Bar plot for median CV machined depth')

nexttile
YgraphDat = H_CCmedian';
bar(XgraphDat,YgraphDat);
legend("0","1")
ylabel('Machined depth (microns)');
title('Bar plot for median CC machined depth')

