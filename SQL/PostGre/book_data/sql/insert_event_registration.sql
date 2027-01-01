INSERT INTO event_registrations (event_id, customer_id, registered_at)
WITH customers AS (
    SELECT DISTINCT o.customer_id
    FROM orders o
    JOIN order_items oi ON o.id = oi.order_id
    JOIN books b ON oi.book_id = b.id
    -- WHERE b.title = 'Such a Fun Age'
	-- where b.id = 1106
	-- WHERE b.title ILIKE '%Before%'
	-- WHERE b.hashtags ILIKE '%japan%' and b.genre_id = 9
	-- WHERE b.genre_id = 35
	where b.hashtags ILIKE '%japan%'
)
SELECT 
    319 AS event_id,
    sc.customer_id,
    CURRENT_TIMESTAMP AS registered_at
FROM customers sc
LEFT JOIN event_registrations er 
       ON er.event_id = 319 
      AND er.customer_id = sc.customer_id
WHERE er.customer_id IS NULL  -- Exclude already registered customers
  AND RANDOM() < 0.05;         -- Pick roughly 50% of eligible customers


-- 1. Create the trigger function
CREATE OR REPLACE FUNCTION update_book_stock_on_order()
RETURNS TRIGGER AS $$
BEGIN
    -- Check if sufficient stock exists
    IF (SELECT stock_quantity FROM books WHERE id = NEW.book_id) < NEW.quantity THEN
        RAISE EXCEPTION 'Insufficient stock for book ID %', NEW.book_id;
    END IF;

    -- Deduct stock_quantity
    UPDATE books
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE id = NEW.book_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Attach the trigger to the order_items table
CREATE TRIGGER trigger_reduce_book_stock
AFTER INSERT ON order_items
FOR EACH ROW
EXECUTE FUNCTION update_book_stock_on_order();

-- buy books
WITH selected_customers AS (
    -- 1. Identify all unique customers who bought a book with #reese
    SELECT DISTINCT o.customer_id
    FROM orders o
    JOIN order_items oi ON o.id = oi.order_id
    JOIN books b ON oi.book_id = b.id
    -- WHERE b.author_id = 85
	-- where b.id = 23
	-- where b.genre_id = 2
	-- WHERE b.hashtags ILIKE '%reesesbookclub%'
	WHERE b.hashtags ILIKE '%philosophy%'
),
eligible_customers AS (
    -- 2. Exclude customers who already bought book 389 and pick ~50%
    SELECT sc.customer_id
    FROM selected_customers sc
    WHERE NOT EXISTS (
        SELECT 1 
        FROM orders o_past
        JOIN order_items oi_past ON o_past.id = oi_past.order_id
        WHERE o_past.customer_id = sc.customer_id
          AND oi_past.book_id = 1126
    )
    AND RANDOM() < 0.55
),
new_orders AS (
    -- 3. Create the orders with total_amount
    INSERT INTO orders (customer_id, order_date, total_amount)
    SELECT 
        ec.customer_id, 
        CURRENT_TIMESTAMP,
        b.price
    FROM eligible_customers ec
    CROSS JOIN books b
    WHERE b.id = 1126 AND b.stock_quantity >= 1 -- Ensure book is in stock
    RETURNING id AS order_id
),
inserted_items AS (
    -- 4. Create order items
    INSERT INTO order_items (order_id, book_id, quantity, unit_price)
    SELECT 
        no.order_id,
        1126 AS book_id,
        1 AS quantity,
        b.price AS unit_price
    FROM new_orders no
    CROSS JOIN books b
    WHERE b.id = 1126
    RETURNING book_id, quantity
)
-- 5. Deduct stock_quantity in the books table for the purchased items
UPDATE books
SET stock_quantity = stock_quantity - sub.total_purchased
FROM (
    SELECT book_id, SUM(quantity) AS total_purchased
    FROM inserted_items
    GROUP BY book_id
) sub
WHERE books.id = sub.book_id;

BEGIN;

INSERT INTO events (name, event_date, location, description, event_type_id)
VALUES
  ('Book Circle - Outline - Rachel Cusk', '2027-01-26 20:00:00', 'the bookshop', 'Conversations, form, and modern literary fiction.', 2),
  ('Inner Compass - Savasana - Judith Hanson Lasater', '2027-01-30 20:00:00', 'the bookshop', 'Radical rest and restorative practice.', 2),
  ('Silicon Shores - Monthly Python and AI - Coding Session', '2027-02-05 20:00:00', 'the bookshop', 'Hands-on Python coding session and AI discussion.', 2),
  ('Extra Work - 80,000 Hours - Benjamin Todd', '2027-02-19 20:00:00', 'the bookshop', 'Meaningful careers and impact.', 2),
  ('Investigating crime - The Keeper - Tana French', '2027-02-23 20:00:00', 'the bookshop', 'Psychological tension, investigation, and atmosphere.', 2),
  ('Social Network - Daddy Issues - Sofia Franklyn', '2027-03-05 20:00:00', 'the bookshop veranda', 'Pop culture, humor, and social chat.', 3),
  ('Silicon Shores - The AGI Chronicles - Kevin Roose', '2027-03-19 20:00:00', 'the bookshop', 'AI race, superintelligence, and tech debate.', 2),
  ('Reeses Book Club Tarifa Edition - Hollywood Ending - John Green', '2027-03-23 20:00:00', 'the bookshop', 'Character-driven fiction and book club discussion.', 2),
  ('Design - Towards Light - Tadao Ando', '2027-03-25 20:00:00', 'the bookshop', 'Architecture, light, and spatial philosophy.', 2),
  ('Movie night - My Neighbor Totoro', '2027-03-27 20:00:00', 'the bookshop', 'Classic animated film screening and discussion.', 3),
  ('Curious Cosmos - Alexander: God, King, Man - Edmund Richardson', '2027-03-29 20:00:00', 'the bookshop', 'Ancient leadership, biography, and historical inquiry.', 2),
  ('Fantasy and Superheros - The Seven Moons of Maali Almeida - Shehan Karunatilaka', '2027-03-31 20:00:00', 'the bookshop', 'Afterlife satire and magical realism.', 2),
  ('Extra Work - Social Capital at Work - John Burrows', '2027-04-02 20:00:00', 'the bookshop', 'Trust, engagement, and teams.', 2),
  ('Poetry night - Albertine - Anne Carson', '2027-04-10 20:00:00', 'the bookshop', 'Poetry reading and discussion.', 2),
  ('Colourful kitchen - Love & Lemons: Pop of Flavour - Jeanine Donofrio', '2027-04-14 18:00:00', 'the bookshop - kitchen', 'Bright vegetarian cooking and seasonal produce.', 1),
  ('Social Network - Look What You Made Me Do - John Lanchester', '2027-04-16 20:00:00', 'the bookshop veranda', 'Satire and modern social commentary.', 3),
  ('The Lineup - The Wave - Susan Casey', '2027-04-22 20:00:00', 'the bookshop veranda', 'Big-wave oceanography and surf culture.', 2),
  ('Inner Compass - Wintering - Katherine May', '2027-04-24 20:00:00', 'the bookshop', 'Retreat, rest, and difficult seasons.', 2),
  ('Book Circle - The Things We Never Say - Elizabeth Strout', '2027-04-27 20:00:00', 'the bookshop', 'Family ties, quiet truths, and character studies.', 2),
  ('Fantasy and Superheros - The Magic Books - Anne Lawrence-Mathers', '2027-04-28 20:00:00', 'the bookshop', 'Medieval manuscripts and enchantment.', 2),
  ('Silicon Shores - Coding session Python - Data & Books', '2027-04-30 20:00:00', 'the bookshop', 'Python workshop for readers and builders.', 2),
  ('Serial II - Rubicon - Tom Holland', '2027-05-06 20:00:00', 'the bookshop', 'Serialized history of the Roman Republic.', 2),
  ('Movie night - Before Sunrise', '2027-05-08 20:00:00', 'the bookshop', 'Romantic drama screening and Q&A.', 3),
  ('Wanderlust Wayfarers - The Pathless Land - Tim Hannigan', '2027-05-10 20:00:00', 'the bookshop', 'Walking across Ireland and off-grid routes.', 2),
  ('Investigating crime - Sleuth-Hound - Lindsey Fitzharris', '2027-05-11 20:00:00', 'the bookshop', 'Medical history and the real Sherlock Holmes.', 2),
  ('Fantasy and Superheros - Languishing under Glass - Jason Erik Lundberg', '2027-05-12 20:00:00', 'the bookshop', 'Speculative short fiction and worldbuilding.', 2),
  ('Extra Work - The Wellbeing Imperative - Ian P. Collins', '2027-05-14 20:00:00', 'the bookshop', 'Sustainable performance and health.', 2),
  ('Design - Skateboarding and the City - Iain Borden', '2027-05-20 20:00:00', 'the bookshop', 'Urban design and street architecture.', 2),
  ('Poetry night - A Room of Ones Own - Selected Lines', '2027-05-22 20:00:00', 'the bookshop', 'Lyricism and literary essays.', 2),
  ('Curious Cosmos - The Brilliance of Dolphins - Kelly Jaakkola', '2027-05-24 20:00:00', 'the bookshop', 'Exploring dolphin cognition, ocean acoustics, and marine life.', 2),
  ('Reeses Book Club Tarifa Edition - Tech Wives - Kirstin Chen', '2027-05-25 20:00:00', 'the bookshop', 'Ambition, Silicon Valley, and modern drama.', 2),
  ('Colourful kitchen - Eating with the Sun - Megan Zhang', '2027-05-26 18:00:00', 'the bookshop - kitchen', 'Food, family, and the Chinese calendar.', 1),
  ('Social Network - Lies We Live With - Anthony Shieh', '2027-05-28 20:00:00', 'the bookshop veranda', 'Social essays and evening drinks.', 3),
  ('The Lineup - In Waves - A.J. Dungo', '2027-06-03 20:00:00', 'the bookshop veranda', 'Graphic memoir of surfing, grief, and the sea.', 2),
  ('Inner Compass - The Artists Way - Julia Cameron', '2027-06-05 20:00:00', 'the bookshop', 'Morning pages and creative recovery.', 2),
  ('Wanderlust Wayfarers - Free Ride - Noraly Schoenmaker', '2027-06-07 20:00:00', 'the bookshop', 'Long-distance motorcycle travel and resilience.', 2),
  ('Book Circle - John of John - Douglas Stuart', '2027-06-08 20:00:00', 'the bookshop', 'Contemporary Scottish fiction and identity.', 2),
  ('Japan Explorer - The Museum of Silence - Yoko Ogawa', '2027-06-09 20:00:00', 'the bookshop', 'Quiet Japanese fiction and memory.', 2),
  ('Silicon Shores - How to Talk to AI - Jamie Bartlett', '2027-06-11 20:00:00', 'the bookshop', 'Human-AI interaction and society.', 2),
  ('Serial II - Persians - Lloyd Llewellyn-Jones', '2027-06-17 20:00:00', 'the bookshop', 'Empire chronicles and ancient courts.', 2),
  ('Movie night - Murder on the Orient Express', '2027-06-19 20:00:00', 'the bookshop', 'Mystery film night and discussion.', 3),
  ('Curious Cosmos - When the Forest Breathes - Suzanne Simard', '2027-06-21 20:00:00', 'the bookshop', 'Forest ecology, underground networks, and resilience.', 2),
  ('Investigating crime - The Man Who Stole the Gods - Matthew Campbell', '2027-06-22 20:00:00', 'the bookshop', 'Art crime, war, and global investigations.', 2),
  ('Fantasy and Superheros - The First Fossil Hunters - Adrienne Mayor', '2027-06-23 20:00:00', 'the bookshop', 'Mythology, monsters, and ancient science.', 2),
  ('Design - The Art of Noticing - Rob Walker', '2027-06-24 20:00:00', 'the bookshop', 'Observation, creativity, and everyday design.', 2),
  ('Extra Work - Life in Perspective - Tiago Forte', '2027-06-25 20:00:00', 'the bookshop', 'Annual reviews and personal planning.', 2),
  ('Poetry night - The Sea: A Love Story - Sophie Blackall', '2027-06-26 20:00:00', 'the bookshop', 'Illustrated verse and ocean reflections.', 2),
  ('The Lineup - Amazing Surf Stories - Alex Wade', '2027-07-01 20:00:00', 'the bookshop veranda', 'Classic surf tales and coastal riders.', 2),
  ('Inner Compass - The Work of Philosophy - Jared Henderson', '2027-07-03 20:00:00', 'the bookshop', 'Reclaiming the life of the mind.', 2),
  ('Wanderlust Wayfarers - Northbound - Naomi Arnold', '2027-07-05 20:00:00', 'the bookshop', 'Hiking New Zealand and mountain trails.', 2),
  ('Colourful kitchen - Dumpling Therapy - Miranda Brown', '2027-07-07 18:00:00', 'the bookshop - kitchen', 'Culinary history and dumpling traditions.', 1),
  ('Serial II - Babylon - Paul Kriwaczek', '2027-07-08 20:00:00', 'the bookshop', 'Mesopotamian origins in installments.', 2),
  ('Social Network - Everything to the Sea - Alicia Upano', '2027-07-09 20:00:00', 'the bookshop veranda', 'Coastal community social night.', 3),
  ('Movie night - The Devil Wears Prada', '2027-07-10 20:00:00', 'the bookshop', 'Comedy-drama screening and book comparison.', 3),
  ('Curious Cosmos - A World Appears - Michael Pollan', '2027-07-12 20:00:00', 'the bookshop', 'A journey into consciousness, perception, and science.', 2),
  ('Reeses Book Club Tarifa Edition - Pool House - Mary H.K. Choi', '2027-07-13 20:00:00', 'the bookshop', 'Summer tensions, friendship, and relationships.', 2),
  ('Design - Hot Type - Jeff Jarvis', '2027-07-15 20:00:00', 'the bookshop', 'Typography, printing presses, and media design.', 2),
  ('Poetry night - Where the Earth Meets the Sky - Louise K. Blight', '2027-07-17 20:00:00', 'the bookshop', 'Seabirds, coast, and poetic prose.', 2),
  ('Wanderlust Wayfarers - On the Hippie Trail - Rick Steves', '2027-07-19 20:00:00', 'the bookshop', 'Classic overland routes from Istanbul to Kathmandu.', 2),
  ('Japan Explorer - All the Lovers in the Night - Mieko Kawakami', '2027-07-21 20:00:00', 'the bookshop', 'Tokyo literary fiction and solitude.', 2),
  ('The Lineup - Native Moments - Nic Schuck', '2027-07-22 20:00:00', 'the bookshop veranda', 'Surfing, travel, and ocean awareness.', 2),
  ('Silicon Shores - Python Meetup - Automation Lab', '2027-07-23 20:00:00', 'the bookshop', 'Monthly Python coding meetup.', 2),
  ('Inner Compass - The Law of the Sublime - Robert Greene', '2027-07-24 20:00:00', 'the bookshop', 'Awe, perspective, and mastery.', 2),
  ('Curious Cosmos - The Butterfly Season - Lea Korsgaard', '2027-07-26 20:00:00', 'the bookshop', 'Nature mysteries, metamorphosis, and wonder.', 2),
  ('Book Circle - Stations - Louise Kennedy', '2027-07-27 20:00:00', 'the bookshop', 'Irish literary fiction and sharp dialogue.', 2),
  ('Serial II - Assyria - Eckart Frahm', '2027-07-29 20:00:00', 'the bookshop', 'Rise and fall of an ancient empire.', 2),
  ('Movie night - High Fidelity', '2027-07-31 20:00:00', 'the bookshop', 'Music and bookshop film night.', 3),
  ('Wanderlust Wayfarers - Fiesta - Daniel Stables', '2027-08-02 20:00:00', 'the bookshop', 'Spanish festivals, regional culture, and travel.', 2),
  ('Fantasy and Superheros - Finding Aladdin - Matthew Teller', '2027-08-04 20:00:00', 'the bookshop', 'Storytelling traditions and folklore.', 2),
  ('Design - On the Mark - Florence Hazrat', '2027-08-05 20:00:00', 'the bookshop', 'Punctuation history and editorial craft.', 2),
  ('Extra Work - Start Grow Sell - Jürgen Ingels', '2027-08-06 20:00:00', 'the bookshop', 'Entrepreneurship lessons and Q&A.', 2),
  ('Poetry night - Counting Penguins - Peter John Watson', '2027-08-07 20:00:00', 'the bookshop', 'Polar imagery and open mic.', 2),
  ('Curious Cosmos - Blue Mind - Wallace J. Nichols', '2027-08-09 20:00:00', 'the bookshop', 'How water shapes wellbeing and calm in Tarifa.', 2),
  ('Investigating crime - The Hunt - Ryan Devereaux', '2027-08-10 20:00:00', 'the bookshop', 'Investigative journalism and retribution.', 2),
  ('The Lineup - Water Music - David Rearwin', '2027-08-12 20:00:00', 'the bookshop veranda', 'Journeyman surf adventures.', 2),
  ('Inner Compass - White Nights - Fyodor Dostoevsky', '2027-08-14 20:00:00', 'the bookshop', 'Longing, memory, and classic novellas.', 2),
  ('Wanderlust Wayfarers - Small Earthquakes - Shafik Meghji', '2027-08-16 20:00:00', 'the bookshop', 'Journeys through South America and history.', 2),
  ('Colourful kitchen - Wine: A Global History - Kathleen Burk', '2027-08-18 18:00:00', 'the bookshop - kitchen', 'Tasting notes and global wine culture.', 1),
  ('Serial II - Weavers, Scribes, and Kings - Amanda H. Podany', '2027-08-19 20:00:00', 'the bookshop', 'Near Eastern chronicles.', 2),
  ('Social Network - Festive & Coastal Social', '2027-08-20 20:00:00', 'the bookshop veranda', 'Tarifa bookshop social mixer.', 3),
  ('Movie night - Tokyo Express', '2027-08-21 20:00:00', 'the bookshop', 'Noir mystery screening and debate.', 3),
  ('Curious Cosmos - The 4% Universe - Richard Panek', '2027-08-23 20:00:00', 'the bookshop', 'Dark matter, dark energy, and cosmology.', 2),
  ('Reeses Book Club Tarifa Edition - The First House - Avni Doshi', '2027-08-24 20:00:00', 'the bookshop', 'Family dynamics and literary fiction.', 2),
  ('Design - Daily Rituals - Mason Currey', '2027-08-26 20:00:00', 'the bookshop', 'Creative habits and studio routines.', 2),
  ('Poetry night - The Renoir Girls - Catherine Ostler', '2027-08-28 20:00:00', 'the bookshop', 'Art history and ekphrastic readings.', 2),
  ('Wanderlust Wayfarers - The Wilder Way - Eva zu Beck', '2027-08-30 20:00:00', 'the bookshop', 'Nomadic travel, slow roads, and storytelling.', 2),
  ('Japan Explorer - Tales of Green Tea - Miyako Watanabe', '2027-09-01 20:00:00', 'the bookshop', 'Tea, essays, and cozy Japanese reflections.', 2),
  ('The Lineup - Bad Karma - Paul Wilson', '2027-09-02 20:00:00', 'the bookshop veranda', 'Surf culture and coastal life.', 2),
  ('Silicon Shores - Project Maven - Katrina Manson', '2027-09-03 20:00:00', 'the bookshop', 'Defense tech, AI, and journalism.', 2),
  ('Inner Compass - Savasana - Judith Hanson Lasater', '2027-09-04 20:00:00', 'the bookshop', 'Radical rest and restorative practice.', 2),
  ('Curious Cosmos - Pluck - Jennifer Ackerman', '2027-09-06 20:00:00', 'the bookshop', 'The new science of female birds and evolution.', 2),
  ('Serial II - Napoleon and His Marshals - Andrew Roberts', '2027-09-09 20:00:00', 'the bookshop', 'Campaigns, rivalries, and history.', 2),
  ('Movie night - Compartment No. 6', '2027-09-11 20:00:00', 'the bookshop', 'Rail travel film screening.', 3),
  ('Wanderlust Wayfarers - True North - Paul Theroux', '2027-09-13 20:00:00', 'the bookshop', 'Road trips and reflections across Canada.', 2),
  ('Book Circle - Kin - Tayari Jones', '2027-09-14 20:00:00', 'the bookshop', 'Belonging, kinship, and modern storytelling.', 2),
  ('Fantasy and Superheros - Garden - Hiroko Oyamada', '2027-09-15 20:00:00', 'the bookshop', 'Surreal Japanese fiction and nature.', 2),
  ('Design - Towards Light - Tadao Ando', '2027-09-16 20:00:00', 'the bookshop', 'Architecture, light, and spatial philosophy.', 2),
  ('Extra Work - Creative Money - AJ Ayers', '2027-09-17 20:00:00', 'the bookshop', 'Finances for artists and independents.', 2),
  ('Poetry night - Albertine - Anne Carson', '2027-09-18 20:00:00', 'the bookshop', 'Poetry reading and discussion.', 2),
  ('Curious Cosmos - In Search of Lost Thoughts - Emily Crane', '2027-09-20 20:00:00', 'the bookshop', 'Neuroscience, memory, and human cognition.', 2),
  ('The Lineup - The Wave - Susan Casey', '2027-09-23 20:00:00', 'the bookshop veranda', 'Big-wave oceanography and surf culture.', 2),
  ('Inner Compass - Wintering - Katherine May', '2027-09-25 20:00:00', 'the bookshop', 'Retreat, rest, and difficult seasons.', 2),
  ('Wanderlust Wayfarers - The Pathless Land - Tim Hannigan', '2027-09-27 20:00:00', 'the bookshop', 'Walking across Ireland and off-grid routes.', 2),
  ('Investigating crime - Tokyo Express - Seicho Matsumoto', '2027-09-28 20:00:00', 'the bookshop', 'Classic Japanese timetable mystery.', 2),
  ('Colourful kitchen - Treats from the Osaka Bakery - Usagi Tsuchiya', '2027-09-29 18:00:00', 'the bookshop - kitchen', 'Baking, comfort, and Japanese food stories.', 1),
  ('Serial II - Rubicon - Tom Holland', '2027-09-30 20:00:00', 'the bookshop', 'Serialized history of the Roman Republic.', 2),
  ('Social Network - Autumn Reader Meetup', '2027-10-01 20:00:00', 'the bookshop veranda', 'Community recommendations and drinks.', 3),
  ('Movie night - The Museum of Innocence', '2027-10-02 20:00:00', 'the bookshop', 'Adaptation screening and talk.', 3),
  ('Curious Cosmos - Europe: The First 100 Million Years - Tim Flannery', '2027-10-04 20:00:00', 'the bookshop', 'Deep natural history and paleontology.', 2),
  ('Design - Skateboarding and the City - Iain Borden', '2027-10-07 20:00:00', 'the bookshop', 'Urban design and street architecture.', 2),
  ('Poetry night - A Room of Ones Own - Selected Lines', '2027-10-09 20:00:00', 'the bookshop', 'Lyricism and literary essays.', 2),
  ('Wanderlust Wayfarers - Free Ride - Noraly Schoenmaker', '2027-10-11 20:00:00', 'the bookshop', 'Long-distance motorcycle travel and resilience.', 2),
  ('Reeses Book Club Tarifa Edition - Sunflower Season - Danica Nava', '2027-10-12 20:00:00', 'the bookshop', 'Contemporary romance and community.', 2),
  ('Japan Explorer - Archipelago of the Sun - Yoko Tawada', '2027-10-13 20:00:00', 'the bookshop', 'Language, islands, and speculative prose.', 2),
  ('The Lineup - In Waves - A.J. Dungo', '2027-10-14 20:00:00', 'the bookshop veranda', 'Graphic memoir of surfing, grief, and the sea.', 2),
  ('Silicon Shores - Monthly Python and AI - Coding Session', '2027-10-15 20:00:00', 'the bookshop', 'Hands-on Python coding session and AI discussion.', 2),
  ('Inner Compass - The Artists Way - Julia Cameron', '2027-10-16 20:00:00', 'the bookshop', 'Morning pages and creative recovery.', 2),
  ('Curious Cosmos - Alexander: God, King, Man - Edmund Richardson', '2027-10-18 20:00:00', 'the bookshop', 'Ancient leadership, biography, and historical inquiry.', 2),
  ('Serial II - Persians - Lloyd Llewellyn-Jones', '2027-10-21 20:00:00', 'the bookshop', 'Empire chronicles and ancient courts.', 2),
  ('Extra Work - 80,000 Hours - Benjamin Todd', '2027-10-22 20:00:00', 'the bookshop', 'Meaningful careers and impact.', 2),
  ('Movie night - Regime Change', '2027-10-23 20:00:00', 'the bookshop', 'Documentary screening and media discussion.', 3),
  ('Wanderlust Wayfarers - Northbound - Naomi Arnold', '2027-10-25 20:00:00', 'the bookshop', 'Hiking New Zealand and mountain trails.', 2),
  ('Book Circle - Departure(s) - Julian Barnes', '2027-10-26 20:00:00', 'the bookshop', 'Memory, time, and late-career reflections.', 2),
  ('Fantasy and Superheros - The Seven Moons of Maali Almeida - Shehan Karunatilaka', '2027-10-27 20:00:00', 'the bookshop', 'Afterlife satire and magical realism.', 2),
  ('Design - The Art of Noticing - Rob Walker', '2027-10-28 20:00:00', 'the bookshop', 'Observation, creativity, and everyday design.', 2),
  ('Social Network - Daddy Issues - Sofia Franklyn', '2027-10-29 20:00:00', 'the bookshop veranda', 'Pop culture, humor, and social chat.', 3),
  ('Poetry night - The Sea: A Love Story - Sophie Blackall', '2027-10-30 20:00:00', 'the bookshop', 'Illustrated verse and ocean reflections.', 2),
  ('Curious Cosmos - The Brilliance of Dolphins - Kelly Jaakkola', '2027-11-01 20:00:00', 'the bookshop', 'Exploring dolphin cognition, ocean acoustics, and marine life.', 2),
  ('Colourful kitchen - Uncommon Grounds - Mark Pendergrast', '2027-11-03 18:00:00', 'the bookshop - kitchen', 'Coffee history and brewing session.', 1),
  ('The Lineup - Amazing Surf Stories - Alex Wade', '2027-11-04 20:00:00', 'the bookshop veranda', 'Classic surf tales and coastal riders.', 2),
  ('Silicon Shores - The AGI Chronicles - Kevin Roose', '2027-11-05 20:00:00', 'the bookshop', 'AI race, superintelligence, and tech debate.', 2),
  ('Inner Compass - The Work of Philosophy - Jared Henderson', '2027-11-06 20:00:00', 'the bookshop', 'Reclaiming the life of the mind.', 2),
  ('Wanderlust Wayfarers - On the Hippie Trail - Rick Steves', '2027-11-08 20:00:00', 'the bookshop', 'Classic overland routes from Istanbul to Kathmandu.', 2),
  ('Investigating crime - A Case of Exploding Mangoes - Mohammed Hanif', '2027-11-09 20:00:00', 'the bookshop', 'Political satire and intrigue.', 2),
  ('Japan Explorer - Zen and Ghibli - Toshio Suzuki', '2027-11-10 20:00:00', 'the bookshop', 'Studio Ghibli craft and Zen philosophy.', 2),
  ('Serial II - Babylon - Paul Kriwaczek', '2027-11-11 20:00:00', 'the bookshop', 'Mesopotamian origins in installments.', 2),
  ('Extra Work - Social Capital at Work - John Burrows', '2027-11-12 20:00:00', 'the bookshop', 'Trust, engagement, and teams.', 2),
  ('Movie night - In Waves', '2027-11-13 20:00:00', 'the bookshop', 'Graphic-novel-inspired visual cinema.', 3),
  ('Curious Cosmos - When the Forest Breathes - Suzanne Simard', '2027-11-15 20:00:00', 'the bookshop', 'Forest ecology, underground networks, and resilience.', 2),
  ('Fantasy and Superheros - The Magic Books - Anne Lawrence-Mathers', '2027-11-17 20:00:00', 'the bookshop', 'Medieval manuscripts and enchantment.', 2),
  ('Design - Hot Type - Jeff Jarvis', '2027-11-18 20:00:00', 'the bookshop', 'Typography, printing presses, and media design.', 2),
  ('Social Network - Look What You Made Me Do - John Lanchester', '2027-11-19 20:00:00', 'the bookshop veranda', 'Satire and modern social commentary.', 3),
  ('Poetry night - Where the Earth Meets the Sky - Louise K. Blight', '2027-11-20 20:00:00', 'the bookshop', 'Seabirds, coast, and poetic prose.', 2),
  ('Wanderlust Wayfarers - Fiesta - Daniel Stables', '2027-11-22 20:00:00', 'the bookshop', 'Spanish festivals, regional culture, and travel.', 2),
  ('Reeses Book Club Tarifa Edition - Free Therapy - Rebecca Ivory', '2027-11-23 20:00:00', 'the bookshop', 'Sharp humor and contemporary fiction.', 2),
  ('Colourful kitchen - Love & Lemons: Pop of Flavour - Jeanine Donofrio', '2027-11-24 18:00:00', 'the bookshop - kitchen', 'Bright vegetarian cooking and seasonal produce.', 1),
  ('The Lineup - Native Moments - Nic Schuck', '2027-11-25 20:00:00', 'the bookshop veranda', 'Surfing, travel, and ocean awareness.', 2),
  ('Silicon Shores - Coding session Python - Data & Books', '2027-11-26 20:00:00', 'the bookshop', 'Python workshop for readers and builders.', 2),
  ('Inner Compass - The Law of the Sublime - Robert Greene', '2027-11-27 20:00:00', 'the bookshop', 'Awe, perspective, and mastery.', 2),
  ('Curious Cosmos - A World Appears - Michael Pollan', '2027-11-29 20:00:00', 'the bookshop', 'A journey into consciousness, perception, and science.', 2),
  ('Japan Explorer - Shikoku Pilgrimage - Lonely Planet', '2027-12-01 20:00:00', 'the bookshop', 'Temple walks and sacred routes in Japan.', 2),
  ('Serial II - Assyria - Eckart Frahm', '2027-12-02 20:00:00', 'the bookshop', 'Rise and fall of an ancient empire.', 2),
  ('Extra Work - The Wellbeing Imperative - Ian P. Collins', '2027-12-03 20:00:00', 'the bookshop', 'Sustainable performance and health.', 2),
  ('Movie night - My Neighbor Totoro', '2027-12-04 20:00:00', 'the bookshop', 'Classic animated film screening and discussion.', 3),
  ('Wanderlust Wayfarers - Small Earthquakes - Shafik Meghji', '2027-12-06 20:00:00', 'the bookshop', 'Journeys through South America and history.', 2),
  ('Fantasy and Superheros - Languishing under Glass - Jason Erik Lundberg', '2027-12-08 20:00:00', 'the bookshop', 'Speculative short fiction and worldbuilding.', 2),
  ('Design - On the Mark - Florence Hazrat', '2027-12-09 20:00:00', 'the bookshop', 'Punctuation history and editorial craft.', 2),
  ('Social Network - Lies We Live With - Anthony Shieh', '2027-12-10 20:00:00', 'the bookshop veranda', 'Social essays and evening drinks.', 3),
  ('Poetry night - Counting Penguins - Peter John Watson', '2027-12-11 20:00:00', 'the bookshop', 'Polar imagery and open mic.', 2),
  ('Curious Cosmos - The Butterfly Season - Lea Korsgaard', '2027-12-13 20:00:00', 'the bookshop', 'Nature mysteries, metamorphosis, and wonder.', 2),
  ('Book Circle - Transcription - Ben Lerner', '2027-12-14 20:00:00', 'the bookshop', 'Obsession, archival work, and fiction.', 2),
  ('Colourful kitchen - Eating with the Sun - Megan Zhang', '2027-12-15 18:00:00', 'the bookshop - kitchen', 'Food, family, and the Chinese calendar.', 1),
  ('The Lineup - Water Music - David Rearwin', '2027-12-16 20:00:00', 'the bookshop veranda', 'Journeyman surf adventures.', 2),
  ('Silicon Shores - How to Talk to AI - Jamie Bartlett', '2027-12-17 20:00:00', 'the bookshop', 'Human-AI interaction and society.', 2),
  ('Inner Compass - White Nights - Fyodor Dostoevsky', '2027-12-18 20:00:00', 'the bookshop', 'Longing, memory, and classic novellas.', 2),
  ('Wanderlust Wayfarers - The Wilder Way - Eva zu Beck', '2027-12-20 20:00:00', 'the bookshop', 'Nomadic travel, slow roads, and storytelling.', 2),
  ('Japan Explorer - The Museum of Silence - Yoko Ogawa', '2027-12-22 20:00:00', 'the bookshop', 'Quiet Japanese fiction and memory.', 2),
  ('Serial II - Weavers, Scribes, and Kings - Amanda H. Podany', '2027-12-23 20:00:00', 'the bookshop', 'Near Eastern chronicles.', 2),
  ('Extra Work - Life in Perspective - Tiago Forte', '2027-12-24 20:00:00', 'the bookshop', 'Annual reviews and personal planning.', 2),
  ('Movie night - Before Sunrise', '2027-12-25 20:00:00', 'the bookshop', 'Romantic drama screening and Q&A.', 3),
  ('Curious Cosmos - Blue Mind - Wallace J. Nichols', '2027-12-27 20:00:00', 'the bookshop', 'How water shapes wellbeing and calm in Tarifa.', 2),
  ('Investigating crime - The Keeper - Tana French', '2027-12-28 20:00:00', 'the bookshop', 'Psychological tension, investigation, and atmosphere.', 2),
  ('Fantasy and Superheros - The First Fossil Hunters - Adrienne Mayor', '2027-12-29 20:00:00', 'the bookshop', 'Mythology, monsters, and ancient science.', 2),
  ('Design - Daily Rituals - Mason Currey', '2027-12-30 20:00:00', 'the bookshop', 'Creative habits and studio routines.', 2),
  ('Social Network - Everything to the Sea - Alicia Upano', '2027-12-31 20:00:00', 'the bookshop veranda', 'Coastal community social night.', 3);

COMMIT;
```[cite: 3]
