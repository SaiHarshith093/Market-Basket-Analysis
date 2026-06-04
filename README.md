# Market Basket Analysis Using Apriori Algorithm

## 📌 Project Overview

Market Basket Analysis is a data mining technique used to discover relationships between items frequently purchased together. This project uses the Apriori Algorithm to identify association rules and generate valuable business insights from transaction data.

## 🎯 Problem Statement

Retail businesses often need to understand customer purchasing behavior to improve product placement, cross-selling strategies, and promotional campaigns. This project analyzes transaction data to identify frequently purchased item combinations and generates association rules.

## 🚀 Features

* Data Cleaning and Preprocessing
* Frequent Itemset Generation
* Association Rule Mining
* Calculation of Support, Confidence, and Lift
* Data Visualization
* Business Insights Generation

## 🛠️ Technologies Used

* Python
* Pandas
* NumPy
* Matplotlib
* Seaborn
* Mlxtend
* Jupyter Notebook

## 📂 Dataset

The dataset contains customer transaction records where each transaction consists of multiple purchased products.

Example:

| Transaction ID | Items Purchased            |
| -------------- | -------------------------- |
| 1              | Bread, Milk                |
| 2              | Bread, Diapers, Beer, Eggs |
| 3              | Milk, Diapers, Beer, Cola  |

## ⚙️ Methodology

### Step 1: Data Preprocessing

* Handle missing values
* Convert transactional data into basket format
* Apply one-hot encoding

### Step 2: Frequent Itemset Mining

* Apply Apriori Algorithm
* Generate frequent itemsets based on minimum support threshold

### Step 3: Association Rule Generation

* Calculate:

  * Support
  * Confidence
  * Lift
* Generate strong association rules

### Step 4: Visualization

* Frequent item distribution
* Support vs Confidence analysis
* Association rule insights

## 📊 Results

### Example Association Rules

| Rule           | Support | Confidence | Lift |
| -------------- | ------- | ---------- | ---- |
| Bread → Milk   | 0.35    | 0.72       | 1.85 |
| Diapers → Beer | 0.28    | 0.68       | 2.10 |
| Milk → Bread   | 0.35    | 0.65       | 1.85 |

### Key Insights

* Customers purchasing Bread often purchase Milk.
* Beer and Diapers show strong purchasing correlation.
* Product bundling opportunities can increase sales.

## 📷 Screenshots

### Dashboard

![Dashboard](screenshots/dashboard.png)

### Analysis Summary 

![Analysis Summary](screenshots/analysis-summary.png)

### Association Rules Output

![Association Rules](screenshots/association-rules.png)

### Analytics

![Analytics](screenshots/analytics.png)

## ▶️ How to Run the Project

### Clone Repository

```bash
git clone https://github.com/SaiHarshith093/Market-Basket-Analysis.git
```

### Navigate to Project Folder

```bash
cd Market-Basket-Analysis
```

### Install Dependencies

```bash
pip install -r requirements.txt
```

### Run the Notebook

```bash
jupyter notebook
```

Open the notebook and execute all cells.

## 📈 Applications

* Product Recommendation Systems
* Retail Analytics
* Inventory Management
* Cross-Selling Strategies
* Customer Behavior Analysis

## 🔮 Future Improvements

* FP-Growth Algorithm Implementation
* Interactive Dashboard using Streamlit
* Real-Time Recommendation Engine
* Larger Retail Datasets
* Advanced Visualization Techniques

## 👨‍💻 Author

Sai Harshith Myla

GitHub: https://github.com/SaiHarshith093

## ⭐ Acknowledgements

This project was developed as part of a Data Mining and Machine Learning learning initiative to understand association rule mining and retail analytics.
