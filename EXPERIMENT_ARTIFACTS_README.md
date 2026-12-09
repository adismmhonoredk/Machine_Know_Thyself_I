# Machine, Know Thyself I — Experiment Artifacts

Outputs from the final completed Google Colab run on 22 November 2026.
These files accompany the main notebook and MATLAB demonstration.

## Contents

- `data/processed/` — the frozen execution-level index, duplicate-aware split, and the 73-feature table (Parquet).
- `data/metadata/` — sensor/column schema, feature-cache information, provenance, preprocessing settings, supervisor specification, and alarm threshold.
- `results/models/` — fitted model bundle (`robot_fault_models.joblib`) and model metadata.
- `results/tables/` — performance and diagnostic tables, including duplicate-feature analysis.
- `results/figures/` — figures suitable for the course report and slides.
- `results/predictions/` — held-out decisions plus small MATLAB input/replay CSVs.
- `logs/` — final run summary, library versions, and configuration.

## Final run at a glance

- Executions: **2045** main; TRAIN **1209**, DEV **414**, TEST **418**, rare probe **3**, overlap excluded **1**.
- Sensor-derived predictors: **73**.
- Normal-only PCA components: **13**.
- Alarm threshold (SPE): **0.2861**.
- TEST results: ROC-AUC **0.6946**, PR-AUC **0.5947**, known-fault Macro-F1 **0.6557**, two-stage Macro-F1 **0.4633**, direct Logistic Regression Macro-F1 **0.5040**.
- MATLAB sample motions: normal run **118** and missing-screw run **2838** (627 trajectory rows total).
- MATLAB supervisor event sequence: **31** steps. The event order and operator actions are illustrative, not a chronological physical robot log.

## Source and reproducibility

Original data: **AURSAD v1.1**, DOI: https://doi.org/10.5281/zenodo.4559556

The 6.4 GB `AURSAD.h5` is **not included**. The Colab notebook can obtain the source separately.
Use the notebook as the reproducible analysis; these are the saved products of one final run.
The original full dataset's verified MD5 is `08e4706cf15144761a12cb86bd071d72`.
The metadata contain historical Google Colab paths: they describe the execution environment and are not required local paths for reading these files.

The fitted `.joblib` file is a Python serialization. **Load only from trusted sources** and use compatible scikit-learn versions; see `results/models/model_metadata.json` and `logs/environment_manifest.json`.

The source dataset is Leporowski, B., Tola, D., Hansen, C., & Iosifidis, A. (2021). *AURSAD: Universal Robot Screwdriving Anomaly Detection Dataset* (Version 1.1). Zenodo. https://doi.org/10.5281/zenodo.4559556.

The original dataset is licensed under [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). The included data-derived materials are adaptations or extracts: selected sensor channels, execution-level statistics, duplicate-aware partitions, evaluation outputs, plots, and selected joint-angle trajectories and motion replays. The original dataset creators are credited above. The full raw dataset is not included. The CC BY 4.0 terms continue to apply to the underlying AURSAD material; the original project code and writing have a separate copyright notice.

## Packaging

This archive deliberately omits macOS `__MACOSX`, `.DS_Store` sidecars, duplicate manifests, obsolete export inventories, and an older experiment-registry snapshot with inconsistent split counts.
No numerical data, fitted models, graphs, or final result tables were altered.

Place the `data/`, `results/`, and `logs/` directories alongside the main notebook and `matlab/` directory in the project repository. The `matlab/data/` directory includes a second copy of only the small CSVs needed for its own demonstration.
