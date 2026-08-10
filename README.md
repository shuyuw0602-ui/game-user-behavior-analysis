# Game User Behavior Analysis

## Project Overview
This project analyzes game user behavior using two datasets:
- **Cookie Cats** (90,189 players) — A/B test data from a real mobile game
- **Online Gaming Behavior** (40,034 players) — User engagement and churn data

The analysis covers retention analysis, A/B testing, funnel analysis, and churn prediction using machine learning.

## Tools & Technologies
- **Python** — Pandas, Matplotlib, Seaborn, Scikit-learn
- **SQL** — Snowflake
- - **Visualization** — Tableau ([Dashboard Link](https://public.tableau.com/app/profile/shuyu.wang8034/viz/GameUserBehaviorAnalysis/1?publish=yes))
  - ## Power BI Dashboard
![Power BI Dashboard](powerbi_dashboard.png)

## Project Structure
game_user_behavior_analysis/

├── notebooks/

│   ├── 01_EDA.ipynb

│   ├── 02_Retention_AB_Test.ipynb

│   ├── 03_Funnel_Analysis.ipynb

│   └── 04_Churn_Prediction.ipynb

├── sql/

│   └── analysis.sql

├── data/

│   ├── cookie_cats_clean.csv

│   └── online_gaming_behavior_dataset.csv

└── README.md

## Key Findings

### 1. Retention Analysis
- Day 1 retention: **44.5%**
- Day 7 retention: **18.6%**
- Most churn occurs within the first week after install

### 2. A/B Test Results
- Tested gate placement at level 30 vs level 40
- Day 7 retention: Gate 30 = **18.25%** vs Gate 40 = **17.42%**
- Z-test result: **p = 0.0011** (statistically significant)
- **Recommendation: Keep gate at level 30**

### 3. User Segmentation
| Segment | Users | Day 7 Retention |
|---|---|---|
| Casual (0-5 rounds) | 27.7% | 1.3% |
| Mid-core (6-50 rounds) | 47.8% | 9.2% |
| Hardcore (51+ rounds) | 24.5% | 53.3% |

### 4. Funnel Analysis
| Stage | Users | % of Total |
|---|---|---|
| All Users | 40,034 | 100% |
| Active (Sessions/week ≥ 2) | 36,087 | 90.1% |
| Engaged (Level ≥ 20) | 29,006 | 72.5% |
| Paying | 5,831 | 14.6% |

Biggest drop-off: Engaged → Paying (**79.9% drop-off**)

### 5. Churn Prediction Model
| Model | Accuracy | ROC-AUC |
|---|---|---|
| Logistic Regression | 87.5% | 0.905 |
| Random Forest | **94.6%** | **0.938** |

Top churn predictors:
1. SessionsPerWeek (0.449)
2. AvgSessionDurationMinutes (0.284)
3. PlayerLevel (0.058)

## Business Recommendations
1. **Keep gate at level 30** — statistically proven to improve 7-day retention
2. **Target Mid-core users** — largest segment (47.8%) but high churn risk, intervene at Day 5-6 with push notifications or rewards
3. **Optimize paying conversion** — 79.9% of engaged users never pay, improve in-app purchase prompts around level 20
4. **Monitor SessionsPerWeek and AvgSessionDuration** — strongest churn signals, trigger intervention when these metrics decline

## Data Sources
- Cookie Cats: [Kaggle](https://www.kaggle.com/datasets/mursideyarkin/mobile-games-ab-testing-cookie-cats)
- Gaming Behavior: [Kaggle](https://www.kaggle.com/datasets/rabieelkharoua/predict-online-gaming-behavior-dataset)
