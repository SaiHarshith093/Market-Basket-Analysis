from datetime import datetime
from typing import List, Optional
from bson import ObjectId

class Transaction:
    def __init__(self, customer_id: str, items: List[str], total_amount: float = 0.0, 
                 transaction_id: Optional[str] = None, timestamp: Optional[datetime] = None):
        self.id = transaction_id or str(ObjectId())
        self.customer_id = customer_id
        self.items = items
        self.total_amount = total_amount
        self.timestamp = timestamp or datetime.utcnow()
    
    def to_dict(self):
        return {
            'id': self.id,
            'customer_id': self.customer_id,
            'items': self.items,
            'total_amount': self.total_amount,
            'timestamp': self.timestamp
        }
    
    @classmethod
    def from_dict(cls, data):
        return cls(
            transaction_id=data.get('id'),
            customer_id=data['customer_id'],
            items=data['items'],
            total_amount=data.get('total_amount', 0.0),
            timestamp=data.get('timestamp')
        )
