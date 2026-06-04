from datetime import datetime
from typing import List, Dict, Any, Optional
from bson import ObjectId

class AssociationRule:
    def __init__(self, antecedents: List[str], consequents: List[str], 
                 support: float, confidence: float, lift: float):
        self.antecedents = antecedents
        self.consequents = consequents
        self.support = support
        self.confidence = confidence
        self.lift = lift
        self.description = self._generate_description()
    
    def _generate_description(self):
        antecedents_str = " and ".join(self.antecedents)
        consequents_str = " and ".join(self.consequents)
        return f"Customers who buy {antecedents_str} often also buy {consequents_str}"
    
    def to_dict(self):
        return {
            'antecedents': self.antecedents,
            'consequents': self.consequents,
            'support': self.support,
            'confidence': self.confidence,
            'lift': self.lift,
            'description': self.description
        }

class AnalysisResult:
    def __init__(self, file_name: str, user_id: str = "default", 
                 analysis_id: Optional[str] = None, created_at: Optional[datetime] = None):
        self.id = analysis_id or str(ObjectId())
        self.file_name = file_name
        self.user_id = user_id
        self.created_at = created_at or datetime.utcnow()
        self.total_transactions = 0
        self.unique_items = 0
        self.rules = []
        self.metrics = {}
        self.status = "processing"
    
    def add_rule(self, rule: AssociationRule):
        self.rules.append(rule)
    
    def set_metrics(self, total_transactions: int, unique_items: int, 
                   processing_time: float, algorithm: str, min_support: float, 
                   min_confidence: float):
        self.total_transactions = total_transactions
        self.unique_items = unique_items
        self.metrics = {
            'processing_time': processing_time,
            'algorithm': algorithm,
            'min_support': min_support,
            'min_confidence': min_confidence
        }
        self.status = "completed"
    
    def to_dict(self):
        return {
            'id': str(self.id),
            'file_name': self.file_name,
            'user_id': self.user_id,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'total_transactions': self.total_transactions,
            'unique_items': self.unique_items,
            'rules': [rule.to_dict() for rule in self.rules],
            'metrics': self.metrics,
            'status': self.status
        }
    
    @classmethod
    def from_dict(cls, data):
        analysis = cls(
            file_name=data['file_name'],
            user_id=data.get('user_id', 'default'),
            analysis_id=data.get('id'),
            created_at=data.get('created_at')
        )
        analysis.total_transactions = data.get('total_transactions', 0)
        analysis.unique_items = data.get('unique_items', 0)
        analysis.metrics = data.get('metrics', {})
        analysis.status = data.get('status', 'processing')
        
        # Load rules
        for rule_data in data.get('rules', []):
            rule = AssociationRule(
                antecedents=rule_data['antecedents'],
                consequents=rule_data['consequents'],
                support=rule_data['support'],
                confidence=rule_data['confidence'],
                lift=rule_data['lift']
            )
            analysis.rules.append(rule)
        
        return analysis
