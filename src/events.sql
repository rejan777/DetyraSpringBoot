-- =====================================================================
-- events.sql
-- Detyra 1: tabela events + 10 evente në 3 qytete (Tiranë, Durrës, Shkodër)
-- Detyra 2: query-t bazë (a)–(f) + sfida registrations me JOIN
-- =====================================================================

-- Fshin tabelat e vjetra që skripti të mund të ekzekutohet sa herë të duash
-- (registrations fshihet e para, sepse varet nga events)
DROP TABLE IF EXISTS registrations;
DROP TABLE IF EXISTS events;

-- Krijon tabelën events; NOT NULL dhe CHECK e mbrojnë nga të dhëna të gabuara
CREATE TABLE events (
    id         SERIAL PRIMARY KEY,
    title      VARCHAR(100) NOT NULL,
    location   VARCHAR(100) NOT NULL,
    start_date DATE NOT NULL,
    capacity   INT NOT NULL CHECK (capacity > 0)
);

-- Shton 10 evente në 3 qytete
INSERT INTO events (title, location, start_date, capacity) VALUES
    ('Java Meetup',              'Tiranë',  '2026-12-15',  50),
    ('Spring Boot Workshop',     'Tiranë',  '2026-12-20',  30),
    ('Hackathon Tirana',         'Tiranë',  '2027-01-10', 120),
    ('SQL per Fillestare',       'Tiranë',  '2027-01-18',  40),
    ('Docker & DevOps Day',      'Durrës',  '2026-12-18',  60),
    ('Frontend Night',           'Durrës',  '2027-01-08',  35),
    ('Code Review Session',      'Durrës',  '2027-01-25',  20),
    ('Startup Pitch Night',      'Shkodër', '2026-12-22',  80),
    ('Git & GitHub Bootcamp',    'Shkodër', '2027-01-12',  25),
    ('AI per Zhvilluesit',       'Shkodër', '2027-02-02', 150);

-- Kriteri i pranimit i detyrës 1: kthen 10 rreshta
SELECT * FROM events;


-- =====================================================================
-- QUERY-T BAZË
-- =====================================================================

-- (a) Eventet në Durrës, të renditura sipas datës
SELECT title, start_date, capacity
FROM events
WHERE location = 'Durrës'
ORDER BY start_date;

-- (b) Eventet me mbi 100 vende (capacity > 100), nga më i madhi te më i vogli
SELECT title, location, capacity
FROM events
WHERE capacity > 100
ORDER BY capacity DESC;

-- (c) 3 eventet më të afërta në kohë: vetëm ato që nuk kanë kaluar (nga sot e tutje),
--     të renditura nga data më e afërt, dhe merren vetëm 3 të parat me LIMIT
SELECT title, location, start_date
FROM events
WHERE start_date >= CURRENT_DATE
ORDER BY start_date
LIMIT 3;

-- (d) Ndryshon kapacitetin e eventit 'Java Meetup' nga 50 në 75
--     (WHERE është i domosdoshëm: pa të, UPDATE ndryshon të GJITHA rreshtat)
UPDATE events
SET capacity = 75
WHERE title = 'Java Meetup';

-- Kontroll pas (d): kapaciteti i ri i 'Java Meetup'
SELECT title, capacity FROM events WHERE title = 'Java Meetup';

-- (e) Fshin eventin 'Code Review Session'
--     (edhe këtu WHERE është i domosdoshëm: pa të, DELETE fshin të gjithë tabelën)
DELETE FROM events
WHERE title = 'Code Review Session';

-- Kontroll pas (e): duhet të kenë mbetur 9 evente
SELECT COUNT(*) AS evente_te_mbetura FROM events;

-- (f) Numri i eventeve për çdo qytet: GROUP BY i bashkon rreshtat me të njëjtin
--     location, ndërsa COUNT(*) numëron sa rreshta ka çdo grup
SELECT location, COUNT(*) AS numri_i_eventeve
FROM events
GROUP BY location
ORDER BY numri_i_eventeve DESC, location;


-- =====================================================================
-- SFIDË SHTESË: tabela registrations me foreign key te events + JOIN
-- =====================================================================

-- Krijon tabelën registrations; event_id është FOREIGN KEY që tregon te events(id),
-- prandaj nuk mund të regjistrohesh në një event që nuk ekziston.
-- ON DELETE CASCADE: kur fshihet një event, fshihen edhe regjistrimet e tij.
-- UNIQUE (event_id, email): i njëjti person nuk regjistrohet dy herë në të njëjtin event.
CREATE TABLE registrations (
    id            SERIAL PRIMARY KEY,
    event_id      INT NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL,
    registered_at TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE (event_id, email)
);

-- Shton pjesëmarrës; event_id gjendet sipas titullit, që të mos varemi nga numrat e id-ve
INSERT INTO registrations (event_id, full_name, email) VALUES
    ((SELECT id FROM events WHERE title = 'Java Meetup'),         'Arben Hoxha',  'arben@example.com'),
    ((SELECT id FROM events WHERE title = 'Java Meetup'),         'Elira Shehu',  'elira@example.com'),
    ((SELECT id FROM events WHERE title = 'Java Meetup'),         'Dritan Kola',  'dritan@example.com'),
    ((SELECT id FROM events WHERE title = 'Hackathon Tirana'),    'Elira Shehu',  'elira@example.com'),
    ((SELECT id FROM events WHERE title = 'Frontend Night'),      'Besa Leka',    'besa@example.com'),
    ((SELECT id FROM events WHERE title = 'Startup Pitch Night'), 'Arben Hoxha',  'arben@example.com');

-- JOIN: liston pjesëmarrësit e eventit 'Java Meetup'.
-- JOIN lidh çdo regjistrim me eventin e vet sipas kushtit r.event_id = e.id
SELECT e.title, e.start_date, r.full_name, r.email
FROM registrations r
JOIN events e ON r.event_id = e.id
WHERE e.title = 'Java Meetup'
ORDER BY r.full_name;

-- Bonus: sa pjesëmarrës ka çdo event. LEFT JOIN i mban edhe eventet pa asnjë regjistrim (0)
SELECT e.title, COUNT(r.id) AS pjesemarres
FROM events e
LEFT JOIN registrations r ON r.event_id = e.id
GROUP BY e.id, e.title
ORDER BY pjesemarres DESC, e.title;

-- Sfida e detyrës 1 (ekzekutoje veçmas): dështon për shkak të CHECK (capacity > 0)
-- INSERT INTO events (title, location, start_date, capacity)
-- VALUES ('Event Bosh', 'Tiranë', '2027-03-01', 0);
