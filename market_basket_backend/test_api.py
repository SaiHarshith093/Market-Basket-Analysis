#!/usr/bin/env python3
"""
Test script for Market Basket Analysis API
Run this to test the API endpoints
"""

import requests
import json
import os

# API base URL
BASE_URL = "http://localhost:5000/api"

def test_health_check():
    """Test health check endpoint"""
    print("🔍 Testing health check...")
    try:
        response = requests.get(f"{BASE_URL}/health")
        if response.status_code == 200:
            print("✅ Health check passed")
            print(f"   Response: {response.json()}")
        else:
            print(f"❌ Health check failed: {response.status_code}")
    except Exception as e:
        print(f"❌ Health check error: {e}")

def test_analytics_overview():
    """Test analytics overview endpoint"""
    print("\n📊 Testing analytics overview...")
    try:
        response = requests.get(f"{BASE_URL}/analytics/overview")
        if response.status_code == 200:
            print("✅ Analytics overview passed")
            print(f"   Response: {response.json()}")
        else:
            print(f"❌ Analytics overview failed: {response.status_code}")
    except Exception as e:
        print(f"❌ Analytics overview error: {e}")

def test_file_upload():
    """Test file upload endpoint"""
    print("\n📁 Testing file upload...")
    try:
        # Check if sample file exists
        sample_file = "data/sample_transactions.csv"
        if not os.path.exists(sample_file):
            print(f"❌ Sample file not found: {sample_file}")
            return
        
        # Upload sample file
        with open(sample_file, 'rb') as f:
            files = {'file': f}
            data = {
                'min_support': 0.1,
                'min_confidence': 0.5,
                'max_rules': 10
            }
            response = requests.post(f"{BASE_URL}/upload", files=files, data=data)
        
        if response.status_code == 200:
            print("✅ File upload passed")
            result = response.json()
            print(f"   Analysis ID: {result.get('id')}")
            print(f"   Rules found: {len(result.get('rules', []))}")
            print(f"   Transactions: {result.get('total_transactions')}")
        else:
            print(f"❌ File upload failed: {response.status_code}")
            print(f"   Error: {response.text}")
    except Exception as e:
        print(f"❌ File upload error: {e}")

def test_history():
    """Test history endpoint"""
    print("\n📚 Testing history...")
    try:
        response = requests.get(f"{BASE_URL}/history")
        if response.status_code == 200:
            print("✅ History passed")
            analyses = response.json()
            print(f"   Found {len(analyses)} analyses")
        else:
            print(f"❌ History failed: {response.status_code}")
    except Exception as e:
        print(f"❌ History error: {e}")

def main():
    """Run all tests"""
    print("🧪 Market Basket Analysis API Test Suite")
    print("=" * 50)
    
    # Run tests
    test_health_check()
    test_analytics_overview()
    test_file_upload()
    test_history()
    
    print("\n" + "=" * 50)
    print("🏁 Test suite completed!")

if __name__ == '__main__':
    main()
