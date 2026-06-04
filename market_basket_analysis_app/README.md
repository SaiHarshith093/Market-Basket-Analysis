# Market Basket Analysis App

A comprehensive Flutter mobile application for Market Basket Analysis, designed to help retail store owners understand customer purchasing patterns and improve sales strategies.

## Features

### 📊 **Analytics Dashboard**
- Real-time analytics overview
- Interactive charts and visualizations
- Key performance metrics
- Top association rules display

### 📁 **File Upload & Processing**
- CSV file upload with validation
- Support for multiple file formats (CSV, XLSX, XLS)
- Real-time processing status
- File size and format validation

### 🔍 **Market Basket Analysis**
- Apriori algorithm implementation
- Association rule generation
- Support, Confidence, and Lift metrics
- Human-readable rule descriptions

### 📈 **Data Visualization**
- Interactive charts using FL Chart
- Analysis trends over time
- Rules distribution charts
- Confidence vs Lift scatter plots

### 📱 **Modern UI/UX**
- Material Design 3
- Responsive layout
- Dark/Light theme support
- Intuitive navigation

## Screenshots

The app features a clean, modern interface with:
- **Home Screen**: Analytics overview with quick actions
- **Upload Screen**: File selection and upload interface
- **Analytics Screen**: Detailed charts and metrics
- **History Screen**: Past analysis results
- **Analysis Detail Screen**: Detailed view of specific analyses

## Installation

### Prerequisites
- Flutter SDK (3.4.4 or higher)
- Dart SDK
- Android Studio / VS Code
- MongoDB (for backend)

### Setup

1. **Clone the repository**
```bash
git clone <repository-url>
cd market_basket_analysis_app
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate model files**
```bash
flutter packages pub run build_runner build
```

4. **Run the app**
```bash
flutter run
```

## Project Structure

```
lib/
├── constants/          # App constants and configuration
├── models/            # Data models with JSON serialization
├── services/          # API and data services
├── screens/           # UI screens
├── widgets/           # Reusable UI components
└── utils/             # Utility functions
```

## Key Components

### Data Models
- `Transaction`: Represents individual transactions
- `AssociationRule`: Association rules with metrics
- `AnalysisResult`: Complete analysis results
- `User`: User profile information

### Services
- `ApiService`: Handles API communication
- `DataService`: Local data storage
- `AppState`: State management with Provider

### Screens
- `HomeScreen`: Main dashboard
- `UploadScreen`: File upload interface
- `AnalyticsScreen`: Charts and visualizations
- `HistoryScreen`: Analysis history
- `AnalysisDetailScreen`: Detailed analysis view

## API Integration

The app communicates with a Flask backend API:

- **Base URL**: `http://localhost:5000/api`
- **Endpoints**:
  - `POST /upload` - Upload and analyze files
  - `GET /history` - Get analysis history
  - `GET /results/<id>` - Get specific analysis
  - `GET /analytics/overview` - Get analytics overview

## Configuration

Update the API base URL in `lib/constants/app_constants.dart`:

```dart
static const String baseUrl = 'http://your-api-url:5000/api';
```

## Dependencies

- `http`: HTTP client for API calls
- `file_picker`: File selection
- `provider`: State management
- `fl_chart`: Charts and visualizations
- `shared_preferences`: Local storage
- `dio`: Advanced HTTP client
- `json_annotation`: JSON serialization

## Usage

1. **Upload Data**: Select a CSV file with transaction data
2. **View Analysis**: See association rules and metrics
3. **Explore Analytics**: Use charts to understand patterns
4. **Review History**: Access past analyses

## CSV Format

Expected CSV format for transaction data:
```csv
transaction_id,customer_id,items
1,CUST001,"Bread,Milk,Butter"
2,CUST002,"Milk,Eggs"
3,CUST003,"Bread,Butter,Jam"
```

## Team Members

- **23BQ1A05A5** - Flutter Development & UI/UX
- **23BQ1A05A0** - Backend Development & ML Algorithms
- **23BQ1A05A9** - Data Analysis & Visualization

## Technical Specifications

- **Framework**: Flutter 3.4.4+
- **Language**: Dart
- **State Management**: Provider
- **Backend**: Flask (Python)
- **Database**: MongoDB
- **ML Library**: mlxtend (Apriori algorithm)

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is developed for academic purposes as part of the course requirements.

## Support

For issues and questions, please contact the development team or create an issue in the repository.