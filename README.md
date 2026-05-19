# DLWcalc

## Introduction

This repository contains a collection of R scripts for calculating total energy expenditure (TEE) and related parameters from doubly labeled water (DLW) measurements using different types of input data.

The scripts are currently under development and are presented in a plain-script format for internal use. Once the calculations have been validated in a larger cohort, these scripts may be merged into an R package containing functions for automated DLW-based energy expenditure calculations.

All standard DLW calculations and quality-control checks are based on IAEA guidelines unless otherwise indicated. Columns labeled `Speakman 2021` are calculated using the Speakman 2021 equations/reference approach. Columns labeled `Plateau method` use plateau/enrichment-based estimates rather than regression back-extrapolated intercepts where applicable.

## Script naming conventions

- `std protocol`: Standard DLW protocol using the conventional oxygen isotope approach, based on the standard literature protocol described in the IAEA guidelines.
- `17O`: Calculations use 17-O measurements instead of the standard 18-O measurements.
- `1% enriched`: Calculations use 1% enriched oxygen isotope data instead of the 10% enriched oxygen isotope dose used in the standard DLW protocol.
- `depleted`: Calculations use data from a DLW experiment with oxygen-depleted water. In this case, the oxygen isotope signal increases/enriches over time rather than decreasing/eliminating over time as in the standard protocol.
- `3points`: Calculations use only three sampling timepoints: ~ 5 h, 7 h, and 168 h.
- `wo3h`: Calculations exclude the first post-dose sample, i.e. the ~ 3 h sample.
- `adjTP`: The suffix `adjTP` indicates that adjusted sampling timepoints are used in the calculations.

## Script overview

- `01_DLW calculations_std protocol_17O_adjTP`  
  Standard DLW protocol calculation using adjusted timepoints and 17O measurements instead of 18O.

- `01_DLW calculations_std protocol_17O_adjTP_3points`  
  Standard DLW protocol calculation using 17O measurements and only three timepoints: ~ 5 h, 7 h, and 168 h.

- `01_DLW calculations_std protocol_17O_adjTP_wo3h`  
  Standard DLW protocol calculation using 17O measurements, adjusted timepoints, and excluding the ~ 3 h sample.

- `01_DLW calculations_std protocol_adjTP`  
  Standard DLW protocol calculation using adjusted timepoints and the conventional oxygen isotope approach.

- `01_DLW calculations_std protocol_adjTP.wo3h`  
  Standard DLW protocol calculation using adjusted timepoints and excluding the ~ 3 h sample.

- `01_DLW calculations_std protocol_adjTP_3points`  
  Standard DLW protocol calculation using only three timepoints: ~ 5 h, 7 h, and 168 h.

- `02_DLW calculations_1%enriched_adjTP`  
  DLW calculation using 1% enriched oxygen isotope data and adjusted timepoints.

- `02_DLW calculations_1%enriched_adjTP.wo3h`  
  DLW calculation using 1% enriched oxygen isotope data, adjusted timepoints, and excluding the ~ 3 h sample.

- `02_DLW calculations_1%enriched_adjTP_3points`  
  DLW calculation using 1% enriched oxygen isotope data and only three timepoints: ~ 5 h, 7 h, and 168 h.

- `02_DLW calculations_1%enriched_O17_adjTP`  
  DLW calculation using 1% enriched oxygen isotope data, adjusted timepoints, and 17O measurements instead of 18O.

- `02_DLW calculations_1%enriched_O17_adjTP.wo3h`  
  DLW calculation using 1% enriched oxygen isotope data and 17O measurements, excluding the ~ 3 h sample.

- `02_DLW calculations_1%enriched_O17_adjTP_3points`  
  DLW calculation using 1% enriched oxygen isotope data, 17O measurements, and only three timepoints: ~ 5 h, 7 h, and 168 h.

- `03_DLW calculations_depleted_adjTP`  
  DLW calculation using oxygen-depleted water and adjusted timepoints. Oxygen isotope calculations are based on enrichment over time rather than isotope elimination.

- `03_DLW calculations_depleted_adjTP.wo3h`  
  DLW calculation using oxygen-depleted water, adjusted timepoints, and excluding the ~ 3 h sample.

- `03_DLW calculations_depleted_adjTP_3points`  
  DLW calculation using oxygen-depleted water and only three timepoints: ~ 5 h, 7 h, and 168 h.

- `03_DLW calculations_depleted_adjTP_17O`  
  DLW calculation using oxygen-depleted water, adjusted timepoints, and 17O measurements.

- `03_DLW calculations_depleted_adjTP-17O.wo3h`  
  DLW calculation using oxygen-depleted water and 17O measurements, excluding the ~ 3 h sample.

- `03_DLW calculations_depleted_adjTP_17O_3points`  
  DLW calculation using oxygen-depleted water, 17O measurements, and only three timepoints: ~ 5 h, 7 h, and 168 h.

## Input data

The input data must follow the instructions provided in the `input_data.xlsx` file. This Excel workbook contains a template of the input dataset used for the calculations.

Each additional column represents data for a given subject. Values entered as `NA` should remain missing. Values entered as `0` must be replaced with the actual parameter values or measurements. Date and time values are shown in the expected input format.

Each Excel sheet displays a data input template that matches the argument `sheet` for the input dataframe called `data`, which is used by the scripts to process the corresponding calculations.

## Output files

The path where output files should be saved must be specified in the scripts using:

```r
setwd("out_dir")
```

The output files include:

1. An Excel workbook containing:
   - DLW calculation results
   - DLW quality-check parameters
   - DLW quality-check flags
2. Linear regression plots showing isotope depletion/enrichment over time based on the measurements.

Output file names can be edited, but they are set by default to automatically match the calculation type used in each script.

## Variables calculated in the results sheet

- `TBWd (kg)`: Total body water estimated from the deuterium dilution space; `d` = deuterium / 2H-derived estimate.
- `TBWo (kg)`: Total body water estimated from the oxygen isotope dilution space; `o` = oxygen-derived estimate, usually 18O-derived.
- `TBW avg (kg)`: Average total body water, calculated by averaging the deuterium-derived and oxygen-derived TBW estimates; reported in kilograms.
- `TBW avg (mol)`: Average total body water converted from kilograms to moles of water.
- `rCO2 (mol/d)`: Rate of carbon dioxide production per day; reported in moles CO2 per day.
- `rCO2 (L/d)`: Rate of carbon dioxide production per day; reported as liters CO2 per day.
- `TEE (kcal/d)`: Total energy expenditure per day; reported in kilocalories per day.
- `TEE (MJ/d)`: Total energy expenditure per day; reported in megajoules per day.
- `TBW avg (kg) [Speakman 2021]`: Average total body water in kilograms calculated using the standardized Speakman 2021 DLW calculation approach.
- `TBW avg (mol) [Speakman 2021]`: Average total body water in moles calculated using the Speakman 2021 approach.
- `rCO2 (L/d) [Speakman 2021]`: Daily CO2 production in liters per day calculated using the Speakman 2021 equation/standardized DLW method.
- `TEE (MJ/d) [Speakman 2021]`: Total energy expenditure in megajoules per day derived from the Speakman 2021 rCO2 calculation.
- `TEE (kcal/d) [Speakman 2021]`: Total energy expenditure in kilocalories per day derived from the Speakman 2021 rCO2 calculation.
- `TBW avg (kg) [Plateau method]`: Average total body water in kilograms calculated using plateau enrichment values after isotope equilibration.
- `TBW avg (mol) [Plateau method]`: Plateau-method average total body water converted to moles.
- `rCO2 (L/d) [Plateau method]`: Daily CO2 production in liters per day calculated using TBW/isotope spaces derived by the plateau method.
- `TEE (MJ/d) [Plateau method]`: Total energy expenditure in megajoules per day based on plateau-method rCO2.
- `TEE (kcal/d) [Plateau method]`: Total energy expenditure in kilocalories per day based on plateau-method rCO2.
- `TBW avg (kg) [Speakman 2021, Plateau method]`: Average total body water in kilograms calculated using plateau-derived isotope dilution values together with the Speakman 2021 calculation framework.
- `TBW avg (mol) [Speakman 2021, Plateau method]`: Same as above, but converted to moles of water.
- `rCO2 (L/d) [Speakman 2021, Plateau method]`: Daily CO2 production in liters per day calculated using both the Speakman 2021 equation and plateau-method isotope dilution estimates.
- `TEE (MJ/d) [Speakman 2021, Plateau method]`: Total energy expenditure in megajoules per day based on the combined Speakman 2021 + plateau-method calculation.
- `TEE (kcal/d) [Speakman 2021, Plateau method]`: Total energy expenditure in kilocalories per day based on the combined Speakman 2021 + plateau-method calculation.
- `FFM (kg)`: Fat-free mass; body mass excluding fat, typically estimated from TBW using an assumed hydration fraction of fat-free mass.
- `FFM (kg) [Speakman 2021]`: Fat-free mass estimated from the Speakman 2021-derived TBW value.
- `Fat (kg)`: Fat mass in kilograms; usually calculated as body weight minus FFM.
- `Fat (kg) [Speakman 2021]`: Fat mass calculated from Speakman 2021-derived FFM.
- `Body fat (%)`: Percentage of total body weight represented by fat mass.
- `Body fat (%) [Speakman 2021]`: Body fat percentage calculated using Speakman 2021-derived FFM/fat mass.
- `FFM (kg) [Plateau method]`: Fat-free mass estimated from plateau-method TBW.
- `FFM (kg) [Speakman 2021, Plateau method]`: Fat-free mass estimated from TBW calculated using both the Speakman 2021 framework and plateau method.
- `Fat (kg) [Plateau method]`: Fat mass calculated from plateau-method FFM.
- `Fat (kg) [Speakman 2021, Plateau method]`: Fat mass calculated from FFM derived using the combined Speakman 2021 + plateau method.
- `Body fat (%) [Plateau method]`: Body fat percentage calculated from plateau-method fat mass.
- `Body fat (%) [Speakman 2021, Plateau method]`: Body fat percentage calculated from fat mass derived using the combined Speakman 2021 + plateau method.

## Quality-control variables

The following variables are calculated in the quality-check parameter sheet and flagged as `Passed` or `Failed` in the quality-check flag sheet:

- `R2 check`: Checks the goodness of fit of the isotope elimination/enrichment curves.
- `Nd/No check`: Checks whether the ratio between the deuterium dilution space (`Nd`) and oxygen dilution space (`No`) is within the expected physiological range. This is used to identify possible problems with isotope dosing, sampling, enrichment measurement, or dilution-space calculation.
- `Nd/No [Plateau method] check`: Same as the `Nd/No check`, but calculated using dilution spaces derived from the plateau method.
- `ko/kd`: Ratio between the oxygen elimination rate constant (`ko`) and the deuterium elimination rate constant (`kd`).
- `ko/kd check`: Checks whether the `ko/kd` ratio is within the expected range for valid DLW measurements.
- `xs2-H last day`: Excess deuterium enrichment on the final sampling day.
- `xs18/17-O last day`: Excess oxygen enrichment on the final sampling day.
- `2-H intraday check`: Checks the agreement between same-day or closely spaced post-dose deuterium enrichment measurements.
- `18/17-O intraday check`: Checks the agreement between same-day or closely spaced post-dose oxygen enrichment measurements.

## References

- INTERNATIONAL ATOMIC ENERGY AGENCY. *Assessment of Body Composition and Total Energy Expenditure in Humans Using Stable Isotope Techniques*. IAEA, Vienna, 2009.
- Speakman, John R., Yosuke Yamada, Hiroyuki Sagayama, et al. 2021. “A Standard Calculation Methodology for Human Doubly Labeled Water Studies.” *Cell Reports Medicine* 2 (2): 100203. https://doi.org/10.1016/j.xcrm.2021.100203
