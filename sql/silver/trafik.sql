.pager off
-- Oturum 4 ödevi | Trafik silver tablosu: Ocak'ın backfill'i ve API'nin iki günü
-- Çalıştırma: DuckDB'de .read sql/silver/trafik.sql
-- Dosya kendi başına çalışır: kullandığı görünümü ve tabloyu kendisi tanımlar.
-- Dosya ikinci kez çalıştığında tablo değişmez: satır sayısı, araç toplamı ve snapshot sayısı aynı kalır.
-- Dosya lake.silver.trafik tablosunu silmez; tablo yoksa kurar.
-- Ödevin adımları ödev belgesinde ve oturumlar/04/OKU-BENI.md dosyasının "Ödev" bölümündedir.

-- Adım 1: API yanıtlarının tipli görünümü. veri/api/trafik_1_subat ve veri/api/trafik_2_subat klasörlerinin
-- bütün dosyalarını okur.


-- Adım 2: silver trafik tablosu. Yoksa kurulur.


-- Adım 3: Ocak'ın backfill'i. lake.bronze.trafik tablosunun Ocak satırları MERGE ile gelir.


-- Adım 4: API kayıtları MERGE ile gelir.


-- Adım 5: kontrol. Güne göre satır ve araç sayısı.

