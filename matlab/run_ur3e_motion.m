
%% Chapter 10 — UR3e Recorded Motion Replay
% Replay real AURSAD joint positions (not a physics simulation).

clear; clc;

root = fileparts(mfilename('fullpath'));
inputFile = fullfile(root, 'data', 'ur3e_sample_trajectories_v1.csv');
outputDir = fullfile(root, 'results');

if ~isfolder(outputDir)
    mkdir(outputDir);
end

%% 1. Load data
T = readtable(inputFile);

qNames = arrayfun(@(k) sprintf('actual_q_%d', k), 0:5, ...
    'UniformOutput', false);

assert(all(ismember(qNames, T.Properties.VariableNames)), ...
    'Missing joint columns.');
assert(all(isfinite(T{:, qNames}), 'all'), ...
    'Invalid joint values.');

robot = loadrobot('universalUR3e', 'DataFormat', 'row');
ids = unique(T.execution_id, 'stable');

assert(numel(ids) == 2, 'Expected two executions.');

%% 2. Settings
SAVE_VIDEO = true;
FRAME_STEP = 5;

%% 3. Replay
for j = 1:numel(ids)

    data = T(T.execution_id == ids(j), :);
    q = data{:, qNames};
    times = data.timestamp - data.timestamp(1);

    assert(all(diff(times) > 0), 'Invalid timestamps.');

    if data.true_label(1) == 0
        shortName = 'normal';
    else
        shortName = 'missing_screw';
    end

    fig = figure('Name', shortName, ...
        'Color', 'w', 'Position', [120 120 850 600]);

    ax = axes('Parent', fig);

    % Initial robot configuration
    show(robot, q(1,:), ...
        'Parent', ax, ...
        'PreservePlot', false, ...
        'FastUpdate', true, ...
        'Frames', 'off');

    axis(ax, 'equal');
    axis(ax, [-0.8 0.8 -0.8 0.8 -0.5 1.0]);
    view(ax, 135, 25);
    grid(ax, 'on');

    % Optional video
    if SAVE_VIDEO
        videoName = fullfile(outputDir, ...
            sprintf('ur3e_%s_%d.mp4', shortName, ids(j)));

        video = VideoWriter(videoName, 'MPEG-4');
        video.FrameRate = 8;
        open(video);
    end

    % Animate recorded joint positions
    frameIds = unique([1:FRAME_STEP:size(q,1), size(q,1)]);

    for k = frameIds

        show(robot, q(k,:), ...
            'Parent', ax, ...
            'PreservePlot', false, ...
            'FastUpdate', true, ...
            'Frames', 'off');

        title(ax, sprintf('UR3e | %s | t = %.1f s', ...
            strrep(shortName, '_', ' '), times(k)));

        drawnow;

        if SAVE_VIDEO
            writeVideo(video, getframe(fig));
        end
    end

    if SAVE_VIDEO
        close(video);
    end

    % Save final frame
    imageName = fullfile(outputDir, ...
        sprintf('ur3e_%s_%d.png', shortName, ids(j)));

    exportgraphics(ax, imageName, 'Resolution', 200);

    fprintf('Execution %d (%s): %d samples, %.2f s.\n', ...
        ids(j), shortName, height(data), times(end));
end

fprintf('Results saved in: %s\n', outputDir);
