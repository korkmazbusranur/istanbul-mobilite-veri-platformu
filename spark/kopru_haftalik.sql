-- Oturum 6 | Ödev: bir hafta önceyle karşılaştırma
-- Bu dosyayı siz dolduruyorsunuz. Çalıştırma, terminalde depo kökünden:
--   bash oturumlar/06/spark.sh -f spark/kopru_haftalik.sql
-- Dosya kendi başına çalışır: ikinci kez çalıştığında aynı tabloyu verir.

-- Adım 1. lake.gold.kopru_haftalik tablosu 
-- Kaynak: lake.gold.kopru_saatlik. Her köprü, gün ve saat için bir satır. Kolonlar:
--   kopru, tarih, saat, ort_arac  kaynak tablodaki gibi
--   gecen_hafta                   aynı köprüde, 7 gün önce, aynı saatteki ort_arac
--   fark                          ort_arac - gecen_hafta, bir ondalıkla Kalıp:
--CREATE OR REPLACE TABLE lake.gold.kopru_haftalik
--USING iceberg
--AS
--SELECT b.kopru, b.tarih, b.saat, b.ort_arac,
--       g.ort_arac AS gecen_hafta,
--       <fark> AS fark
--FROM lake.gold.kopru_saatlik b
--JOIN lake.gold.kopru_saatlik g
--ON <üç koşul, AND ile>;

CREATE OR REPLACE TABLE lake.gold.kopru_haftalik
USING iceberg
AS
SELECT b.kopru, b.tarih, b.saat, b.ort_arac,
       g.ort_arac AS gecen_hafta,
       round(b.ort_arac - g.ort_arac, 1) AS fark
FROM lake.gold.kopru_saatlik b
JOIN lake.gold.kopru_saatlik g
ON b.kopru = g.kopru AND b.saat = g.saat AND g.tarih = date_sub(b.tarih, 7);



-- • Yedi gün önceki satırı olmayan satırlar tabloya girmez. JOIN bunu kendiliğinden yapar; LEFT 
-- JOIN yazılırsa bu satırlar gecen_hafta boş olarak tabloya girer. 
--• CREATE OR REPLACE dosyanın ikinci çalıştırmada aynı tabloyu vermesini sağlar. 
--• Tabloya partition eklenmez. Neden eklenmediğini performans notunun ikinci sorusunda 

--Tablo 37.226 satır olur; tarihler 2024-01-08 ile 2024-12-31 arasındadır. Kontrol, Spark terminalinde: 

SELECT count(*) AS satir, min(tarih) AS ilk, max(tarih) AS son FROM lake.gold.kopru_haftalik;




-- Adım 2. Bakım ekibinin sorusu: gece 03.00'te trafiği haftadan haftaya en çok oynayan köprüsü hangisi
-- Her köprü için saat 3 satırlarında fark'ın mutlak değerinin ortalaması: abs(fark) farkın işaretini atar, artış da azalış da oynama sayılır.
-- Sonuç büyükten küçüğe sıralanır.Gece 03.00'te trafiği en çok oynayan köprü GROUP BY, avg, abs  Kalıp: 

--SELECT kopru, round(avg(abs(<kolon>)), 1) AS ort_oynama...
--FROM <tablo>
--WHERE <koşul>
--GROUP BY kopru
--ORDER BY ort_oynama DESC; 


SELECT kopru, round(avg(abs(fark)), 1) AS ort_oynama
FROM lake.gold.kopru_haftalik
WHERE saat = 3
GROUP BY kopru
ORDER BY ort_oynama DESC;




-- Performans notu. Her sorunun altındaki Cevap satırını doldurun; satırlar -- ile başlar.
-- 1. Spark Adım 1'deki join için hangi stratejiyi seçti? Planın hangi satırında gördünüz, neden bu stratejiyi seçti?
-- Cevap:Broadcast HashJoin stratejisini tercih etti.  Planın AdaptiveSparkPlan altındaki Project satırının devamında yer alan BroadcastHashJoin operatöründe gördük.
-- Spark, varsayılan olarak yaklaşık 10 MB'a kadar olan tabloları belleğe sığacak boyutta kabul eder ve bu yöntemi otomatik olarak seçer.
-- Bu kural sayesinde,ağ üzerinden büyük veri transferi yaşanmadan küçük tabloyu belleğe alarak diğer tablodaki verileri hızla eşleştirir ve 
-- ağ üzerinden veri taşıma maliyetini ortadan kaldırır.
-- 2. lake.gold.kopru_haftalik kaç dosyadan oluşuyor? Bu tabloya partition ekler miydiniz? Neden?
-- Cevap:Tablo tek bir fiziksel dosyadan oluşmaktadır ve ortalama boyutu yaklaşık 260.97 KB'tır. Veriler çok büyük hacimli olmadığından ve
-- belirli zaman dilimlerine odaklanmayı gerektirmediğinden, 
-- bu tabloya partition eklemek performansı artırmaz; aksine gereksiz metaveri oluşturur.
-- Tablo 1 adet ~261 KB'lık dosyadan oluştuğu için (Iceberg bir veri dosyasını 512 MB'a kadar doldurur), bu boyutta bir tabloya partition eklenmez. 
-- 3. Adım 2'nin sonucuna göre bakım ekibi geçen haftanın gece trafiğine hangi köprüde en az güvenebilir?
-- Cevap:Yüksek haftalık artış (%13.1) ve değişkenlik gösterdiği için bakım ekibinin gece trafiğine en az güvenebileceği köprü Yavuz Sultan Selim Köprüsü'dür.
