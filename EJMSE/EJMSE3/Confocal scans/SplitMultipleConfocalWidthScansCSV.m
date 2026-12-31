clear; clc; close all; % resets Venv

% reads a width profile scan and isolates the multiple grooves
% same as the non-multiple but assumes there are multiple repeated scans
% with the same number of grooves in the scans, and the same tracks

%% read csv data

% read in the raw csv file

[filename,filepath] = uigetfile("*.csv","MultiSelect","on"); % read in multiple csv files
fileLoc = filepath+""+filename; % need to use +""+ to convert filepath to string then concatenate to cell array to make a string array


% input data relevant to all of the scans
numGrooves = input("Number of grooves in the signal?: "); % how many grooves are in the signal
firstTrackId = input("What is the track# for the first groove in the scan?: "); % how many grooves are in the signal

% for loop for each scan
for scanNum = 1:length(fileLoc)
    
    % rawTab = readtable(fileLoc);
    
    % reading as a matrix as there's no varnames anyways
    rawDat = readmatrix(fileLoc(scanNum));
    
    scanID = rawDat(1:end-1,1); % the id of each scan datapoint
    zDat = rawDat(1:end-1,2); % elevation in nm
    zDatmum = zDat/1000; % elevation in microns (mu m)
    Lscan = abs(rawDat(end,2)); % the length of the scan in mm
    xDx = Lscan/(length(zDat)-1); % infer the xDiff
    xDat = (0:xDx:Lscan).';
    
%% plot the scan and isolate grooves
    
    % plots the profile signal
    figure
    plot(xDat,zDatmum)
    xlabel("X (mm)")
    ylabel("Z (\mu m)")
    title("The raw elevation profile")
    
    % isolate groove from elevation signal
        
    isoGrooveMethod = 2; % 1 for use of findchangepts, 2 for use of findpeaks
    
    switch isoGrooveMethod
    
        case 1
            % grooveEdgeId = findchangepts(zDatmum,'MaxNumChanges',numGrooves*2,"Statistic","linear");
            grooveEdgeId = findchangepts(zDatmum,'MaxNumChanges',numGrooves*2,"Statistic","mean");
            
            hold on
            xline(xDat(grooveEdgeId),"--k","Edge")
            hold off
            
            if numGrooves >1
                scanStartID = 1;
                for i = 1:numGrooves
            
                    if i<numGrooves
                        scanEndID = round(mean([grooveEdgeId(2*i),grooveEdgeId(2*i+1)]));
                    else
                        scanEndID = length(xDat);
                    end
                    grooveIDrange{i}(:,1) = scanStartID:scanEndID;
            %         xDatGrooveIso{i} = xDat(grooveIDrange{i});
                
            %         scanStartID = scanEndID+1;
                    scanStartID = scanEndID; % might make more sense for the sake of scan length
                end
            else
                error("There's only one groove, nothing to isolate, you don't need this code")
            end
    
        case 2
            % model and detrend for better local optima search
    
            % model the overall trend
            mdlOrder = 1;
            DTmdl = polyfitn(xDat,zDatmum,mdlOrder);
            DTmdlZdat = polyvaln(DTmdl,xDat);
            
            % detrend the surface
            zDatDT = zDatmum - DTmdlZdat;
    
            % smooth it a bit too
            zDatDTsm = smoothdata(zDatDT);
            
            % find the peaks
            MinpkProm = round(range(zDatDTsm)/3);
            [~,grooveID] = findpeaks(-zDatDTsm,"NPeaks",numGrooves,"SortStr","descend","MinPeakProminence",MinpkProm);
            grooveID = sort(grooveID);
    
            % plot the peaks to verify that they make sense
            hold on
            xline(xDat(grooveID),"--k","Groove")
            hold off
            
            scanStartID = 1;
            for i = 1:numGrooves
                if i<numGrooves
                        scanEndID = round(mean([grooveID(i),grooveID(i+1)]));
                    else
                        scanEndID = length(xDat);
                    end
                    grooveIDrange{i} = scanStartID:scanEndID;
                    grooveIDrange{i} = grooveIDrange{i}(:);
                    scanStartID = scanEndID;
            end
    
        otherwise
            error("No such isoGrooveMethod")
    end

%% save grooves as csv
    
%     firstTrackId = input("What is the track# for the first groove in the scan?: "); % how many grooves are in the signal
    
    findTrack = "Track(.+?)_";
    
    for i = 1:numGrooves
        saveDat = rawDat(grooveIDrange{i},:);
        grooveScanLength(i) = (length(grooveIDrange{i})-1)*xDx;
        saveDat(end+1,:) = [nan,grooveScanLength(i)];
    
        replaceTrack = "Track" + (firstTrackId+i-1) + "_";
        newFileName = regexprep(string(filename(scanNum)),findTrack,replaceTrack);
    
        writematrix(saveDat,newFileName)
    end
    
    LscanTot = sum(grooveScanLength);

end