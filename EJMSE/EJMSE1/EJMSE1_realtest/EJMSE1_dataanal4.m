clear; clc; close all; % resets Venv

% extended analysis to include the values omitted due to droplet formation
% requires file EJMSE1_dataSynop-4 and above

%% Read data
[filename,filepath] = uigetfile("*.csv");
% rawDat = readtable(filepath+"/"+filename);
rawDat = readtable(filepath+"/"+filename,"VariableNamingRule","preserve");

% include arc and droplet as predictors
useArcNDrop = false;

Xid = [1,3,4];
Yid = [5,6,7,8,9,10];

XDat = table2array(rawDat(:,Xid));
YDat = table2array(rawDat(:,Yid));
arcName = "Sustained arc";
arcDat = rawDat.(arcName);
dropDat = rawDat.("Droplet");
runorderDat = rawDat.("Run order");
doeDat = rawDat.("DOE type");
numDat = height(YDat);

% load var names
Xnames = rawDat.Properties.VariableNames(Xid);
Ynames = rawDat.Properties.VariableNames(Yid);

if(useArcNDrop)
    XDat = [XDat,arcDat,dropDat];
    Xnames = rawDat.Properties.VariableNames([Xid,11,12]);
end

XDatnorm = normalize(XDat); % normalised input

FFid = find(doeDat == "FF");
OPid = find(doeDat == "OP");
APid = find(doeDat == "AP");


XopDat = XDat(OPid,:); % all X values for all OPs (just OP lvls)
YopDat = YDat(OPid,:); % all Y values for all OPs
XffDat = XDat(FFid,:);
YffDat = YDat(FFid,:);
XapDat = XDat(APid,:);
YapDat = YDat(APid,:);

%% Include errors

%{
% programming uncertainty according to XLN30052 datasheet
Xerr(:,1) = 0.005; % (mm) nozzle ID uncertainty
Xerr(:,2) = 100; % (mL/min) flow rate uncertainty
Xerr(:,3) = XDat(:,3)*0.0005+0.15; % (V) programmed voltage uncertainty
Yerr(:,1) = YDat(:,1)*0.001+0.0156; % (A) current readback uncertainty
Yerr(:,2) = 2*Xerr(:,1).*+Yerr(:,1).*YDat;
%}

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
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Histogram of response")
for i = 1:length(Ynames)
    nexttile
    histogram(YDat(:,i),round(sqrt(numDat)))
    xlabel(Ynames{i})
end

%% graph arc data

figure
[~,AX,BigAX,~,~] = plotmatrix(XDat,arcDat,'x');

% effect of voltage
voltLvls = unique(XDat(:,3));
for i = 1:length(voltLvls)
    voltArcProb(i) = mean(arcDat(XDat(:,3)==voltLvls(i)));
end

%% classify arcs

% arcMdl = fitclinear(XDat,arcDat); % linear classifier 
arcMdl = fitcnb(XDat,arcDat,"PredictorNames",Xnames); % Naive Bayes classifier 

[arcPred,arcPredScores] = predict(arcMdl,XDat); % predict class
arcRes = arcPred == arcDat; % right or wrong classification?
arcAccuracy = mean(arcRes);

figure
tl = tiledlayout("flow","TileSpacing","compact");

for i = 1:width(XDat)
    [pdy,pdx] = partialDependence(arcMdl,i,arcMdl.ClassNames);
%     [pdy,pdx] = partialDependence(arcMdl,i,["Spark","Arc"]);

    nexttile
    bar(pdx,pdy)
    legend(string(arcMdl.ClassNames),"Location","east")
    xlabel(Xnames{i})
    ylabel("Scores")
    title("Partial Dependence Plot (Arc?)")
end


%% OP response plots

Yop = mean(YopDat,1); % sample mean Y values for OP
Ystdev = std(YopDat,1); % sample standard deviation of the sample
Ysterr = Ystdev/sqrt(length(XopDat)); % standard error of the sample mean

% for values where you only take one measurement, the error should be ~stdev

% Lag plot of OPs
% any time effects on response?
figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"OP response lag plot")
for i = 1:length(Ynames)
    nexttile
    scatter(1:height(YopDat),YopDat(:,i),'x')
    ylabel(Ynames{i})
    xlabel("run id")
    yline(Yop(i),'--r')
    xlim([1, height(YopDat)])
    xticks(1:height(YopDat))
    xlim padded
    ylim padded
end

% Distribution of OPs
% histogram of Yop values
figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Histogram of OP response")
for i = 1:length(Ynames)
    nexttile
    histogram(YopDat(:,i),round(sqrt(height(YopDat))))
    xlabel(Ynames{i})
end

%% Main effects FF data

% train a linear model for the FF data
for i = 1:length(Yid)
    YffMdl{i} = fitlm(XffDat,YffDat(:,i),VarNames=[Xnames,Ynames(i)]);
end

% plot the linear effects
figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Full factorial main effects according to linear model")
for i = 1:length(Yid)
    nexttile
    plotEffects(YffMdl{i})
%     title(Ynames{i})
    % title("Main Effect for FF of " + Ynames{i})
    xlabel("Change in " + Ynames{i})
    % ytickangle(50)
    yl = yticklabels;
    if i == 1 || i == 3 || i == 5
        for j = 1:length(yl)
            % yl{j} = replace(yl{j},":",newline); % for default text interpreter
            yl{j} = replace(yl{j},":",":\newline"); % for tex interpreter
        end
    else
        for j = 1:length(yl)
            yl{j} = "";
        end
    end
    ax = gca;
    ax.TickLabelInterpreter = 'tex';
    yticklabels(yl)
end

%% FF contour plot

Xcomb = nchoosek(1:length(Xnames),2); % isolate two variables frm XDat at a time

% generate Xlinspace
Xlinspace(:,1) = linspace(min(XffDat(:,1)),max(XffDat(:,1))); % preallocate
for i = 2:width(XffDat)
    Xlinspace(:,i) = linspace(min(XffDat(:,i)),max(XffDat(:,i)));
end

Xexclude = 3:-1:1;

for i = 1:height(Xcomb)
    Xtemp = XffDat(:,Xcomb(i,:)); % isolate two variables of interest
    
    % make a meshgrid across range of values
    [Xgrid1,Xgrid2] = meshgrid(Xlinspace(:,Xcomb(i,1)),Xlinspace(:,Xcomb(i,2)));
    Xgrid3 = ones(size(Xgrid1))*mean(unique(XffDat(:,Xexclude(i))));
%     Xgrid3 = mean(unique(XDat(:,Xexclude(i))));
    
    % should the excluded variable be the median/mean value?
    % evaluate model across meshgrid
    figure
    tl = tiledlayout("flow","TileSpacing","compact");
    title(tl,"Modelled contour plot for " + Xnames{Xcomb(i,1)} + " and " + Xnames{Xcomb(i,2)})
    
    Ygrid = [];
    for j = 1:length(Ynames)
        % generate Ygrid using models
        for k = 1:length(Xgrid1)
            XgridTemp = [Xgrid1(:,k),Xgrid2(:,k),Xgrid3(:,k)];
            XgridTemp(:,Xcomb(i,1)) = Xgrid1(:,k);
            XgridTemp(:,Xcomb(i,2)) = Xgrid2(:,k);
            XgridTemp(:,Xexclude(i)) = Xgrid3(:,k);
%             Ygrid(:,k) = polyvaln(Ymdl(j),XgridTemp);
            Ygrid(:,k) = predict(YffMdl{i},XgridTemp);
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

%% Perform ANOVA

for i = 1:length(Ynames)
    anovaPmain(:,i) = anovan(YDat(:,i),XDat,"varnames",Xnames,"display","off");
    [anovaP(:,i),anovaTbl{i}] = anovan(YDat(:,i),XDat,"model","interaction","varnames",Xnames,"display","off");
%     [anovaP{i},anovaTbl{i}] = anovan(YDat(:,i),XDat,"model","interaction","varnames",Xnames);
end

%% full model of CCF
% also get a linear model for observing main effects

mdlord = 2;
% mdlord = [2,2,1,2,1,2];

% model a polynomial, one normalised one not, and a linear model
for i = 1:length(Yid)
    Ymdl(i) = polyfitn(XDat,YDat(:,i),mdlord);
    % Ymdl(i) = polyfitn(XDat,YDat(:,i),mdlord(i));
    Ymdl(i).VarNames = Xnames;

    YmdlNorm(i) = polyfitn(zscore(XDat),YDat(:,i),mdlord);
    % YmdlNorm(i) = polyfitn(zscore(XDat),YDat(:,i),mdlord(i));
%     YmdlNormPoly{i} = polyn2sympoly(YmdlNorm(i)); % don't have sympoly toolbox
    
    % train linear model to show off main effects
%     YmdlLin{i} = fitlm(XDat,YDat(:,i));
    % YmdlLin{i} = fitlm(XDat,YDat(:,i),VarNames=[Xnames,Ynames(i)]);
%     YmdlLin{i} = fitlm(rawDat(:,Xid),Ynames{i}+"~"); % finish?
    YmdlLin(i) = polyfitn(XDat,YDat(:,i),1);
    YmdlLin(i).VarNames = Xnames;
end
% clear Ymdl

% Residuals of quad model
for i = 1:length(Ynames)
    YDatpred(:,i) = polyvaln(Ymdl(i),XDat);
end
YDatpredStdev = std(YDatpred);
YMdlRes = YDatpred - YDat;
YMdlResStdev = std(YMdlRes);

% identify model outliers
resOutliers = isoutlier(YMdlRes);

% Residuals of lin model
for i = 1:length(Ynames)
    YDatpredLin(:,i) = polyvaln(YmdlLin(i),XDat);
end
YMdlResLin = YDatpredLin - YDat;

%% model PRESS
% leave one out cross-validation (LOOCV)
loocvpartition = cvpartition(length(XDat),"LeaveOut");
% idxTrain = training(loocvpartition);
% tblTrain = tbl(idxTrain,:);
% idxNew = test(loocvpartition);
% tblNew = tbl(idxNew,:);

mdlord = 1;

% model a polynomial, one normalised one not, and a linear model
for i = 1:length(Yid)
    
    for j = 1:length(XDat)
        trainId = training(loocvpartition,j);
        testId = ~trainId;
        
        Xtrain = XDat(trainId,:);
        Ytrain = YDat(trainId,i);
        
        YmdlPRESS{i,j} = polyfitn(Xtrain,Ytrain,mdlord);
        YmdlPRESS{i,j}.VarNames = Xnames;
        
        Xtest = XDat(testId,:);
        Ytest = YDat(testId,i);
        
        Ypred(i,j) = polyvaln(YmdlPRESS{i,j},Xtest);
        Yres(i,j) = Ypred(i,j) - Ytest;
        Ypress(i,j) = Yres(i,j)^2;
    end

    PRESS(i) = sum(Ypress(i,:));
    R2pred(i) = 1 - PRESS(i)/sum((YDat(:,i) - mean(YDat(:,i))).^2);
end


%% Kriging aka Gaussian Process Regression (GRP) interpolation model
% can be better than IDW or spline as it better handles uncertainty

YKriging = [];
for i = 1:length(Yid)
    YKriging{i} = fitrgp(XDat,YDat(:,i),"PredictorNames",Xnames);
end

%% Graphical indicators of response surface model fit

% residuals distribution histogram
% are the residuals distributed normally?
figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Histogram of model residuals")
for i = 1:length(Ynames)
    nexttile
    histogram(YMdlRes(:,i),round(sqrt(numDat)))
    xlabel("Residual "+ Ynames{i})
end

% scatter plots
% response vs predictions
figure
tl = tiledlayout("flow","TileSpacing","compact");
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
tl = tiledlayout("flow","TileSpacing","compact");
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
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Residuals vs predictions")
for i = 1:length(Ynames)
    nexttile
    scatter(YMdlRes(:,i),YDatpred(:,i),'x')
    xlabel("Residual " + Ynames{i})
    ylabel("Predicted " + Ynames{i})

    text(YMdlRes(:,i),YDatpred(:,i),sprintfc(' %d',1:length(YDat(:,i)))) % lbl datapoints
end

% graph residuals for quadratic
figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Quadratic response surface model residuals")
for i = 1:width(YMdlRes)
    nexttile
    yline(0)
    ylabel("Model residual\newline" + Ynames{i})
    xlabel("Groove ID")
    hold on
    % plot the data residuals
    scatter(runorderDat(FFid),YMdlRes(FFid,i),"b+")
    scatter(runorderDat(OPid),YMdlRes(OPid,i),"rx")
    scatter(runorderDat(APid),YMdlRes(APid,i),"g*")
    % plot the outliers
    % tempId = 1:height(YMdlRes);
    % tempId = tempId(resOutliers(:,i));
    % scatter(runorderDat(tempId),YMdlRes(tempId,i),"ko")
    hold off
    xlim padded
    ylim padded
end
legend("","FF","OP","AP","Orientation","horizontal")
lgd = legend;
lgd.Layout.Tile = "South";

% graph residuals for linear model
figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Linear model residuals")
for i = 1:width(YMdlResLin)
    nexttile
    yline(0)
    ylabel("Model residual\newline" + Ynames{i})
    xlabel("Groove ID")
    hold on
    % plot the data residuals
    scatter(runorderDat(FFid),YMdlResLin(FFid,i),"b+")
    scatter(runorderDat(OPid),YMdlResLin(OPid,i),"rx")
    scatter(runorderDat(APid),YMdlResLin(APid,i),"g*")
    hold off
    xlim padded
    ylim padded
end
legend("","FF","OP","AP","Orientation","horizontal")
lgd = legend;
lgd.Layout.Tile = "South";

%% main effects all data

for i = 1:length(Yid)
    YmdlLinME{i} = fitlm(XDat,YDat(:,i),VarNames=[Xnames,Ynames(i)]);
end

figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Main effects according to linear model")
for i = 1:length(Yid)
    nexttile
    plotEffects(YmdlLinME{i})
%     title(Ynames{i})
    % title("Main Effect for FF of " + Ynames{i})
    xlabel("Change in " + Ynames{i})
    % ytickangle(50)
    yl = yticklabels;
    if i == 1 || i == 3 || i == 5
        for j = 1:length(yl)
            % yl{j} = replace(yl{j},":",newline); % for default text interpreter
            yl{j} = replace(yl{j},":",":\newline"); % for tex interpreter
        end
    else
        for j = 1:length(yl)
            yl{j} = "";
        end
    end
    ax = gca;
    ax.TickLabelInterpreter = 'tex';
    yticklabels(yl)
end

%% Contour plot linear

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
    tl = tiledlayout("flow","TileSpacing","compact");
    title(tl,"Modelled contour plot for " + Xnames{Xcomb(i,1)} + " and " + Xnames{Xcomb(i,2)})
    
    Ygrid = [];
    for j = 1:length(Ynames)
        % generate Ygrid using models
        for k = 1:length(Xgrid1)
            XgridTemp = [Xgrid1(:,k),Xgrid2(:,k),Xgrid3(:,k)];
            XgridTemp(:,Xcomb(i,1)) = Xgrid1(:,k);
            XgridTemp(:,Xcomb(i,2)) = Xgrid2(:,k);
            XgridTemp(:,Xexclude(i)) = Xgrid3(:,k);
            Ygrid(:,k) = polyvaln(YmdlLin(j),XgridTemp);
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

    % save the figure as a vector image
    imgName = "ContourLin_"+i;
    % print(gcf,'-vector','-dsvg',[imgName,'.svg'])
    print(imgName,'-vector','-dsvg')
end


%% interpolated contour plot

Xcomb = nchoosek(1:length(Xnames),2); % isolate two variables frm XDat at a time

for i = 1:height(Xcomb)
    Xtemp = XDat(:,Xcomb(i,:)); % isolate two variables of interest
    
    % make a meshgrid across range of values
    Xtemp1 = XDat(:,Xcomb(i,1)); % vector for x axis of contour plot
    Xtemp2 = XDat(:,Xcomb(i,2)); % vector for y axis of contour plot
    [Xgrid1,Xgrid2] = meshgrid(unique(Xtemp1),unique(Xtemp2));

    figure
    tl = tiledlayout("flow","TileSpacing","compact");
    title(tl,"Interpolated contour plot for " + Xnames{Xcomb(i,1)} + " and " + Xnames{Xcomb(i,2)})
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

    % save the figure as a vector image
    imgName = "ContourInt_"+i;
    % print(gcf,'-vector','-dsvg',[imgName,'.svg'])
    print(imgName,'-vector','-dsvg')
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
    tl = tiledlayout("flow","TileSpacing","compact");
    title(tl,"Modelled contour plot for " + Xnames{Xcomb(i,1)} + " and " + Xnames{Xcomb(i,2)})
    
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

    % save the figure as a vector image
    imgName = "ContourMdl_"+i;
    % print(gcf,'-vector','-dsvg',[imgName,'.svg'])
    print(imgName,'-vector','-dsvg')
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

%% Optimise model for target

% optimise parameters for max MRR (Icrit)

% using parameters explored
[maxIcrit,maxIcritid] = max(YDat(:,1));
XmaxMRR = XDat(maxIcritid,:);

% generate gridspace
lengthLinspace = 25;
Xlin = [];
for i = 1:width(XDat)
    Xlin(:,i) = linspace(min(XDat(:,i)),max(XDat(:,i)),lengthLinspace);
end
% [Xgrid1,Xgrid2,Xgrid3] = meshgrid(unique(XDat(:,1)),unique(XDat(:,2)),unique(XDat(:,3)));
[Xgrid1,Xgrid2,Xgrid3] = meshgrid(Xlin(:,1),Xlin(:,2),Xlin(:,3));

% using interpolated values (from interpolated contour data)
Ygrid = griddata(XDat(:,1),XDat(:,2),XDat(:,3),YDat(:,1),Xgrid1,Xgrid2,Xgrid3,"natural"); % duplicate datapoints (OPs) will be averaged

figure
slice(Xgrid1,Xgrid2,Xgrid3,Ygrid,mean(Xlin(:,1)),mean(Xlin(:,2)),mean(Xlin(:,3)))
xlabel(Xnames{1})
ylabel(Xnames{2})
zlabel(Xnames{3})
cbar = colorbar;
ylabel(cbar,Ynames{1})
title("Slice plot of Icrit (interpolation)")

[maxIcrit,maxIcritid] = max(Ygrid,[],"all");
XmaxMRR = [Xgrid1(maxIcritid),Xgrid2(maxIcritid),Xgrid3(maxIcritid)];

% using response surface model
% interpolated model data
% Ygrid = griddata(XDat(:,1),XDat(:,2),XDat(:,3),YDatpred(:,1),Xgrid1,Xgrid2,Xgrid3,"natural"); % duplicate datapoints (OPs) will be averaged

% using actual model data
Ygrid = [];
for j = 1:width(Xgrid2)
    for k = 1:width(Xgrid3)
        XgridTemp = [Xgrid1(:,j,k),Xgrid2(:,j,k),Xgrid3(:,j,k)];
        Ygrid(:,j,k) = polyvaln(Ymdl(1),XgridTemp);
    end
end

figure
slice(Xgrid1,Xgrid2,Xgrid3,Ygrid,mean(Xlin(:,1)),mean(Xlin(:,2)),mean(Xlin(:,3)))
xlabel(Xnames{1})
ylabel(Xnames{2})
zlabel(Xnames{3})
cbar = colorbar;
ylabel(cbar,Ynames{1})
title("Slice plot of Icrit (model)")

[maxIcrit,maxIcritid] = max(Ygrid,[],"all");
XmaxMRR = [Xgrid1(maxIcritid),Xgrid2(maxIcritid),Xgrid3(maxIcritid)];

% optimise parameters for max surface smoothing (Jcrit)

% using response surface model
Ygrid = [];
for j = 1:width(Xgrid2)
    for k = 1:width(Xgrid3)
        XgridTemp = [Xgrid1(:,j,k),Xgrid2(:,j,k),Xgrid3(:,j,k)];
        Ygrid(:,j,k) = polyvaln(Ymdl(2),XgridTemp);
    end
end

[maxJcrit,maxJcritid] = max(Ygrid,[],"all");
XmaxMRR = [Xgrid1(maxJcritid),Xgrid2(maxJcritid),Xgrid3(maxJcritid)];

% optimise parameters for reduced power draw (Icrit/Pcrit)
% bruh, Icrit/Pcrit = V

%% Specify predictor variable value for predictions

XtoPred = [1.768,800,100]; % inputs to model

%% Predictions using the FF mdl

YPred = [];
for i = 1:length(Ynames)
    [YPred(:,i),YPredCI(:,i)] = predict(YffMdl{i},XtoPred); % predict the response for the target input
end

%% Predictions using quadratic model

% assuming all of the threshold variables in YPred are the expected
% threshold, what is the 95% confidence threshold?
% need to use standard deviation of the residuals YMdlResStdev

YPred = [];
for i = 1:length(Ynames)
    YPred(:,i) = polyvaln(Ymdl(i),XtoPred); % predict the response for the target input
    Ypd(i) = makedist("Normal","mu",YPred(i),"sigma",YMdlResStdev(i)); % make a distribution (probability density function)
    YPredCI(:,i) = icdf(Ypd(i),[0.05,0.95]); % use the inverse cumulative distribution function to find 5% or 95% threshold
end

YPred = array2table(YPred,"VariableNames",Ynames); % convert to a table so you have the varnames

%% Predictions using Kriging interpolation

YPred = [];
for i = 1:length(Ynames)
    YPred(:,i) = predict(YKriging{i},XtoPred); % predict the response for the target input
end

YPred = array2table(YPred,"VariableNames",Ynames); % convert to a table so you have the varnames

%% Re-model with reduced dataset

% classify outliers using model residual outliers
% if more than one of the responses is an outlier
LogicOutlier = [];
for i = 1:numDat
    LogicOutlier(i,:) = sum(resOutliers(i,:))>1;
end

Xoutliers = XDat(LogicOutlier==1,:);
XRed = XDat(~LogicOutlier,:);
YRed = YDat(~LogicOutlier,:);

% retrain the model minus outliers
for i = 1:length(Yid)
    YmdlReduce(i) = polyfitn(XRed,YRed(:,i),mdlord);
    YmdlReduce(i).VarNames = Xnames;
end

%% re-model PRESS
% leave one out cross-validation (LOOCV)
loocvpartition = cvpartition(length(XRed),"LeaveOut");

mdlord = 1;

% model a polynomial, one normalised one not, and a linear model
for i = 1:length(Yid)
    
    for j = 1:length(XRed)
        trainId = training(loocvpartition,j);
        testId = ~trainId;
        
        Xtrain = XRed(trainId,:);
        Ytrain = YRed(trainId,i);
        
        YmdlPRESS{i,j} = polyfitn(Xtrain,Ytrain,mdlord);
        YmdlPRESS{i,j}.VarNames = Xnames;
        
        Xtest = XDat(testId,:);
        Ytest = YDat(testId,i);
        
        Ypred(i,j) = polyvaln(YmdlPRESS{i,j},Xtest);
        Yres(i,j) = Ypred(i,j) - Ytest;
        Ypress(i,j) = Yres(i,j)^2;
    end

    redPRESS(i) = sum(Ypress(i,:));
    redR2pred(i) = 1 - redPRESS(i)/sum((YRed(:,i) - mean(YRed(:,i))).^2);
end


%% Predictions using reduced quadratic model

% assuming all of the threshold variables in YPred are the expected
% threshold, what is the 95% confidence threshold?
% need to use standard deviation of the residuals YMdlResStdev

YPred = [];
for i = 1:length(Ynames)
    YPred(:,i) = polyvaln(YmdlReduce(i),XtoPred); % predict the response for the target input
    Ypd(i) = makedist("Normal","mu",YPred(i),"sigma",YMdlResStdev(i)); % make a distribution (probability density function)
    Y95confidence(:,i) = icdf(Ypd(i),[0.05,0.95]); % use the inverse cumulative distribution function to find 5% or 95% threshold
end

YPred = array2table(YPred,"VariableNames",Ynames); % convert to a table so you have the varnames
