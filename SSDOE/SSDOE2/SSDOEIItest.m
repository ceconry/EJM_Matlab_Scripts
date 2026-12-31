%% Constant current - average current density vs Ra

% current density in A/mm^2
% for Xval matrix, the 3rd column is current and 4th is nozzle
nozzleArea = (pi/4*Xval_CC(:,4).^2);
CD_CC = Xval_CC(:,3)./nozzleArea;

% get indices for all 4 combinations of current and nozzle
% for X matrix, the 2nd column is current and 3rd is nozzle
[CDscatRange(:,1),~] = find(X_CC(:,2)==1&X_CC(:,3)==1);
[CDscatRange(:,2),~] = find(X_CC(:,2)==1&X_CC(:,3)==0);
[CDscatRange(:,3),~] = find(X_CC(:,2)==0&X_CC(:,3)==1);
[CDscatRange(:,4),~] = find(X_CC(:,2)==0&X_CC(:,3)==0);

figure('Name','Average current density vs surface roughness');

hold on
% scatter(CD_CC,Y_CC(:,1),'.')

scatter(CD_CC(CDscatRange(:,1)),Y_CC(CDscatRange(:,1),1),'r','^')
scatter(CD_CC(CDscatRange(:,2)),Y_CC(CDscatRange(:,2),1),'r','v')
scatter(CD_CC(CDscatRange(:,3)),Y_CC(CDscatRange(:,3),1),'b','^')
scatter(CD_CC(CDscatRange(:,4)),Y_CC(CDscatRange(:,4),1),'b','v')

ylabel('Surface Ra (microns)');
xlabel('Average current density (A/mm^2)');
title('Scatter plot for average current density vs surface roughness')

hold off

% main effects
figure('Name','Average current density vs surface roughness');
maineffectsplot(Y_CC(:,1),CD_CC)

ylabel('Surface Ra (microns)');
xlabel('Average current density (A/mm^2)');
title('Main effects plot for average current density vs surface roughness')

%% Constant Current - Working gap to nozzle diameter/area ratio vs surface Ra

% for Xval matrix, the 7th column is working gap and 4th is nozzle
WGND_CC = Xval_CC(:,7)./Xval_CC(:,4);
WGNA_CC = Xval_CC(:,7)./nozzleArea;
% get indices for all 4 combinations of working gap and nozzle
% for X matrix, the 6th column is working gap and 3rd is nozzle
[WGNscatRange(:,1),~] = find(X_CC(:,6)==1&X_CC(:,3)==1);
[WGNscatRange(:,2),~] = find(X_CC(:,6)==1&X_CC(:,3)==0);
[WGNscatRange(:,3),~] = find(X_CC(:,6)==0&X_CC(:,3)==1);
[WGNscatRange(:,4),~] = find(X_CC(:,6)==0&X_CC(:,3)==0);

figure('Name','Working gap to nozzle diameter ratio vs surface roughness');
hold on

scatter(WGND_CC(WGNscatRange(:,1)),Y_CC(WGNscatRange(:,1),1),'r','^')
scatter(WGND_CC(WGNscatRange(:,2)),Y_CC(WGNscatRange(:,2),1),'r','v')
scatter(WGND_CC(WGNscatRange(:,3)),Y_CC(WGNscatRange(:,3),1),'b','^')
scatter(WGND_CC(WGNscatRange(:,4)),Y_CC(WGNscatRange(:,4),1),'b','v')

ylabel('Surface Ra (microns)');
xlabel('Working gap to nozzle diameter ratio');
title('Scatter plot of working gap to nozzle diameter ratio vs surface roughness')

hold off

% main effects
figure('Name','Working gap to nozzle diameter ratio vs surface roughness');
maineffectsplot(Y_CC(:,1),WGND_CC)

ylabel('Surface Ra (microns)');
xlabel('Working gap to nozzle diameter ratio');
title('Main effects plot for working gap to nozzle diameter ratio vs surface roughness')

% nozzle area
figure('Name','Working gap to nozzle area ratio vs surface roughness');
hold on

scatter(WGNA_CC(WGNscatRange(:,1)),Y_CC(WGNscatRange(:,1),1),'r','^')
scatter(WGNA_CC(WGNscatRange(:,2)),Y_CC(WGNscatRange(:,2),1),'r','v')
scatter(WGNA_CC(WGNscatRange(:,3)),Y_CC(WGNscatRange(:,3),1),'b','^')
scatter(WGNA_CC(WGNscatRange(:,4)),Y_CC(WGNscatRange(:,4),1),'b','v')

ylabel('Surface Ra (microns)');
xlabel('Working gap to nozzle area ratio (1/mm)');
title('Scatter plot of working gap to nozzle area ratio vs surface roughness')

hold off

% main effects
figure('Name','Working gap to nozzle area ratio vs surface roughness');
maineffectsplot(Y_CC(:,1),WGNA_CC)

ylabel('Surface Ra (microns)');
xlabel('Working gap to nozzle area ratio (1/mm)');
title('Main effects plot for working gap to nozzle area ratio vs surface roughness')

%% Literally a copy paste of above but for percentage improvement to Ra

%% Average current density vs normalised improvement to Ra
% Constant current

% scatter plot
figure('Name','Average current density vs normalised improvement to surface roughness');

hold on

scatter(CD_CC(CDscatRange(:,1)),deltaYnorm_CC(CDscatRange(:,1),1),'r','^')
scatter(CD_CC(CDscatRange(:,2)),deltaYnorm_CC(CDscatRange(:,2),1),'r','v')
scatter(CD_CC(CDscatRange(:,3)),deltaYnorm_CC(CDscatRange(:,3),1),'b','^')
scatter(CD_CC(CDscatRange(:,4)),deltaYnorm_CC(CDscatRange(:,4),1),'b','v')

ylabel('Normalised improvement to Surface Ra');
xlabel('Average current density (A/mm^2)');
title('Scatter plot for average current density vs normalised improvement to surface roughness')

hold off

% main effects
figure('Name','Average current density vs normalised improvement to surface roughness');
maineffectsplot(deltaYnorm_CC(:,1),CD_CC)

ylabel('Normalised improvement to Surface Ra');
xlabel('Average current density (A/mm^2)');
title('Main effects plot for average current density vs normalised improvement to surface roughness')

%% Working gap to nozzle diameter/area ratio vs normalised improvement to surface Ra
% Constant Current only

figure('Name','Working gap to nozzle diameter ratio vs normalised improvement to surface roughness');
hold on

scatter(WGND_CC(WGNscatRange(:,1)),deltaYnorm_CC(WGNscatRange(:,1),1),'r','^')
scatter(WGND_CC(WGNscatRange(:,2)),deltaYnorm_CC(WGNscatRange(:,2),1),'r','v')
scatter(WGND_CC(WGNscatRange(:,3)),deltaYnorm_CC(WGNscatRange(:,3),1),'b','^')
scatter(WGND_CC(WGNscatRange(:,4)),deltaYnorm_CC(WGNscatRange(:,4),1),'b','v')

ylabel('Normalised improvement to Surface Ra');
xlabel('Working gap to nozzle diameter ratio');
title('Scatter plot of working gap to nozzle diameter ratio vs normalised improvement to surface roughness')

hold off

% main effects
figure('Name','Working gap to nozzle diameter ratio vs normalised improvement to surface roughness');
maineffectsplot(deltaYnorm_CC(:,1),WGND_CC)

ylabel('Normalised improvement to Surface Ra');
xlabel('Working gap to nozzle diameter ratio');
title('Main effects plot for working gap to nozzle diameter ratio vs normalised improvement to surface roughness')

% nozzle area
figure('Name','Working gap to nozzle area ratio vs normalised improvement to surface roughness');
hold on

scatter(WGNA_CC(WGNscatRange(:,1)),deltaYnorm_CC(WGNscatRange(:,1),1),'r','^')
scatter(WGNA_CC(WGNscatRange(:,2)),deltaYnorm_CC(WGNscatRange(:,2),1),'r','v')
scatter(WGNA_CC(WGNscatRange(:,3)),deltaYnorm_CC(WGNscatRange(:,3),1),'b','^')
scatter(WGNA_CC(WGNscatRange(:,4)),deltaYnorm_CC(WGNscatRange(:,4),1),'b','v')

ylabel('Normalised improvement to Surface Ra');
xlabel('Working gap to nozzle area ratio (1/mm)');
title('Scatter plot of working gap to nozzle area ratio vs normalised improvement to surface roughness')

hold off

% main effects
figure('Name','Working gap to nozzle area ratio vs normalised improvement to surface roughness');
maineffectsplot(deltaYnorm_CC(:,1),WGNA_CC)

ylabel('Normalised improvement to Surface Ra');
xlabel('Working gap to nozzle area ratio (1/mm)');
title('Main effects plot for working gap to nozzle area ratio vs normalised improvement to surface roughness')

Youtliers = isoutlier(Y_CC);
Youtliers = isoutlier(deltaYnorm_CC);