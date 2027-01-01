# Healthcare Provider Fraud Triage

A data science project that uses healthcare claims data, SQL-based feature engineering, and machine learning to prioritise healthcare providers for fraud investigation.

## 1. Project Overview

The objective of this project is to identify potentially fraudulent healthcare providers and prioritise them for investigation using historical healthcare claims data.

Rather than treating fraud detection as a simple classification problem, this project focuses on **risk-based triage**: identifying the providers that should receive attention first when investigation resources are limited.

The project compares machine learning models against a Biggest Billers baseline to evaluate whether provider-level claim behaviour adds useful information beyond reimbursement volume.

## 2. Dataset

**Source:** [Healthcare Provider Fraud Detection Analysis – Kaggle](https://www.kaggle.com/datasets/rohitrox/healthcare-provider-fraud-detection-analysis)

The project uses four labelled training CSV files:

| File | Description |
|---|---|
| `Train-1542865627584.csv` | Provider-level fraud labels |
| `Train_Beneficiarydata-1542865627584.csv` | Beneficiary information |
| `Train_Inpatientdata-1542865627584.csv` | Inpatient healthcare claims |
| `Train_Outpatientdata-1542865627584.csv` | Outpatient healthcare claims |

The dataset also contains test files, which are not mixed with the labelled training data.

### Dataset structure

- 5,410 healthcare providers
- 138,556 beneficiaries
- 40,474 inpatient claims
- 517,737 outpatient claims
- 558,211 combined claims

The target variable, `PotentialFraud`, is defined at the provider level.

## 3. Data Processing and SQL Pipeline

DuckDB is used as the central data processing engine.

The SQL pipeline handles:

1. Loading the original CSV datasets.
2. Combining inpatient and outpatient claims.
3. Enriching claims with beneficiary information.
4. Aggregating claims into provider-level summaries.
5. Engineering the final provider-level modelling dataset.

The pipeline is organised into four SQL scripts and executed through `run_pipeline.py`.

```bash
python run_pipeline.py
```

The final modelling dataset is stored in DuckDB as `model_dataset`.

The notebook reads this dataset directly rather than rebuilding the SQL transformations in Python.

## 4. Feature Engineering

The final modelling dataset contains **5,410 providers and 19 columns**, including 14 modelling features.

The engineered features cover two broad categories:

### Provider size features

- Total number of claims
- Total reimbursement
- Maximum claim amount
- Number of physicians

### Provider behaviour features

- Average claim amount
- Average inpatient claim amount
- Average outpatient claim amount
- Inpatient claim share
- Claims per beneficiary
- Claims per physician
- Same-day repeat rate
- Average beneficiary age
- Average chronic condition count
- Average claim duration

Skewed numerical features are log-transformed before model training.

Two feature sets are evaluated:

- **Size + behaviour:** all 14 features.
- **Behaviour only:** 10 behaviour-related features.

## 5. Exploratory Data Analysis

The provider-level target distribution is:

| Provider label | Count |
|---|---:|
| Non-fraud | 4,904 |
| Potential fraud | 506 |
| Total | 5,410 |

Potentially fraudulent providers account for approximately **9.35% of providers**.

Despite representing a relatively small proportion of providers, they account for approximately **53.13% of total reimbursement** in the dataset.

### Reimbursement concentration

The reimbursement analysis shows that:

- 1,014 providers, representing approximately 18.74% of providers, account for 80.02% of total reimbursement.

This concentration motivates the comparison between machine learning-based risk ranking and a Biggest Billers baseline.

## 6. Machine Learning Models

Two classification algorithms are evaluated:

- Logistic Regression
- Random Forest

The models are evaluated using two feature sets:

1. Size + behaviour
2. Behaviour only

A Biggest Billers baseline is also included. It ranks providers by total reimbursement rather than using machine learning.

### Evaluation metrics

- ROC-AUC
- PR-AUC
- Precision
- Recall
- Lift
- Reimbursement captured

Stratified five-fold cross-validation is used for model evaluation.

## 7. Model Evaluation Results

The saved notebook results show the following PR-AUC values:

| Model | PR-AUC |
|---|---:|
| Logistic Regression — size + behaviour | 0.6846 |
| Random Forest — size + behaviour | 0.6650 |
| Logistic Regression — behaviour only | 0.4823 |
| Random Forest — behaviour only | 0.5599 |
| Biggest Billers baseline | 0.6857 |

The Biggest Billers baseline performs slightly better than Logistic Regression on PR-AUC. However, model performance should also be evaluated in the context of how many fraud-labelled providers can be identified within a limited review capacity.

### Top-k fraud triage

The following results compare the number of fraud-labelled providers captured when reviewing the highest-ranked providers.

| Review capacity | Logistic Regression | Biggest Billers |
|---|---:|---:|
| Top 5% (271 providers) | 207 | 207 |
| Top 10% (541 providers) | 331 | 328 |
| Top 20% (1,082 providers) | 444 | 431 |

The Logistic Regression model provides a small improvement over the billing baseline at the 10% and 20% review thresholds.

### Five-seed stability analysis

| Review capacity | Model: mean ± std | Biggest Billers |
|---|---:|---:|
| Top 5% | 205.8 ± 2.0 | 207 |
| Top 10% | 329.2 ± 1.3 | 328 |
| Top 20% | 443.0 ± 2.1 | 431 |

These results indicate that the model's top-20% triage performance is relatively stable across the evaluated random seeds.

## 8. Low-Volume Provider Handling

Providers with 10 or fewer claims are flagged as low-volume providers.

This rule helps identify cases where a small number of claims may produce misleadingly high risk scores.

The low-volume flag is retained in the dashboard dataset, and low-volume providers are excluded from the top-20 review list.

This is a review-prioritisation rule, not a determination that a provider is fraudulent or non-fraudulent.

## 9. Provider Case Studies

Four providers are examined to understand how the model behaves in different situations:

| Provider | Case study |
|---|---|
| PRV52019 | Large, fraud-labelled provider ranked highly |
| PRV53394 | Large, unlabelled provider flagged as a review candidate |
| PRV55895 | Very low-volume, fraud-labelled provider |
| PRV57080 | Single-claim provider with unusually high reimbursement |

These examples demonstrate why model scores should be interpreted alongside claim volume and provider-level context.

A high risk score is an indication for further investigation, not proof of fraud.

## 10. Dashboard Outputs

The notebook generates two CSV files for downstream dashboard use:

- `dashboard_data.csv` — provider-level risk scores, ranks, features, and low-volume flags.
- `top20_review_list.csv` — the highest-ranked providers after excluding low-volume providers.

These outputs can be used to build an interactive fraud-risk monitoring dashboard.

## 11. Technology Stack

- **Python** — data analysis and machine learning
- **DuckDB** — SQL-based data processing and feature engineering
- **Pandas** — data manipulation
- **NumPy** — numerical operations
- **Scikit-learn** — Logistic Regression, Random Forest, and model evaluation
- **Matplotlib / Seaborn** — exploratory data analysis and visualisation
- **Jupyter Notebook** — analysis and documentation

## 12. Repository Structure

```text
fraud-triage/
│
├── data/
│   └── Original training CSV files
│
├── sql/
│   ├── 01_load_data.sql
│   ├── 02_claims_and_enrichment.sql
│   ├── 03_provider_features.sql
│   └── 04_model_dataset.sql
│
├── notebooks/
│   └── fraud_triage.ipynb
│
├── dashboard/
│   ├── dashboard_data.csv
│   └── top20_review_list.csv
│
├── run_pipeline.py
├── requirements.txt
├── .gitignore
└── README.md
```

## 13. Setup and Execution

### Clone the repository

```bash
git clone <repository-url>
cd fraud-triage
```

### Create and activate a virtual environment

```bash
python -m venv .venv
source .venv/bin/activate
```

### Install dependencies

```bash
pip install -r requirements.txt
```

### Prepare the dataset

Download the training CSV files from the Kaggle dataset and place them in the `data/` directory.

### Execute the SQL pipeline

```bash
python run_pipeline.py
```

### Run the analysis

Open `notebooks/fraud_triage.ipynb` in Jupyter Notebook or VS Code and run all cells.

## 14. Limitations

- The dataset contains historical claims and provider-level labels.
- A fraud label does not independently establish that fraud occurred.
- The model identifies statistical risk patterns, not confirmed fraudulent activity.
- Low-volume providers may produce unstable risk scores.
- The model's performance depends on the available training data and engineered features.
- Final investigation decisions require additional evidence and human review.

## 15. Conclusion

This project demonstrates an end-to-end healthcare provider fraud triage workflow combining SQL-based data engineering, exploratory analysis, feature engineering, and machine learning.

The results show that reimbursement volume is a strong indicator for prioritising providers. Adding provider-level behavioural features provides additional value, particularly when reviewing the top 20% of providers.

The final output is a ranked provider-level review list designed to support investigation prioritisation rather than automatically determine fraud.