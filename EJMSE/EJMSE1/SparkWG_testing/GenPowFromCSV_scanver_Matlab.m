clear; clc; close all; % resets Venv


%% input nozzle data
nozzleID = input("Nozzle internal diameter (mm)?: "); % nozzle internal diameter in mm

nozzleAmm2 = 0.5*pi*(nozzleID/2)^2; % nozzle area in mm^2
nozzleAcm2 = 0.5*pi*(nozzleID/20)^2; % nozzle area in cm^2
nozzleAm2 = 0.5*pi*(nozzleID/2000)^2; % nozzle area in m^2

%% read csv data
for i = 1:2
    [filename,filepath] = uigetfile("*.csv");
%     rawDat{i} = csvread(filename);
    rawDat{i} = readmatrix(filepath+"/"+filename);
    
    timeDat{i} = rawDat{i}(:,1); % Time data column vector
    timeDat{i}(1)=[];
    VDat{i} = rawDat{i}(:,2); % Voltage data column vector
    VDat{i}(1)=[];
    IDat{i} = rawDat{i}(:,3); % Current data column vector
    IDat{i}(1)=[];
    PDat{i} = VDat{i}.*IDat{i}; % Power data column vector
    numDat{i} = length(PDat{i});

    % get downsampled current
    dIDat{i} = diff(IDat{i}); % current change (dI) values in Amps
    stepID{i} = [0;find(dIDat{i})]+1; % sample id for each step
    IDatDS{i} = IDat{i}(stepID{i}); % downsampled current, one value per step
%     medIDiff(i) = median(dIDat{i}(dIDat{i}~=0)); % median I diff
    medIDiff(i) = median(nonzeros(dIDat{i})); % median I diff

    % get downsampled voltage? hard to tell as it is CV mode

    % get downsampled time
    dtDat{i} = diff(timeDat{i}); % time change (dt) values in seconds
    timeDatDS{i} = diff(timeDat{i}(stepID{i})); % time change (dt) values in seconds for downsampled signal
    
    % get samplerate
    sampleRate{i} = numDat{i}/timeDat{i}(numDat{i}); % sample rate (Hz)
    
    % get current density
    JDatmm2{i} = IDat{i}/nozzleAmm2; % Current density in A/mm^2
    JDatcm2{i} = IDat{i}/nozzleAcm2; % Current density in A/cm^2
    JDatm2{i} = IDat{i}/nozzleAm2; % Current density in A/m^2

    % get peak values
    IMax{i} = max(IDat{i}); % max current
    Jmm2Max{i} = max(JDatmm2{i}); % max current density

    % compute total charge transfer
    QTrans{i} = mean(IDat{i})*max(timeDat{i}); % Charge transfer in Coulombs
    
    % compute jet resistance
    RDat{i} = VDat{i}./IDat{i}; % jet resistance in Ohms

    % Calculate errors based on datasheet values
    Verr{i} = VDat{i}*(0.05/100) + 75/1000; % +/- error in V
    Ierr{i} = IDat{i}*(0.1/100) + 15.6/1000; % +/- error in A
    meanIerr(i) = mean(Ierr{i}); % mean error in A

    IerrDS{i} = Ierr{i}(stepID{i}) + medIDiff(i); % the downsampled current error
end

%% estimate working gap (assume linear change)
WGS = 3.0; % scan working gap (mm)
Rtivity = median(RDat{1}(1:10))*nozzleAmm2/WGS; % resistivity in Ohm*mm
Ctivity = (1/Rtivity)*(1000/0.1); % conductivity in mS/cm
WGDat{1} = RDat{1}*nozzleAmm2/Rtivity; % WG predicted (mm)
WGerr = abs(mean(WGDat{1})-(nozzleAmm2/Rtivity)*(mean(VDat{1})./(mean(IDat{1})+meanIerr(1)))); % error in
% working gap prediction (mm) *******doesn't make sense*******
deltaWG = WGS - WGDat{1}; % get the change in working gap for flat surface (mm)

% scale up sample rate
scanTimeScaled = timeDat{1}.*(timeDat{2}(numDat{2})/timeDat{1}(numDat{1}));
deltaWGscaled = interp1(scanTimeScaled,deltaWG,timeDat{2},'spline'); % spline interpolate (more like extrapolate)

WG0 = 1.0; % initial working gap (mm)
WG1 = 0.4; % final working gap (mm)
WGDat{2} = linspace(WG0, WG1, numDat{2}); % linearly reduces from WG0 to WG1
WGDat{2} = WGDat{2}(:); % force into column vector
WGDat{2} = WGDat{2} + deltaWGscaled; % account for surface elevation variation

WGmeas = RDat{2}*nozzleAmm2/Rtivity; % the working gap computed using the raw current signal and the acquired resistivity
WGdiscrep = WGDat{2} - WGmeas; % difference between expected and recorded

%% Graph figures

j = 1;

figure(j)
j=j+1;
plot(timeDat{1}, IDat{1})
title("Scan pass current")
xlabel("Time (s)")
ylabel("Current scan (A)")

figure(j)
j=j+1;

subplot(2,1,1);
plot(timeDat{2}, VDat{2})
title("Spark pass voltage")
xlabel("Time (s)")
ylabel("Voltage (V)")

subplot(2,1,2);
plot(timeDat{2}, IDat{2})
title("Spark pass current")
xlabel("Time (s)")
ylabel("Current (A)")

% sparkLoc = locate([2,1]);
%[temp,sparkT,sparkI,temp,temp] = xclick([0]); %takes x position of mouse, not point

figure(j)
j=j+1;

subplot(2,2,1);
plot(timeDat{2}, deltaWGscaled)
title("Measured surface elevation")
xlabel("Time (s)")
ylabel("Elevation (mm)")

subplot(2,2,2);
plot(timeDat{2}, WGDat{2})
title("Compensated expected working gap")
xlabel("Time (s)")
ylabel("Working gap (mm)")

subplot(2,2,3);
plot(timeDat{2}, WGmeas)
title("Current/resistivity inferred working gap")
xlabel("Time (s)")
ylabel("Measured working gap (mm)")

subplot(2,2,4);
plot(timeDat{2}, WGdiscrep)
title("Working gap discrepancy")
xlabel("Time (s)")
ylabel("Working gap discrepancy (mm)")

noSparkID = find(abs(VDat{2}-median(VDat{2}))<0.1); % Index of non-spark values
[WGbestEst,WGoutliers] = rmoutliers(WGmeas(noSparkID));
noSparkID(WGoutliers) = [];

figure(j)
j=j+1;

subplot(2,1,1);
plot(timeDat{2}(noSparkID), WGbestEst)
title("Acquiring WG best-estimate")
xlabel("Time (s)")
ylabel("Working gap best-estimate (mm)")
hold on

% interested in extrapolating what WG should be (omitting nozzle damage)
stdyState = 12:248;
expectedWGmdl = fitlm(timeDat{2}(stdyState),WGbestEst(stdyState));
extrapolateWG = predict(expectedWGmdl,timeDat{2});
plot(timeDat{2}, extrapolateWG)
hold off

subplot(2,1,2);
plot(timeDat{2}(noSparkID), WGDat{2}(noSparkID) - WGbestEst)
title("Discrepancy of WG best-estimate")
xlabel("Time (s)")
ylabel("Working gap best-estimate (mm)")


figure(j)
j=j+1;
title("Working gap comparisons")
xlabel("Time (s)")
ylabel("Working gap (mm)")
hold on
plot(timeDat{2}, WGDat{2})
plot(timeDat{2}(noSparkID), WGbestEst)
plot(timeDat{2}, extrapolateWG)
hold off
legend("G-code + surface scan", "Scan rstvty, no sparks", "Scan rstvty, no nozzle shortening");

figure(j)
j=j+1;

subplot(2,1,1);
scatter(timeDat{1}, IDat{1},1)
hold on
scatter(timeDat{1}(stepID{1}), IDatDS{1},10)
hold off
title("Scan pass current steps vs downsample")
xlabel("Time (s)")
ylabel("Current (A)")

subplot(2,1,2);
scatter(timeDat{2}, IDat{2},1)
hold on
scatter(timeDat{2}(stepID{2}), IDatDS{2},10)
hold off
title("Spark pass current steps vs downsample")
xlabel("Time (s)")
ylabel("Current (A)")

figure(j)
j=j+1;

subplot(2,1,1);
errorbar(timeDat{1}(stepID{1}), IDatDS{1}, Ierr{1}(stepID{1}))
title("Scan pass current (downsampled) with error")
xlabel("Time (s)")
ylabel("Current (A)")

subplot(2,1,2);
errorbar(timeDat{2}(stepID{2}), IDatDS{2}, Ierr{2}(stepID{2}))
title("Spark pass current (downsampled) with error")
xlabel("Time (s)")
ylabel("Current (A)")


%% Interpolate the downsampled spark current

interpSampleRate = 100;
% interpT = 0:1/interpSampleRate:timeDat{2}(end);
interpT = 0:1/interpSampleRate:timeDat{2}(stepID{2}(end));
interpI = interp1(timeDat{2}(stepID{2}),IDatDS{2},interpT,'pchip');
interpI_spl = interp1(timeDat{2}(stepID{2}),IDatDS{2},interpT,'spline');
interpI_mak = interp1(timeDat{2}(stepID{2}),IDatDS{2},interpT,'makima');
interpI_fft = interpft(IDatDS{2},length(interpT));

figure(j)
j=j+1;
scatter(timeDat{2}(stepID{2}), IDatDS{2}, 10)
title("Downsampled and interpolated spark pass current")
xlabel("Time (s)")
ylabel("Current (A)")
hold on
plot(interpT, interpI)
plot(interpT, interpI_spl)
plot(interpT, interpI_mak)
plot(interpT, interpI_fft)
hold off
legend("datapoints","pchip","spline","makima","fft")

% pchip -> v. good
% makima -> v. good
% spline -> poor
% fft -> v. poor


% sparkT = input("Input time at which spark occurs using voltage drop (s): "); %spark onset time
% identThresh = 0.001; % threshold in seconds
% sparkID = find(abs(timeDat{2} - sparkT) < identThresh);
% sparkID = 249; % 249 for first spark or 510 for second
% sparkI = IDat{2}(sparkID); % current pre-spark
% sparkWG = WGDat{2}(sparkID); % spark working gap in mm
% sparkWGalt = WGmeas(sparkID); % spark working gap in mm using the resistivity
% sparkDS = median(VDat{1})/sparkWG; % dielectric strength (V/mm)
% sparkDSalt = median(VDat{1})/sparkWGalt; % dielectric strength (V/mm)
