# Ödev 2 — Kısa Rapor

**Öğrenci:** Muhammed Emin Mazlum  
**Ders:** Veritabanı Yönetim Sistemleri  
**Ödev:** JOIN, ERD ve Normalizasyon  
**Veritabanı:** `robot_fleet`

## 1. Fan-out

`robots` tablosu `missions` ile birleştirilirken her robot, sahip olduğu görev sayısı kadar satıra genişler. Bu nedenle `SUM(r.battery_level)` aynı robotun bataryasını her görevi için tekrar toplar. Verilen veri dosyasına göre JOIN sonucu beklenen toplam 700, her robotu yalnızca bir kez sayan `EXISTS` yaklaşımının toplamı 262'dir; JOIN toplamı 438 fazla görünür. Örneğin Atlas-01'in 82 birim bataryası 3 görev nedeniyle üç kez sayılır. Böyle bir hata gerçek bir raporda batarya kapasitesini ve kaynak miktarlarını olduğundan yüksek göstererek yanlış operasyon kararlarına yol açabilir. **Teslimden önce iki sorguyu PostgreSQL'de çalıştırıp bu sayıları çıktıyla doğrulayın.**

## 2. ERD'de en zor karar

En çok düşündüğüm karar, LLM açıklamalarını doğrudan `recommendations` tablosunda bir sütun olarak tutmak yerine ayrı `explanations` tablosuna ayırmaktı. Tek tablo yaklaşımı daha basit görünse de bir öneri için birden fazla model çağrısı yapılması, yeniden deneme veya maliyetin her çağrı için ayrı izlenmesi gerektiğinde tekrar ve NULL alanlar doğurur. Bu nedenle her açıklama/çağrı kaydını kendi `id` anahtarıyla saklayıp `recommendation_id` üzerinden öneriye bağlamayı seçtim. Böylece her önerinin sıfır veya çok açıklama çağrısı olabilir ve çağrı başına model, token ve maliyet bilgileri ayrı izlenebilir.

## Yapay zekâ ve araç kullanımı beyanı

Bu ödev hazırlanırken yapay zekâdan SQL sorgularını taslaklama, ERD ilişkilerini değerlendirme ve normalizasyon açıklamalarını düzenleme konusunda yardım alınmıştır. Teslimden önce sorguların kendi bilgisayarımda çalıştırılması, gerçek çıktılarla yorumların doğrulanması ve dosyaların ders yönergesine göre gözden geçirilmesi gerekmektedir.
