%% Chapter 10 — MATLAB replay of the verified Python supervisor
% Four abstract states; input events come from the held-out model decisions.
% The operator events are illustrative, not observations from AURSAD.
clear; clc;
root = fileparts(mfilename('fullpath'));
inputFile = fullfile(root, 'data', 'matlab_supervisor_events_v1.csv');
referenceFile = fullfile(root, 'data', 'supervisor_reference_trace_v1.csv');
outputDir = fullfile(root, 'results');
if ~isfolder(outputDir), mkdir(outputDir); end

E = readtable(inputFile);
R = readtable(referenceFile);
assert(height(E) == height(R) && isequal(E.step, R.step), 'Event/reference steps differ.');
assert(all(strcmp(string(E.event), string(R.event))), 'Event labels differ.');
assert(all(E.event_code >= 1 & E.event_code <= 5), 'Unknown event code.');

stateNames = ["RUNNING", "STOPPED", "INSPECTION", "READY"];
state = 1;                 % Initial state: RUNNING
predicted = zeros(height(E), 1);

for i = 1:height(E)
    ev = E.event_code(i);
    switch state
        case 1  % RUNNING
            if ev == 2, state = 2; end
        case 2  % STOPPED
            if ev == 3, state = 3; end
        case 3  % INSPECTION
            if ev == 4, state = 4;
            elseif ev == 2, state = 2;
            end
        case 4  % READY
            if ev == 5, state = 1;
            elseif ev == 2, state = 2;
            end
    end
    predicted(i) = state;
end

matlabState = reshape(stateNames(predicted), [], 1);
pythonState = string(R.state);
matched = matlabState == pythonState;
assert(all(matched), 'MATLAB and Python supervisor states do not match.');

comparison = table(E.step, string(E.event), pythonState, matlabState, matched, ...
    'VariableNames', {'step','event','python_state','matlab_state','match'});
writetable(comparison, fullfile(outputDir,'supervisor_conformance.csv'));
fprintf('Supervisor replay: %d / %d states match Python.\n', sum(matched), height(E));
disp(comparison(1:min(12,height(E)),:));

% Graph of the states after each event; step zero is the initial state.
fig = figure('Color','w','Name','Robot supervisor — actual ML events');
stairs(0:height(E), [1; predicted], 'LineWidth', 2);
hold on;
alarmSteps = find(E.event_code == 2);
scatter(alarmSteps, predicted(alarmSteps), 48, 'r', 'filled', 'DisplayName','Fault alarm');
hold off;
yticks(1:4); yticklabels(cellstr(stateNames)); ylim([0.6 4.4]);
xlabel('Event step (illustrative order)'); ylabel('Supervisor state');
title('Supervisory replay — verified against Python');
grid on;
saveas(fig, fullfile(outputDir,'supervisor_timeline.png'));
savefig(fig, fullfile(outputDir,'supervisor_timeline.fig'));
fprintf('Saved timeline PNG and editable MATLAB figure in: %s\n', outputDir);
