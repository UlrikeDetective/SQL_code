# Strategic Plan: Yoga Studio Management System (Tarifa Beach Yoga)

## 0. Project Description
**Tarifa Beach Yoga** is a full-stack management system designed for a boutique side-business offering morning yoga sessions on the sun-bleached shores of Tarifa. The application serves two primary purposes: providing a seamless, "Zen" booking experience for students (both local residents and seasonal visitors) and a robust "Beach Mode" dashboard for the owner to manage finances, inventory, and attendance under the bright Andalusian sun.

The project is a learning-focused implementation using **Django** and **PostgreSQL**, prioritizing functional business logic and a high-contrast, mobile-first aesthetic inspired by the "Pueblo Blanco" and the swirling blues of the Strait.

## 1. Understanding the Goal
The objective is to build a full-stack web application for a beach yoga business in Tarifa using **Django** and **PostgreSQL**. The system will manage student bookings (front end) and business operations/analytics (back end).

## 2. Business Financial Parameters

### 2.1 Package Pricing & Historical Evolution

The studio employs a tier-based package model for both regular morning beach yoga, evening sunset meditation, and intensive weekend workshops. Pricing was revised for the 2027 season, taking effect on **1st of January 2027**.

#### Price History Comparison Table

| Category | Offering | 2026 Price (Until Dec 31, 2026) | 2027 Price (Effective Jan 1, 2027) | Adjustment | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Yoga** | Single Lesson | 15.00 € | 17.00 € | +2.00 € (+13.3%) | Price adjusted |
| **Yoga** | 3 Lessons Pack | 40.00 € | 45.00 € | +5.00 € (+12.5%) | Price adjusted |
| **Yoga** | 5 Lessons Pack | 55.00 € *(50.00 € early plan)* | 65.00 € | +10.00 € (+18.2%) | Price adjusted |
| **Yoga** | 10 Lessons Pack | 100.00 € | 115.00 € | +15.00 € (+15.0%) | Price adjusted |
| **Meditation** | Single Session | 5.00 € | 7.00 € | +2.00 € (+40.0%) | Price adjusted |
| **Meditation** | 3 Sessions Pack | — | 20.00 € | New offering | **NEW in 2027** |
| **Meditation** | 5 Sessions Pack | 20.00 € | 25.00 € | +5.00 € (+25.0%) | Price adjusted |
| **Workshops** | Yoga Workshop (4 hours) | — | 50.00 € | New offering | **NEW in 2027** |
| **Workshops** | Workshop (8 hours) | — | 100.00 € | New offering | **NEW in 2027** |

#### Pricing Era Details

1. **2026 Season (Launch & Baseline, through Dec 31, 2026):**
   *   **Morning Yoga:** Single (15 €), 3-pack (40 €), 5-pack (55 €), 10-pack (100 €).
   *   **Sunset Meditation:** Single (5 €), 5-pack (20 €).
   *   Packages purchased in 2026 remain valid until remaining credits are exhausted.

2. **2027 Season (Effective 1st of January 2027):**
   *   **Morning Yoga:** Single (17 €), 3-pack (45 €), 5-pack (65 €), 10-pack (115 €).
   *   **Sunset Meditation:** Single (7 €), 3-pack (20 € - *new addition*), 5-pack (25 €).
   *   **Intensive Workshops (New Category):**
       *   **Yoga Workshop (4 hours):** 50.00 € per session.
       *   **Workshop (8 hours):** 100.00 € per full-day intensive.
   *   **System Implementation:** Automatically switches active rates when `date >= 2027-01-01`, with preview and early-booking support via the package selection interface.

### 2.2 Expenses (Cost of Doing Business)
*   **Yoga Mats (Inventory):**
    *   10 mats: 31.33 € / piece
    *   20 mats: 31.05 € / piece
    *   30 mats: 29.33 € / piece
    *   *Note: Lifetime of 1-2 years for beach use.*
*   **Recurring Costs:** Gas, Car maintenance, Taxes.
*   **Advertising:** Blackboards at surf schools/cafes, Instagram ads, and other marketing.

## 3. Investigation & Analysis
### Current Environment
*   **OS:** Darwin (macOS).
*   **Stack:** Python (Django), PostgreSQL, Conda (Environment management), `.env` (Security).
*   **Constraints:** Max 20 students, Min 3 students per lesson. Standard time: Mon-Sat 9am-10am.

## 4. Proposed Strategic Approach

### Phase 1: Environment & Project Setup [COMPLETED]
1.  **Conda Setup:** [DONE] Created and activated `django` environment.
2.  **Django Dependencies:** [DONE] Installed `django`, `psycopg2-binary`, `python-dotenv`.
3.  **Database Configuration:** [DONE] Created `yoga` database and configured `.env`.
4.  **Django Initialization:** [DONE] Initialized project `yoga_project` and app `core`.

### Phase 2: Data Modeling [COMPLETED]
1.  **Models Defined:** [DONE] `Customer`, `Lesson`, `Package`, `Expense`, and `Inventory` models implemented.
2.  **Migrations:** [DONE] Database schema applied to PostgreSQL.
3.  **Admin Registration:** [DONE] All models registered for easy management.

### Phase 3: Business Logic & Dashboards [COMPLETED]
1.  **Booking Logic:** [DONE] Credit deduction, session-based login, and capacity blocking.
2.  **Cancellations:** [DONE] 24-hour rule and credit refund logic implemented.
3.  **Financial Reporting:** [DONE] Owner view with gross income, expenses, and P&L.
4.  **Tax Calculations:** [DONE] Monthly breakdown of **IVA (21%)**, **IRPF (20%)**, and **Social Security (RETA)**.
5.  **Advanced Tracking:** [DONE] Furthest-booking tracking for local Tarifa engagement.
6.  **Attendance Flow:** [DONE] Custom beach-mode attendance tracking.

### Phase 4: Frontend Development [COMPLETED]
1.  **Design Theme:** [DONE] "Wind, Whitewash, and the Strait" with 🪷 Lotus iconography.
2.  **Monthly Calendar:** [DONE] Past lesson fading and status highlighting.
3.  **Owner Dashboard:** [DONE] Balanced three-column grid with financial overview table.
4.  **Public Booking:** [DONE] Self-service cancellation and status messages.

### Phase 5: 2027 Season Pricing & Workshop Expansion [COMPLETED]
1.  **Price Increase Implementation:** [DONE] Updated Yoga packages (17€, 45€, 65€, 115€) and Meditation packages (7€, 20€, 25€).
2.  **Workshop Offerings:** [DONE] Added 4-hour (50€) and 8-hour (100€) workshops to data models, migrations, views, and calendar legend.
3.  **Date-Effective Scheduling:** [DONE] System automatically applies 2027 rates starting 1st of January 2027 while preserving historical 2026 purchases and supporting early preview.
4.  **Public Transparency:** [DONE] Interactive package selector with schedule toggle and comprehensive price history table on the packages page.
5.  **Automated Testing:** [DONE] Full test coverage with 18 unit tests validating purchases, booking deduction, calendar rendering, and date transition.

## 7. Color Theme (Implemented)
* **Theme:** Wind, Whitewash, and the Strait.
* This palette captures the stark white walls of the old town, the golden shifting dunes of Valdevaqueros, and the deep, swirling blues where two seas collide.
* **Pueblo Blanco:** #FFFFFF (Crisp Lime-Wash), #F2F2F2 (Salt Spray), #D1CCC0 (Ancient Cobblestone)
* **The Two Seas:** #005F73 (Deep Atlantic), #0A9396 (Mediterranean Teal), #94D2BD (Shallow Lagoon)
* **The Dunes:** #E9D8A6 (Windblown Sand), #EE9B00 (Golden Hour Sun), #CA6702 (Terra Cotta Roofs)
* **Levante Energy:** #AE2012 (Spanish Red), #3D5A80 (Kitesurf Blue), #001219 (The Strait at Night)

## 8. Font Style (Implemented)
1. **The "Nautical Log" (IBM Plex Mono)**
   * High-precision, modern monospace font. Feels like a technical readout for wind speeds.
   * Vibe: Professional, clean, and rhythmic.
2. **The "Sun-Bleached Postcard" (Courier Prime)**
   * Redesigned for screen legibility while keeping the authentic typewriter soul.
   * Vibe: Nostalgic, literary, and relaxed.
3. **The "Salt-Sprayed Journal" (Special Elite)**
   * Looks like an old typewriter sitting in a seaside cafe for 30 years.
   * Vibe: Rugged, bohemian, and authentic.
4. **The "Surf Culture" (Space Mono)**
   * Eclectic and geometric. Matches the high-energy kitesurfers at Valdevaqueros.
   * Vibe: Eclectic, modern, and high-energy.

**Implementation Pairing:**
* **Headline:** Space Mono (Bold)
* **Body Text:** IBM Plex Mono
