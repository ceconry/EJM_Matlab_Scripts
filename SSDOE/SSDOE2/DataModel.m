%% Use real values and appropriate units

% general template
XvarStr = ["Initial Ra","Initial Rz","Power supply","Nozzle inner diameter","Flow rate","Feed rate","Number of passes","Working gap"];
XvarStr(:,6+1)=[]; % eliminate number of passes
numVarval=length(XvarStr);
Xunits = ["microns","microns","N/A","mm","ml/min","mm/min","N/A","mm"];
Xunits(:,6+1)=[]; % eliminate number of passes
strRa = string(initRough(2,2));
strRz = string(initRough(2,3));
Xmin = [strRa,strRz,"N/A","0.58","0.2","100","10","0.35"];
Xmin(:,6+1)=[]; % eliminate number of passes
strRa = string(initRough(1,2));
strRz = string(initRough(1,3));
Xmax = [strRa,strRz,"N/A","0.838","0.5","1000","100","0.6"];
Xmax(:,6+1)=[]; % eliminate number of passes
Xvalues = table(XvarStr',Xunits',Xmin',Xmax');

% CV Xvalues
XvarStr_CV=XvarStr;Xunits_CV=Xunits;Xmin_CV=Xmin;Xmax_CV=Xmax;
XvarStr_CV(3) = "Constant Voltage";
Xunits_CV(3) = "V";
Xmin_CV(3) = "20";
Xmax_CV(3) = "85";
XCVvalues = table(XvarStr_CV',Xunits_CV',Xmin_CV',Xmax_CV');

% CC Xvalues
XvarStr_CC=XvarStr;Xunits_CC=Xunits;Xmin_CC=Xmin;Xmax_CC=Xmax;
XvarStr_CC(3) = "Constant Current";
Xunits_CC(3) = "A";
Xmin_CC(3) = "0.25";
Xmax_CC(3) = "0.75";
XCCvalues = table(XvarStr_CC',Xunits_CC',Xmin_CC',Xmax_CC');

% Apply values to input matrix

Xval_CV = X_CV;
Xval_CC = X_CC;

% tricky because converting first variable into two values

i = 1;
Xval_CV(X_CV(:,1)==0,i)=Xmin_CV(i);
Xval_CV(X_CV(:,1)==1,i)=Xmax_CV(i);
Xval_CC(X_CC(:,1)==0,i)=Xmin_CC(i);
Xval_CC(X_CC(:,1)==1,i)=Xmax_CC(i);
i = 2;
Xval_CV(X_CV(:,1)==0,i)=Xmin_CV(i);
Xval_CV(X_CV(:,1)==1,i)=Xmax_CV(i);
Xval_CC(X_CC(:,1)==0,i)=Xmin_CC(i);
Xval_CC(X_CC(:,1)==1,i)=Xmax_CC(i);
for i = 3:numVarval
    Xval_CV(X_CV(:,i-1)==0,i)=Xmin_CV(i);
    Xval_CV(X_CV(:,i-1)==1,i)=Xmax_CV(i);
    Xval_CC(X_CC(:,i-1)==0,i)=Xmin_CC(i);
    Xval_CC(X_CC(:,i-1)==1,i)=Xmax_CC(i);
end

%% Use data matrix

% - Generate a linear model
% - Make conclusions based on model

% For problem of constant current vs constant voltage
% - use separate models?


% Train linear models using normalised values
CVmodelRa = fitlm(X_CV,Y_CV(:,1));
CVmodelRz = fitlm(X_CV,Y_CV(:,2));
CCmodelRa = fitlm(X_CC,Y_CC(:,1));
CCmodelRz = fitlm(X_CC,Y_CC(:,2));

% Train linear models using real values
CVvalmodelRa = fitlm(Xval_CV,Y_CV(:,1));
CVvalmodelRz = fitlm(Xval_CV,Y_CV(:,2));
CCvalmodelRa = fitlm(Xval_CC,Y_CC(:,1));
CCvalmodelRz = fitlm(Xval_CC,Y_CC(:,2));

% yCVRaPred = predict(CVmodelRa,X_CV);

% ******************* Plot the models ********************

figure('Name','Plot of linear models');

subplot(2,2,1);
plot(CVmodelRa)
% ylabel('Reduction of Surface Ra (microns)');
title('Linear model for CV Ra')

subplot(2,2,2);
plot(CVmodelRz)
% ylabel('Reduction of Surface Rz (microns)');
title('Linear model for CV Rz')

subplot(2,2,3);
plot(CCmodelRa)
% ylabel('Reduction of Surface Ra (microns)');
title('Linear model for CC Ra')

subplot(2,2,4);
plot(CCmodelRz)
% ylabel('Reduction of Surface Rz (microns)');
title('Linear model for CC Rz')


%% Remodel the linear model of the whole dataset

readDatasheet = false;
savename = "factorLvl.mat";

if readDatasheet
    currPath = pwd;
    datasheetName = "SSDOE2_data.ods";
    fileLoc = currPath+"/"+datasheetName;
    
    sheetName = "JustFactorLevels";
    factorTab = readtable(fileLoc,"VariableNamingRule","preserve",...
        "Sheet",sheetName); %"Range","1:129"

    % save the data into mat files
    
    save(savename,"factorTab");
else
    load(savename);
end


XvarStr = ["Initial Rz (\mu{}m)","Fixed current?","Mean current (A)","Mean voltage (V)","Nozzle diameter (mm)","Flow rate (ml/min)","Feed rate (mm/min)","Working gap (mm)"];
YvarStr = ["Rz (\mu{}m)", "Depth (\mu{}m)"];
% \mu{}m
% \mathrm{\mu}m

% train linear models
Xtrain = round(table2array(factorTab),3,"significant");
Ytrain(:,1) = [[Rz_CC.mean],[Rz_CV.mean]]';
linMdlRz = fitlm(Xtrain,Ytrain(:,1),VarNames=[XvarStr,YvarStr(1)]);
Ytrain(:,2) = [H_CC;H_CV];
linMdlDepth = fitlm(Xtrain,Ytrain(:,2),VarNames=[XvarStr,YvarStr(2)]);

linMdl{1} = linMdlRz;
linMdl{2} = linMdlDepth;

figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Full factorial main effects according to linear model")

for i = 1:length(linMdl)
    nexttile
    plotEffects(linMdl{i})
%     title(Ynames{i})
    % title("Main Effect for FF of " + Ynames{i})
    xlabel("Effect on " + YvarStr(i))
    % ytickangle(50)
    yl = yticklabels;
    if i >1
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


%% redo modelling of the CV and the CC data
XtrainC{1} = Xtrain(Xtrain(:,2)==1,:);
XtrainC{1}(:,[2,4]) = []; % Xtrain CC
XtrainC{2} = Xtrain(Xtrain(:,2)==0,:);
XtrainC{2}(:,[2,3]) = []; % Xtrain CV

YtrainC{1} = [Rz_CC.mean]';
YtrainC{2} = [Rz_CV.mean]';
YtrainC{3} = H_CC;
YtrainC{4} = H_CV;

XvarStrC{1} = ["Initial Rz (\mu{}m)","Current (A)","Nozzle diameter (mm)","Flow rate (ml/min)","Feed rate (mm/min)","Working gap (mm)"];
XvarStrC{2} = ["Initial Rz (\mu{}m)","Voltage (V)","Nozzle diameter (mm)","Flow rate (ml/min)","Feed rate (mm/min)","Working gap (mm)"];
YvarStrC = ["Rz (\mu{}m)", "Depth (\mu{}m)"];

figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Full factorial main effects according to linear model")
for i = [1,3,2,4]
    
    Xmdl = XtrainC{mod(i+1,2)+1}; % CC if i is odd CV if even
    Ymdl = YtrainC{i};

    linMdlC{i} = fitlm(Xmdl,Ymdl,VarNames=[XvarStrC{mod(i+1,2)+1},YvarStr((i>2) +1)]);

    nexttile
    plotEffects(linMdlC{i})
%     title(Ynames{i})
    % title("Main Effect for FF of " + Ynames{i})
    xlabel("Effect on " + YvarStr((i>2) +1))
    % ytickangle(50)
    yl = yticklabels;
    if i>2 %mod(i+1,2)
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


figure('Name','Plot of linear models');
tl = tiledlayout("flow","TileSpacing","compact");
for i = [1,3,2,4]
    nexttile

    plot(linMdlC{i})
end

%% model with interaction terms
% just perform a linear model again but with product combinations of the
% variables

% get every two-way combination of the 6 variables
comb2way = nchoosek(1:width(XtrainC{1}),2);
XshortStr{1} = ["Rz0", "I", "di", "Q", "vTool", "WG"];
XshortStr{2} = XshortStr{1};
XshortStr{2}(2) = "V";

XvarStrCND{1} = ["Initial Rz","Current","Nozzle diameter","Flow rate","Feed rate","Working gap"];
XvarStrCND{2} = XvarStrCND{1};
XvarStrCND{2}(2) = "Voltage";

XtrainCintrct = [];
XvarStrCintrct = [];
for i = 1:length(XtrainC)
    varComb = [];
    strComb = [];
    for j = 1:height(comb2way)
        varComb(:,1) = XtrainC{i}(:,comb2way(j,1));
        varComb(:,2) = XtrainC{i}(:,comb2way(j,2));
        
        XtrainCintrct{i}(:,j) = varComb(:,1).*varComb(:,2);

        strComb{1} = XshortStr{i}(comb2way(j,1));
        strComb{2} = XshortStr{i}(comb2way(j,2));
        XvarStrCintrct{i}(j) = strComb{1} + " * " + strComb{2};
    end
end

% model and plot main effects
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Linear model main effects and 2 way interactions")
for i = [1,3,2,4]
    
    Xmdl = [XtrainC{mod(i+1,2)+1},XtrainCintrct{mod(i+1,2)+1}]; % CC if i is odd CV if even
    Ymdl = YtrainC{i};
    varnameTemp = [XvarStrCND{mod(i+1,2)+1}+" ("+XshortStr{mod(i+1,2)+1}+")",XvarStrCintrct{mod(i+1,2)+1},YvarStr((i>2) +1)];
    linMdlCintrct{i} = fitlm(Xmdl,Ymdl,VarNames=varnameTemp);

    nexttile
    plotEffects(linMdlCintrct{i})
%     title(Ynames{i})
    % title("Main Effect for FF of " + Ynames{i})
    xlabel("Effect on " + YvarStr((i>2) +1))
    % ytickangle(50)
    yl = yticklabels;
    if i>2 %mod(i+1,2)
        for j = 1:length(yl)
            % yl{j} = replace(yl{j},":",newline); % for default text interpreter
            % yl{j} = replace(yl{j},":",":\newline"); % for tex interpreter
            yl{j} = strtok(yl{j},":"); % cut down the labels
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

figure('Name','Plot of linear models with interactions');
tl = tiledlayout("flow","TileSpacing","compact");
for i = [1,3,2,4]
    nexttile

    plot(linMdlCintrct{i})
end

%% ANOVA

% anovan full
anovan(Ytrain(:,1),Xinteract,"varnames",XinteractNames,"model","interaction");
anovan(Ytrain(:,2),Xinteract,"varnames",XinteractNames,"model","interaction");

% anova continuous
XvarStrCND{1} = ["Initial Rz","Current","Nozzle diameter","Flow rate","Feed rate","Working gap"];
XvarStrCND{2} = XvarStrCND{1};
XvarStrCND{2}(2) = "Voltage";
% without interactions
for i = 1:length(YtrainC)
    [pValsC{i},ANOVAtblC{i},ANOVAstatsC{i},termsC{i}] = anovan(YtrainC{i},XtrainC{mod(i+1,2)+1},"varnames",XvarStrCND{mod(i+1,2)+1},"continuous",1:length(XvarStrCND{mod(i+1,2)+1}));
end
% with interactions
for i = 1:length(YtrainC)
    [pValsC{i},ANOVAtblC{i},ANOVAstatsC{i},termsC{i}] = anovan(YtrainC{i},XtrainC{mod(i+1,2)+1},"varnames",XvarStrCND{mod(i+1,2)+1},"model","interaction","continuous",1:length(XvarStrCND{mod(i+1,2)+1}));
end

%% model with interaction terms using a terms matrix

% model and plot main effects
figure
tl = tiledlayout("flow","TileSpacing","compact");
title(tl,"Linear model main effects and 2 way interactions")
for i = [1,3,2,4]
    termsTemp = termsC{i};
    termsTemp(:,end+1) = 0;
    
    Xmdl = XtrainC{mod(i+1,2)+1}; % CC if i is odd CV if even
    Ymdl = YtrainC{i};
    varnameTemp = [XvarStrC{mod(i+1,2)+1},YvarStr((i>2) +1)];
    linMdlCintrct{i} = fitlm(Xmdl,Ymdl,termsTemp,VarNames=varnameTemp);

    nexttile
    plotEffects(linMdlCintrct{i})
%     title(Ynames{i})
    % title("Main Effect for FF of " + Ynames{i})
    xlabel("Effect on " + YvarStr((i>2) +1))
    % ytickangle(50)
    yl = yticklabels;
    if i>2 %mod(i+1,2)
        for j = 1:length(yl)
            % yl{j} = replace(yl{j},":",newline); % for default text interpreter
            % yl{j} = replace(yl{j},":",":\newline"); % for tex interpreter
            yl{j} = strtok(yl{j},":"); % cut down the labels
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

%% interaction plot (2-way)

for i = 1:length(compareId)
    figure
    tl = tiledlayout("flow","TileSpacing","compact");
    for j = 1:height(compareId{i})
        nexttile
        varA = linMdlCintrct{i}.PredictorNames(compareId{i}(j,1));
        varB = linMdlCintrct{i}.PredictorNames(compareId{i}(j,2));
        % plotInteraction(linMdlCintrct{i},varA,varB)
        plotInteraction(linMdlCintrct{i},varA,varB,"predictions")
        lgd = legend;
        lgd.Location = "southoutside";
        lgd.Orientation = "horizontal";

        lines = findobj(gca,"Type","Line");

        set(lines(1),"LineStyle","--")
        set(lines(2),"LineStyle",":")
        set(lines(3),"LineStyle","-.")
    end
end

%% multiple comparison

% anova partial
XtrainCat{1} = X_CC;
XtrainCat{2} = X_CV;
for i = 1:length(YtrainC)
    [~,~,CatStats{i},~] =  anovan(YtrainC{i},XtrainCat{mod(i+1,2)+1},"varnames",XvarStrCND{mod(i+1,2)+1},"model","interaction");
end

% isolate the comparisons of interest
compareId{1} = [1,2;1,6];
compareId{2} = [1,2;1,3;2,3];
compareId{3} = [1,3;2,3;2,6];
compareId{4} = [2,3];

% perform the multiple comparisons
for i = 1:length(YtrainC)
    figure 
    tl = tiledlayout("flow","TileSpacing","compact");
    for j = 1:height(compareId{i})
        nexttile
        multcompare(CatStats{i},"Dimension",compareId{i}(j,:));
    end
end

%% bar chart interactions

compareGroups = [];
% convert compareId into groups
for i = 1:length(compareId)    
    for j = 1:height(compareId{i})
        XA(:,1) = XtrainCat{mod(i+1,2)+1}(:,compareId{i}(j,1));
        XB(:,1) = XtrainCat{mod(i+1,2)+1}(:,compareId{i}(j,2));
        XABname(1) = XvarStrCND{mod(i+1,2)+1}(compareId{i}(j,1));
        XABname(2) = XvarStrCND{mod(i+1,2)+1}(compareId{i}(j,2));
        
        cGtemp = strings(size(XA));
        cGtemp(XA == 0 & XB == 0) = XABname(1) + " (lo), " + XABname(2) + " (lo)";
        cGtemp(XA == 1 & XB == 0) = XABname(1) + " (hi), " + XABname(2) + " (lo)";
        cGtemp(XA == 0 & XB == 1) = XABname(1) + " (lo), " + XABname(2) + " (hi)";
        cGtemp(XA == 1 & XB == 1) = XABname(1) + " (hi), " + XABname(2) + " (hi)";
        compareGroups{i}{j} = categorical(cGtemp);
    end
end

for i = 1:length(compareId)
    figure 
    tl = tiledlayout("flow","TileSpacing","compact");
    for j = 1:height(compareId{i})
        nexttile
        cGtemp = compareGroups{i}{:,j};
        boxchart(cGtemp,YtrainC{i})
    end
end

%% interaction plot (full)
%{
Xinteract = [X_CC;X_CV];
Xinteract = [Xinteract(:,1),[ones(length(X_CC),1);zeros(length(X_CV),1)],Xinteract(:,2:end)];
XinteractNames = ["Workpiece as received?","Fixed current?","Power level","Nozzle diameter","Flow rate","Feed rate","Working gap"];
figure
interactionplot(Ytrain(:,1),Xinteract,'varnames',XinteractNames) % for Rz
figure
interactionplot(Ytrain(:,2),Xinteract,'varnames',XinteractNames) % for depth
%}

for i = 1 :length(YtrainC)
    figure
    interactionplot(YtrainC{i},XtrainCat{mod(i+1,2)+1},'varnames',XshortStr{mod(i+1,2)+1})
end


%% size of workspace
d=whos;
memorySize = sum([d.bytes])/10^6; %number of MB