%% phenocam_api_downloader_simple.m
% 
% PhenoCam API mid-day image downloader
% - Uses official API
% - Filters by date range
% - Downloads available mid-day image only and places into a directory labeled with date range. 
% - Saves metadata CSV

% Note: The API only allows mid-day download. Download of images from other times of day 
% must be done via an account at phenocam.nau.edu. Anyone can sign up for an account.

clear; clc;

%% ================= USER INPUT =================


% Get folder to save the images in
saveFolder = uigetdir(pwd,"Select output folder to save images");
if (saveFolder == 0)
    error('User canceled selecting save folder.');
end

% Use a simple Modal Form to get site, date range, and days to get.
prompt = {'Site', 'StartDate', 'EndDate','Every n Day'};
dlgtitle = 'Enter Info';
dims = [1 50; 1 50; 1 20; 1 20];           % height x width (chars)
definput = {'cmarshtypha', '2026-01-01', '2026-02-01','1'};
answer = inputdlg(prompt, dlgtitle, dims, definput);

if isempty(answer)
    disp('User cancelled');
else
    site = answer{1};
    startDate = datetime(answer{2},'InputFormat','yyyy-MM-dd');
    startDate.Format = 'yyyy-MM-dd';
    endDate = datetime(answer{3},'InputFormat','yyyy-MM-dd');
    endDate.Format = 'yyyy-MM-dd';
    nDays = str2double(answer{4});    
end

%% ===============================================

%% ---------- Date Range ----------

dates = startDate:nDays:endDate;

%% ---------- API Endpoint ----------
apiURL = sprintf('https://phenocam.nau.edu/webcam/network/middayimglist/%s', site);

fprintf('\nFetching midday image list from API...\n');

options = weboptions( ...
    'ContentType','json', ...
    'UserAgent','Mozilla/5.0', ...
    'Timeout',60);

try
    apiData = webread(apiURL, options);
catch ME
    error('API request failed: %s', ME.message);
end

if ~isfield(apiData,'images')
    error('Unexpected API response format.');
end

imgStructs = apiData.images;

%% ---------- Extract URLs ----------
urls = {};
for i = 1:length(imgStructs)
    if isfield(imgStructs(i),'midimg')
        urls{end+1} = imgStructs(i).midimg;
    end
end

fprintf('Total images retrieved from API: %d\n\n', length(urls));

%% ---------- Output Folder ----------
outputFolder = sprintf('%s_%s_to_%s', ...
    saveFolder+ "\" + site, char(startDate), char(endDate));

if ~exist(outputFolder,'dir')
    mkdir(outputFolder);
end

metadata = {};

%% ================= MAIN LOOP =================
for d = dates
    
    dateStr = datestr(d,'yyyy-mm-dd');
    dateKey = datestr(d,'yyyy_mm_dd');
    
    fprintf('Processing %s\n', dateStr);
    
    % Find URL matching this date
    idx = contains(urls, sprintf('%s_%s', site, dateKey));
    dayUrls = urls(idx);
    
    if isempty(dayUrls)
        metadata(end+1,:) = {dateStr,'','No image'};
        continue;
    end
    
    % Only one mid-day image expected
    bestURL = dayUrls{1};
    
    % Fix relative URL
    if startsWith(bestURL,'/')
        bestURL = ['https://phenocam.nau.edu' bestURL];
    end
    
    % Download image
    [~, fname, ext] = fileparts(bestURL);
    outFile = fullfile(outputFolder,[fname ext]);
    
    try
        fprintf('  Downloading %s\n', fname);
        websave(outFile, bestURL);
        status = 'Downloaded';
    catch ME
        fprintf('  Download failed: %s\n', ME.message);
        status = 'DownloadError';
    end
    
    metadata(end+1,:) = {dateStr,[fname ext],status};
end

%% ================= SAVE METADATA =================
metaTbl = cell2table(metadata, ...
    'VariableNames',{'Date','Filename','Status'});

csvFile = fullfile(outputFolder,'metadata.csv');
writetable(metaTbl,csvFile);

fprintf('\nFinished.\nMetadata saved to:\n%s\n', csvFile);