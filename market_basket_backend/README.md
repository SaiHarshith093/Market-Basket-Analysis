# Market Basket Analysis Backend

A Flask-based REST API for performing Market Basket Analysis using machine learning algorithms.

## Features

- **File Upload**: Upload CSV files containing transaction data
- **Market Basket Analysis**: Uses Apriori algorithm to find association rules
- **MongoDB Integration**: Stores analysis results and transaction data
- **RESTful API**: Clean API endpoints for frontend integration
- **Real-time Processing**: Fast analysis with configurable parameters

## Installation

1. Install Python dependencies:
```bash
pip install -r requirements.txt
```

2. Install MongoDB (if not already installed):
- Download from https://www.mongodb.com/try/download/community
- Start MongoDB service

3. Set environment variables (optional):
```bash
export MONGO_URI=mongodb://localhost:27017/market_basket
export UPLOAD_FOLDER=uploads
export PORT=5000
```

## Running the Application

1. Start MongoDB service
2. Run the Flask application:
```bash
python app.py
```

The API will be available at `http://localhost:5000`

## API Endpoints

### Health Check
- `GET /api/health` - Check API status

### File Upload & Analysis
- `POST /api/upload` - Upload CSV file and perform analysis
- `POST /api/analyze` - Analyze transaction data directly

### Results
- `GET /api/results/<analysis_id>` - Get specific analysis result
- `GET /api/results/<analysis_id>/top-rules` - Get top association rules

### History & Analytics
- `GET /api/history` - Get analysis history
- `GET /api/analytics/overview` - Get analytics overview
- `GET /api/analytics/charts` - Get chart data

## CSV Format

The expected CSV format for transaction data:
```csv
transaction_id,customer_id,items
1,CUST001,"Bread,Milk,Butter"
2,CUST002,"Milk,Eggs"
3,CUST003,"Bread,Butter,Jam"
```

## Parameters

- `min_support`: Minimum support threshold (default: 0.01)
- `min_confidence`: Minimum confidence threshold (default: 0.5)
- `max_rules`: Maximum number of rules to return (default: 100)

## Sample Data

A sample CSV file is provided in `data/sample_transactions.csv` for testing.

## Team Members

- 23BQ1A05F0
- 23BQ1A05I3
- 23BQ1A05H8
