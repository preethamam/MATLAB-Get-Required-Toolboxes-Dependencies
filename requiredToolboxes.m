% requiredToolboxes.m
% List MATLAB products/toolboxes required by all .m files in a folder and
% its sub-folders, excluding files listed in ignoreFiles and folders listed
% in ignoreFolders, and report per-file usage.
% The report is written to requirements.txt in the scanned folder.

clc; close all; clear;

%% User settings

% Folder to scan, with its sub-folders (pwd is the current folder).
folderPath = pwd;

ignoreFiles = {
    'scrachPaper.m'
    'requiredToolboxes.m'
};

% Folders to skip (the folder, its files, and all of its sub-folders).
%   - A bare name (e.g. 'tests') skips every folder with that name at any depth.
%   - A path (e.g. 'external/old') skips that folder relative to folderPath.
%   - An absolute path skips that exact folder.
ignoreFolders = {
    '.git'
    'Archive'
};

% Resolve to a full path, so that the ignore lists also work when folderPath
% is relative.
folderInfo = dir(folderPath);
if isempty(folderInfo) || ~folderInfo(1).isdir
    error('Folder not found: %s', folderPath);
end
folderPath = folderInfo(1).folder;

outputFile = fullfile(folderPath, 'requirements.txt');
fid = fopen(outputFile, 'w');

if fid == -1
    error('Could not open requirements.txt for writing.');
end

%% Collect .m files

fileStruct = dir(fullfile(folderPath, '**', '*.m'));
filesArray = {};

rootNorm   = normalizePath(folderPath);
ignoreNorm = cellfun(@normalizePath, ignoreFolders, 'UniformOutput', false);

for k = 1:numel(fileStruct)
    fileName = fileStruct(k).name;
    if fileStruct(k).isdir || ismember(fileName, ignoreFiles)
        continue;
    end
    if isInIgnoredFolder(fileStruct(k).folder, rootNorm, ignoreNorm)
        continue;
    end
    filesArray{end+1,1} = fullfile(fileStruct(k).folder, fileName); %#ok<SAGROW>
end

if isempty(filesArray)
    fprintf(fid, 'No .m files found after applying ignore lists.\nFolder: %s\n', folderPath);
    fclose(fid);
    return;
end

%% Analyze toolbox usage (per file + global)

toolboxMap = containers.Map('KeyType','char','ValueType','any');

perFileToolboxes = struct( ...
    'fileName',   {}, ...
    'toolboxes',  {}, ...
    'errorText',  {} );

% Calls to the project's own functions are followed only if those functions
% are on the path. Add the project's folders, except ignored ones, for the
% analysis only.
projectFolders = strsplit(genpath(folderPath), pathsep);
keepFolder = ~cellfun(@(p) isempty(p) || ...
    isInIgnoredFolder(p, rootNorm, ignoreNorm), projectFolders);
oldPath = addpath(strjoin(projectFolders(keepFolder), pathsep));

for f = 1:numel(filesArray)

    thisFileFull = filesArray{f};
    [~, fileNameOnly, fileExt] = fileparts(thisFileFull);
    fileLabel = [fileNameOnly fileExt];

    errorText = '';
    try
        [~, pListFile] = matlab.codetools.requiredFilesAndProducts({thisFileFull});
    catch err
        pListFile = [];
        % Keep the message on one line, without links or the folder path
        errorText = regexprep(err.message, '</?a[^>]*>', '');
        errorText = strrep(errorText, [fileparts(thisFileFull) filesep], '');
        errorText = strtrim(regexprep(errorText, '\s+', ' '));
    end

    perFileToolboxes(f).fileName  = fileLabel;
    perFileToolboxes(f).toolboxes = pListFile;
    perFileToolboxes(f).errorText = errorText;

    for i = 1:numel(pListFile)
        productName    = pListFile(i).Name;
        productVersion = pListFile(i).Version;

        if ~isKey(toolboxMap, productName)
            info.Name    = productName;
            info.Version = productVersion;
            info.Files   = {fileLabel};
            toolboxMap(productName) = info;
        else
            info = toolboxMap(productName);
            if ~ismember(fileLabel, info.Files)
                info.Files{end+1} = fileLabel;
            end
            toolboxMap(productName) = info;
        end
    end
end

path(oldPath);
numFailed = sum(~cellfun(@isempty, {perFileToolboxes.errorText}));

%% Global toolbox list

toolboxNames = keys(toolboxMap);
[~, sortIdx] = sort(lower(toolboxNames));
toolboxNames = toolboxNames(sortIdx);

fprintf(fid, 'Overall/global required MATLAB products/toolboxes:\n');

if isempty(toolboxNames)
    fprintf(fid, '  (None identified.)\n');
else
    for k = 1:numel(toolboxNames)
        info = toolboxMap(toolboxNames{k});
        fprintf(fid, '  %2d) %s\n', k, info.Name);
        fprintf(fid, '      Version : %s\n', info.Version);
    end
end

if numFailed > 0
    fprintf(fid, ['\n  Warning: %d file(s) could not be analyzed, so this list may be\n' ...
        '  incomplete. See the per-file list for the reasons.\n'], numFailed);
end

%% Toolbox usage summary

fprintf(fid, '\nToolbox usage summary:\n');
for k = 1:numel(toolboxNames)
    info = toolboxMap(toolboxNames{k});
    fprintf(fid, '  - %s : used in %d file(s)\n', info.Name, numel(info.Files));

    % --- Added lines: list filenames ---
    for ff = 1:numel(info.Files)
        fprintf(fid, '        • %s\n', info.Files{ff});
    end
    % -----------------------------------
end


%% Per-file toolbox list

fprintf(fid, '\nPer-file required MATLAB products/toolboxes:\n');

for f = 1:numel(perFileToolboxes)
    fileLabel = perFileToolboxes(f).fileName;
    pListFile = perFileToolboxes(f).toolboxes;

    fprintf(fid, '\n  %s\n', fileLabel);

    if ~isempty(perFileToolboxes(f).errorText)
        fprintf(fid, '    (Analysis failed: %s)\n', perFileToolboxes(f).errorText);
    elseif isempty(pListFile)
        fprintf(fid, '    (Base MATLAB only)\n');
    else
        for i = 1:numel(pListFile)
            fprintf(fid, '    %2d) %s\n', i, pListFile(i).Name);
            fprintf(fid, '        Version : %s\n', pListFile(i).Version);
        end
    end
end

%% Files analyzed

fprintf(fid, '\nFiles analyzed:\n');
for i = 1:numel(filesArray)
    [~, fileNameOnly, fileExt] = fileparts(filesArray{i});
    fprintf(fid, '  - %s%s\n', fileNameOnly, fileExt);
end
fclose(fid);


%% Final console output
disp('Requirements file is created.');
if numFailed > 0
    fprintf('%d file(s) could not be analyzed. See the report for the reasons.\n', numFailed);
end

%% Local functions

function p = normalizePath(p)
% Use '/' separators, drop trailing separators, and fold case on Windows.
p = strrep(char(p), '\', '/');
while numel(p) > 1 && p(end) == '/'
    p(end) = [];
end
if ispc
    p = lower(p);
end
end

function tf = isInIgnoredFolder(folder, rootNorm, ignoreNorm)
% True if folder is, or lies inside, any folder listed in ignoreFolders.
folderNorm = normalizePath(folder);
if strncmp(folderNorm, [rootNorm '/'], numel(rootNorm) + 1)
    relPath = folderNorm(numel(rootNorm) + 2:end);
else
    relPath = '';   % file sits directly in folderPath
end
segments = strsplit(relPath, '/');

tf = false;
for i = 1:numel(ignoreNorm)
    entry = ignoreNorm{i};
    if isempty(entry)
        continue;
    end
    if contains(entry, '/')
        % Relative (to folderPath) or absolute folder path
        tf = pathStartsWith(relPath, entry) || pathStartsWith(folderNorm, entry);
    else
        % Bare folder name: match at any depth
        tf = any(strcmp(segments, entry));
    end
    if tf
        return;
    end
end
end

function tf = pathStartsWith(p, prefix)
tf = strcmp(p, prefix) || strncmp(p, [prefix '/'], numel(prefix) + 1);
end

