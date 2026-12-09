# Machine, Know Thyself I — MATLAB demo

Small MATLAB R2024a demonstrations for a **Data Mining course project** using the AURSAD UR3e dataset.
The full AURSAD HDF5 (~6.4 GB) is **not** included.

## Run

1. Open this folder in MATLAB (set it as **Current Folder**).
2. Run `run_supervisor_replay.m`. The stored replay contains **31 events**; MATLAB matched **31/31** Python reference states in the provided `supervisor_conformance.csv`.
3. Run `run_ur3e_motion.m` to replay the two recorded robot executions and regenerate their videos.
4. Run `run_ur3e_side_by_side.m` to combine the two generated MP4 files into one comparison video with large permanent NORMAL / MISSING SCREW labels. It reads execution IDs from the CSV, so no IDs are hard-coded.

5. Run `build_stateflow_supervisor.m` to build and simulate the Stateflow model using the saved event CSV. The stored `results/stateflow_conformance.csv` records **31/31** matching states. The archived `.slx` is in `results/`; the builder saves a fresh model in the MATLAB folder and supplies the workspace input.

**Requirements:** MATLAB R2024a, Robotics System Toolbox, Simulink and Stateflow; MPEG-4 support and `VideoReader`/`VideoWriter`. The video-combining script uses `imresize` (Image Processing Toolbox).

## Current exported samples

| Recorded execution | Label | Samples | Anomaly score | Stage-1 alarm |
| --- | --- | ---: | ---: | --- |
| `118` | normal | 345 | 0.035 | No |
| `2838` | missing_screw | 282 | 0.983 | Yes |

Stage-1 alarm threshold: **0.286**. These are **completed-execution** scores, not live per-frame anomaly predictions.

## Files

- `run_supervisor_replay.m` — deterministic four-state supervisor and MATLAB–Python conformance check.
- `run_ur3e_motion.m` — kinematic replay of recorded joint angles, optional MP4 export.
- `run_ur3e_side_by_side.m` — joins the two MP4s with fixed labels rendered directly in the pixels (no figure capture).
- `build_stateflow_supervisor.m` — builds and runs the Stateflow chart and compares its output with Python.
- `results/mkt_stateflow_supervisor.slx` — saved Stateflow model.
- `data/` — three small exported CSVs: reference trace, supervisor events, two robot trajectories.
- `results/` — the current matching conformance CSV, state diagram, two single-run videos, and updated combined video and image.

## Scope

The supervisor events combine held-out ML predictions in an **illustrative, nonchronological order** with **simulated operator actions**. Matching the Python replay checks discrete-state consistency only; the MATLAB script and Stateflow chart both match the saved Python trace (31/31). It does not validate physical robot safety or online fault detection. The robot videos replay **recorded joint angles**, not a physical/dynamic simulation.

Source dataset: Leporowski, B., Tola, D., Hansen, C., & Iosifidis, A. (2021), [AURSAD v1.1 on Zenodo](https://doi.org/10.5281/zenodo.4559556), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The trajectory CSV and motion replays are selected extracts and adaptations of the original recorded joint angles; see the [main README](../README.md) for attribution and scope.
