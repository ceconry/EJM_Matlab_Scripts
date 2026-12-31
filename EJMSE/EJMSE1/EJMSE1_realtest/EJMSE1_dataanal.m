clear; clc; close all; % resets Venv

%% Read data
[filename,filepath] = uigetfile("*.csv");
% rawDat = readtable(filepath+"/"+filename);
rawDat = readtable(filepath+"/"+filename,"VariableNamingRule","preserve");

Xid = [1,3,4];
Yid = [5,6,8,9];

XDat = table2array(rawDat(:,Xid));
YDat = table2array(rawDat(:,Yid));
numDat = height(YDat);

XDatnorm = normalize(XDat);

%% Include errors

%{
% programming uncertainty according to XLN30052 datasheet
Xerr(:,1) = 0.005; % (mm) nozzle ID uncertainty
Xerr(:,2) = 100; % (mL/min) flow rate uncertainty
Xerr(:,3) =  XDat(:,3)*0.0005+0.15; % (V) programmed voltage uncertainty
Yerr(:,1) = YDat(:,1)*0.001+0.0156; % (A) current readback uncertainty
Yerr(:,2) = 2*Xerr(:,1).*+Yerr(:,1).*YDat;
%}
%% Find OPs

% first acquire factor levels
% Xlvls = unique(XDat);

% assume OPs are in the middle of the dataset
Xop = median(XDat,1); % what the OP lvls look like
XopId = find(sum(XDat==Xop,2)==width(Xop)); % all rows equal to Xop

XopDat = XDat(XopId,:); % all X values for all OPs (just OP lvls)
YopDat = YDat(XopId,:); % all Y values for all OPs

%{
% eliminate outlier (OP5)
XopDat(5,:) = [];
YopDat(5,:) = [];
%}

Yop = mean(YopDat,1); % sample mean Y values for OP
Ystdev = std(YopDat,1); % sample standard deviation of the sample
Ysterr = Ystdev/sqrt(length(XopId)); % standard error of the sample mean

% for values where you only take one measurement, the error should be ~stdev

%% Graph data

% scatterplot matrix
figure
[~,AX,BigAX,~,~] = plotmatrix(XDat,YDat,'x');

%{
for i = 1:length(Yid)
    for j = 1:length(Xid)
        AX(i,j).XLabel.String = rawDat.Properties.VariableNames{Xid(j)};
        AX(i,j).YLabel.String = rawDat.Properties.VariableNames{Yid(i)};
    end
end
%}

Xnames = rawDat.Properties.VariableNames(Xid);
Ynames = rawDat.Properties.VariableNames(Yid);

% label each sub scatter plot
for j = 1:length(Xid)
%     AX(length(Yid),j).XLabel.String = rawDat.Properties.VariableNames{Xid(j)};
    AX(length(Yid),j).XLabel.String = Xnames{j};
end
for i = 1:length(Yid)
%     AX(i,1).YLabel.String = rawDat.Properties.VariableNames{Yid(i)};
    AX(i,1).YLabel.String = Ynames{i};
end

% Y response distribution
figure
tl = tiledlayout(2,2,"TileSpacing","compact");
title(tl,"Histogram of response")
for i = 1:length(Ynames)
    nexttile
    histogram(YDat(:,i),round(sqrt(numDat)))
    xlabel(Ynames{i})
end

figure
interactionplot(YDat(:,1),XDat,"varnames",Xnames);

%% OP response plots
% Lag plot of OPs
% any time effects on response?
figure
tl = tiledlayout(2,2,"TileSpacing","compact");
title(tl,"OP response lag plot")
for i = 1:length(Ynames)
    nexttile
    scatter(1:height(YopDat),YopDat(:,i),'x')
    ylabel(Ynames{i})
    xlabel("id")
    yline(Yop(i),'--r')
end

% Distribution of OPs
% histogram of Yop values
figure
tl = tiledlayout(2,2,"TileSpacing","compact");
title(tl,"Histogram of OP response")
for i = 1:length(Ynames)
    nexttile
    histogram(YopDat(:,i),round(sqrt(height(YopDat))))
    xlabel(Ynames{i})
end

%% Prepare for ANOVA

% Three assumptions that must be met
% Normality: Response for each process variable must be normally distributed
% Homogeneity of variance: Response variance should be the same for each group
% Independence: Data in each group must be independent and randomly sampled

% Normality tests: Shapiro-Wilk test or Kolmogorov-Smirnov test


% Homogeneity of variance tests: Levene's test or Bartlett's test
% for i = 1:length(Ynames)
%     pHomoVar(:,i) = vartestn(YDat(:,i),XDat);
% end

%% Perform ANOVA

for i = 1:length(Ynames)
    anovaPmain(:,i) = anovan(YDat(:,i),XDat,"varnames",Xnames,"display","off");
    [anovaP(:,i),anovaTbl{i}] = anovan(YDat(:,i),XDat,"model","interaction","varnames",Xnames,"display","off");
%     [anovaP{i},anovaTbl{i}] = anovan(YDat(:,i),XDat,"model","interaction","varnames",Xnames);
end

%% Perform ANOVA using more Yvals

YDatExt = YDat;
YDatExt(:,end+1) = YDatExt(:,1).*XDat(:,end); % (W) compute power
YDatExt(:,end+1) = YDatExt(:,3).*XDat(:,1); % compute dimless WGcrit

% YDatExt(:,end+1) = table2array(rawDat(:,end)); % include did arc occur bool?

for i = 1:width(YDatExt)
    anovaPmainExt(:,i) = anovan(YDatExt(:,i),XDat,"varnames",Xnames,"display","off");
    [anovaPExt(:,i),anovaTblExt{i}] = anovan(YDatExt(:,i),XDat,"model","interaction","varnames",Xnames,"display","off");
end

%% model system

mdlord = 2;

for i = 1:length(Yid)
    Ymdl(i) = polyfitn(XDat,YDat(:,i),mdlord);
    Ymdl(i).VarNames = Xnames;

    YmdlNorm(i) = polyfitn(zscore(XDat),YDat(:,i),mdlord);
%     YmdlNormPoly{i} = polyn2sympoly(YmdlNorm(i)); % don't have sympoly toolbox
    
    % train linear model to show off main effects
%     YmdlLin{i} = fitlm(XDat,YDat(:,i));
    YmdlLin{i} = fitlm(XDat,YDat(:,i),VarNames=[Xnames,Ynames(i)]);
%     YmdlLin{i} = fitlm(rawDat(:,Xid),Ynames{i}+"~"); % finish?
end
% clear Ymdl

% Residuals of model

for i = 1:length(Ynames)
    YDatpred(:,i) = polyvaln(Ymdl(i),XDat);
end
YMdlRes = YDatpred - YDat;

resOutliers = isoutlier(YMdlRes);

%% Graphical indicators of model fit

% residuals distribution histogram
% are the residuals distributed normally?
figure
tl = tiledlayout(2,2,"TileSpacing","compact");
title(tl,"Histogram of model residuals")
for i = 1:length(Ynames)
    nexttile
    histogram(YMdlRes(:,i),round(sqrt(numDat)))
    xlabel("Residual "+ Ynames{i})
end

% scatter plots
% response vs predictions
figure
tl = tiledlayout(2,2,"TileSpacing","compact");
title(tl,"Response vs predictions")
for i = 1:length(Ynames)
    nexttile
    scatter(YDat(:,i),YDatpred(:,i),'x')
    xlabel(Ynames{i})
    ylabel("Predicted " + Ynames{i})

    text(YDat(:,i),YDatpred(:,i),sprintfc(' %d',1:length(YDat(:,i)))) % lbl datapoints
    
    % add a line for perfect match (resp == pred)
    respIspredLine = linspace(min(YDat(:,i)),max(YDat(:,i)));
    hold on
    plot(respIspredLine,respIspredLine)
    hold off
end

% residuals vs response
figure
tl = tiledlayout(2,2,"TileSpacing","compact");
title(tl,"Residuals vs response")
for i = 1:length(Ynames)
    nexttile
    scatter(YMdlRes(:,i),YDat(:,i),'x')
    xlabel("Residual " + Ynames{i})
    ylabel(Ynames{i})

    text(YMdlRes(:,i),YDat(:,i),sprintfc(' %d',1:length(YDat(:,i)))) % lbl datapoints
end

% residuals vs predictions
figure
tl = tiledlayout(2,2,"TileSpacing","compact");
title(tl,"Residuals vs predictions")
for i = 1:length(Ynames)
    nexttile
    scatter(YMdlRes(:,i),YDatpred(:,i),'x')
    xlabel("Residual " + Ynames{i})
    ylabel("Predicted " + Ynames{i})

    text(YMdlRes(:,i),YDatpred(:,i),sprintfc(' %d',1:length(YDat(:,i)))) % lbl datapoints
end

%% graph main effects
%{
for i = 1:length(Yid)
    figure
    maineffectsplot(YDat(:,i),XDat,'varnames',Xnames)
    title(Ynames{i})
end

for i = 1:length(Yid)
    figure
    multivarichart(YDat(:,i),XDat,'varnames',Xnames)
    title(Ynames{i})
end
%}
%% graph main effects according to linear model

for i = 1:length(Yid)
    figure
    plotEffects(YmdlLin{i})
%     title(Ynames{i})
    title("Main Effect")
    xlabel("Change in " + Ynames{i})
    ytickangle(50)
end

%% graph residuals plot of the linear model
%{
for i = 1:length(Yid)
    figure
    plotResiduals(YmdlLin{i})
end
%}

%% interpolated contour plot

Xcomb = nchoosek(1:length(Xnames),2); % isolate two variables frm XDat at a time

for i = 1:height(Xcomb)
    Xtemp = XDat(:,Xcomb(i,:)); % isolate two variables of interest
    
    % make a meshgrid across range of values
    Xtemp1 = XDat(:,Xcomb(i,1)); % vector for x axis of contour plot
    Xtemp2 = XDat(:,Xcomb(i,2)); % vector for y axis of contour plot
    [Xgrid1,Xgrid2] = meshgrid(unique(Xtemp1),unique(Xtemp2));

    figure
    tiledlayout(2,2,"TileSpacing","compact")
    Ygrid = [];
    for j = 1:length(Ynames)
        Ygrid = griddata(Xtemp1,Xtemp2,YDat(:,j),Xgrid1,Xgrid2,'linear');
        
        nexttile
        contourf(Xgrid1,Xgrid2,Ygrid)
        xlabel(Xnames{Xcomb(i,1)})
        ylabel(Xnames{Xcomb(i,2)})
        title("Contour plot against " + Ynames{j})
        cbar = colorbar;
        ylabel(cbar,Ynames{j})
    end
end

%% modelled contour plot

% generate Xlinspace
Xlinspace(:,1) = linspace(min(XDat(:,1)),max(XDat(:,1))); % preallocate
for i = 2:width(XDat)
    Xlinspace(:,i) = linspace(min(XDat(:,i)),max(XDat(:,i)));
end

Xexclude = 3:-1:1;

for i = 1:height(Xcomb)
    Xtemp = XDat(:,Xcomb(i,:)); % isolate two variables of interest
    
    % make a meshgrid across range of values
    [Xgrid1,Xgrid2] = meshgrid(Xlinspace(:,Xcomb(i,1)),Xlinspace(:,Xcomb(i,2)));
    Xgrid3 = ones(size(Xgrid1))*mean(unique(XDat(:,Xexclude(i))));
%     Xgrid3 = mean(unique(XDat(:,Xexclude(i))));
    
    % should the excluded variable be the median/mean value?
    % evaluate model across meshgrid
    figure
    tiledlayout(2,2,"TileSpacing","compact")
    Ygrid = [];
    for j = 1:length(Ynames)
        % generate Ygrid using models
        for k = 1:length(Xgrid1)
            XgridTemp = [Xgrid1(:,k),Xgrid2(:,k),Xgrid3(:,k)];
            XgridTemp(:,Xcomb(i,1)) = Xgrid1(:,k);
            XgridTemp(:,Xcomb(i,2)) = Xgrid2(:,k);
            XgridTemp(:,Xexclude(i)) = Xgrid3(:,k);
            Ygrid(:,k) = polyvaln(Ymdl(j),XgridTemp);
        end
        % ************ need to fix issue with the Xgrid values not being in
        % a correct order ***********************

        nexttile
        contourf(Xgrid1,Xgrid2,Ygrid)
        xlabel(Xnames{Xcomb(i,1)})
        ylabel(Xnames{Xcomb(i,2)})
        title("Contour plot against " + Ynames{j})
        cbar = colorbar;
        ylabel(cbar,Ynames{j})
    end
end

%% Regression assessment plots

for i = 1:length(Ynames)
    anovaTbl{i} = anova(YmdlLin{i},"summary");
%{
    % Partial dependence plot
    figure
    plotPartialDependence(YmdlLin{i},[1,2])
    
    % Local interpretable model-agnostic explanations (LIME)
    figure

    
    % Shapley values
%}
end
