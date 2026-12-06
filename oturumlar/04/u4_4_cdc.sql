
.pager off

-- Oturum 4 | Uygulama 4: CDC olaylarını hat tablosuna uygulamak

-- Adım 1: hat tablosu
CREATE TABLE IF NOT EXISTS lake.silver.hat AS
SELECT DISTINCT
       line_name AS hat,
       trim(replace(line, '"', '')) AS guzergah,
       0::BIGINT AS _lsn
FROM lake.silver.toplu_ulasim
WHERE transition_date < DATE '2024-02-01';

-- Adım 2: şema evrimi
ALTER TABLE lake.silver.hat
ADD COLUMN IF NOT EXISTS acilis_tarihi DATE;

-- Adım 3: olay görünümü
CREATE OR REPLACE VIEW hat_olay AS
SELECT lsn, op,
       coalesce(after.hat, before.hat) AS hat,
       after.guzergah AS guzergah,
       after.acilis_tarihi AS acilis_tarihi
FROM read_json('veri/cdc/hat_olaylari.json');

-- Adım 4: hat başına son olay
CREATE OR REPLACE VIEW hat_son_olay AS
SELECT *
FROM hat_olay
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY hat
    ORDER BY lsn DESC
) = 1;

SELECT op, count(*) AS hat
FROM hat_son_olay
GROUP BY ALL
ORDER BY op;

-- Adım 5: olayların tabloya uygulanması
MERGE INTO lake.silver.hat AS h
USING hat_son_olay AS o
ON h.hat = o.hat

WHEN MATCHED AND o.op = 'd' THEN
    DELETE

WHEN MATCHED AND o.lsn > h._lsn THEN
    UPDATE SET
        guzergah = o.guzergah,
        acilis_tarihi = o.acilis_tarihi,
        _lsn = o.lsn

WHEN NOT MATCHED AND o.op <> 'd' THEN
    INSERT (hat, guzergah, _lsn, acilis_tarihi)
    VALUES (o.hat, o.guzergah, o.lsn, o.acilis_tarihi);

-- Adım 6: kontrol
SELECT count(*) AS satir,
       count(acilis_tarihi) AS acilis_tarihli,
       (SELECT guzergah
        FROM lake.silver.hat
        WHERE hat = '500T') AS guzergah_500t,
       (SELECT count(*)
        FROM iceberg_snapshots('lake.silver.hat')) AS snapshot,
       (SELECT count(*) FROM (
            (SELECT hat
             FROM lake.silver.hat
             EXCEPT
             SELECT line_name
             FROM lake.silver.toplu_ulasim
             WHERE transition_date >= DATE '2024-02-01')
            UNION ALL
            (SELECT line_name
             FROM lake.silver.toplu_ulasim
             WHERE transition_date >= DATE '2024-02-01'
             EXCEPT
             SELECT hat
             FROM lake.silver.hat)
       )) AS fark
FROM lake.silver.hat;

-- İleri görev: mantıksal silme

DROP TABLE IF EXISTS lake.silver.hat_mantiksal;

CREATE TABLE lake.silver.hat_mantiksal AS
SELECT DISTINCT
       line_name AS hat,
       trim(replace(line, '"', '')) AS guzergah,
       0::BIGINT AS _lsn,
       NULL::DATE AS acilis_tarihi,
       false AS silindi
FROM lake.silver.toplu_ulasim
WHERE transition_date < DATE '2024-02-01';

-- ③ Mantıksal silme MERGE işlemi
MERGE INTO lake.silver.hat_mantiksal AS h
USING hat_son_olay AS o
ON h.hat = o.hat

WHEN MATCHED AND o.lsn > h._lsn THEN
    UPDATE SET
        guzergah = CASE
            WHEN o.op = 'd' THEN h.guzergah
            ELSE o.guzergah
        END,
        acilis_tarihi = CASE
            WHEN o.op = 'd' THEN h.acilis_tarihi
            ELSE o.acilis_tarihi
        END,
        _lsn = o.lsn,
        silindi = (o.op = 'd')

WHEN NOT MATCHED AND o.op <> 'd' THEN
    INSERT (hat, guzergah, _lsn, acilis_tarihi, silindi)
    VALUES (o.hat, o.guzergah, o.lsn, o.acilis_tarihi, false);

-- İleri görev kontrolü
SELECT
    count(*) AS satir,
    count(*) FILTER (WHERE silindi) AS silinen
FROM lake.silver.hat_mantiksal;
