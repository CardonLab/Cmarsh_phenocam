function data = userFormWithFolder()
% userFormWithFolder  Modal form that includes a folder selector using uigetdir.
% Returns a struct with fields Name, Email, Folder if OK pressed, otherwise [].

fig = uifigure('Name','Input Form','Position',[500 500 420 200]);

% Name
uilabel(fig, Position=[20 150 80 22], Text='Name:');
efName = uieditfield(fig, 'text', Position=[110 150 280 22], Value='John Doe');

% Email
uilabel(fig, Position=[20 110 80 22], Text='Email:');
efEmail = uieditfield(fig, 'text', Position=[110 110 280 22], Value='john@example.com');

% Folder with Browse button
uilabel(fig, Position=[20 70 80 22], Text='Folder:');
efFolder = uieditfield(fig, 'text', Position=[110 70 200 22], Value=pwd);
btnBrowse = uibutton(fig, 'push', Position=[320 70 70 22], Text='Browse...', ...
    ButtonPushedFcn = @(~,~) browseFolder());

% OK / Cancel
btnOK = uibutton(fig, 'push', Position=[110 20 80 30], Text='OK', ...
    ButtonPushedFcn = @(~,~) onOK());
btnCancel = uibutton(fig, 'push', Position=[210 20 80 30], Text='Cancel', ...
    ButtonPushedFcn = @(~,~) onCancel());

% Make modal
fig.WindowStyle = 'modal';
uiwait(fig);

% Return result
if isvalid(fig) && isfield(fig.UserData, 'result') && ~isempty(fig.UserData.result)
    data = fig.UserData.result;
    delete(fig);
else
    data = [];
    if isvalid(fig), delete(fig); end
end

% --- Nested callbacks -------------------------------------------------
    function browseFolder()
        startPath = efFolder.Value;
        if isempty(startPath) || ~isfolder(startPath)
            startPath = pwd;
        end
        sel = uigetdir(startPath, 'Select Folder');
        if ischar(sel) && sel ~= 0
            efFolder.Value = sel;
        end
    end

    function onOK()
        % basic validation
        if isempty(strtrim(efName.Value)) || isempty(strtrim(efEmail.Value))
            uialert(fig, 'Name and Email are required.', 'Missing Info');
            return
        end
        fig.UserData.result = struct(...
            'Name', efName.Value, ...
            'Email', efEmail.Value, ...
            'Folder', efFolder.Value);
        uiresume(fig);
    end

    function onCancel()
        fig.UserData.result = [];
        uiresume(fig);
    end
end
