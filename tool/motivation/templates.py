# Günlük motivasyon — kullanıcının verisinden üretilen kartların metin şablonları.
# Türler: data (3. "Senin verinden"), lookback (4. "Geçmişe bakış"), celebration (6. "Kutlama").
# (id, tür, koşullar, TR, EN)
# Yer tutucular: {n} sayı, {habit} alışkanlık adı, {exercise} egzersiz adı,
#   {then}/{now}/{value} biçimlenmiş değer ("60 kg", "135 lb"), {volume} biçimlenmiş toplam,
#   {hours} biçimlenmiş süre ("7 sa 20 dk" / "7 h 20 min"), {days} gün sayısı.
# Koşullar (seçici servisi kullanır):
#   "min": {yer_tutucu: en küçük değer}  -> altında kart gösterilmez (İngilizce çoğul da bu yüzden güvenli)
#   "at":  [kilometre taşları]            -> sadece {n} bu değerlerden birine eşitken (kutlamalar)
# TR kuralı: yer tutucudan hemen sonra ek gelmez ("{n}'inci" yok); ek sayıya göre değişir.
T = [
    # --- 3. Senin verinden ---
    ("t_water_streak", "data", {"min": {"n": 3}}, "Su hedefini {n} gündür üst üste tutturuyorsun.", "You've hit your water goal {n} days in a row."),
    ("t_habit_streak", "data", {"min": {"n": 3}}, "“{habit}” serisi: {n} gün. Devam!", "“{habit}” streak: {n} days. Keep going!"),
    ("t_sleep_streak", "data", {"min": {"n": 3}}, "{n} gecedir uyku hedefine ulaşıyorsun.", "{n} nights in a row at your sleep goal."),
    ("t_workouts_week", "data", {"min": {"n": 2}}, "Bu hafta {n} antrenman yaptın. Ritim iyi.", "{n} workouts this week. Nice rhythm."),
    ("t_volume_week", "data", {}, "Bu hafta toplam {volume} kaldırdın.", "You've lifted {volume} in total this week."),
    ("t_protein_days", "data", {"min": {"n": 3}}, "Son 7 günün {n} gününde protein hedefine ulaştın.", "You hit your protein goal on {n} of the last 7 days."),
    ("t_sleep_avg", "data", {}, "Son 7 gecede ortalama {hours} uyudun.", "You've averaged {hours} of sleep over the last 7 nights."),
    ("t_meals_week", "data", {"min": {"n": 5}}, "Bu hafta {n} öğün kaydettin. Kayıt tutmak işin yarısı.", "You've logged {n} meals this week. Tracking is half the work."),
    ("t_habits_all_week", "data", {"min": {"n": 3}}, "Bu hafta {n} gün tüm alışkanlıklarını tamamladın.", "You completed all your habits on {n} days this week."),
    # --- 4. Geçmişe bakış ---
    ("t_lift_1m", "lookback", {}, "1 ay önce bugün {exercise}: {then}. Şimdi: {now}.", "One month ago today, {exercise}: {then}. Now: {now}."),
    ("t_lift_3m", "lookback", {}, "3 ay önce {exercise} için en iyi derecen {then} idi. Şimdi {now}.", "Three months ago, your best {exercise} was {then}. Now it's {now}."),
    ("t_workouts_month", "lookback", {"min": {"then": 2, "now": 2}}, "Geçen ay toplam {then} antrenman yaptın; bu ay şimdiden {now} oldu.", "Last month you trained {then} times. This month you're already at {now}."),
    ("t_first_workout", "lookback", {"min": {"days": 30, "n": 2}}, "İlk antrenmanını {days} gün önce kaydettin. O günden beri {n} antrenman yaptın.", "You logged your first workout {days} days ago. You've done {n} workouts since."),
    ("t_water_month", "lookback", {"min": {"n": 2}}, "Bu ay su hedefini {n} gün tutturdun.", "You've hit your water goal on {n} days this month."),
    # --- 6. Kutlama (varsa o günün kartı her zaman kutlama) ---
    ("t_cel_first_workout", "celebration", {}, "İlk antrenmanın kayıtta! Her şey böyle başlar.", "Your first workout is on the record! This is how it all starts."),
    ("t_cel_workouts", "celebration", {"at": [10, 25, 50, 100, 250, 500]}, "Toplam {n} antrenman! Bu artık bir alışkanlık.", "{n} workouts in total! This is officially a habit."),
    ("t_cel_streak", "celebration", {"at": [7, 30, 100, 365]}, "{habit}: {n} günlük seri! Tebrikler.", "{habit}: a {n}-day streak! Well done."),
    ("t_cel_water_week", "celebration", {}, "7 gün üst üste su hedefi! Harika bir hafta.", "Seven days straight at your water goal! Great week."),
    ("t_cel_new_pr", "celebration", {}, "{exercise} için yeni rekor: {value}!", "New record for {exercise}: {value}!"),
    ("t_cel_target_weight", "celebration", {}, "Hedef kilona ulaştın! Bu emeğin tamamı senin.", "You've reached your target weight! All of that effort was yours."),
    ("t_cel_first_meal", "celebration", {}, "İlk öğün kaydın tamam. Başlamak en zor adımdı.", "First meal logged. Starting was the hardest part."),
    ("t_cel_first_body", "celebration", {}, "İlk ölçümün kaydedildi. Artık karşılaştıracak bir başlangıç noktan var.", "First measurement saved. Now you have a starting point to compare against."),
    ("t_cel_app_days", "celebration", {"at": [30, 100, 365]}, "Uygulamayla {n} gün! Burada olduğun için teşekkürler.", "{n} days with the app! Thanks for sticking around."),
]
