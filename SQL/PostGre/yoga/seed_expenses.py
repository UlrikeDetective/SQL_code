import os
import django
from datetime import date
from decimal import Decimal

# Setup Django environment
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'yoga_project.settings')
django.setup()

from core.models import Expense

def seed_december_expenses():
    # Adding December 2026 Social Security & other expenses
    december_expenses = [
        {'date': date(2026, 12, 5), 'category': 'SOCIAL', 'amount': Decimal('230.00'), 'description': 'RETA Social Security December'},
        {'date': date(2026, 12, 10), 'category': 'ADS', 'amount': Decimal('75.00'), 'description': 'Instagram Ads - December Promo'},
        {'date': date(2026, 12, 15), 'category': 'GAS', 'amount': Decimal('90.00'), 'description': 'Gas to Tarifa Beach'},
        {'date': date(2026, 12, 20), 'category': 'INSURANCE', 'amount': Decimal('30.00'), 'description': 'Professional Liability Insurance (Monthly)'},
    ]
    
    for ex in december_expenses:
        Expense.objects.get_or_create(
            date=ex['date'],
            category=ex['category'],
            amount=ex['amount'],
            description=ex['description']
        )
    
    print(f"Successfully seeded {len(december_expenses)} expenses for December 2026.")

if __name__ == "__main__":
    seed_december_expenses()
