
function downloadPhenoCamImages(site, year, month, day, varargin)
    % Download PhenoCam Images for a site, year, month and optionally day-of-month.

    % Constants
    PHENOCAM_URL = 'https://phenocam.nau.edu';
    REQUEST_URL = strcat(PHENOCAM_URL, '/webcam/network/download/');
    LOGIN_URL = strcat(PHENOCAM_URL, '/webcam/accounts/login/');
    REQ_TIMEOUT = 3;

    % Parse optional arguments
    p = inputParser;
    addParameter(p, 'verbose', false, @islogical);
    addParameter(p, 'debug', false, @islogical);
    addParameter(p, 'infrared', false, @islogical);
    parse(p, varargin{:});
    verbose = p.Results.verbose;
    debug = p.Results.debug;
    infrared = p.Results.infrared;

    % Check arguments
    year_first = 2000;
    year_last = year(datetime('today'));
    if year < year_first || year > year_last
        fprintf('no images are available for %d\n', year);
        return;
    end

    if month < 1 || month > 12
        fprintf('month should be an integer in the range 1-12.\n');
        return;
    end

    last_dom = eomday(year, month);
    if ~isempty(day) && (day < 1 || day > last_dom)
        fprintf('for %d-%02d the day of month should be between 1 and %d.\n', year, month, last_dom);
        return;
    end

    % Set up connection logging if verbose
    if debug
        % MATLAB does not have direct equivalent to Python's http.client debugging
        % This is a placeholder for any MATLAB-specific debugging setup
        fprintf('Debug mode enabled (MATLAB does not have direct equivalent to Python''s http.client debugging)\n');
    end

    if verbose
        fprintf('sitename: %s\n', site);
        fprintf('year: %d\n', year);
        fprintf('month: %d\n', month);
        if ~isempty(day)
            fprintf('day: %d\n', day);
        end
        fprintf('verbose: %d\n', verbose);
        fprintf('debug: %d\n', debug);
        fprintf('infrared: %d\n', infrared);
    end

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

    % Open a web session
    options = weboptions('Timeout', REQ_TIMEOUT);

    % Log session in as user
    login(site, username, password, verbose, options, LOGIN_URL, REQ_TIMEOUT);

    % Continue with the rest of the script...
    % (Note: The rest of the Python script would need to be converted similarly)
end

function login(site, username, password, verbose, options, LOGIN_URL, REQ_TIMEOUT)
    % Login to PhenoCam website for open session

    if verbose
        fprintf('GET request for login page\n');
    end

    try
        response = webread(LOGIN_URL, options);
        if verbose
            fprintf('status: 200 (OK)\n');
        end
    catch
        fprintf('error, could not connect to login page\n');
        return;
    end

    % Note: MATLAB does not have direct equivalents to lxml.html and xpath
    % This is a placeholder for parsing the login page
    % In a real implementation, you would need to use a MATLAB HTML parser
    % or convert the response to a string and parse it manually

    % Placeholder for form data construction
    form_data = struct();
    form_data.username = username;
    form_data.password = password;
    form_data.submit = '';
    form_data.next = REQUEST_URL;

    % Update session referer (MATLAB does not have direct equivalent to headers)
    % This is a placeholder for any MATLAB-specific header handling

    % Submit login form
    if verbose
        fprintf('POST request to login page\n');
    end

    try
        response = webwrite(LOGIN_URL, form_data, options);
        if verbose
            fprintf('status: 200 (OK)\n');
        end
    catch
        fprintf('error, could not submit login form\n');
        return;
    end
end


%This MATLAB code provides a basic structure for the PhenoCam image downloader. Note that some Python-specific functionality (like `lxml.html` parsing and `http.client` debugging) does not have direct equivalents in MATLAB, so these parts are marked as placeholders. In a real implementation, you would need to use MATLAB's built-in functions or third-party libraries to achieve similar functionality.

% 1. Set login and target URLs
loginURL = 'https://phenocam.sr.unh.edu';
dataURL = 'https://phenocam.sr.unh.edu'; % Replace with actual URL

% 2. Create weboptions for POST
opts = weboptions('MediaType', 'application/x-www-form-urlencoded');

% 3. Send username/password (requires inspecting form field names)
% This example requires POSTing with 'username' and 'password' fields
params = struct('username', username, 'password', password);
[~, ~, responseOpts] = webwrite(LOGIN_URL, params, opts);

% 4. Extract session cookie from response
cookie = responseOpts.HeaderFields;
% You may need to parse the 'Set-Cookie' header to extract the session ID
% and pass it to webread in the HeaderFields.
