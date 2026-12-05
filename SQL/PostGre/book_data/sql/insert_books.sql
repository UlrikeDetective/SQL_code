BEGIN;

-- =============================================================================
-- 1. INSERT NEW AUTHORS (Skipped if already present in database)
-- =============================================================================
BEGIN;

INSERT INTO authors (first_name, last_name, bio)
VALUES
  ('Daisuke', 'Hosomi', 'Japanese author and minimalist writer.'),
  ('Kevin', 'Kwan', 'Singaporean-born American novelist known for satirical contemporary fiction.'),
  ('Tim', 'Hannigan', 'British travel writer and author.'),
  ('Rachel', 'Cusk', 'Canadian-born British novelist and essayist.'),
  ('Henry', 'Miller', 'American writer and artist known for twentieth-century literary works.'),
  ('Gerald', 'Durrell', 'British naturalist, zookeeper, author, and conservationist.'),
  ('Tadao', 'Ando', 'Pritzker Prize-winning Japanese architect.'),
  ('Susanne', 'Hakenbeck', 'Archaeologist and author.'),
  ('Megan', 'Zhang', 'Writer, chef, and culinary researcher.'),
  ('Yoko', 'Ogawa', 'Acclaimed Japanese novelist and short story writer.'),
  ('Elaine Hsieh', 'Yu', 'Taiwanese-American writer and satirist.'),
  ('Miyako', 'Watanabe', 'Japanese author and essayist.'),
  ('Yoko', 'Tawada', 'Japanese writer who writes in both Japanese and German.'),
  ('Emily', 'Stone', 'Contemporary romance author.'),
  ('Tessa', 'Bailey', 'Bestselling contemporary romance novelist.'),
  ('Maren', 'Moore', 'Contemporary romance author.'),
  ('Hannah', 'Bird', 'Holiday romance author.'),
  ('Lauren', 'Blakely', 'Contemporary romance author.'),
  ('Morgan', 'Elizabeth', 'Contemporary romance author.'),
  ('Chloe', 'Liese', 'Contemporary romance author.'),
  ('Falon', 'Ballard', 'Contemporary romance author.'),
  ('Victoria', 'Lavine', 'Contemporary romance author.'),
  ('Chelsea', 'Curto', 'Contemporary romance author.'),
  ('Julie', 'Murphy', 'Bestselling romance and young adult author.'),
  ('Karissa', 'Kinword', 'Holiday romance author.'),
  ('Navessa', 'Allen', 'Contemporary and dark romance author.'),
  ('Katherine', 'May', 'British writer known for works on rest, seasons, and life transitions.'),
  ('Meg', 'Mason', 'Australian novelist and journalist.'),
  ('Fyodor', 'Dostoevsky', 'Nineteenth-century Russian novelist and short story writer.'),
  ('Virginia', 'Woolf', 'English modernist writer and essayist.'),
  ('Mieko', 'Kawakami', 'Japanese novelist and poet.'),
  ('Seicho', 'Matsumoto', 'Influential Japanese mystery and crime novelist.'),
  ('Lonely', 'Planet', 'Global travel media and guidebook publisher.'),
  ('Toby', 'Wilkinson', 'Historian of ancient history.'),
  ('Various', 'Authors', 'Various authors.')
ON CONFLICT (first_name, last_name) DO NOTHING;

COMMIT;
-- DO UPDATE SET bio = EXCLUDED.bio 
-- WHERE authors.bio IS NULL OR authors.bio = ''



-- =============================================================================
-- 2. INSERT BOOKS
-- =============================================================================
BEGIN;

INSERT INTO books (title, isbn, author_id, genre_id, released_year, price, stock_quantity, pages, hashtags)
VALUES
  ('Let Go: 50 Lessons from Japanese Minimalism to Set You Free', '9781787704619', (SELECT id FROM authors WHERE first_name = 'Daisuke' AND last_name = 'Hosomi' LIMIT 1), 10, 2023, 16.99, 9, 208, '#minimalism #japanesewisdom #simplicity #mindfulness'),
  ('Very Old Money', '9780525520146', (SELECT id FROM authors WHERE first_name = 'Kevin' AND last_name = 'Kwan' LIMIT 1), 9, 2025, 28.99, 8, 384, '#satire #wealth #contemporaryfiction #drama'),
  ('The Pathless Land: Finding a Way Across Ireland', '9781783529124', (SELECT id FROM authors WHERE first_name = 'Tim' AND last_name = 'Hannigan' LIMIT 1), 6, 2024, 24.95, 6, 304, '#ireland #travel #walking #nature'),
  ('Outline', '9780374227920', (SELECT id FROM authors WHERE first_name = 'Rachel' AND last_name = 'Cusk' LIMIT 1), 9, 2014, 17.00, 8, 256, '#literaryfiction #athens #conversations #novel'),
  ('The Colossus of Maroussi', '9780811201094', (SELECT id FROM authors WHERE first_name = 'Henry' AND last_name = 'Miller' LIMIT 1), 6, 1941, 18.95, 6, 256, '#greece #travel #classics #essays'),
  ('My Family and Other Animals', '9780143039020', (SELECT id FROM authors WHERE first_name = 'Gerald' AND last_name = 'Durrell' LIMIT 1), 5, 1956, 16.99, 10, 384, '#corfu #animals #memoir #humor #classics'),
  ('Towards Light: A Philosophy of Life and Architecture', '9780847899123', (SELECT id FROM authors WHERE first_name = 'Tadao' AND last_name = 'Ando' LIMIT 1), 13, 2024, 35.00, 6, 240, '#architecture #philosophy #japan #design'),
  ('Crossing the Danube', '9781789147896', (SELECT id FROM authors WHERE first_name = 'Susanne' AND last_name = 'Hakenbeck' LIMIT 1), 2, 2024, 26.00, 5, 320, '#danube #archaeology #europe #history'),
  ('Eating with the Sun: A Memoir of Food, Family, and the Chinese Calendar', '9780593654123', (SELECT id FROM authors WHERE first_name = 'Megan' AND last_name = 'Zhang' LIMIT 1), 5, 2025, 28.00, 7, 304, '#memoir #food #chinese #family #seasons'),
  ('The Museum of Silence', '9781646221455', (SELECT id FROM authors WHERE first_name = 'Yoko' AND last_name = 'Ogawa' LIMIT 1), 9, 2024, 18.95, 9, 240, '#japanesefiction #memory #quiet #novel'),
  ('Ugliest Dumpling: A Memoir', '9781668012345', (SELECT id FROM authors WHERE first_name = 'Elaine Hsieh' AND last_name = 'Yu' LIMIT 1), 5, 2025, 27.99, 7, 288, '#memoir #humor #identity #satire'),
  ('Tales of Green Tea', '9781787705906', (SELECT id FROM authors WHERE first_name = 'Miyako' AND last_name = 'Watanabe' LIMIT 1), 9, 2024, 17.50, 8, 224, '#japanesefiction #tea #cozy #sliceoflife'),
  ('Archipelago of the Sun', '9780811236127', (SELECT id FROM authors WHERE first_name = 'Yoko' AND last_name = 'Tawada' LIMIT 1), 9, 2025, 18.00, 6, 240, '#japanesefiction #speculativefiction #travel #language'),
  ('Yours for the Season', '9781668034569', (SELECT id FROM authors WHERE first_name = 'Emily' AND last_name = 'Stone' LIMIT 1), 8, 2024, 17.99, 8, 352, '#romance #holiday #winter #cozy'),
  ('Window Shopping', '9780063042315', (SELECT id FROM authors WHERE first_name = 'Tessa' AND last_name = 'Bailey' LIMIT 1), 8, 2021, 17.99, 9, 368, '#romance #holiday #christmas #romcom'),
  ('The Mistletoe Bet', '9781538756126', (SELECT id FROM authors WHERE first_name = 'Maren' AND last_name = 'Moore' LIMIT 1), 8, 2024, 16.99, 7, 320, '#romance #holiday #christmas #bet'),
  ('That Christmas Kind of Feeling', '9781804994566', (SELECT id FROM authors WHERE first_name = 'Hannah' AND last_name = 'Bird' LIMIT 1), 8, 2024, 16.99, 6, 304, '#romance #christmas #winter #cozy'),
  ('My Favourite Holidate', '9781538748121', (SELECT id FROM authors WHERE first_name = 'Lauren' AND last_name = 'Blakely' LIMIT 1), 8, 2024, 17.99, 7, 336, '#romance #holiday #romcom'),
  ('Tis the Season for Revenge', '9781538739129', (SELECT id FROM authors WHERE first_name = 'Morgan' AND last_name = 'Elizabeth' LIMIT 1), 8, 2023, 17.99, 8, 352, '#romance #christmas #holiday #romcom'),
  ('The Mistletoe Motive', '9781541604124', (SELECT id FROM authors WHERE first_name = 'Chloe' AND last_name = 'Liese' LIMIT 1), 8, 2022, 16.99, 7, 256, '#romance #christmas #holiday #grumpyxsunshine'),
  ('All I Want Is You', '9780593641239', (SELECT id FROM authors WHERE first_name = 'Falon' AND last_name = 'Ballard' LIMIT 1), 8, 2024, 17.99, 7, 368, '#romance #holiday #winter'),
  ('Any Trope But You', '9781250897121', (SELECT id FROM authors WHERE first_name = 'Victoria' AND last_name = 'Lavine' LIMIT 1), 8, 2025, 18.99, 6, 336, '#romance #romcom #contemporary'),
  ('Same Time Next Year', '9780063389120', (SELECT id FROM authors WHERE first_name = 'Tessa' AND last_name = 'Bailey' LIMIT 1), 8, 2025, 18.99, 9, 352, '#romance #holiday #winter #newyear'),
  ('Booked for the Holidays', '9781538767122', (SELECT id FROM authors WHERE first_name = 'Chelsea' AND last_name = 'Curto' LIMIT 1), 8, 2024, 17.99, 7, 320, '#romance #holiday #christmas'),
  ('Dashing All the Way', '9781538768129', (SELECT id FROM authors WHERE first_name = 'Chelsea' AND last_name = 'Curto' LIMIT 1), 8, 2025, 17.99, 7, 336, '#romance #holiday #christmas #winter'),
  ('A Holly Jolly Ever After', '9780593441237', (SELECT id FROM authors WHERE first_name = 'Julie' AND last_name = 'Murphy' LIMIT 1), 8, 2024, 18.99, 8, 320, '#romance #christmas #holiday #romcom'),
  ('Christmas in Coconut Creek', '9781538759127', (SELECT id FROM authors WHERE first_name = 'Karissa' AND last_name = 'Kinword' LIMIT 1), 8, 2024, 16.99, 6, 304, '#romance #christmas #tropical #holiday'),
  ('Wreck the Halls', '9780063389236', (SELECT id FROM authors WHERE first_name = 'Tessa' AND last_name = 'Bailey' LIMIT 1), 8, 2024, 18.99, 8, 368, '#romance #christmas #holiday #rockstar'),
  ('A Merry Little Meet Cute', '9780593440988', (SELECT id FROM authors WHERE first_name = 'Julie' AND last_name = 'Murphy' LIMIT 1), 8, 2023, 18.99, 8, 304, '#romance #christmas #holiday #romcom'),
  ('Twelve Loves of Christmas', '9781538761236', (SELECT id FROM authors WHERE first_name = 'Various' AND last_name = 'Authors' LIMIT 1), 8, 2024, 16.99, 6, 288, '#romance #christmas #holiday #anthology'),
  ('Snowed In', '9781538765128', (SELECT id FROM authors WHERE first_name = 'Navessa' AND last_name = 'Allen' LIMIT 1), 8, 2024, 17.99, 7, 352, '#romance #winter #snow #holiday'),
  ('Wintering: The Power of Rest and Retreat in Difficult Times', '9780593189481', (SELECT id FROM authors WHERE first_name = 'Katherine' AND last_name = 'May' LIMIT 1), 10, 2020, 17.99, 11, 256, '#winter #rest #mindfulness #memoir #seasons'),
  ('Sorrow and Bliss', '9780802158710', (SELECT id FROM authors WHERE first_name = 'Meg' AND last_name = 'Mason' LIMIT 1), 9, 2020, 18.00, 8, 304, '#literaryfiction #family #relationships #novel'),
  ('White Nights', '9780140449228', (SELECT id FROM authors WHERE first_name = 'Fyodor' AND last_name = 'Dostoevsky' LIMIT 1), 9, 1848, 11.99, 12, 96, '#russianliterature #classics #love #shortnovel'),
  ('A Room of One''s Own', '9780156787338', (SELECT id FROM authors WHERE first_name = 'Virginia' AND last_name = 'Woolf' LIMIT 1), 4, 1929, 14.99, 11, 128, '#feminism #essays #classics #modernism'),
  ('Mrs. Dalloway', '9780156628709', (SELECT id FROM authors WHERE first_name = 'Virginia' AND last_name = 'Woolf' LIMIT 1), 9, 1925, 14.99, 10, 194, '#london #modernism #classics #literaryfiction'),
  ('Writings from Ancient Egypt', '9780140449440', (SELECT id FROM authors WHERE first_name = 'Toby' AND last_name = 'Wilkinson' LIMIT 1), 2, 1990, 19.99, 6, 448, '#ancientegypt #history #texts #classics'),
  ('All the Lovers in the Night', '9781646221141', (SELECT id FROM authors WHERE first_name = 'Mieko' AND last_name = 'Kawakami' LIMIT 1), 9, 2022, 17.95, 9, 208, '#japanesefiction #tokyo #literaryfiction #novel'),
  ('Tokyo Express', '9780143118190', (SELECT id FROM authors WHERE first_name = 'Seicho' AND last_name = 'Matsumoto' LIMIT 1), 9, 1958, 17.00, 8, 224, '#japanesefiction #mystery #trains #tokyo'),
  ('Shikoku Pilgrimage: Japan''s Sacred Temple Walk', '9781838691233', (SELECT id FROM authors WHERE first_name = 'Lonely' AND last_name = 'Planet' LIMIT 1), 6, 2024, 24.99, 7, 256, '#japan #shikoku #pilgrimage #travel #walking')
ON CONFLICT (isbn) DO NOTHING;

COMMIT;
