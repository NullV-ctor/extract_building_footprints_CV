#!/usr/bin/env bash
set -euo pipefail
# Execute the notebook, which trains the U-Net arms on your supplied dataset.
# Results are preliminary: the full proposal and official evaluator are not implemented.
# ImageNet weights may be fetched by the upstream model library if absent from its cache.
mkdir -p results/logs
P58_RUN=1 jupyter nbconvert --to notebook --execute P58_Polygon_Validation.ipynb --output executed.ipynb --output-dir results/logs --ExecutePreprocessor.timeout=-1
