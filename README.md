# EJM MATLAB Analysis Scripts

A collection of MATLAB scripts for processing and analysing data from **Electrolyte Jet Machining (EJM)** experiments. EJM is a variant of electrochemical machining used to machine micro-dimples and micro-grooves in metals.

The scripts included act as a working research archive, but many are self-contained and reusable. If you work with confocal/profile data, power-supply signals, or microscopy images, several of the scripts below may be of benefit to you, particularly if you work in EJM.

## What's in this repository

The code is split into two project trees, **`SSDOE`** and **`EJMSE`**, each with subfolders of related scripts, alongside a **`G-code`** folder containing the machine tool programs used to machine the grooves. Note that the folders are shown in the order they were written during the PhD. There are certain files that reoccur between experiments, where it must be assumed that the newer files are the more updated versions. The files are provided as is as an archive.
```
.
├── readme.md
├── G-code                            # various G-code for machining groove paths
├── SSDOE/                            # modelling EJM of stainless steel
│   ├── SSDOE2/                       # parameter screening
│   └── SSDOE3/                       # response surface modelling
└── EJMSE/                            # electrical discharges in EJM
    ├── EJMSE1/                       # electrical discharge threshold
    ├── EJMSE2/                       # spectroscopy (CD spectrometer)
    └── EJMSE3/                       # effects of arcing on EJM    
```

## G-code

Machine tool programs (G-code) used to machine the groove paths in the experiments. Each file defines a different groove path pattern.
```
├── Single track.nc                   # single groove track (repeated straight passes)
├── Spiral.nc                         # spiral path (interpolated)
├── SpiralAbs.nc                      # spiral path (absolute coordinates)
├── SpiralAbsVar.nc                   # spiral path (absolute, variable radius via macros)
├── SpiralRel.nc                      # spiral path (relative coordinates)
└── hatch.nc                          # hatch pattern (staggered back-and-forth passes)
```

## SSDOE

Experiments exploring the role of input parameters on the resultant groove in EJM.

### SSDOE2 — parameter screening

This experiment involves the machining of grooves in stainless steel using a wide variety of input variables in EJM, using a 2-level full factorial experimental design. The machined groove depth and surface roughness are measured as the response. The purpose is for parameter screening, isolating process parameters of interest based on the scale of their effect on the response.
```
├── SSDOEIImain.m                     # main program
├── Full_SSDOEIImain.m                # original main program (pre-refactor)
├── DataProcess.m                     # reads all roughness CSV files and categorises them
├── DataMatrix.m                      # links input values to responses
├── DataModel.m                       # models input to response
├── DataPlot.m                        # data visualisation
├── DataPlotWithVariableNames.m       # data visualisation with the variable names
├── SSDOEIItest.m                     # generates additional data from the dataset for analysis
├── readSSDOEIIdata.m                 # returns the CSV files from the specified folder (function)
├── ViewProfiles.m                    # load and display raw confocal profiles
├── getDepth.m                        # isolates individual profiles from a width-profile scan (function)
├── getProfile.m                      # isolates individual groove profiles from a profile vector (function)
├── getSurfaceRoughness.m             # computes surface roughness (EN ISO 21920) based on multiple scans of the same surface (function)
```

### SSDOE3 — response surface modelling

This experiment involves measuring the EJM response to a narrower variable selection based on the parameter screening. A Box-Behnken design is used to train a quadratic model to capture non-linearity in the data. An additional 3-level full factorial dataset is also used to validate the Box-Behnken design. 
```
├── SSDOEIIImain.m                    # main program
├── SSDOEIIImainnofun.m               # main program without helper functions
├── readSSDOEIIIdata.m                # reads the CSV files from the specified folder
├── getDepth.m                        # isolates individual profiles from a width-profile scan (function)
├── getDepthManual.m                  # manual profile isolation (function)
├── getSurfaceRoughness.m             # computes surface roughness (function)
├── getRoughnessManual.m              # manual roughness isolation (function)
├── getEnergyAndPower.m               # returns energy consumed and power array (function)
├── ViewFilePower.m                   # load and display power data
├── ViewFileProfile.m                 # load and display profile data
├── ViewProfileAndGetDepth.m          # load profile and get manually get depth
├── ViewProfileAndGetRoughness.m      # load profile and get manually get roughness
├── polyplotn.m                       # contour plots of a polyfitn model
├── genTreatments.m                   # generate full factorial treatments
```

## EJMSE

Experiments exploring the incidence of electrical discharge and its effects in EJM.

### EJMSE1 — electrical discharge threshold

EJM is performed with high current and low working gap, and the effects of various parameters are explored on the resultant threshold for electrical discharge. 
```
├── EJMSE1_realtest/                  # EJMSE1 experiment that uses frequently updated csv databases
│   ├── EJMSE1_design.m               # define experiment design / factors
│   ├── EJMSE1_dataanal.m             # data analysis
│   ├── EJMSE1_dataanalExt.m          # extended analysis (incl. Pcrit, WG/ND crit)
│   └── EJMSE1_dataanal4.m            # extended analysis (incl. datapoints with droplet formation)
├── NozzleDiameterMeasurements/       # measures nozzle diameter from confocal scans of the tip
│   ├── getNozzleDiam.m               # read nozzle diameter scan data
│   └── nozzleDiamAveraging.m         # weighted average of nozzle diameters
├── Pump test/                        # tests for relating pump voltage to electrolyte flow rate
│   ├── Pumptest_design.m             # design the experiment
│   ├── Pumptest_results.m            # plots and models the flow rate against voltage
│   ├── Pumptest_results_inclElec.m   # pump test for both water and electrolyte data
│   ├── Pumptest_results_2.m          # cleaned up final pumptest
│   ├── genTreatments.m               # generate full factorial treatments
│   ├── polyplot3.m                   # contour plots of a polyfitn model
│   └── polyplotn.m                   # contour plots of a polyfitn model
└── SparkWG_testing/                  # tests relationship between current and working gap
    └── GenPowFromCSV_scanver_Matlab.m  # plot working gap against power data and establish relationship
```

### EJMSE2 — spectroscopy (CD spectrometer)

Very rudimentary attempt to perform emission spectroscopy using a cheap DIY kit. Out of desparation due to lack of appropriate equipment in the college. Ended up omitting an in-depth analysis of electrical discharge in EJM.
```
└── Spectroscopy/
    ├── CD_spectrometer.m             # convert spectrometer image to intensity vs wavelength
    ├── CD_spectrometer1_1.m          # update for images with slit at left edge of image
    └── AnalyseCDSpectroMdls.m        # compare several wavelength-vs-pixel models
```

### EJMSE3 — effects of arcing on EJM

Exploration of the effects of electrical discharge on the resultant machined groove.
```
├── EJMSE3Design.m                    # randomly sort experimental order
├── EJMSE3plots.m                     # generate data summary and figures from main datasheet
├── Confocal scans/
│   ├── ProcessConfocalScanCSV.m      # isolate groove and detrend for individual scans
│   ├── SplitConfocalWidthScansCSV.m  # isolate multiple grooves from a width-profile scan
│   ├── SplitMultipleConfocalWidthScansCSV.m  # isolate multiple grooves (repeated scans)
│   ├── isolateDetrend.m              # isolate and detrend a groove profile
│   ├── BuildMRfromWP.m               # build volumetric removal geometry from width-profile scans
│   ├── getSurfaceRoughness.m         # computes surface roughness (EN ISO 21920)
│   ├── computeSR_bootleg.m           # surface roughness (bootleg from available info, not ISO)
│   ├── relatePowerToProfile.m        # relate power signals to the profile
│   └── ConfocalScansLP/              # scripts for length profile (LP) confocal scans along groove
│       ├── CombinePL.m               # combine three LP scans into one for plotting
│       └── CombinePLforDepth.m       # combine, process, and detrend three LP scans
├── MicroscopeImgs/
│   ├── GetPxlDist.m                  # measure pixel distance / scale in an image
│   └── IdentifyPits.m                # identify surface pitting in a microscope image
│   ├── EJMSE3_pitting_graphs.m       # generate pitting graphs from csv
└── PowerData/
    ├── CleanPowDat.m                 # convert raw power-supply file to simple CSV
    └── GenPowFromCSV_clean.m         # compute electrical stats and plot data
```

## Key scripts

Beyond that project organisation, the scripts group into a few reusable themes:

- Surface roughness and profile analysis
- Electrical / power signal processing
- Experimental design and model plotting
- Image and spectroscopy analysis

### Surface roughness & profile analysis

The most generally reusable scripts. They take a 1-D profile (e.g. from a confocal scan) and produce depth, roughness, and geometry values. Scans may be along the length of the groove or across them.

- **`getSurfaceRoughness.m`** — Computes surface roughness (Ra, Rz, etc.) from a profile in accordance with **EN ISO 21920**.
- **`isolateDetrend.m`** — Isolates a single groove from a width-profile scan and detrends using the original surface.
- **`getDepth.m`**  — Compute the groove depth from width-profile scans.
- **`getProfile.m`** — Isolate individual profiles from a width-profile vector.
- **`BuildMRfromWP.m`** — Builds a volumetric removal geometry from width-profile scans (can do rectangle rule or trapezoidal rule).

### Electrical / power signal processing

Process raw power-supply output into clean data and derived electrical quantities. Power supply in SSDOE is the BK precision 9206 and in EJMSE is the BK precision XLN30052

- **`CleanPowDat.m`** — Converts a raw power-supply file into a simple CSV of time, voltage, and current.
- **`GenPowFromCSV_clean.m`** — Reads the cleaned CSV, computes mean current/voltage/power, and plots the data.
- **`getEnergyAndPower.m`** — Returns the energy consumed and the power array for a run.

### Experimental design & model plotting

- **`genTreatments.m`** — Generates a full factorial set of treatment combinations between min and max values.
- **`polyplotn.m`** / **`polyplot3.m`** — Make contour plots of a `polyfitn` model.

### Image & spectroscopy analysis

- **`IdentifyPits.m`** — Identifies pits in a microscope image (greyscale, threshold-based).
- **`GetPxlDist.m`** — Measures pixel distance / scale in an image (from the image itself or a reference file).
- **`CD_spectrometer1_1.m`** — Converts an emission spectrum image into intensity vs wavelength.

## Getting started

- Requires **MATLAB** (scripts use `readtable`, `csvread`, `findchangepts`, the Image Processing Toolbox, etc.).
- Most scripts read data from CSV files in a known folder — point them at your own data via the `readtable`/`csvread` calls near the top of each script.
- Each script is a standalone entry point; they are not packaged as a single app.

## Notes

- Surface roughness calculations follow **EN ISO 21920** and are computed using the `B51005_Open profile Gaussian filter` library in the Matlab file exchange. This addon is required to perform the surface roughness computations, where the file was edited to remove the GUI that appears on each call.
- The multivariable polynomial models are trained using the `polyfitn` function on Matlab file exchange.
- This is a research archive, not a packaged tool — the scripts assume raw experiment data is available.
