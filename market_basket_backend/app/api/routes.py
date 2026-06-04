from flask import Blueprint, request, jsonify, current_app
import os
from werkzeug.utils import secure_filename
from app.models.database import get_collection
from app.models.analysis import AnalysisResult, AssociationRule
from app.services.ml_service import MarketBasketAnalysisService
from datetime import datetime
import uuid

api_bp = Blueprint('api', __name__)

# Initialize ML service
ml_service = MarketBasketAnalysisService()

# Allowed file extensions
ALLOWED_EXTENSIONS = {'csv', 'xlsx', 'xls'}

def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

@api_bp.route('/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({'status': 'healthy', 'timestamp': datetime.utcnow().isoformat()})

@api_bp.route('/upload', methods=['POST'])
def upload_file():
    """Upload and analyze CSV file"""
    try:
        # Check if file is present
        if 'file' not in request.files:
            return jsonify({'error': 'No file provided'}), 400
        
        file = request.files['file']
        if file.filename == '':
            return jsonify({'error': 'No file selected'}), 400
        
        if not allowed_file(file.filename):
            return jsonify({'error': 'Invalid file type. Only CSV, XLSX, XLS files are allowed'}), 400
        
        # Get parameters
        min_support = float(request.form.get('min_support', 0.01))
        min_confidence = float(request.form.get('min_confidence', 0.5))
        max_rules = int(request.form.get('max_rules', 100))
        
        # Save file
        filename = secure_filename(file.filename)
        timestamp = datetime.utcnow().strftime('%Y%m%d_%H%M%S')
        unique_filename = f"{timestamp}_{filename}"
        file_path = os.path.join(current_app.config['UPLOAD_FOLDER'], unique_filename)
        
        # Create upload directory if it doesn't exist
        os.makedirs(current_app.config['UPLOAD_FOLDER'], exist_ok=True)
        file.save(file_path)
        
        # Create analysis result
        analysis = AnalysisResult(file_name=filename, user_id="default")
        
        try:
            # Perform analysis
            result = ml_service.analyze_csv_file(file_path, min_support, min_confidence, max_rules)
            
            # Update analysis with results
            analysis.set_metrics(
                total_transactions=result['total_transactions'],
                unique_items=result['unique_items'],
                processing_time=result['metrics']['processing_time'],
                algorithm=result['metrics']['algorithm'],
                min_support=min_support,
                min_confidence=min_confidence
            )
            
            # Add rules
            for rule_data in result['rules']:
                rule = AssociationRule(
                    antecedents=rule_data['antecedents'],
                    consequents=rule_data['consequents'],
                    support=rule_data['support'],
                    confidence=rule_data['confidence'],
                    lift=rule_data['lift']
                )
                analysis.add_rule(rule)
            
            # Save to database
            collection = get_collection('analyses')
            analysis_dict = analysis.to_dict()
            result = collection.insert_one(analysis_dict)
            
            # Update the analysis dict with the MongoDB _id
            analysis_dict['_id'] = str(result.inserted_id)
            
            # Clean up file
            os.remove(file_path)
            
            return jsonify(analysis_dict), 200
            
        except Exception as e:
            # Update analysis status to failed
            analysis.status = "failed"
            analysis.metrics = {'error': str(e)}
            
            # Save failed analysis
            collection = get_collection('analyses')
            analysis_dict = analysis.to_dict()
            result = collection.insert_one(analysis_dict)
            analysis_dict['_id'] = str(result.inserted_id)
            
            # Clean up file
            if os.path.exists(file_path):
                os.remove(file_path)
            
            return jsonify({'error': f'Analysis failed: {str(e)}'}), 500
    
    except Exception as e:
        return jsonify({'error': f'Upload failed: {str(e)}'}), 500

@api_bp.route('/analyze', methods=['POST'])
def analyze_data():
    """Analyze transaction data (alternative endpoint)"""
    try:
        data = request.get_json()
        
        if not data or 'transactions' not in data:
            return jsonify({'error': 'No transaction data provided'}), 400
        
        transactions = data['transactions']
        min_support = data.get('min_support', 0.01)
        min_confidence = data.get('min_confidence', 0.5)
        max_rules = data.get('max_rules', 100)
        
        # Perform analysis
        result = ml_service.analyze_transactions(transactions, min_support, min_confidence, max_rules)
        
        return jsonify(result), 200
        
    except Exception as e:
        return jsonify({'error': f'Analysis failed: {str(e)}'}), 500

@api_bp.route('/results/<analysis_id>', methods=['GET'])
def get_analysis_result(analysis_id):
    """Get specific analysis result"""
    try:
        collection = get_collection('analyses')
        analysis = collection.find_one({'id': analysis_id})
        
        if not analysis:
            return jsonify({'error': 'Analysis not found'}), 404
        
        # Convert ObjectId to string
        analysis['_id'] = str(analysis['_id'])
        
        return jsonify(analysis), 200
        
    except Exception as e:
        return jsonify({'error': f'Failed to fetch analysis: {str(e)}'}), 500

@api_bp.route('/results/<analysis_id>/top-rules', methods=['GET'])
def get_top_rules(analysis_id):
    """Get top association rules for an analysis"""
    try:
        collection = get_collection('analyses')
        analysis = collection.find_one({'id': analysis_id})
        
        if not analysis:
            return jsonify({'error': 'Analysis not found'}), 404
        
        limit = request.args.get('limit', 10, type=int)
        rules = analysis.get('rules', [])
        top_rules = sorted(rules, key=lambda x: x['confidence'], reverse=True)[:limit]
        
        return jsonify(top_rules), 200
        
    except Exception as e:
        return jsonify({'error': f'Failed to fetch top rules: {str(e)}'}), 500

@api_bp.route('/history', methods=['GET'])
def get_analysis_history():
    """Get analysis history"""
    try:
        collection = get_collection('analyses')
        user_id = request.args.get('user_id', 'default')
        
        # Get analyses for user, sorted by creation date
        analyses = list(collection.find({'user_id': user_id}).sort('created_at', -1))
        
        # Convert ObjectId to string
        for analysis in analyses:
            analysis['_id'] = str(analysis['_id'])
        
        return jsonify(analyses), 200
        
    except Exception as e:
        return jsonify({'error': f'Failed to fetch history: {str(e)}'}), 500

@api_bp.route('/analytics/overview', methods=['GET'])
def get_analytics_overview():
    """Get analytics overview"""
    try:
        collection = get_collection('analyses')
        user_id = request.args.get('user_id', 'default')
        
        # Get all analyses for user
        analyses = list(collection.find({'user_id': user_id}))
        
        # Generate overview
        overview = ml_service.get_analytics_overview(analyses)
        
        return jsonify(overview), 200
        
    except Exception as e:
        return jsonify({'error': f'Failed to fetch analytics overview: {str(e)}'}), 500

@api_bp.route('/analytics/charts', methods=['GET'])
def get_analytics_charts():
    """Get data for analytics charts"""
    try:
        collection = get_collection('analyses')
        user_id = request.args.get('user_id', 'default')
        
        # Get analyses for user
        analyses = list(collection.find({'user_id': user_id}).sort('created_at', 1))
        
        # Prepare chart data
        chart_data = {
            'analyses_over_time': [],
            'rules_distribution': [],
            'confidence_distribution': []
        }
        
        for analysis in analyses:
            # Analyses over time
            chart_data['analyses_over_time'].append({
                'date': analysis['created_at'].strftime('%Y-%m-%d'),
                'count': 1
            })
            
            # Rules distribution
            chart_data['rules_distribution'].append({
                'analysis_id': analysis['id'],
                'rules_count': len(analysis.get('rules', []))
            })
            
            # Confidence distribution
            for rule in analysis.get('rules', []):
                chart_data['confidence_distribution'].append({
                    'confidence': rule['confidence'],
                    'lift': rule['lift']
                })
        
        return jsonify(chart_data), 200
        
    except Exception as e:
        return jsonify({'error': f'Failed to fetch chart data: {str(e)}'}), 500
