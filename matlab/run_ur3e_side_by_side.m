%% Chapter 10 — Side-by-side UR3e comparison
% Combines recorded motion videos. No live robot or physics simulation.
clear; clc;

root = fileparts(mfilename('fullpath'));
outputDir = fullfile(root, 'results');
T = readtable(fullfile(root, 'data', 'ur3e_sample_trajectories_v1.csv'));

normalId = unique(T.execution_id(T.true_label == 0));
faultId = unique(T.execution_id(T.true_label ~= 0));
assert(isscalar(normalId) && isscalar(faultId), 'Expected two labeled runs.');

normalFile = fullfile(outputDir, sprintf('ur3e_normal_%d.mp4', normalId));
faultFile = fullfile(outputDir, sprintf('ur3e_missing_screw_%d.mp4', faultId));
assert(isfile(normalFile) && isfile(faultFile), 'Run run_ur3e_motion first.');

normal = VideoReader(normalFile);
fault = VideoReader(faultFile);
assert(abs(normal.FrameRate - fault.FrameRate) < 0.01, 'Frame rates differ.');

% Fixed labels drawn directly into video pixels (no MATLAB figures).
leftLabel = makeLabel('NORMAL', [33 105 74]);
rightLabel = makeLabel('MISSING SCREW', [169 57 55]);

outVideo = fullfile(outputDir, 'ur3e_side_by_side_comparison.mp4');
outImage = fullfile(outputDir, 'ur3e_side_by_side_comparison.png');
writer = VideoWriter(outVideo, 'MPEG-4');
writer.FrameRate = normal.FrameRate;
writer.Quality = 90;
open(writer);

leftFrame = readFrame(normal);
rightFrame = readFrame(fault);
n = 0;

while true
    % Remove clipped MATLAB axis titles/toolbars.
    left = imresize(leftFrame(41:end,:,:), [600 850]);
    right = imresize(rightFrame(41:end,:,:), [600 850]);
    combined = [[leftLabel; left], [rightLabel; right]];
    writeVideo(writer, combined);
    n = n + 1;

    if ~hasFrame(normal) && ~hasFrame(fault)
        break;
    end
    if hasFrame(normal), leftFrame = readFrame(normal); end
    if hasFrame(fault), rightFrame = readFrame(fault); end
end

% Hold final comparison frame.
imwrite(combined, outImage);
for k = 1:round(2 * writer.FrameRate)
    writeVideo(writer, combined);
end
close(writer);

fprintf('NORMAL: run %d | MISSING SCREW: run %d\n', normalId, faultId);
fprintf('Saved %d frames: %s\n', n, outVideo);
fprintf('Final image: %s\n', outImage);

%% Small built-in pixel font: no graphics toolbox needed for labels
function banner = makeLabel(label, color)
    width = 850;
    banner = zeros(86, width, 3, 'uint8');
    for channel = 1:3
        banner(:,:,channel) = uint8(color(channel));
    end
    scale = 6;
    advance = 6 * scale;
    x0 = floor((width - (numel(label)*advance - scale))/2) + 1;
    y0 = 23;
    for k = 1:numel(label)
        symbol = glyph(label(k));
        for r = 1:7
            for c = 1:5
                if symbol(r,c) == '1'
                    yy = (y0 + (r-1)*scale):(y0 + r*scale - 1);
                    xx = (x0 + (k-1)*advance + (c-1)*scale): ...
                         (x0 + (k-1)*advance + c*scale - 1);
                    banner(yy,xx,:) = uint8(255);
                end
            end
        end
    end
end

function rows = glyph(letter)
    switch letter
        case 'A', rows = ['01110';'10001';'10001';'11111';'10001';'10001';'10001'];
        case 'C', rows = ['01111';'10000';'10000';'10000';'10000';'10000';'01111'];
        case 'E', rows = ['11111';'10000';'10000';'11110';'10000';'10000';'11111'];
        case 'G', rows = ['01111';'10000';'10000';'10111';'10001';'10001';'01111'];
        case 'I', rows = ['11111';'00100';'00100';'00100';'00100';'00100';'11111'];
        case 'L', rows = ['10000';'10000';'10000';'10000';'10000';'10000';'11111'];
        case 'M', rows = ['10001';'11011';'10101';'10101';'10001';'10001';'10001'];
        case 'N', rows = ['10001';'11001';'10101';'10011';'10001';'10001';'10001'];
        case 'O', rows = ['01110';'10001';'10001';'10001';'10001';'10001';'01110'];
        case 'R', rows = ['11110';'10001';'10001';'11110';'10100';'10010';'10001'];
        case 'S', rows = ['01111';'10000';'10000';'01110';'00001';'00001';'11110'];
        case 'W', rows = ['10001';'10001';'10001';'10101';'10101';'11011';'10001'];
        otherwise, rows = repmat('0', 7, 5);  % Space
    end
end
