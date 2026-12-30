[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25794093.svg)](https://doi.org/10.5281/zenodo.25794093)

## How to cite

González Díez, A. (2026). *MDP Viewer* (Version V23.0.1) [Computer software]. Zenodo. https://doi.org/10.5281/zenodo.25794093


MDP Viewer
A MATLAB Tool for Spatial, Spectral and Temporal Analysis of Pressure Distribution Maps

Author: Alberto González Díez
Affiliation: University of Cantabria, Spain
Academic field: External Geodynamics
Version: V23
Development environment: MATLAB R2025b

1. Overview

MDP Viewer is a MATLAB-based application developed for the visualisation, exploration and quantitative analysis of dynamic pressure distribution maps (MDPs).

The software was developed by Alberto González Díez at the University of Cantabria, Spain, as part of his academic work on spatial analysis, image processing and the characterisation of physical processes.

The application is designed to analyse pressure measurements recorded by Tekscan platforms and exported as CSV files.

It combines spatial visualisation, Fourier spectral analysis, filtering, pressure-gradient analysis and temporal tracking within a single graphical environment.

The primary objective is to provide researchers, educators and students with an accessible tool for examining how pressure distributions vary across space and time.

The software is intended for exploratory analysis, research and educational applications.

2. Main Features
2.1. Automatic Pre-analysis

The application performs an initial examination of the complete pressure recording to identify:

Total number of frames.
Active and inactive frames.
Consecutive contact episodes.
Candidate footprints.
Maximum recorded pressure.
Maximum estimated force.
Temporal duration of contact episodes.

The results are organised into interactive tables that allow users to select individual episodes and candidate footprints for detailed examination.

2.2. Overall Pressure Distribution

The overall pressure view provides:

Maximum pressure recorded by each detector throughout the sequence.
Maximum-pressure maps for individual contact episodes.
Spatial distribution of contact regions.
Comparison of pressure maxima using a common colour scale.

This representation provides an overview of the recording without requiring individual inspection of every frame.

2.3. Spatial Fourier Analysis

The spectral analysis module applies the two-dimensional Fast Fourier Transform (FFT) to individual pressure maps.

It provides:

Visualisation of the original pressure distribution.
Two-dimensional spatial frequency spectrum.
Radially averaged power spectrum.
Cumulative spectral energy.
Interactive selection of spatial cutoff frequencies.

Spatial frequencies are expressed in cycles/cm.

2.4. Spatial Filtering

The application includes four frequency-domain filters:

Ideal low-pass filter.
Gaussian low-pass filter.
Ideal high-pass filter.
Gaussian high-pass filter.

Users can interactively adjust the cutoff frequency and examine:

Filtered pressure distributions.
Residual maps.
Changes in maximum pressure.
Spectral energy retained after filtering.

Filtering is intended to explore spatial structures at different scales.

2.5. Pressure Concentration Analysis

This module identifies local pressure maxima and evaluates their spatial distribution.

It includes:

Detection of strict local maxima.
Spatial pressure-gradient calculation.
Comparison between original and filtered maps.
Tables containing the coordinates and pressure values of detected maxima.
2.6. Gradient Comparison

The gradient comparison module examines changes in spatial pressure gradients between two frames.

It provides:

Gradient magnitude maps.
Differences between gradient magnitudes.
Gradient vector visualisation.
Relative gradient thresholds.
Optional spatial filtering.

This functionality helps identify changes in pressure distribution boundaries and regions of pronounced spatial variation.

2.7. Spatial Tracking

The spatial tracking module follows a selected contact region through consecutive frames.

Tracking is based on spatial connectivity, overlap and proximity between detected regions.

The module displays:

Boundaries of detected contact regions.
Identification of the tracked region.
Temporal evolution of contact area.
Maximum pressure during contact.
Geometric centre coordinates.
Indicators identifying the currently selected frame.
2.8. Trajectories and Centre of Pressure

The trajectory analysis module compares three spatial references:

Maximum-pressure location.
Geometric centre of the tracked region.
Centre of Pressure (COP).

The COP is calculated from the pressure-weighted coordinates of the detectors belonging to the tracked region.

The module provides:

Spatial trajectories.
Temporal evolution of coordinates.
COP displacement.
COP velocity between consecutive frames.
Local and overall visualisation.

These measurements support the exploration of spatial load transfer during contact.

2.9. Results Export

The application can generate a text report containing the principal results of spectral filtering, including:

CSV filename.
Selected frame and recording time.
Filter type.
Cutoff frequency.
Retained spectral energy.
Original and filtered maximum pressure.
Relative pressure changes.
Algebraic force calculations.
Maximum residual.

Reports can be exported in TXT format.

3. Software Requirements

The application was developed and tested using:

MATLAB R2025b
MATLAB Image Processing Toolbox, required for connected-component analysis.

The software uses MATLAB graphical interfaces and is intended for interactive desktop execution.

Compatibility with earlier MATLAB releases has not been verified.

4. Installation
Download visor_MDP_espectral_v23.m from this repository.
Save the file in a local working directory.
Open MATLAB.
Set the MATLAB Current Folder to the directory containing the downloaded file.
Run:
visor_MDP_espectral_v23
Select a compatible Tekscan CSV file when prompted.

The application reads the pressure recording and opens the pre-analysis interface.

MDP Viewer V23 is distributed as a single MATLAB file. No earlier versions of the viewer are required.

5. Input Data

The application reads CSV files containing pressure recordings exported in a compatible Tekscan format.

The input file must provide:

Number of rows and columns.
Spatial separation between detectors.
Pressure values for each frame.
Frame identifiers.
Recording times.

Pressure values are interpreted in kPa, and spatial coordinates in centimetres.

The viewer uses these data to reconstruct the spatial and temporal evolution of the pressure distribution.

Compatibility with every Tekscan device or CSV export configuration has not been established.

6. Synthetic Demonstration Dataset

A synthetic dataset was developed to demonstrate the application and facilitate its use in teaching.

Dataset: pisadas_humanas_sinteticas_v3.csv

The dataset contains:

970 frames.
A sampling frequency of 50 Hz.
Three temporally separated contact episodes.
Synthetic pressure distributions representing human footsteps.

The contact episodes occur in the following frame intervals:

Episode	First frame	Last frame	Active frames
1	75	114	40
2	190	229	40
3	305	344	40

The dataset contains 120 active frames and 850 frames without contact.

These data are entirely synthetic and are intended for software demonstration and educational exercises.

They must not be interpreted as experimental measurements or as a validated biomechanical simulation.

Dataset availability: Distribution details will be provided separately.

7. User Guides

Two user guides are available, in English and Spanish:

English User Guide:
MDP_Viewer_Guide_English.docx

Spanish User Guide:
MDP_Viewer_Guide_Spanish.docx

Both guides include:

Introduction to the analytical approach.
Instructions for loading and exploring pressure recordings.
Description of the pre-analysis interface.
Explanation of the analytical modules.
MATLAB screenshots.
Interpretation of results.
Practical exercises using the synthetic dataset.
Basic technical glossary.

The guides are intended for researchers, educators and students, including users with limited experience in MATLAB and pressure-distribution analysis.

8. Recommended Workflow

A typical analysis follows these steps:

Load a compatible pressure recording.
Examine the automatic pre-analysis results.
Identify relevant contact episodes.
Select a candidate footprint.
Examine the original pressure distribution.
Explore its spatial frequency spectrum.
Apply and compare spatial filters.
Identify pressure concentrations and gradients.
Track the selected contact region.
Analyse geometric-centre and COP trajectories.
Export the relevant spectral-analysis results.
9. Interpretation and Limitations

MDP Viewer is an exploratory analytical tool.

Several limitations should be considered:

Candidate footprints are identified algorithmically and do not constitute automatic anatomical classification.
Spatial filtering may introduce oscillations or negative reconstructed values.
Filtered pressure values are not independent physical measurements.
Contact-region boundaries depend on the selected pressure threshold.
Spatial tracking may be affected by changes in region connectivity or proximity.
COP calculations refer to the selected contact region and do not necessarily represent the global COP of the entire platform.
COP velocity is calculated without temporal smoothing.

Results should always be interpreted alongside the original pressure maps and the temporal evolution of the recording.

The software is not intended for clinical diagnosis.

10. Applications

Potential applications include:

Spatial analysis of plantar pressure distributions.
Investigation of contact dynamics.
Teaching spatial image-processing methods.
Demonstration of Fourier-based filtering.
Analysis of pressure gradients and local maxima.
Exploration of contact-region trajectories.
Development and evaluation of spatial segmentation methods.

The underlying analytical approach may also be relevant to other spatially distributed pressure measurements, provided that the input data are compatible.

11. Author and Academic Affiliation

Alberto González Díez
University of Cantabria
Santander, Spain

Academic field: External Geodynamics

MDP Viewer is a personal software development undertaken within the author's academic activities at the University of Cantabria.

The institutional affiliation identifies the author's academic position and does not imply that the software is an official product of the University of Cantabria.

12. Licence

MDP Viewer is distributed under the MIT License.

Copyright (c) 2026 Alberto González Díez.

See the [LICENSE](LICENSE) file for the full licence terms.
A software licence will be specified before the repository is made public.

Until a licence is included, no permission for redistribution or modification should be assumed.
