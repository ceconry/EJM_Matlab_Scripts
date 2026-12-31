function [zDat_detrend] = isolateDetrend(xDat,zDat,mthd)
%isolateDetrend reads in a profile of a groove and then detrends
%   xDat is the x data in mm
%   zDat is the z data in microns

debugMode = false;

%% smooth the data for detrending

zDatsmth = smoothdata(zDat,"gaussian","SmoothingFactor",0.01);

%% isolate the groove

if debugMode
    figure
    plot(xDat,zDat)
    xlabel("X (mm)")
    ylabel("Z (\mu m)")
    title("The raw elevation profile")
end

numGrooves = 1; % how many grooves are in the signal

origSurfMethod = mthd;

switch origSurfMethod
    case 1 % isolate untouched surface and groove with findchangepoints only
        % findchangepoints finds the top and bottom of the groove edges

        % isolate groove
        
        grooveEdgeId = findchangepts(zDatsmth,'MaxNumChanges',numGrooves*4,"Statistic","linear");
        
        hold on
        xline(xDat(grooveEdgeId),"--k","Edge")
        hold off
        
        % isolate machined surface

        grooveId = grooveEdgeId(2):grooveEdgeId(3);

        grooveXDat = xDat(grooveId);
        grooveZDat = zDat(grooveId);
        grooveBufferLength = 0.5; % (mm) 
        grooveBufferEl = round(grooveBufferLength/xDx);
        grooveEdgeIdInner = [grooveBufferEl,length(grooveZDat)-grooveBufferEl];
        grooveId = grooveEdgeIdInner(1):grooveEdgeIdInner(2);
%         try
%             grooveEdgeIdInner = findchangepts(grooveZDat,'MaxNumChanges',2,"Statistic","mean");
%             grooveId = grooveEdgeIdInner(1):grooveEdgeIdInner(2);
%         catch
%             disp("Couldn't find two nice changepoints for the inner groove edge")
%         end
% 
        grooveXDat = grooveXDat(grooveId);
        grooveZDat = grooveZDat(grooveId);

        grooveLength = range(grooveXDat);

        hold on
        xline(xDat(grooveEdgeIdInner+grooveEdgeId(2)),"--r","Inner groove edge")
        hold off
        
        figure
        plot(grooveXDat,grooveZDat)
        xlabel("X (mm)")
        ylabel("Z (\mu m)")
        title("The isolated groove profile")
        
        % isolate untouched surface
        origSurfZDatsimple{1} = zDat(1:grooveEdgeId(1));
        origSurfZDatsimple{2} = zDat(grooveEdgeId(end):end);
        
        % try findchangepts to remove any groove leftover or else just halve the length
        try
            grooveEdgeIdOuter(1) = findchangepts(origSurfZDatsimple{1},'MaxNumChanges',1,"Statistic","linear");
        catch
            grooveEdgeIdOuter(1) = round(grooveEdgeId(1)/2);
        end
        
        try
            grooveEdgeIdOuter(2) = grooveEdgeId(end) + findchangepts(origSurfZDatsimple{2},'MaxNumChanges',1,"Statistic","linear");
        catch
            grooveEdgeIdOuter(2) = round(mean([grooveEdgeId(end),length(zDat)]));
        end
        
        
        % origSurfZDatsimple{1} = origSurfZDatsimple{1}(1:findchangepts(zDat,'MaxNumChanges',1,"Statistic","linear"));
        % origSurfZDatsimple{2} = origSurfZDatsimple{2}(findchangepts(zDat,'MaxNumChanges',1,"Statistic","linear"):end);
        
        origSurfZDat = zDat;
        % origSurfZDat(grooveEdgeId(1):grooveEdgeId(end)) = nan;
        origSurfZDat(grooveEdgeIdOuter(1):grooveEdgeIdOuter(end)) = nan;

    case 2 % isolate untouched surface and groove by fixed value either side
        % findchangepoints finds the centre of the groove edges and then shifts
        
        % isolate groove
        grooveEdgeId = findchangepts(zDat,'MaxNumChanges',numGrooves*2,"Statistic","mean");
        
        hold on
        xline(xDat(grooveEdgeId),"--k","Edge")
        hold off
        
        grooveEdgeXWidth = 2.5; %(mm)
        grooveEdgeIdWidth = round(grooveEdgeXWidth/xDx);
        grooveId = grooveEdgeId(1)+round(grooveEdgeIdWidth/2):grooveEdgeId(2)-round(grooveEdgeIdWidth/2);
        
        hold on
        xline(xDat([grooveId(1),grooveId(end)]),"--r","Inner groove edge")
        hold off

        grooveXDat = xDat(grooveId);
        grooveZDat = zDat(grooveId);
        
        grooveLength = range(grooveXDat);
        
        figure
        plot(grooveXDat,grooveZDat)
        xlabel("X (mm)")
        ylabel("Z (\mu m)")
        title("The isolated groove profile")

        % isolate untouched surface

        origSurfZDat = zDat;
        % how many mm of length on either side of the groove should be used (0.7mm is good)
        origSurfLength = 1; % (mm) 
        origSurfSamples = round(origSurfLength/xDx); % number of samples to get to that length
        origSurfZDat(origSurfSamples:end-origSurfSamples)=nan;

        % cut off part of the scan?
%         origSurfZDat(end-round(origSurfSamples/2):end)=nan;

    case 3 % isolate original surface by hand
        
        % isolate groove
        grooveEdgeId = findchangepts(zDat,'MaxNumChanges',numGrooves*2,"Statistic","mean");
        
        hold on
        xline(xDat(grooveEdgeId),"--k","Edge")
        hold off
        
        grooveEdgeXWidth = 3.5; %(mm)
        grooveEdgeIdWidth = round(grooveEdgeXWidth/xDx);
        grooveId = grooveEdgeId(1)+round(grooveEdgeIdWidth/2):grooveEdgeId(2)-round(grooveEdgeIdWidth/2);
        
        hold on
        xline(xDat([grooveId(1),grooveId(end)]),"--r","Inner groove edge")
        hold off

        grooveXDat = xDat(grooveId);
        grooveZDat = zDat(grooveId);
        
        grooveLength = range(grooveXDat);
        
        figure
        plot(grooveXDat,grooveZDat)
        xlabel("X (mm)")
        ylabel("Z (\mu m)")
        title("The isolated groove profile")

        % isolate untouched surface
        grooveEdgeXOuter(1) = 0.5; %(mm)
        grooveEdgeXOuter(2) = Lscan-3; %(mm)

        grooveEdgeIdOuter(1) = round(grooveEdgeXOuter(1)/xDx);
        grooveEdgeIdOuter(2) = round(grooveEdgeXOuter(2)/xDx);
        
        origSurfZDat = zDat;
        origSurfZDat(grooveEdgeIdOuter(1):grooveEdgeIdOuter(end)) = nan;
        origSurfZDat(end-round(round(1.5/xDx)):end)=nan;
end

if debugMode
    figure
    plot(xDat,origSurfZDat)
    xlabel("X (mm)")
    ylabel("Z (\mu m)")
    title("The original surface profile")
end

%% rotate and zero the elevation signal (detrend)

polyOrder = 2;

% origSurfZDat_detrend = detrend(origSurfZDat,polyOrder,"omitnan","SamplePoints",xDat);
% this detrends but doesn't save the original polynomial

% detrend the original surface part
origSurfPolyMdl = polyfitn(xDat,origSurfZDat,polyOrder);
origSurfPolyZDat = polyvaln(origSurfPolyMdl,xDat);
origSurfZDat_detrend = origSurfZDat - origSurfPolyZDat;

if debugMode
    hold on 
    plot(xDat,origSurfPolyZDat)
    hold off
end

% detrend the groove based on original surface
groovePolyZDat = polyvaln(origSurfPolyMdl,grooveXDat);
grooveZDat_detrend = grooveZDat - groovePolyZDat;

% overall detrended profile scan based on original surface
zDat_detrend = zDatmum - origSurfPolyZDat;

if debugMode
    figure
    plot(xDat,zDat_detrend)
    xlabel("X (mm)")
    ylabel("Z (\mu m)")
    title("The detrended profile scan")
    
    figure
    plot(grooveXDat,grooveZDat_detrend)
    xlabel("X (mm)")
    ylabel("Z (\mu m)")
    title("The detrended groove")
end

end