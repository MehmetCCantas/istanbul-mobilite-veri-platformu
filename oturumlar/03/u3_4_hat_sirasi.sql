
-- Oturum 3 | Uygulama 4: hatta göre sıralı tablo

-- Adım 1: Silver tablosunun hatta göre sıralı kopyası
DROP TABLE IF EXISTS lake.silver.toplu_ulasim_hat;

CREATE TABLE lake.silver.toplu_ulasim_hat AS
SELECT *
FROM lake.silver.toplu_ulasim
ORDER BY line_name;


-- Adım 2: M2'nin yolculuğu, normal Silver tablosundan
EXPLAIN ANALYZE
SELECT sum(number_of_passage)
FROM lake.silver.toplu_ulasim
WHERE line_name = 'M2';


-- Adım 3: M2'nin yolculuğu, hatta göre sıralı kopyadan
EXPLAIN ANALYZE
SELECT sum(number_of_passage)
FROM lake.silver.toplu_ulasim_hat
WHERE line_name = 'M2';


-- Adım 4: Ocak'ın yolculuğu, hatta göre sıralı kopyadan
EXPLAIN ANALYZE
SELECT sum(number_of_passage)
FROM lake.silver.toplu_ulasim_hat
WHERE transition_date < DATE '2024-02-01';


-- İleri görev: Aya göre bölünmüş ve hatta göre sıralı tablo
DROP TABLE IF EXISTS lake.silver.toplu_ulasim_ay_hat;

CREATE TABLE lake.silver.toplu_ulasim_ay_hat
PARTITIONED BY (ay) AS
SELECT *
FROM lake.silver.toplu_ulasim
ORDER BY line_name;


-- M2'nin yolculuğu, aya göre bölünmüş ve hatta göre sıralı tablodan
EXPLAIN ANALYZE
SELECT sum(number_of_passage)
FROM lake.silver.toplu_ulasim_ay_hat
WHERE line_name = 'M2';


-- Ocak'ın yolculuğu, aya göre bölünmüş ve hatta göre sıralı tablodan
EXPLAIN ANALYZE
SELECT sum(number_of_passage)
FROM lake.silver.toplu_ulasim_ay_hat
WHERE transition_date < DATE '2024-02-01';
