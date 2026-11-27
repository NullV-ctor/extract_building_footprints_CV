# P58 — Polygon-Level Validation of Building-Footprint Extraction

**Status: incomplete research implementation; no training or dataset download has been performed.** The notebook contains U-Net training and provisional evaluation code, but the full proposed study, official evaluator and required controls remain incomplete. This package does not yet reproduce a reportable main table.

## Research question

Does the model that wins on pixel IoU still win after its segmentation masks are turned into regularised polygons? The approved proposal studies SpaceNet-2 Khartoum as the primary area and Las Vegas for transfer, using two matched U-Nets and a Mask R-CNN instance baseline. See [the project explanation](PROJECT_EXPLAINED.md) for the proposal, metrics, controls and viva preparation.

## Dataset and split

[SpaceNet-2 Building Detection](https://spacenet.ai/spacenet-buildings-dataset-v2/) provides imagery and building footprint annotations. The proposal specifies AOI-5 Khartoum spatial 70/15/15 train/validation/test split, plus AOI-2 Las Vegas transfer. An openly licensed Indian tile is qualitative only and must have a recorded source and licence. No dataset files are included or downloaded by this repository.

Prepare extracted images and labels outside the repository. The notebook can discover matching RGB GeoTIFFs and GeoJSON labels and write a spatial-block `manifest.csv` under the dataset root. Inspect its split audit and the dataset licence before training. Do not use test scenes to tune settings.

## Environment and execution

Install `requirements.txt` in a suitable Python environment. Supply the dataset as described in the notebook and set `SPACENET_ROOT` to its location. Running the following command **starts training** and may download ImageNet pretrained weights if not already cached:

```bash
bash run_all.sh
```

The command executes the single notebook and writes preliminary artifacts under `results/`. It is **not yet a full reproduction of the proposal** and does not create an official SpaceNet main table. Opening the notebook without setting `P58_RUN=1` keeps training disabled. Execution has not been tested on the real dataset or GPU. The proposal anticipates an 8–16 GB GPU; actual hardware and runtime remain unmeasured. Never commit datasets, pretrained weights or generated checkpoints to GitHub.

## Implementation status

The notebook contains U-Net training for scratch and pretrained ResNet-34 encoders, BCE + Dice loss, threshold selection on validation, and initial polygon evaluation. The object matching is explicitly custom and provisional, not the official SpaceNet evaluator. Read the notebook's limitations before interpreting any output. The notebook also includes preliminary watershed, scene-shuffle and ground-truth round-trip checks, split audits, and the P2 epsilon sweep. These controls use the provisional matcher and have not been verified with real data. The official evaluator, Mask R-CNN, P3, full geometry metrics, bootstrap analysis and building-size strata remain to be implemented. The notebook has not been validated against SpaceNet files.

## Results

| Proposed model | Pixel IoU/F1 | SpaceNet object F1 | Status |
|---|---|---|---|
| U-Net scratch | — | — | Not trained |
| U-Net pretrained | — | — | Not trained |
| Mask R-CNN | — | — | Not implemented or trained |

Three seeds, 17, 42 and 73, are declared in the notebook. No experiments have produced values, figures, logs or checkpoints in this package.

## Credits

- [SpaceNet-2 dataset](https://spacenet.ai/spacenet-buildings-dataset-v2/) and [SpaceNet utilities](https://github.com/SpaceNetChallenge/utilities): dataset and official evaluation protocol; Van Etten et al., 2018.
- [segmentation_models.pytorch](https://github.com/qubvel-org/segmentation_models.pytorch): U-Net implementation and pretrained encoder interfaces; U-Net: Ronneberger et al., 2015.
- Mask R-CNN is proposed, not yet implemented: He et al., 2017; proposed Detectron2 implementation: [Detectron2](https://github.com/facebookresearch/detectron2).
- Douglas and Peucker, 1973: polygon simplification; Shapely, Rasterio and scikit-image provide geometry, raster and morphology tooling.
- Chawda et al. (2018), Vincent and Varalakshmi (2024), Demir et al. (2018), Girard et al. (2021), and Zorzi et al. (2022): related-work context, as cited in the report.

No external dataset or checkpoint is bundled. Record exact software versions, pretrained weight source, hardware and runtime when the experiments are executed.

## AI declaration and contributions

AI assisted with code, the report, the slides and the explanation guide. Both team members must review and understand them, supply accurate individual contribution statements, and complete the course-required declaration and signatures.

## Public repository

Public repository: https://github.com/NullV-ctor/extract_building_footprints_CV . Anonymous HTTPS git access was verified on 27 November 2026. The final report must include this link and the updated code must be pushed and checked from a fresh clone before submission.
