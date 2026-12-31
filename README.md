# Mitochondrial Membrane Potential Fluorescence Analysis for Fiji

[![DOI](https://zenodo.org/badge/github/1284520445.svg)](https://doi.org/10.5281/zenodo.25822435)

A collection of semi-automated Fiji/ImageJ macros for quantifying mitochondrial membrane potential (MMP)-associated fluorescence from tetramethylrhodamine ethyl ester (TMRE)-labelled microscopy images.

The macros provide a guided workflow for mitochondrial segmentation, fluorescence quantification, manual background ROI selection and export of results for downstream analysis.

## Available Macros

| Macro | Description |
|-------|-------------|
| `Per-Mito-Membrane-Potential-Fluorescence.ijm` | Quantifies fluorescence intensity across all segmented mitochondrial objects. |
| `Soma-Mito-Membrane-Potential-Fluorescence.ijm` | Quantifies fluorescence intensity from densely packed somatic mitochondrial regions using area-based filtering. |

## Features

- Contrast enhancement using contrast-limited adaptive histogram equalisation (CLAHE).
- Binary mask generation and mitochondrial segmentation.
- Measurement of mitochondrial area and mean fluorescence intensity.
- Visual assessment of segmentation quality.
- Manual selection of three mitochondria-free background regions.
- Export of measurements for downstream analysis.

## Requirements

- [Fiji/ImageJ](https://imagej.net/software/fiji/)
- TMRE fluorescence microscopy images in TIFF format.
- Spatially calibrated images for area-based filtering in µm².

## Usage

1. Download the appropriate `.ijm` macro.
2. Prepare TMRE fluorescence images in TIFF format.
3. Run the macro via **Plugins > Macros > Run**.
4. Follow the guided mitochondrial segmentation and fluorescence measurement workflow.
5. Visually assess the quality of mitochondrial segmentation.
6. Select three mitochondria-free background ROIs when prompted.
7. Export the results for downstream analysis.

## Image Processing Parameters

The following parameters were used during development and application of the macros. Feel free to customise to your images.

| Parameter | Value |
|-----------|-------|
| CLAHE block size | 50 |
| CLAHE histogram bins | 256 |
| CLAHE maximum slope | 10 |
| Whole-cell mitochondrial area | 0–Infinity µm² |
| Somatic mitochondrial region area | ≥160 µm² |
| Neuritic mitochondrial object area | <40 µm² |
| Background ROIs per image | 3 |

Area thresholds were empirically determined from representative somatic and neuritic mitochondrial regions. These thresholds may require optimisation for different cell types, imaging conditions and mitochondrial populations.

## Background Correction

Background fluorescence is measured from three manually selected mitochondria-free ROIs per image.

Background-corrected TMRE fluorescence intensity is calculated as:

**Background-corrected TMRE intensity (RFU) = Mitochondrial mean fluorescence intensity − Mean background fluorescence intensity**

Negative background-corrected values are set to zero RFU during downstream analysis.

## Output

Exported measurements include:

- Mitochondrial object area.
- Mean mitochondrial fluorescence intensity (mean grey value).
- Background fluorescence measurements.

These measurements can be used to calculate background-corrected TMRE fluorescence intensity for downstream statistical analysis.

## Citation

If you use these macros in your research, please cite the corresponding Zenodo software record: https://doi.org/10.5281/zenodo.25822435


## Feedback

Questions, bug reports and suggestions are welcome through GitHub Issues.
