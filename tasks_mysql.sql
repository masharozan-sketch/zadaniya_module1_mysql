CREATE DATABASE conferences ;
USE conferences;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  fio VARCHAR(150) NOT NULL,
  b_day DATE,
  email VARCHAR(100),
  phone VARCHAR(20)
);

CREATE TABLE types (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE rooms (
  id INT AUTO_INCREMENT PRIMARY KEY,
  type_id INT NOT NULL,
  seats INT,
  FOREIGN KEY (type_id) REFERENCES types(id)
);

CREATE TABLE payments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  method ENUM('Очное посещение','СБП'),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  room_id INT NOT NULL,
  payment_id INT NOT NULL,
  status ENUM('Новая','Мероприятие назначено','Завершено'),
  created_at DATETIME,
  ended_at DATETIME,
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (room_id) REFERENCES rooms(id),
  FOREIGN KEY (payment_id) REFERENCES payments(id)
);

INSERT INTO users(id, fio, b_day, email, phone) VALUES
(1, 'Смирнова Анна Павловна', '1995-04-12', 'anna@mail.ru', ''),
(2, 'Кузнецов Павел Игоревич', '1983-09-23', '', '+79001112233'),
(3, 'Орлова Мария Дмитриевна', '1978-12-01', '', '');

INSERT INTO types(id, name) VALUES
(5, 'Аудитория'),
(6, 'Коворкинг'),
(7, 'Кинозал');

INSERT INTO rooms(id, type_id, seats) VALUES
(20, 5, 80),
(21, 6, 25),
(22, 7, 120);

INSERT INTO payments(id, user_id, method) VALUES
(30, 1, 'Очное посещение'),
(31, 2, 'Очное посещение'),
(32, 3, 'СБП');

INSERT INTO requests(id, user_id, room_id, payment_id, status, created_at, ended_at) VALUES
(40, 1, 20, 30, 'Мероприятие назначено', '2026-02-01', '2026-02-05'),
(41, 2, 21, 31, 'Завершено', '2026-03-10', '2026-03-12'),
(42, 3, 22, 32, 'Новая', '2026-04-15', NULL);

-- 1. Все пользователи
SELECT * FROM users;

-- 2. Пользователи с пустым email
SELECT fio, email FROM users WHERE email = '';

-- 3. Типы помещений по алфавиту
SELECT name FROM types ORDER BY name;

-- 4. Два помещения с наибольшим числом мест
SELECT * FROM rooms ORDER BY seats DESC LIMIT 2;

-- 5. Пользователи, родившиеся после 1985, по дате рождения
SELECT fio, birth FROM users
WHERE YEAR(birth) > 1985
ORDER BY birth;

-- 6. Тип и количество помещений этого типа
SELECT name, COUNT(rooms.id) FROM types
JOIN rooms ON rooms.type_id = types.id
GROUP BY name;

-- 7. Номер заявки, ФИО, тип помещения и статус
SELECT requests.id, fio, name, status FROM requests
JOIN users ON user_id = users.id
JOIN rooms ON room_id = rooms.id
JOIN types ON rooms.type_id = types.id;

-- 8. Количество заявок по статусам
SELECT status, COUNT(*) FROM requests GROUP BY status;

-- 9. ФИО и способ оплаты для пользователей с записью в payments
SELECT fio, method FROM users
JOIN payments ON payments.user_id = users.id;

-- 10. Пользователи с назначенной заявкой: всего заявок, назначенных, первая и последняя дата
SELECT fio, COUNT(requests.id), SUM(status = 'Мероприятие назначено'),
       MIN(created_at), MAX(created_at)
FROM users
JOIN requests ON user_id = users.id
WHERE status = 'Мероприятие назначено'
GROUP BY fio
ORDER BY COUNT(requests.id) DESC;