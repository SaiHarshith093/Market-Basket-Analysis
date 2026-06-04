from flask import Flask
from flask_cors import CORS
from app.api.routes import api_bp
from app.models.database import init_db
import os
from dotenv import load_dotenv

load_dotenv()

def create_app():
    app = Flask(__name__)
    CORS(app)
    
    # Configuration
    app.config['MONGO_URI'] = os.getenv('MONGO_URI', 'mongodb://localhost:27017/market_basket')
    app.config['UPLOAD_FOLDER'] = os.getenv('UPLOAD_FOLDER', 'uploads')
    app.config['MAX_CONTENT_LENGTH'] = 10 * 1024 * 1024  # 10MB max file size
    
    # Create upload directory if it doesn't exist
    os.makedirs(app.config['UPLOAD_FOLDER'], exist_ok=True)
    
    # Initialize database
    init_db(app)
    
    # Register blueprints
    app.register_blueprint(api_bp, url_prefix='/api')
    
    return app

if __name__ == '__main__':
    app = create_app()
    print("🚀 Starting Market Basket Analysis Backend Server...")
    print("=" * 50)
    print(f"📡 Server running on: http://0.0.0.0:5000")
    print(f"🔧 Debug mode: True")
    print(f"📊 API endpoints available at: http://0.0.0.0:5000/api")
    print("=" * 50)
    # On Windows, Werkzeug's reloader can trigger WinError 10038; disable reloader
    app.run(host='0.0.0.0', port=int(os.getenv('PORT', 5000)), debug=False, use_reloader=False)
