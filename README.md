# Machine, Know Thyself I

**Interpretable Data Mining for Robot Self-Monitoring and Fault Isolation**

Mahdi Heidarpoor — HSE University, 2026/27

Data Mining course project (Modern Technologies of Statistical Data Processing).
Instructor: Ruslan Iskyandyarov.

## Overview

The project uses recorded AURSAD UR3e screwdriving executions to explore sensor features, PCA and clustering, anomaly detection and known-fault classification. A finite-state supervisor is checked in Python and replayed in MATLAB and Stateflow; recorded joint angles are visualized in MATLAB.

## Report and presentation

- [Scientific report](report/Machine_Know_Thyself_1.pdf)
- [Presentation (PDF)](presentation/Robot%20Self-Monitoring%20and%20Fault%20Isolation.pdf)
- [MATLAB motion comparison (MP4)](matlab/results/ur3e_side_by_side_comparison.mp4) — the PDF contains static video previews.

## Repository layout

- `report/`: final scientific report (PDF).
- `presentation/`: final course presentation (PDF).
- `notebooks/`: completed Colab notebook with saved outputs.
- `data/`: processed features, duplicate-aware split and metadata.
- `results/`: fitted models, evaluation tables, figures and predictions.
- `logs/`: final run configuration and environment.
- `matlab/`: self-contained MATLAB scripts, exported CSVs, saved Stateflow model and recorded demonstration videos.

## Run

Open the notebook in Google Colab and follow its setup. It reuses an existing verified AURSAD dataset or obtains it from Zenodo if missing. The full 6.4 GB HDF5 file is not bundled. The saved model bundle is in `results/models/robot_fault_models.joblib`; load only trusted serializations with compatible library versions. See `logs/environment_manifest.json`.

For the MATLAB extension, see `matlab/README.md`. The recorded conformance tables each contain 31 matching states. The scripts use an illustrative event sequence, not a physical robot control experiment.

## Results

418 held-out executions: PCA detector ROC-AUC 0.6946, PR-AUC 0.5947; 8/278 normal false alarms and 95/140 missed faults. Known-fault classifier Macro-F1 0.6557; gated system 0.4633; direct logistic regression 0.5040. Both MATLAB and Stateflow match 31/31 Python reference states.

## Data and attribution

The source dataset is Leporowski, B., Tola, D., Hansen, C., & Iosifidis, A. (2021). *AURSAD: Universal Robot Screwdriving Anomaly Detection Dataset* (Version 1.1). Zenodo. https://doi.org/10.5281/zenodo.4559556.

The original dataset is licensed under [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). The included data-derived materials are adaptations or extracts: selected sensor channels, execution-level statistics, duplicate-aware partitions, evaluation outputs, plots, and selected joint-angle trajectories and motion replays. The original dataset creators are credited above. The full raw dataset is not included. The CC BY 4.0 terms continue to apply to the underlying AURSAD material; the original project code and writing have a separate copyright notice.

The decorative report and presentation illustrations are AI-generated fictional artwork inspired by NieR:Automata and Portal 2. They are not experimental images or official artwork, and no affiliation with the games or their rights holders is implied.

## Licence

Copyright © 2026 Mahdi Heidarpoor. Original project materials are available for noncommercial personal, educational and academic research use under the [project licence](LICENSE.md), with attribution required. Business, enterprise and commercial use require prior written permission. Third-party materials retain their original licences, including CC BY 4.0 for the underlying AURSAD dataset.
