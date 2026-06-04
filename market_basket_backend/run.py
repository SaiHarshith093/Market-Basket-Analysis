#!/usr/bin/env python3
"""
Market Basket Analysis Backend Server
Run this script to start the Flask development server
"""

import os
import sys
from app import create_app

def main():
    """Main function to start the Flask application"""
    print("🚀 Starting Market Basket Analysis Backend Server...")
    print("=" * 50)
    
    # Create Flask app
    app = create_app()
    
    # Get configuration
    port = int(os.getenv('PORT', 5000))
    host = os.getenv('HOST', '0.0.0.0')
    debug = os.getenv('FLASK_ENV', 'development') == 'development'
    
    print(f"📡 Server running on: http://{host}:{port}")
    print(f"🔧 Debug mode: {debug}")
    print(f"📊 API endpoints available at: http://{host}:{port}/api")
    print("=" * 50)
    print("Press Ctrl+C to stop the server")
    print()
    
    try:
        # Run the Flask app
        app.run(host=host, port=port, debug=debug)
    except KeyboardInterrupt:
        print("\n🛑 Server stopped by user")
    except Exception as e:
        print(f"❌ Error starting server: {e}")
        sys.exit(1)

if __name__ == '__main__':
    main()
