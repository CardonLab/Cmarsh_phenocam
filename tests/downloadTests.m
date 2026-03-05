% ============================================================
% MATLAB Script: Download PhenoCam Images via API
% Author: [Your Name]
% Description:
%   Queries the PhenoCam API for available images and downloads
%   only existing files for a given site and date range.
% Requirements:
%   - MATLAB R2016b or newer
%   - Internet connection
% ============================================================

% -------- USER SETTINGS --------
siteName   = 'cmarshtypha';       % PhenoCam site short name
startDate  = datetime(2026, 1, 1);  % Start date
endDate    = datetime(2026, 2, 1);  % End date
hourFilter = [];              % Hour of day to filter (set [] for all hours)
saveFolder = fullfile(pwd, 'phenocam_images_api'); % Local save folder

% -------- CREATE SAVE FOLDER --------
if ~exist(saveFolder, 'dir')
    mkdir(saveFolder);
end

% -------- LOOP THROUGH DATES --------
currentDate = startDate;

while currentDate <= endDate
    
    try
        % Build API URL for this date
        % API returns JSON with available images
        apiUrl = sprintf( ...
            'https://phenocam.nau.edu/api/image/list/%s/%04d/%02d/%02d/', ...
            siteName, year(currentDate), month(currentDate), day(currentDate));
        
        fprintf('Querying API: %s\n', apiUrl);
        data = webread(apiUrl); % Read JSON response
        
        if isfield(data, 'images') && ~isempty(data.images)
            for i = 1:length(data.images)
                imgInfo = data.images{i};
                
                % Extract timestamp
                imgTime = datetime(imgInfo.date, 'InputFormat', 'yyyy-MM-dd HH:mm:ss', 'TimeZone', 'UTC');
                
                % Filter by hour if requested
                if ~isempty(hourFilter) && hour(imgTime) ~= hourFilter
                    continue;
                end
                
                % Download image
                imgUrl = imgInfo.url;
                localFile = fullfile(saveFolder, sprintf('%s_%s.jpg', ...
                    siteName, datestr(imgTime, 'yyyy_mm_dd_HHMMss')));
                
                fprintf('Downloading: %s\n', imgUrl);
                try
                    websave(localFile, imgUrl);
                catch ME
                    fprintf('  Failed to download: %s\n', ME.message);
                end
            end
        else
            fprintf('No images found for %s\n', datestr(currentDate));
        end
        
    catch ME
        fprintf('API query failed for %s: %s\n', datestr(currentDate), ME.message);
    end
    
    % Move to next day
    currentDate = currentDate + days(1);
end

fprintf('Download complete. Images saved in: %s\n', saveFolder);


% --------------From copilot-----------------

function downloadedFiles = downloadPhenocamImages(siteName, startDate, endDate, outFolder)
% downloadPhenocamImages Download Phenocam images for a site between dates.
%   siteName   - string or char, e.g. "cmarshtypha"
%   startDate  - datetime or text (e.g. "2023-01-01")
%   endDate    - datetime or text (e.g. "2023-01-31")
%   outFolder  - folder to save images (optional, default = pwd)
%   Returns cell array of full file paths downloadedFiles.

if nargin < 4 || isempty(outFolder)
    outFolder = pwd;
end
if ~isfolder(outFolder)
    mkdir(outFolder);
end

% Normalize dates to datetime
startDate = datetime(startDate);
endDate   = datetime(endDate);

% Example API URL pattern (adjust to the API you have)
% Many Phenocam APIs provide a JSON list of images for a camera.
% Replace the URL below with the correct API endpoint if needed.
imagesApiUrl = sprintf("https://phenocam.nau.edu/api/cameras/%s/images/", string(siteName));

% Some APIs accept query parameters start and end; set them if supported.
opts = weboptions("Timeout",30, "ContentType", "json");

% If the API supports query string parameters, append them:
qs = sprintf("?startdate=%s&enddate=%s", datestr(startDate, "yyyy-mm-dd"), datestr(endDate, "yyyy-mm-dd"));
fullUrl = imagesApiUrl + qs;

% Fetch JSON list of image records
try
    imgList = webread(fullUrl, opts);
catch ME
    error("Failed to fetch image list: %s\nURL: %s", ME.message, char(fullUrl));
end

% imgList should be an array/struct array with fields for date and URL.
% Adjust these field names to those returned by your API.
% Common names: 'date', 'datetime', 'timestamp', 'url', 'file', 'path'
dateField = "date";   % change if API uses other field
urlField  = "url";    % change if API uses other field

% Convert struct/array to table for convenient filtering, handle containers
if isstruct(imgList)
    S = imgList;
    try
        % convert to table; if field names vary, you'll need to adapt
        T = struct2table(S);
    catch
        error("Unexpected JSON structure. Inspect imgList in workspace to determine date and URL fields.");
    end
elseif istable(imgList)
    T = imgList;
else
    error("Unexpected response format. Expected struct array or table.");
end

% Ensure expected fields exist
if ~ismember(dateField, T.Properties.VariableNames) || ~ismember(urlField, T.Properties.VariableNames)
    error("Response does not contain expected fields '%s' and '%s'. Inspect the JSON structure.", dateField, urlField);
end

% Parse dates and filter by range
try
    dt = datetime(T.(dateField));
catch
    % try parsing as char
    dt = datetime(string(T.(dateField)));
end
mask = dt >= startDate & dt <= endDate;
Tsel = T(mask, :);

if isempty(Tsel)
    downloadedFiles = {};
    fprintf("No images found for %s between %s and %s.\n", siteName, datestr(startDate), datestr(endDate));
    return
end

% Download each image (preserve name from URL)
n = height(Tsel);
downloadedFiles = cell(n,1);
for k = 1:n
    imgUrl = string(Tsel.(urlField)(k));
    % parse filename from URL
    try
        uri = matlab.net.URI(imgUrl);
        [~, name, ext] = fileparts(char(uri.Path));
        if isempty(name) && isempty(ext)
            % fallback: use last token of full URL
            tokens = split(imgUrl, '/');
            fname = tokens{end};
        else
            fname = string(name + ext);
        end
    catch
        fname = sprintf("%s_%03d.jpg", siteName, k);
    end

    outFile = fullfile(outFolder, char(fname));
    try
        websave(outFile, char(imgUrl), weboptions("Timeout",60));
        downloadedFiles{k} = outFile;
        fprintf("Saved: %s\n", outFile);
    catch ME
        warning("Failed to download %s: %s", imgUrl, ME.message);
        downloadedFiles{k} = "";
    end
end

end
