-- Uygulama 1: toplu ulaşımın en yoğun saati.
-- İstek: toplu ulaşım planlama ekibi ek seferlerin saatini belirleyecek ve platformdan tek bir cevap bekliyor:
-- günün hangi saatinde en çok yolculuk yapılıyor?
-- Model her saat için bir satır üretir. Kolonlar: saat ve o saatteki toplam yolculuk (yolculuk).
-- Saat bilgisini taşıyan modeli projede bulun ve ref ile okuyun.
-- SELECT'i bu satırların altına yazın ve kaydedin (Ctrl+S).
-- Çalıştırma, dbt terminalinde: dbt-core run --select toplu_ulasim+
-- Mevcut açıklama satırları...

SELECT
    transition_hour AS saat,
    SUM(number_of_passage) AS yolculuk
FROM {{ ref('toplu_ulasim') }}
GROUP BY transition_hour