% ============================================================
% MATLAB Script: Bulk Download PhenoCam Images (ZIP)
% Author: [Your Name]
% Description:
%   Downloads all images for a site and date range in a single ZIP
%   using the PhenoCam API bulk download feature, then extracts them.
% Requirements:
%   - MATLAB R2016b or newer
%   - Internet connection
% ============================================================

% ----------Constants---------------
    PHENOCAM_URL = 'https://phenocam.nau.edu';
    REQUEST_URL = strcat(PHENOCAM_URL, '/webcam/network/download/');
    LOGIN_URL = strcat(PHENOCAM_URL, '/api-token-auth/');
    REQ_TIMEOUT = 5;

 % Get PhenoCam user and password from environment variables
    username = getenv('PHENOCAM_USER');
    if isempty(username)
        fprintf('Set username in PHENOCAM_USER env var\n');
        return;
    end
    password = getenv('PHENOCAM_PASSWD');
    if isempty(password)
        fprintf('Set password in PHENOCAM_PASSWD env var\n');
        return;
    end

% Create a structure for the login data
params = struct('username', username, 'password', password);
% Open a web session
 opts = weboptions('Timeout', REQ_TIMEOUT);
% Use webwrite to send a POST request and receive the token
try
    response = webwrite(LOGIN_URL, params, opts);
    authToken = response.token;
    fprintf('Successfully logged in. Token: %s\n', authToken);
catch ME
    error('Login failed: %s', ME.message);
end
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

% Example: Get information for a specific camera site
siteUrl = strcat('https://phenocam.nau.edu/api/cameras/', site);
siteData = webread(siteUrl, opts);

% Display some data
disp(siteData);

% Add token to header in options
options = weboptions('HeaderFields', {'Authorization', ['Token ' authToken]},'Timeout',60);

% Request the image list for site
imageApiUrl = strcat(PHENOCAM_URL,"/api/siteimagelist/",site,"/");
imageList = webread(imageApiUrl, options); % 'options' contains your Auth Token
imageUrlList = imageList.imagelist;
daterange = srring(startDate,"yyyy_MM_dd");

testImageUrl = char(imageUrlList(1));
websave('pheno_test.jpg', testImageUrl);
img = imread('pheno_test.jpg');
imshow(img);

% -------- LOOP THROUGH DATES --------
currentDate = startDate;
while currentDate <= endDate
    try
        % Format date and time for PhenoCam filename
        dateStr = datestr(currentDate, 'yyyy_mm_dd');
        hourStr = sprintf('%02d', hourFilter);
        
        % Example URL pattern for midday images
        % Format: https://phenocam.sr.unh.edu/data/archive/{site}/{YYYY}/{MM}/{site}_{YYYY}_{MM}_{DD}_{HH}0000.jpg
        url = sprintf('https://phenocam.nau.edu/data/archive/%s/%04d/%02d/%s_%s_%s_%s0000.jpg', ...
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