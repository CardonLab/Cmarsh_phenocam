% ============================================================
% MATLAB Script: Download PhenoCam Images
% Author: [Your Name]
% Description:
%   Downloads images from the PhenoCam Network for a given site,
%   date range, and time of day.
% Requirements:
%   - MATLAB R2016b or newer
%   - Internet connection
% ============================================================
prompt = {'Site', 'StartDate', 'EndDate','Every n Day', 'SaveFolder'};
dlgtitle = 'Enter Info';
dims = [1 50; 1 50; 1 20; 1 20; 1 20];           % height x width (chars)
definput = {'cmashtypha', '2026-01-01', '2026-02-01','1', pwd};
answer = inputdlg(prompt, dlgtitle, dims, definput);

if isempty(answer)
    disp('User cancelled');
else
    sitename = answer{1};
    startdate = datetime(answer{2},'InputFormat','yyyy-MM-dd');
    endDate = datetime(answer{3},'InputFormat','yyyy-MM-dd');
    nDays = str2double(answer{4});
    
end

% -------- USER SETTINGS --------
siteName   = 'cmarshtypha';       % PhenoCam site name (e.g., 'harvard', 'niwot', 'bartlett')
startDate  = datetime(2025, 4, 29);  % Start date
endDate    = datetime(2026, 3, 1);  % End date
hourFilter = 12;              % Hour of day (24h format) to download (e.g., 12 = noon)
saveFolder = fullfile(pwd, 'phenocam_images'); % Local save folder

% -------- CREATE SAVE FOLDER --------
if ~exist(saveFolder, 'dir')
    mkdir(saveFolder);
end

% -------- LOOP THROUGH DATES --------
currentDate = startDate;
while currentDate <= endDate
    try
        % Format date and time for PhenoCam filename
        dateStr = datestr(currentDate, 'yyyy_mm_dd');
        hourStr = sprintf('%02d', hourFilter);
        
        % Example URL pattern for midday images
        % Format: https://phenocam.sr.unh.edu/data/archive/{site}/{YYYY}/{MM}/{site}_{YYYY}_{MM}_{DD}_{HH}0000.jpg
        url = sprintf('https://phenocam.sr.unh.edu/data/archive/%s/%04d/%02d/%s_%s_%s_%s0000.jpg', ...
            siteName, year(currentDate), month(currentDate), siteName, ...
            datestr(currentDate, 'yyyy'), datestr(currentDate, 'mm'), datestr(currentDate, 'dd'), hourStr);
        
        % Local file path
        localFile = fullfile(saveFolder, sprintf('%s_%s_%s0000.jpg', ...
            siteName, dateStr, hourStr));
        
        % Download image
        fprintf('Downloading: %s\n', url);
        websave(localFile, url);
        
    catch ME
        fprintf('Failed to download for %s: %s\n', datestr(currentDate), ME.message);
    end
    
    % Move to next day
    currentDate = currentDate + days(1);
end

fprintf('Download complete. Images saved in: %s\n', saveFolder);


%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":5.4}
%---
