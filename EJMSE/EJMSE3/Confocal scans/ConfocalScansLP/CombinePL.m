clear; clc; close all; % resets Venv

% combines all three scans into a single one for plotting

%% read in files
fileslist = dir;

for i = 1:length(fileslist)
    filename{i} = fileslist(i).name;
    csvID(i) = ~isempty(strfind(filename{i},"EJMSE3_Track"));
end

csvNames = filename(csvID);
filepath = pwd;

for i = 1:length(csvNames)
    fileLoc = filepath+"/"+csvNames{i};
    rawDat = readmatrix(fileLoc);
    rawProfile{i} = rawDat(:,2);
end

%% need to combine three profiles at a time
combProf = [];

for i = 1:3:length(csvNames)
    for j =1:3
        currProf{j} = rawProfile{i+j-1};
        currProf{j}(end) = [];
        numEl(j) = length(currProf{j});
    end
    
    resampleRate = round(min(numEl)/10);
    
    newProf = [];
    for j =1:3
%         newProf(:,j) = resample(currProf{j},resampleRate,numEl(j));
        newProf(:,j) = currProf{j}(1:min(numEl));
    end

    combProf{(i+2)/3} = mean(newProf,2);
    combProfName{(i+2)/3} = csvNames{i};

%     figure
%     plot(combProf)
end

%% reorder the scans and trim bad scans

reorderId = [11,12,17:length(combProf),1:10,13:16];
reCombProf = combProf(reorderId);
reCombProfName = combProfName(reorderId);

badId = [2,4,6,9];
reCombProf(badId) = [];
reCombProfName(badId) = [];

figure
tiledlayout("flow")
for i = 1:length(reCombProf)
    nexttile
    plot(reCombProf{i})
    title(reCombProfName{i})
end

%% Detrend the grooves

% simple method for the sake of graphing
polyOrder = 2;
for i = 1:length(reCombProf)
    numElforMdl = round(length(reCombProf{i})/50);
    
    profId = 1:length(reCombProf{i});
    surfToMdl = reCombProf{i};
    surfToMdl(numElforMdl:end-numElforMdl) = nan;

    surfMdl = polyfitn(profId,surfToMdl,polyOrder);
    trendLine = polyvaln(surfMdl,profId);

    deReCombProf{i} = reCombProf{i} - trendLine;
end

figure
tiledlayout("flow")
for i = 1:length(deReCombProf)
    nexttile
    plot(deReCombProf{i})
    title(reCombProfName{i})
end