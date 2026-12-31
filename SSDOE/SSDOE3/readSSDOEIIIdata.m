function structData = readSSDOEIIIdata(folderToSearch, structData)
% Function to read the csv files from specified folder

    % find all csv files
    % (** to search for zero or more folders, * to search single folder deep)
    fileDir = dir(strcat(folderToSearch, "/*.csv"));

    % May need advanced text search -> regular expressions (regexp)

    % make a new struct to keep all the important data together
    % need to use for loop as structs are awful for vectorisation
    
    numFiles = length(fileDir);
    for i = 1:numFiles
        structData(i,:).filename = string(fileDir(i).name);

        folderName = string(fileDir(i).folder);
        folderName = extractAfter(folderName,folderToSearch);
        if ismissing(folderName)
            folderName = folderToSearch;
        end
            
        structData(i,:).relFolder = strcat(folderToSearch, folderName);
        
        % locate, read and store file data
        fileLoc = strcat(structData(i,:).relFolder,"\",structData(i,:).filename);
        fileData = readmatrix(fileLoc);
        structData(i,:).data = fileData;
    end
    
    % function takes 12.1264 s
    % structData.data is like 200MBs according to function "whos"
end

