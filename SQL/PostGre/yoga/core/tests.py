from datetime import date, time, timedelta
from unittest.mock import patch
from django.test import TestCase, Client
from django.utils import timezone
from django.urls import reverse
from .models import Lesson, Customer, Package

class LessonModelTest(TestCase):
    def test_is_in_future(self):
        # Past lesson
        past_date = date.today() - timedelta(days=1)
        past_lesson = Lesson.objects.create(date=past_date, time=time(9, 0))
        self.assertFalse(past_lesson.is_in_future)

        # Future lesson
        future_date = date.today() + timedelta(days=1)
        future_lesson = Lesson.objects.create(date=future_date, time=time(9, 0))
        self.assertTrue(future_lesson.is_in_future)

class BookingViewTest(TestCase):
    def setUp(self):
        self.client = Client()
        self.customer = Customer.objects.create(
            name="Test User",
            email="test@example.com",
            customer_type='VISITOR'
        )
        self.package = Package.objects.create(
            customer=self.customer,
            total_lessons=5,
            remaining_lessons=5,
            price_paid=55.00
        )

    def test_book_past_lesson_fails(self):
        past_date = date.today() - timedelta(days=1)
        lesson = Lesson.objects.create(date=past_date, time=time(9, 0))
        
        response = self.client.post(reverse('book_lesson', args=[lesson.id]), {
            'email': 'test@example.com'
        })
        
        # Should redirect back to lessons (or stay on same page with error, based on current view logic it redirects to lessons)
        self.assertEqual(response.status_code, 302)
        self.assertEqual(lesson.attendees.count(), 0)
        
        # Follow redirect to check messages
        response = self.client.get(response.url)
        self.assertContains(response, "This lesson has already passed.")

    def test_book_future_lesson_succeeds(self):
        future_date = date.today() + timedelta(days=1)
        lesson = Lesson.objects.create(date=future_date, time=time(9, 0))
        
        response = self.client.post(reverse('book_lesson', args=[lesson.id]), {
            'email': 'test@example.com'
        })
        
        self.assertEqual(response.status_code, 302)
        self.assertEqual(lesson.attendees.count(), 1)
        
        # Follow redirect to check messages
        response = self.client.get(response.url)
        self.assertContains(response, "Successfully booked!")


class PackagesAccountTest(TestCase):
    def setUp(self):
        self.client = Client()
        self.customer = Customer.objects.create(name="Ana", email="ana@example.com")

    def test_login_with_known_email_sets_session(self):
        response = self.client.post(reverse('customer_login'), {'email': 'ANA@example.com'})
        self.assertRedirects(response, reverse('packages'))
        self.assertEqual(self.client.session['customer_email'], 'ana@example.com')

    def test_login_with_unknown_email_fails(self):
        self.client.post(reverse('customer_login'), {'email': 'nobody@example.com'})
        self.assertNotIn('customer_email', self.client.session)

    def test_register_creates_customer_and_logs_in(self):
        response = self.client.post(reverse('register'), {
            'name': 'Lucía', 'email': 'Lucia@Example.com', 'phone': '', 'city': 'Tarifa',
        })
        self.assertRedirects(response, reverse('packages'))
        customer = Customer.objects.get(email='lucia@example.com')
        self.assertEqual(customer.customer_type, 'LOCAL')
        self.assertEqual(self.client.session['customer_email'], 'lucia@example.com')

    def test_register_with_existing_email_is_rejected(self):
        self.client.post(reverse('register'), {'name': 'Other', 'email': 'ana@example.com'})
        self.assertEqual(Customer.objects.filter(email='ana@example.com').count(), 1)
        self.assertNotIn('customer_email', self.client.session)

    def test_register_requires_name_and_valid_email(self):
        self.client.post(reverse('register'), {'name': '', 'email': 'x@example.com'})
        self.client.post(reverse('register'), {'name': 'X', 'email': 'not-an-email'})
        self.assertFalse(Customer.objects.filter(name='X').exists())
        self.assertFalse(Customer.objects.filter(email='x@example.com').exists())

    def test_buy_requires_login(self):
        self.client.post(reverse('buy_package'), {'package': 'yoga-3'})
        self.assertFalse(Package.objects.exists())

    def test_buy_uses_server_side_price(self):
        self.client.post(reverse('customer_login'), {'email': 'ana@example.com'})
        response = self.client.post(reverse('buy_package'), {'package': 'meditation-5', 'price': '1'})
        self.assertRedirects(response, reverse('lessons'))
        package = Package.objects.get(customer=self.customer)
        self.assertEqual((package.package_type, package.total_lessons, package.price_paid), ('MEDITATION', 5, 20))

    def test_buy_rejects_unknown_package(self):
        self.client.post(reverse('customer_login'), {'email': 'ana@example.com'})
        self.client.post(reverse('buy_package'), {'package': 'yoga-999'})
        self.assertFalse(Package.objects.exists())

    def test_packages_page_shows_one_menu_with_prices(self):
        response = self.client.get(reverse('packages'))
        self.assertContains(response, 'name="package"', count=1)
        self.assertContains(response, 'Single Lesson')
        self.assertContains(response, '15€')
        self.assertNotContains(response, 'Drop-in session')

    def test_packages_page_shows_history_table_and_notice(self):
        """Verify the packages page displays the price schedule and upcoming notice."""
        response = self.client.get(reverse('packages'))
        self.assertContains(response, 'Price Schedule &amp; History')
        self.assertContains(response, '1st of January 2027')
        self.assertContains(response, 'Yoga Workshop (4 hours)')
        self.assertContains(response, 'Workshop (8 hours)')
        self.assertContains(response, '50.00 €')
        self.assertContains(response, '100.00 €')
        self.assertContains(response, '17.00 €')
        self.assertContains(response, '45.00 €')
        self.assertContains(response, '65.00 €')
        self.assertContains(response, '115.00 €')

    def test_packages_page_2027_schedule_view(self):
        """Verify querying ?pricing=2027 renders the new 2027 prices and workshop optgroup."""
        response = self.client.get(reverse('packages') + '?pricing=2027')
        self.assertContains(response, '17€')
        self.assertContains(response, '45€')
        self.assertContains(response, '65€')
        self.assertContains(response, '115€')
        self.assertContains(response, '7€')
        self.assertContains(response, '3 Meditation Sessions')
        self.assertContains(response, '20€')
        self.assertContains(response, '25€')
        self.assertContains(response, '<optgroup label="Workshops">')
        self.assertContains(response, 'Yoga Workshop (4 hours)')
        self.assertContains(response, '50€')
        self.assertContains(response, 'Workshop (8 hours)')
        self.assertContains(response, '100€')

    def test_buy_2027_yoga_packages(self):
        """Verify purchasing 2027 yoga packages creates records with the new rates."""
        self.client.post(reverse('customer_login'), {'email': 'ana@example.com'})

        # Single Lesson: 17€
        self.client.post(reverse('buy_package'), {'package': 'yoga-1', 'pricing_schedule': '2027'})
        p1 = Package.objects.filter(customer=self.customer, package_type='YOGA', total_lessons=1).first()
        self.assertIsNotNone(p1)
        self.assertEqual(p1.price_paid, 17)

        # 3 Lessons: 45€
        self.client.post(reverse('buy_package'), {'package': 'yoga-3', 'pricing_schedule': '2027'})
        p3 = Package.objects.filter(customer=self.customer, package_type='YOGA', total_lessons=3).first()
        self.assertIsNotNone(p3)
        self.assertEqual(p3.price_paid, 45)

        # 5 Lessons: 65€
        self.client.post(reverse('buy_package'), {'package': 'yoga-5', 'pricing_schedule': '2027'})
        p5 = Package.objects.filter(customer=self.customer, package_type='YOGA', total_lessons=5).first()
        self.assertIsNotNone(p5)
        self.assertEqual(p5.price_paid, 65)

        # 10 Lessons: 115€
        self.client.post(reverse('buy_package'), {'package': 'yoga-10', 'pricing_schedule': '2027'})
        p10 = Package.objects.filter(customer=self.customer, package_type='YOGA', total_lessons=10).first()
        self.assertIsNotNone(p10)
        self.assertEqual(p10.price_paid, 115)

    def test_buy_2027_meditation_packages(self):
        """Verify purchasing 2027 meditation packages creates records with updated rates."""
        self.client.post(reverse('customer_login'), {'email': 'ana@example.com'})

        # Single: 7€
        self.client.post(reverse('buy_package'), {'package': 'meditation-1', 'pricing_schedule': '2027'})
        pm1 = Package.objects.filter(customer=self.customer, package_type='MEDITATION', total_lessons=1).first()
        self.assertIsNotNone(pm1)
        self.assertEqual(pm1.price_paid, 7)

        # 3 Sessions: 20€ (New)
        self.client.post(reverse('buy_package'), {'package': 'meditation-3', 'pricing_schedule': '2027'})
        pm3 = Package.objects.filter(customer=self.customer, package_type='MEDITATION', total_lessons=3).first()
        self.assertIsNotNone(pm3)
        self.assertEqual(pm3.price_paid, 20)

        # 5 Sessions: 25€
        self.client.post(reverse('buy_package'), {'package': 'meditation-5', 'pricing_schedule': '2027'})
        pm5 = Package.objects.filter(customer=self.customer, package_type='MEDITATION', total_lessons=5).first()
        self.assertIsNotNone(pm5)
        self.assertEqual(pm5.price_paid, 25)

    def test_buy_2027_workshops_and_book(self):
        """Verify purchasing workshops and booking a workshop lesson."""
        self.client.post(reverse('customer_login'), {'email': 'ana@example.com'})

        # Buy 4-hour workshop (50€)
        self.client.post(reverse('buy_package'), {'package': 'workshop-4h', 'pricing_schedule': '2027'})
        w4 = Package.objects.filter(customer=self.customer, package_type='WORKSHOP_4H').first()
        self.assertIsNotNone(w4)
        self.assertEqual(w4.price_paid, 50)
        self.assertEqual(w4.remaining_lessons, 1)

        # Buy 8-hour workshop (100€)
        self.client.post(reverse('buy_package'), {'package': 'workshop-8h', 'pricing_schedule': '2027'})
        w8 = Package.objects.filter(customer=self.customer, package_type='WORKSHOP_8H').first()
        self.assertIsNotNone(w8)
        self.assertEqual(w8.price_paid, 100)
        self.assertEqual(w8.remaining_lessons, 1)

        # Create future 4-hour workshop lesson and book it
        future_date = date.today() + timedelta(days=5)
        workshop_lesson = Lesson.objects.create(
            date=future_date,
            time=time(10, 0),
            lesson_type='WORKSHOP_4H'
        )
        response = self.client.post(reverse('book_lesson', args=[workshop_lesson.id]), {
            'email': 'ana@example.com'
        })
        self.assertEqual(response.status_code, 302)
        w4.refresh_from_db()
        self.assertEqual(w4.remaining_lessons, 0)
        self.assertEqual(workshop_lesson.attendees.count(), 1)

    def test_automatic_2027_transition_on_jan_1(self):
        """Verify that starting Jan 1, 2027, the page and purchases default to 2027 pricing."""
        class MockDate(date):
            @classmethod
            def today(cls):
                return cls(2027, 1, 1)

        with patch('core.views.date', MockDate):
            # The packages page without query params automatically shows 2027 season
            response = self.client.get(reverse('packages'))
            self.assertContains(response, '2027 Season Pricing')
            self.assertContains(response, '17€')
            self.assertContains(response, '45€')
            self.assertContains(response, '65€')
            self.assertContains(response, '115€')
            self.assertContains(response, '7€')
            self.assertContains(response, '20€')
            self.assertContains(response, '25€')
            self.assertContains(response, 'Yoga Workshop (4 hours)')
            self.assertContains(response, 'Workshop (8 hours)')

            # Purchasing without explicit schedule defaults to 2027 prices
            self.client.post(reverse('customer_login'), {'email': 'ana@example.com'})
            self.client.post(reverse('buy_package'), {'package': 'yoga-1'})
            pkg = Package.objects.filter(customer=self.customer, total_lessons=1).latest('id')
            self.assertEqual(pkg.price_paid, 17)
            self.assertEqual(pkg.purchase_date, date(2027, 1, 1))
