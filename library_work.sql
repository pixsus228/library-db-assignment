-- Частина I: DDL (Створення таблиць)
CREATE TABLE genres (
    genre_id SERIAL PRIMARY KEY,
    genre_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE authors (
    author_id SERIAL PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    birth_year SMALLINT CHECK (birth_year > 0),
    country VARCHAR(60) DEFAULT 'Невідомо'
);

CREATE TABLE books (
    book_id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    author_id INTEGER NOT NULL REFERENCES authors(author_id),
    genre_id INTEGER NOT NULL REFERENCES genres(genre_id),
    published_year SMALLINT NOT NULL,
    total_copies INTEGER DEFAULT 1 CHECK (total_copies >= 0),
    available_copies INTEGER DEFAULT 1 CHECK (available_copies >= 0),
    description TEXT
);

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE,
    registered_at DATE DEFAULT CURRENT_DATE,
    is_active BOOLEAN DEFAULT TRUE,
    phone VARCHAR(20) DEFAULT NULL
);

CREATE TABLE borrowings (
    borrowing_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    book_id INTEGER NOT NULL REFERENCES books(book_id),
    borrowed_at DATE NOT NULL,
    due_date DATE NOT NULL,
    returned_at DATE
);

CREATE TABLE reviews (
    review_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    book_id INTEGER NOT NULL REFERENCES books(book_id),
    rating SMALLINT CHECK (rating BETWEEN 1 AND 5),
    comment_text TEXT,
    reviewed_at DATE DEFAULT CURRENT_DATE
);

-- Частина II: DML (Наповнення даними)
INSERT INTO genres (genre_name) VALUES 
('Фантастика'), ('Детектив'), ('Роман'), ('Наукова фантастика'), ('Біографія');

INSERT INTO authors (first_name, last_name, birth_year, country) VALUES
('Іван', 'Франко', 1856, 'Україна'),
('Ліна', 'Костенко', 1930, 'Україна'),
('Джордж', 'Орвелл', 1903, 'Велика Британія'),
('Агата', 'Крісті', 1890, 'Велика Британія'),
('Айзек', 'Азімов', 1920, 'США');

INSERT INTO books (title, author_id, genre_id, published_year, total_copies, available_copies) VALUES
('Захар Беркут', 1, 3, 1883, 3, 3),
('1984', 3, 1, 1949, 5, 4),
('Вбивство Роджера Екроіда', 4, 2, 1926, 4, 4),
('Я, Робот', 5, 4, 1950, 2, 2);

INSERT INTO users (username, email, is_active) VALUES 
('olena_koval', 'olena@example.com', TRUE),
('mykola_p', 'mykola@example.com', TRUE),
('banned_user', 'banned@example.com', FALSE);

-- Частина III: DQL (Запити)
-- Завдання 3.1: Список всіх книг
SELECT title, published_year, available_copies FROM books ORDER BY published_year DESC;

-- Завдання 3.2: Активні користувачі
SELECT username, email FROM users WHERE is_active = TRUE;

-- Завдання 3.3: Книги конкретного жанру (Фантастика)
SELECT b.title FROM books b JOIN genres g ON b.genre_id = g.genre_id WHERE g.genre_name = 'Фантастика';

-- Завдання 3.8: Прострочені повернення
SELECT u.username, b.title, (CURRENT_DATE - br.due_date) AS days_overdue
FROM borrowings br
JOIN users u ON br.user_id = u.user_id
JOIN books b ON br.book_id = b.book_id
WHERE br.due_date < CURRENT_DATE AND br.returned_at IS NULL;

-- Завдання 3.11: Топ-3 читача
SELECT u.username, COUNT(br.borrowing_id) AS total_borrowed
FROM users u
JOIN borrowings br ON u.user_id = br.user_id
GROUP BY u.username
ORDER BY total_borrowed DESC
LIMIT 3;