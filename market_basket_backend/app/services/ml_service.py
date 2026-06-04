import pandas as pd
import numpy as np
from mlxtend.frequent_patterns import apriori, association_rules
from mlxtend.preprocessing import TransactionEncoder
from typing import List, Tuple, Dict, Any
import time

class MarketBasketAnalysisService:
    def __init__(self):
        self.min_support = 0.01
        self.min_confidence = 0.5
        self.max_rules = 100
    
    def analyze_transactions(self, transactions: List[List[str]], 
                           min_support: float = 0.01, 
                           min_confidence: float = 0.5,
                           max_rules: int = 100) -> Dict[str, Any]:
        """
        Perform market basket analysis on transaction data
        """
        start_time = time.time()
        
        # Set parameters
        self.min_support = min_support
        self.min_confidence = min_confidence
        self.max_rules = max_rules
        
        print(f"🔍 Analyzing {len(transactions)} transactions...")
        print(f"📊 Parameters: min_support={min_support}, min_confidence={min_confidence}")
        
        # Convert transactions to binary matrix
        te = TransactionEncoder()
        te_ary = te.fit(transactions).transform(transactions)
        df = pd.DataFrame(te_ary, columns=te.columns_)
        
        # Calculate metrics
        total_transactions = len(transactions)
        unique_items = len(te.columns_)
        
        print(f"📈 Found {unique_items} unique items")
        
        # Generate frequent itemsets using Apriori
        try:
            frequent_itemsets = apriori(df, min_support=min_support, use_colnames=True)
            print(f"🎯 Found {len(frequent_itemsets)} frequent itemsets")
        except Exception as e:
            print(f"⚠️ Error generating frequent itemsets: {e}")
            frequent_itemsets = pd.DataFrame()
        
        # Generate association rules
        association_rules_list = []
        if len(frequent_itemsets) > 0:
            try:
                rules = association_rules(frequent_itemsets, 
                                        metric="confidence", 
                                        min_threshold=min_confidence)
                
                if len(rules) > 0:
                    # Sort by confidence and limit results
                    rules = rules.sort_values('confidence', ascending=False).head(max_rules)
                    
                    # Convert to our format
                    for _, rule in rules.iterrows():
                        antecedents = list(rule['antecedents'])
                        consequents = list(rule['consequents'])
                        
                        association_rule = {
                            'antecedents': antecedents,
                            'consequents': consequents,
                            'support': float(rule['support']),
                            'confidence': float(rule['confidence']),
                            'lift': float(rule['lift']),
                            'description': self._generate_rule_description(antecedents, consequents)
                        }
                        association_rules_list.append(association_rule)
                    
                    print(f"✅ Generated {len(association_rules_list)} association rules")
                else:
                    print("⚠️ No association rules found with current parameters")
            except Exception as e:
                print(f"⚠️ Error generating association rules: {e}")
        else:
            print("⚠️ No frequent itemsets found - try lowering min_support")
        
        processing_time = time.time() - start_time
        
        return {
            'total_transactions': total_transactions,
            'unique_items': unique_items,
            'rules': association_rules_list,
            'metrics': {
                'processing_time': processing_time,
                'algorithm': 'Apriori',
                'min_support': min_support,
                'min_confidence': min_confidence,
                'rules_found': len(association_rules_list)
            }
        }
    
    def _generate_rule_description(self, antecedents: List[str], consequents: List[str]) -> str:
        """Generate human-readable description of association rule"""
        antecedents_str = " and ".join(antecedents)
        consequents_str = " and ".join(consequents)
        return f"Customers who buy {antecedents_str} often also buy {consequents_str}"
    
    def analyze_csv_file(self, file_path: str, 
                        min_support: float = 0.01, 
                        min_confidence: float = 0.5,
                        max_rules: int = 100) -> Dict[str, Any]:
        """
        Analyze CSV file containing transaction data
        Expected format: transaction_id,customer_id,items
        """
        try:
            # Read CSV file
            df = pd.read_csv(file_path)
            print(f"📊 Loaded CSV with {len(df)} rows and columns: {list(df.columns)}")
            
            # Validate required columns
            required_columns = ['transaction_id', 'customer_id', 'items']
            if not all(col in df.columns for col in required_columns):
                raise ValueError(f"CSV must contain columns: {required_columns}")
            
            # Parse items column (assuming comma-separated items in quotes)
            transactions = []
            for _, row in df.iterrows():
                items_str = str(row['items']).strip('"\'')
                items = [item.strip() for item in items_str.split(',') if item.strip()]
                if items:  # Only add non-empty transactions
                    transactions.append(items)
            
            print(f"📈 Parsed {len(transactions)} transactions")
            
            # Perform analysis
            result = self.analyze_transactions(transactions, min_support, min_confidence, max_rules)
            print(f"✅ Analysis complete: {len(result['rules'])} rules found")
            return result
            
        except Exception as e:
            print(f"❌ Error analyzing CSV file: {str(e)}")
            raise Exception(f"Error analyzing CSV file: {str(e)}")
    
    def get_top_rules(self, analysis_result: Dict[str, Any], limit: int = 10) -> List[Dict[str, Any]]:
        """Get top association rules by confidence"""
        rules = analysis_result.get('rules', [])
        return sorted(rules, key=lambda x: x['confidence'], reverse=True)[:limit]
    
    def get_analytics_overview(self, all_analyses: List[Dict[str, Any]]) -> Dict[str, Any]:
        """Generate analytics overview from all analyses"""
        total_analyses = len(all_analyses)
        total_transactions = sum(analysis.get('total_transactions', 0) for analysis in all_analyses)
        total_rules = sum(len(analysis.get('rules', [])) for analysis in all_analyses)
        
        # Get most recent analysis
        recent_analysis = all_analyses[0] if all_analyses else {}
        top_association = "No associations found"
        
        if recent_analysis.get('rules'):
            top_rule = max(recent_analysis['rules'], key=lambda x: x['confidence'])
            top_association = top_rule['description']
        
        return {
            'total_analyses': total_analyses,
            'total_transactions': total_transactions,
            'total_rules': total_rules,
            'recent_insights': len(recent_analysis.get('rules', [])),
            'top_association': top_association
        }
