# 0001 Mimari: batch, streaming ve tablo formatı

Durum: Önerildi
Tarih: 23 Kasım 2026

## Bağlam

Projenin iki temel veri işleme ihtiyacı bulunmaktadır:

Aylık hat raporu: Her ayın kapanışından sonra hat ve ilçe bazında yolcu toplamlarının hesaplanması.

Durak yoğunluğu: 5 dakikadan eski olmayan geçiş sayılarının takip edilmesi ve yoğunluk eşiği aşıldığında alarm üretilmesi.

Bu iki ihtiyaç farklı gecikme hedeflerine sahiptir. Aylık raporlama için bir günlük gecikme yeterliyken durak yoğunluğu için en fazla 5 dakikalık gecikme gerekmektedir.

Ayrıca maliyet, veri erişimi, güvenlik ve veri yönetimi de mimari seçiminde dikkate alınmalıdır.
## Karar

Aylık raporlama için Batch Processing, 5 dakikalık durak yoğunluğu takibi ve alarm sistemi için Kafka ve Spark Structured Streaming kullanılarak hibrit mimari tercih edilmiştir. Ortak tablo formatı olarak Apache Iceberg, katalog yönetimi için Apache Polaris seçilmiştir.

## Gerekçe

Gecikme:

Aylık hat raporlarında bir günlük gecikme kabul edilebilir.

Durak yoğunluğunda 5 dakikadan eski olmayan veriler gereklidir.

Bu nedenle iki farklı işleme yaklaşımı birlikte kullanılmalıdır.

Maliyet:

Batch işlemleri yalnızca ihtiyaç duyulan zamanlarda çalıştırılarak kaynak tüketimi azaltılabilir.

Streaming bileşenleri sürekli çalışacağı için ek kaynak ve işletim maliyeti oluşturur.

Hibrit mimari, her iş için uygun maliyetli işleme yönteminin seçilmesini sağlar.

Yönetişim:

Verilere erişim yetkilendirme ve izleme mekanizmalarıyla yönetilmelidir.

Kişisel veri içeren sentetik veriler maskelenmelidir.

Apache Polaris merkezi katalog yönetimi sağlar.

Elenen seçenek:

Yalnızca Batch mimarisi, 5 dakikalık güncellik hedefini karşılayamaz.

Yalnızca Streaming mimarisi, aylık raporlama için gereksiz sürekli kaynak tüketimine neden olabilir.

Bu nedenle hibrit mimari tercih edilmiştir.



## Sonuçlar

Olumlu sonuçlar:

Aylık raporlama ve gerçek zamanlıya yakın durak yoğunluğu takibi aynı platformda gerçekleştirilir.

Her iş yükü için uygun veri işleme yöntemi kullanılır.

Apache Iceberg sayesinde snapshot ve geçmişe dönük sorgulama imkânı sağlanır.

Apache Polaris ile merkezi katalog yönetimi gerçekleştirilir.

Maliyetler ve riskler:

Kafka ve Spark Structured Streaming sürekli çalışacağı için ek kaynak tüketimi oluşur.

Batch ve Streaming işlerinin ayrı ayrı izlenmesi ve yönetilmesi gerekir.

5 dakikalık gecikme hedefinin korunması için veri akışı ve işlem süreleri takip edilmelidir.

Veri erişimi, güvenlik ve maskeleme süreçlerinin doğru uygulanması gerekir.
