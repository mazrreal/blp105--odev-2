-- Ödev 2, Bölüm 1: Filo soruları
-- Ad Soyad: Muhammed Emin Mazlum
-- Veritabanı: robot_fleet
-- Her sorguyu robot_fleet veritabanında çalıştırıp gerçek çıktıyı kontrol edin.

-- Soru 1: Her robotun adı, operatör adı ve operatör telefonu (INNER JOIN)
SELECT r.name AS robot_adi,
       o.operator_name AS operator_adi,
       o.phone AS operator_telefonu
FROM robots AS r
INNER JOIN operators AS o
        ON r.operator_name = o.operator_name
ORDER BY r.id;

-- Yorum: INNER JOIN yalnızca bir operatörle eşleşen robotları döndürür; operatörü NULL olan Mars-03 listede görünmez.


-- Soru 2: Aynı liste, bütün robotlar görünsün (LEFT JOIN)
SELECT r.name AS robot_adi,
       o.operator_name AS operator_adi,
       o.phone AS operator_telefonu
FROM robots AS r
LEFT JOIN operators AS o
       ON r.operator_name = o.operator_name
ORDER BY r.id;

-- Yorum: LEFT JOIN robots tablosundaki bütün robotları korur; Mars-03 görünür ancak operatör adı ve telefonu NULL olur.


-- Soru 3: Hiç görev almamış robotların adı ve modeli
SELECT r.name AS robot_adi,
       r.model AS model
FROM robots AS r
LEFT JOIN missions AS m
       ON m.robot_id = r.id
WHERE m.id IS NULL
ORDER BY r.id;

-- Yorum: Görev tablosunda eşleşen kaydı bulunmayan robotlar döner; verilen veri kümesinde Kartal-02, Atlas-03, Mars-03 ve Kartal-04 beklenir.


-- Soru 4a: JOIN ile hesaplanan toplam batarya (görevi olan robotlar)
SELECT SUM(r.battery_level) AS join_batarya_toplami
FROM robots AS r
INNER JOIN missions AS m
        ON m.robot_id = r.id;

-- Soru 4b: Görevi olan robotların bataryasını JOIN olmadan, her robotu bir kez sayarak hesapla
SELECT SUM(r.battery_level) AS tekil_robot_batarya_toplami
FROM robots AS r
WHERE EXISTS (
    SELECT 1
    FROM missions AS m
    WHERE m.robot_id = r.id
);

-- Yorum: JOIN bir robotu her görevi için yeniden üretebildiğinden SUM değerini şişirebilir; EXISTS ise her robotu bir kez hesaba katar.
-- Verilen veriyle NULL batarya SUM tarafından yok sayılır; 4a ve 4b çıktısını çalıştırıp rapordaki fan-out alanını doğrulayın.


-- Soru 5: Robot başına görev sayısı; count(*) ve count(m.id) yan yana
SELECT r.name AS robot_adi,
       COUNT(*) AS count_star,
       COUNT(m.id) AS count_m_id
FROM robots AS r
LEFT JOIN missions AS m
       ON m.robot_id = r.id
GROUP BY r.id, r.name
ORDER BY r.id;

-- Yorum: Görevi olmayan robotlarda LEFT JOIN bir NULL satırı ürettiğinden COUNT(*) 1, COUNT(m.id) ise 0 olur.
