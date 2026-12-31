clear; clc; close all; % resets Venv

% define factors
flist(1).name = ("Nozzle diameter"); % factor name
flist(1).unit = ("mm"); % factor units
flist(1).min = 0.41; % lowest value
flist(1).max = 1.7; % highest value

ndAvail = [0.0826,0.26,0.41,0.511,0.58,0.838,0.96,1.37,1.7]; % list of available nozzle diameters

flist(2).name = ("Pump Power"); % factor name
flist(2).unit = ("V"); % factor units
flist(2).min = 1; % lowest value
flist(2).max = 3; % highest value

flist(3).name = ("Working gap"); % factor name
flist(3).unit = ("mm"); % factor units
flist(3).min = 0.35; % lowest value
flist(3).max = 2.0; % highest value

numFac = length(flist);
dFF2 = ff2n(numFac); % generate DOE
numExp = length(dFF2); % number of experimental runs

% put lvl vals into dFF2
for i = 1:3
    lvlRange = flist(i).max-flist(i).min;
    dFF2vals(:,i) = dFF2(:,i).*lvlRange + flist(i).min;
end

dPB = hadamard(4);
dPB(:,1)=[];

numNoz = 5;
nozzleTest = fullfact(numNoz);
nozzleTest = rescale(nozzleTest,ndAvail(1),ndAvail(end));

% find array elements in nozzle diameter dCCvals that are closest to
% available nozzles https://uk.mathworks.com/matlabcentral/answers/637835-finding-elements-of-one-vector-that-are-closest-to-elements-of-another