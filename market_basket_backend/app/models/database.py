from pymongo import MongoClient
from datetime import datetime
import os

client = None
db = None

def init_db(app):
    global client, db
    try:
        client = MongoClient(app.config['MONGO_URI'], serverSelectionTimeoutMS=5000)
        # Test the connection
        client.admin.command('ping')
        db = client.get_default_database()
        
        # Create indexes for better performance
        try:
            db.analyses.create_index("created_at")
            db.analyses.create_index("user_id")
            db.transactions.create_index("analysis_id")
            db.transactions.create_index("customer_id")
        except Exception as e:
            print(f"Warning: Could not create indexes: {e}")
        
        print("✅ MongoDB connected successfully")
    except Exception as e:
        print(f"⚠️ MongoDB connection failed: {e}")
        print("🔄 Running in demo mode without database")
        # Create a mock database for demo purposes
        db = None

def get_db():
    return db

def get_collection(collection_name):
    if db is None:
        # Return a mock collection for demo mode
        return MockCollection()
    return db[collection_name]

class MockCollection:
    """Mock collection for demo mode when MongoDB is not available"""
    def __init__(self):
        self.data = []
    
    def insert_one(self, document):
        document['_id'] = f"mock_{len(self.data)}"
        self.data.append(document)
        return type('Result', (), {'inserted_id': document['_id']})()
    
    def find_one(self, query):
        for doc in self.data:
            if all(doc.get(k) == v for k, v in query.items()):
                return doc
        return None
    
    def find(self, query=None):
        if query is None:
            return self.data
        result = []
        for doc in self.data:
            if all(doc.get(k) == v for k, v in query.items()):
                result.append(doc)
        return result
    
    def create_index(self, field):
        pass  # Mock method
