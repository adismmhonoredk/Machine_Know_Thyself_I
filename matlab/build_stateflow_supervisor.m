function build_stateflow_supervisor()
% Build and test the four-state supervisory Stateflow chart.
% Uses the saved illustrative event sequence from the MATLAB data folder.

root = fileparts(mfilename('fullpath'));
inFile = fullfile(root, 'data', 'matlab_supervisor_events_v1.csv');
refFile = fullfile(root, 'data', 'supervisor_reference_trace_v1.csv');
outDir = fullfile(root, 'results');
if ~isfolder(outDir), mkdir(outDir); end

E = readtable(inFile);
R = readtable(refFile);
assert(height(E) == height(R) && all(E.step == R.step), ...
    'Event and reference traces do not match.');
assert(all(ismember(E.event_code, 1:5)), 'Unknown event code.');

model = 'mkt_stateflow_supervisor';
modelFile = fullfile(root, [model '.slx']);
if bdIsLoaded(model), close_system(model, 0); end

%% 1. Create Stateflow chart
sfnew('-MATLAB', model);
ch = find(sfroot, '-isa', 'Stateflow.Chart', ...
    'Path', [model '/Chart']);
assert(isscalar(ch), 'Stateflow chart not found.');

names = {'RUNNING','STOPPED','INSPECTION','READY'};
positions = [60 65 160 80; 345 65 160 80; ...
             345 280 160 80; 60 280 160 80];
st = cell(1,4);
for k = 1:4
    st{k} = Stateflow.State(ch);
    st{k}.Position = positions(k,:);
    st{k}.LabelString = sprintf('%s\nentry: state_code = %d;', ...
        names{k}, k);
end

% Input and output
u = Stateflow.Data(ch);
u.Name = 'event_code';
u.Scope = 'Input';
u.DataType = 'double';

y = Stateflow.Data(ch);
y.Name = 'state_code';
y.Scope = 'Output';
y.DataType = 'double';

% Initial state
init = Stateflow.Transition(ch);
init.Destination = st{1};
init.DestinationOClock = 0;
init.SourceEndpoint = init.DestinationEndpoint - [0 35];
init.Midpoint = init.DestinationEndpoint - [0 18];

% Meaningful transitions; other inputs keep the current state.
addTransition(ch,st{1},st{2},2,3,9);   % fault -> stop
addTransition(ch,st{2},st{3},3,6,12);  % acknowledge -> inspect
addTransition(ch,st{3},st{4},4,9,3);   % passed -> ready
addTransition(ch,st{4},st{1},5,12,6);  % reset -> run
addTransition(ch,st{3},st{2},2,2,4);   % new fault -> stop
addTransition(ch,st{4},st{2},2,1,7);   % new fault -> stop

%% 2. Connect recorded event sequence
add_block('simulink/Sources/From Workspace', ...
    [model '/RecordedEvents'], 'VariableName', 'event_series', ...
    'Interpolate', 'off', ...
    'OutputAfterFinalValue', 'Holding final value', ...
    'Position', [20 170 145 210]);
add_block('simulink/Sinks/To Workspace', ...
    [model '/StateTrace'], 'VariableName', 'state_trace', ...
    'SaveFormat', 'Timeseries', 'Position', [490 170 615 210]);
set_param([model '/Chart'], 'Position', [220 145 390 245]);
add_line(model, 'RecordedEvents/1', 'Chart/1', 'autorouting', 'on');
add_line(model, 'Chart/1', 'StateTrace/1', 'autorouting', 'on');

n = height(E);
set_param(model, 'Solver', 'FixedStepDiscrete', 'FixedStep', '1', ...
    'StopTime', num2str(n-1), 'ReturnWorkspaceOutputs', 'on');
save_system(model, modelFile);

%% 3. Simulate and compare to Python
in = Simulink.SimulationInput(model);
in = in.setVariable('event_series', ...
    timeseries(double(E.event_code), (0:n-1)'));
simOut = sim(in);
trace = simOut.get('state_trace');

% Align sampled output to event steps.
observed = interp1(double(trace.Time(:)), ...
    double(trace.Data(:)), (0:n-1)', 'previous', 'extrap');
[found, expected] = ismember(cellstr(string(R.state)), names);
assert(all(found), 'Unknown reference state.');

matched = round(observed(:)) == expected(:);
comparison = table(E.step, string(E.event), string(R.state), ...
    round(observed(:)), matched, 'VariableNames', ...
    {'step','event','python_state','stateflow_code','match'});
writetable(comparison, fullfile(outDir, 'stateflow_conformance.csv'));

fprintf('Stateflow: %d / %d states match Python.\n', ...
    nnz(matched), n);
fprintf('Saved model: %s\n', modelFile);
assert(all(matched), 'Stateflow differs from Python: inspect conformance CSV.');

view(ch);
end

function addTransition(ch, a, b, eventCode, sourceClock, destinationClock)
    t = Stateflow.Transition(ch);
    t.Source = a;
    t.Destination = b;
    t.SourceOClock = sourceClock;
    t.DestinationOClock = destinationClock;
    t.LabelString = sprintf('[event_code == %d]', eventCode);
end
