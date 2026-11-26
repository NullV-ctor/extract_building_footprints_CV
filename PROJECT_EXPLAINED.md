# P58 project explained — study and viva guide

**Status:** No training or evaluation was carried out while preparing this project. Model scores, example failures, gate outcomes, actual hardware and runtime remain unknown. Check the notebook and README for which parts are implemented before claiming that an experiment ran.

## 1. What problem are we trying to solve?

A satellite image contains roofs and other land cover. A building-footprint system takes that image and outputs a polygon outlining each building. Polygons are useful in a geographic information system (GIS) because they can be stored, measured and edited as map objects.

A common segmentation score checks pixels: how many predicted building pixels overlap the correct pixels? But a map also needs individual building polygons with sensible boundaries. A model may have a good pixel score while merging adjacent buildings or drawing jagged outlines. Our research question is:

> Does the model that wins on pixel IoU still win once its masks are converted into regularised polygons?

The research contribution proposed here is the **controlled comparison** of polygon processing on the same model predictions. It is not a claim that we invented U-Net, Mask R-CNN or a new polygon algorithm.

## 2. What data does the proposal use?

The primary dataset is [SpaceNet-2 building detection](https://spacenet.ai/spacenet-buildings-dataset-v2/), using AOI-5 Khartoum. Its images have building footprint annotations. AOI-2 Las Vegas is for testing how a Khartoum-trained model and its selected polygon tolerance transfer to a different city. The proposal also allows one openly licensed Indian-city tile as a qualitative demonstration, with its source and licence recorded. One image cannot establish performance across India.

Khartoum scenes should be split by geographic blocks into approximately 70% training, 15% validation and 15% test. Geographic blocking helps reduce leakage between neighbouring scenes. The validation set chooses parameters; the test set measures the final frozen choices. For Vegas, the model weights are fixed; its validation split may choose a *local polygon tolerance* for comparison, while its test split stays untouched until scoring.

No dataset is included in this package or downloaded during preparation. You must obtain it in the environment where you run the project and respect its terms. The official SpaceNet page describes the data and access. A hosted notebook runtime is one option, provided that you arrange access and storage there.

## 3. Which models were proposed?

- **Model A — U-Net from scratch:** an encoder compresses image features, and a decoder reconstructs a pixel-level building mask. Skip connections transfer spatial detail from the encoder to the decoder. Random initialization means training begins without learned encoder weights.
- **Model B — pretrained U-Net:** the same architecture and the same binary cross-entropy plus Dice loss as A, but its encoder starts with ImageNet weights. This comparison isolates encoder initialization as closely as the setup allows. The proposal expects B to maintain or improve pixel metrics but does not predeclare its polygon ranking.
- **Model C — Mask R-CNN:** an instance-segmentation system that proposes individual objects and predicts a mask for each. The proposal specifies a COCO-pretrained backbone. It is a system-level comparison: it predicts individual instances, while U-Net predicts a semantic building region that can merge touching buildings.

These are **proposed models**; a model is only a completed baseline when the implementation runs and its corresponding output is logged. Check the notebook's status and actual results before describing an arm as completed. Pretrained weights need to be supplied in the run environment or made available through the relevant framework; they are not included in this package.

## 4. How does the method work?

1. Feed a satellite scene to a segmentation model. For U-Net the proposal pads a 650×650 scene to 672×672, runs inference, crops back, and applies a validation-selected threshold. Touching semantic regions require the fixed watershed/distance-transform separation step. Mask R-CNN instead supplies separate predicted instances.
2. Convert the predicted masks to polygons in the original scene coordinate system.
3. Apply the proposal's four rungs to the **same predictions**:
   - **P0:** raw vectorisation and a small-area filter.
   - **P1:** cleanup, including controlled morphology and hole/component cleanup.
   - **P2:** topology-preserving Douglas–Peucker simplification, with epsilon values 0.5, 1, 2, 3 and 5 pixels. A larger epsilon can reduce detail more aggressively.
   - **P3:** right-angle regularisation only if edge-angle evidence supports an orthogonal shape. The proposal does not force every building into a rectangle.
4. Compare raster accuracy, object accuracy and polygon geometry. The P0–P3 comparison is the principal ablation: it changes the polygon-processing rung while holding the original prediction fixed.

## 5. What do the metrics mean?

- **Pixel IoU** = true-positive pixels / (true positives + false positives + false negatives). It measures overlap for building pixels.
- **Pixel F1** = 2TP / (2TP + FP + FN). It summarizes pixel precision and recall.
- **Object F1:** compare predicted buildings with reference buildings using the official SpaceNet matching protocol at polygon IoU ≥ 0.5. A matched building is a true positive; unmatched predictions and references contribute false positives and false negatives. Report precision and recall too. The [SpaceNet utilities](https://github.com/SpaceNetChallenge/utilities) describe the evaluator; a custom implementation must not be presented as the official evaluator without comparison.
- **ΔF1:** object F1 at a rung minus object F1 at P0. Positive means improvement and negative means a loss relative to P0.
- **Vertex reduction:** 1 − (mean predicted exterior vertices at the rung / mean at P0). Fewer vertices make polygons simpler, but reducing too much can damage the boundary.
- **Angle regularity:** the share of meaningful corners within 5° of a right angle; compare to reference annotations as well. The annotations are a convention, not necessarily perfect physical truth.
- **Hausdorff distance:** a symmetric measure of the largest separation between matched polygon boundaries, reported in metres after using a suitable metric coordinate system. Smaller is better.
- **Validity and overlap:** whether geometries are valid and whether neighbouring predicted polygons overlap. Record polygonisation runtime per scene on specified hardware.

A score or result cannot be supplied until it is actually calculated from the experiment. Every value placed in the report needs a traceable log.

## 6. What makes the experiment rigorous?

The proposal requires three training seeds and per-seed results, validation-only tuning, a frozen configuration, and a single test evaluation after choices are fixed. Its required controls include:

- **Scene shuffle:** compare predictions to a different scene; object F1 should be ≤0.02. If it fails, stop and investigate scene IDs, coordinate systems and indexing.
- **Ground-truth round trip:** rasterise known reference polygons, pass the masks through the polygon pipeline and compare with the original polygons. This estimates loss introduced by the conversion stage even with perfect masks.
- **Synthetic geometry and coordinate checks:** verify polygon matching, angle measurements, coordinate conversion and the pad/crop operation against known examples.
- **Extreme regularity:** compare the strongest setting against P0 to show the price of aggressive simplification.
- **Size strata:** define small, medium and large building tertiles from training annotations and report their results separately.

For model pairs, the proposal specifies 1,000 bootstrap resamples of test scenes. A meaningful ranking reversal requires the object-F1 difference confidence interval to exclude zero and to have the opposite direction to the pixel ranking. Wide intervals or seed variation can make the evidence inconclusive.

## 7. What do the four hypotheses say?

- **H1:** pretrained U-Net should maintain or improve pixel metrics over scratch U-Net; no polygon-rank direction was claimed.
- **H2:** at least one low or moderate epsilon should substantially reduce vertices while keeping object F1 close to P0. If it does not, report simplification as costly.
- **H3:** P3 should improve angle regularity for polygons passing its orthogonality gate. Any accuracy change is measured rather than assumed.
- **H4:** the Khartoum-selected epsilon is applied unchanged in Vegas; compare it with an epsilon chosen on Vegas validation to estimate transfer cost.

Do not rewrite these expectations to fit an outcome. A negative or inconclusive outcome is a valid result if the experiment and reporting are honest.

## 8. What goes in the teacher's submission?

Your teacher asks for a 4–6 page CVPR two-column report excluding references, a public GitHub link, a PPTX of at most ten slides and a results folder. The report must include related work, methods with reuse acknowledged, experimental metrics, at least one ablation, failure analysis, changes from the proposal, limitations, references, contributions and an AI declaration. The slides must reflect the same numbers. The repo must have a README, requirements, `bash run_all.sh`, seeds and logs, hardware and actual runtime, dataset and reuse credits, and no dataset, checkpoint or file over 100 MB pushed to GitHub.

The current report and slides are **drafts**: actual results, evidence-based failures, gate outcomes, runtime, a working public repository link, individual contribution statements and signatures are outstanding. The results folder contains no experimental results. No offline trained demo exists yet. A complete submission requires implementing and running the remaining parts, committing traceable logs and figures, updating the report and slides, then verifying the public repository and fresh-clone reproduction. The final ZIP is named `UCS532_P58_1024030756_1024170256.zip` based on the proposal's names and roll numbers.

## 9. Viva questions to practise

**Why U-Net?** It is a standard semantic segmentation baseline and gives a controlled comparison of random versus pretrained encoder initialization when architecture and loss are held fixed.

**Why Mask R-CNN?** It represents an instance-segmentation approach that predicts separate buildings. The comparison with U-Net is system-level because their outputs differ.

**Why is pixel IoU insufficient?** Pixel overlap does not explicitly measure whether each building is a separate, valid and geometrically usable polygon.

**What does the ablation prove?** If run correctly, it measures how each polygonisation stage affects accuracy and geometry for fixed predictions. It does not by itself prove that the segmentation network is better in every setting.

**Why do the ground-truth round trip?** It shows how much error the mask-to-polygon conversion can add even when the input mask comes from the reference polygons.

**Why freeze choices before test?** Choosing thresholds or tolerances from the test set biases the final performance estimate. Vegas validation may choose a local tolerance, but its test set remains held out.

**Where does it fail?** Answer from actual failure cases after running it. Plausible cases to investigate include merged buildings, missed small roofs and simplification removing roof details; these are not observed findings in this package.

**Was AI used?** Yes. AI assisted with code and drafting. Both students should inspect, understand and correct the material and provide the declaration and individual contributions required by the course.
