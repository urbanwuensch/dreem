<img src="top right corner logo.png" width="100" height="auto" align="right"/>

# modeloverview

Compare all fitted models of a dataset in one table.

## Syntax

`overview = modeloverview(data)`

## Description

`modeloverview` collects the fit statistics of every PARAFAC or PCA model in `data.models` into a table with one row per model. It gathers the evidence used to choose the number of components (explained variance, core consistency, share of unconverged starts and the split-half validation status) and the settings each model was fitted with.

The table is the same as the `PARAFAC model overview` / `PCA model overview` sheet written by [`exportresults`](exportresults.html), without the column `selected for export`. Use it to compare models in the command window or in a script, or save it with `writetable`, for example for the supplement of a paper.

> ***Note:*** The table contains statistics, not the models themselves. Look at the loadings, residuals and leverages too (e.g. with [`viewmodels`](viewmodels.html) and [`viewdmr`](viewdmr.html)) before deciding on a number of components.

> ***Note:*** A model is only validated if `status` is `validated`. This is set by [`fitparafac`](fitparafac.html) with the `"fitsplits"` option after [`splitdataset`](splitdataset.html). Removing samples or wavelengths deletes all models, so their statistics have to be produced again.

## Examples

1. Show the fit statistics of all models:
`tbx.modeloverview(samples)`

2. Save them as a csv file:
`writetable(tbx.modeloverview(samples),"modeloverview.csv")`

3. Find the models that passed split-half validation:
`ov = tbx.modeloverview(samples);`
`ov.f(ov.status=="validated")`

## Input arguments

<details open>
<summary><b>`data` - dataset with models</b></summary>
<i>drEEMdataset</i>
        
A dataset of the class `drEEMdataset` that passes the validation function `tbx.validatedataset(data)`. If no model has been fitted, `overview` is an empty table.

</details>

## Output arguments

<details open>
<summary><b>`overview` - fit statistics, one row per model</b></summary>
<i>table</i>
        
| Column | Content |
|---|---|
| `f` | number of components (the index in `data.models`) |
| `status` | split-half validation: `validated`, `not validated` or `not yet validated`; PCA: `Model fitted` |
| `percentExplained` | variance explained by the model (%) |
| `error` | sum of squared residuals of the best start |
| `core` | core consistency (%); `NaN` for PCA |
| `percentUnconverged` | share of starts that reached `maxIteration` (%); `0` for PCA |
| `initialization` | how the starts were initialized |
| `starts` | number of starts |
| `convergence` | convergence criterion |
| `constraints` | constraints applied to the loadings |
| `toolbox` | engine used for the fit (`parafac3w`, `nway`; PCA: MATLAB SVD) |
| `modelName` | `PARAFAC` or `PCA` |

Text columns are strings. Scores, loadings, leverages, residuals and component contributions are not included; they are in `data.models(f)`.

</details>