import os
import django
from datetime import date
from decimal import Decimal

# Setup Django environment
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'yoga_project.settings')
django.setup()

from core.models import Expense

def seed_january_expenses():
    # Adding January 2027 Social Security & other expenses
    january_expenses = [
        {'date': date(2027, 1, 5), 'category': 'SOCIAL', 'amount': Decimal('230.00'), 'description': 'RETA Social Security January'},
        {'date': date(2027, 1, 10), 'category': 'ADS', 'amount': Decimal('75.00'), 'description': 'Instagram Ads - January Promo'},
        {'date': date(2027, 1, 15), 'category': 'GAS', 'amount': Decimal('90.00'), 'description': 'Gas to Tarifa Beach'},
        {'date': date(2027, 1, 20), 'category': 'INSURANCE', 'amount': Decimal('30.00'), 'description': 'Professional Liability Insurance (Monthly)'},
    ]
    
    for ex in january_expenses:
        Expense.objects.get_or_create(
            date=ex['date'],
            category=ex['category'],
            amount=ex['amount'],
            description=ex['description']
        )
    
    print(f"Successfully seeded {len(january_expenses)} expenses for January 2027.")

if __name__ == "__main__":
    seed_january_expenses()
