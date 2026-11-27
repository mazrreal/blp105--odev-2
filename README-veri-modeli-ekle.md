## Veri Modeli

Bu model, eğitim platformunda öneri kayıtlarını, bir öneri için üretilen LLM açıklama/çağrı kayıtlarını ve kullanıcı etkileşimlerini ayrı tutar. Senaryodaki kaynak tablo adayları temel alınmıştır. Gerçek kaynak veri kümesinin öneri gösterimi, açıklama ve LLM maliyeti alanlarını içermediği unutulmamalıdır; bu şema final projesinde uygulama tarafından üretilecek kayıtlar içindir.

### Güncel ERD

```mermaid
erDiagram
    RECOMMENDATIONS ||--o{ EXPLANATIONS : "has"
    RECOMMENDATIONS ||--o{ CLICKS : "receives"

    RECOMMENDATIONS {
        bigint id PK
        varchar student_group
        varchar course_category
        timestamptz generated_at
    }
    EXPLANATIONS {
        bigint id PK
        bigint recommendation_id FK
        varchar model_name
        integer total_tokens
        numeric cost_usd
        timestamptz created_at
    }
    CLICKS {
        bigint id PK
        bigint recommendation_id FK
        boolean was_clicked
        timestamptz click_time
    }
```

**İlişkiler ve katılım**
- Bir `RECOMMENDATIONS` kaydı sıfır veya çok `EXPLANATIONS` kaydına sahip olabilir; her `EXPLANATIONS` kaydı tam olarak bir öneriye aittir. Açıklama üretimi başarısız olabilir veya henüz yapılmamış olabilir; bu nedenle öneri tarafındaki katılım isteğe bağlıdır, açıklama tarafında öneri FK'si zorunludur.
- Bir `RECOMMENDATIONS` kaydı sıfır veya çok `CLICKS` kaydına sahip olabilir; her `CLICKS` kaydı tam olarak bir öneriye aittir. Öneri hiç tıklanmayabilir; her tıklama/etkileşim kaydı bir öneriye bağlanmalıdır.

**Kardinalite notu:** İki ilişki de 1-N'dir. Senaryo, bir öneri için birden fazla LLM çağrısı ve etkileşim olayının kaydedilmesine izin verdiği için ara tablo gerektiren M-N ilişki yoktur. Uygulama kuralı her öneri için tek bir açıklamaya izin verecek şekilde değişirse `EXPLANATIONS.recommendation_id` üzerine `UNIQUE` kısıtı eklenerek 1-1 tasarlanabilir.

### Normalizasyon notu

| Normal form / tablo | Karar ve belirleyici bağımlılık | Gerekçe |
|---|---|---|
| 1NF — `CLICKS` | `id` → `recommendation_id, was_clicked, click_time` | Her satır tek bir etkileşim olayını, her sütun tek bir değeri temsil eder; tıklama zamanları tek hücrede liste olarak saklanmaz. |
| 2NF — `EXPLANATIONS` | `id` → `recommendation_id, model_name, total_tokens, cost_usd, created_at` | Tek sütunlu `id` birincil anahtarı kullanıldığından bileşik anahtarın yalnızca bir parçasına bağlı kısmi bağımlılık yoktur. Açıklama/çağrı ayrıntıları öneri tablosuna yinelenerek yazılmaz. |
| 3NF — `RECOMMENDATIONS` ve `EXPLANATIONS` | `recommendation_id` öneri kaydını belirler; `id` açıklama çağrısını belirler | `model_name`, token ve maliyet çağrı kaydında tutulur; öneri kategorisi ve oluşturulma zamanı öneri tablosunda kalır. Böylece öneriye ait alanlar her açıklama satırında tekrar edilmez. |

Tablo ayırma kararı, önerinin kendisi ile zaman içinde oluşabilecek açıklama çağrılarının ve tıklama olaylarının farklı varlıklar olmasıdır. Bu ayrım, aynı önerinin birden çok etkileşim alması durumunda öneri bilgisinin tekrar tekrar saklanmasını önler.

### İki JOIN sorusu

1. **Soru:** Her öneri için kategori ve varsa kullanılan LLM modelini listeleyin.  
   **Birleşme:** `recommendations.id = explanations.recommendation_id`  
   **JOIN türü:** `LEFT JOIN`; açıklama üretilememiş öneriler de listede kalmalıdır.

2. **Soru:** Hiç tıklama kaydı almamış önerileri bulun.  
   **Birleşme:** `recommendations.id = clicks.recommendation_id`  
   **JOIN türü:** `LEFT JOIN`, ardından `WHERE clicks.id IS NULL`; eşleşen etkileşim satırı olmayan öneriler bulunur.

### Tasarım varsayımları ve sınırlar

- `recommendations.id`, `explanations.id` ve `clicks.id` yapay birincil anahtarlarıdır.
- `explanations.recommendation_id` ve `clicks.recommendation_id` yabancı anahtarları zorunlu olmalıdır.
- `was_clicked` alanı NULL olabilir mi, yoksa yalnızca olay kayıtları mı tutulacak sorusu uygulama gereksinimiyle kesinleştirilmelidir. Gerçek veri kaynağında öneri gösterimi/tıklama ve LLM maliyeti kayıtları yoksa bu şema tek başına araştırma sorusunu cevaplamaz.
