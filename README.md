# University-Projects

This repository documents my learning process in Actuarial Science through various university projects and exercises. It is a space to track my progress and understanding of key concepts.

## Projects

### Machine learning

| Project | Course | Summary |
|---|---|---|
| [`aprendizaje-automatico-regresion`](aprendizaje-automatico-regresion) | Aprendizaje Automático | ADA 1: exploratory analysis and linear regression models for the Boston housing data, plus regularization exercises. |
| [`aprendizaje-automatico-clasificacion`](aprendizaje-automatico-clasificacion) | Aprendizaje Automático | ADA 2 and ADA 3: logistic regression with cross-validation, random forests, boosting and SVM classification. |
| [`aprendizaje-automatico-proyecto-final`](aprendizaje-automatico-proyecto-final) | Aprendizaje Automático | Final project: credit default prediction (Bagging, Random Forest, XGBoost, radial SVM) with threshold calibration and stratified bootstrap. |

### Survival and multivariate analysis

| Project | Course | Summary |
|---|---|---|
| [`analisis-supervivencia`](analisis-supervivencia) | Análisis de Supervivencia | ADA 2 and Cox model exercises with the `uis`, `lung` and `turnover` datasets. |
| [`analisis-supervivencia-proyecto-final`](analisis-supervivencia-proyecto-final) | Análisis de Supervivencia | Final project: mortality modeling of advanced-age insureds using Kaplan-Meier, Collett selection, Cox model and residual diagnostics. |
| [`metodos-multivariados-unsupervised`](metodos-multivariados-unsupervised) | Métodos Multivariados | Exploratory multivariate analysis, principal components and hierarchical/non-hierarchical clustering. |
| [`metodos-multivariados-discriminante`](metodos-multivariados-discriminante) | Métodos Multivariados | ADA 4: discriminant analysis of an insurance portfolio, including the written report. |
| [`metodos-multivariados-proyecto-final`](metodos-multivariados-proyecto-final) | Métodos Multivariados | Final project: exploratory analysis and OLS, Ridge and Lasso regression with cross-validation to predict annual insurance premiums. |

### Actuarial and financial modeling

| Project | Course | Summary |
|---|---|---|
| [`calculo-no-vida-distribuciones`](calculo-no-vida-distribuciones) | Cálculo Actuarial de No Vida | ADA 2: compound distributions, Panjer recursion and simulation of aggregate losses. |
| [`calculo-no-vida-reservas`](calculo-no-vida-reservas) | Cálculo Actuarial de No Vida | ADA 3: claims analysis, loss distributions and reserve estimation. |
| [`pensiones-proyeccion-actuarial`](pensiones-proyeccion-actuarial) | Seguro Social y Pensiones Privadas | Actuarial valuation of pension liabilities, replacement matrices, deterministic projections and final actuarial report. |
| [`Credit Risk Analysis`](Credit%20Risk%20Analysis) | Credit risk | Statistical analysis of loan amounts by credit history. |
| [`Random Variables Simulation`](Random%20Variables%20Simulation) | Probability and simulation | Simulation of binomial, exponential, gamma and geometric variables, plus an investment simulation. |
| [`cetes_prediction`](cetes_prediction) | Financial modeling | Analysis and prediction of CETES interest rates. |
| [`getStockInfo`](getStockInfo) | Financial data | Command-line tool for retrieving stock information with `yfinance`. |

### Data management

| Project | Course | Summary |
|---|---|---|
| [`gestion-datos-mongodb`](gestion-datos-mongodb) | Gestión y Modelado de Datos | MongoDB exercises, JSON Schema validation, data cleaning and a music catalogue report. |

## Environment

- Python **3.14** (pinned in `.python-version`) with dependencies managed by [`uv`](https://docs.astral.sh/uv/).
- R 4.6 for the R scripts and R notebooks.
- Recreate the Python environment and register the notebook kernel with:

  ```bash
  uv sync
  uv run python -m ipykernel install --prefix .venv --name university-projects
  ```

- Some original course notebooks imported a private `mi_libreria` package. Small local compatibility modules are included in `calculo-no-vida-distribuciones` and `calculo-no-vida-reservas` so those notebooks can run without the private package.
- The MongoDB project needs connection credentials in `gestion-datos-mongodb/.env`; see `.env.example` in that folder.

## Notes

- Course labs taken directly from the professor's repository are intentionally **not** included as personal projects.
- Project folders include a `README.md` with their contents and any special requirements.
