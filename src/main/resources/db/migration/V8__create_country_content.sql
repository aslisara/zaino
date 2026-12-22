-- Ülkenin Ruhu: ülke içeriği bir kez hazırlanır, kontrol edilir ve buradan okunur (AI kullanılmaz).
-- Ülke ISO 3166-1 alpha-2 koduyla tanınır; name_tr uygulamadaki ülke listesiyle eşleşir.
-- reviewed = false olan ülke, app.content.include-unreviewed açık değilse gösterilmez.

CREATE TABLE countries (
    code        VARCHAR(2)   PRIMARY KEY CHECK (code ~ '^[A-Z]{2}$'),
    name_tr     VARCHAR(100) NOT NULL UNIQUE,
    name_en     VARCHAR(100) NOT NULL,
    speech_lang VARCHAR(10)  NOT NULL,
    reviewed    BOOLEAN      NOT NULL DEFAULT FALSE
);

-- Ülke başına tek olan metinler, her dil için bir satır.
CREATE TABLE country_profiles (
    country_code       VARCHAR(2)   NOT NULL REFERENCES countries (code) ON DELETE CASCADE,
    lang               VARCHAR(2)   NOT NULL CHECK (lang IN ('tr', 'en')),
    name               VARCHAR(100) NOT NULL,
    tagline            VARCHAR(200) NOT NULL,
    concept_word       VARCHAR(100) NOT NULL,
    concept_pron       VARCHAR(100),
    concept_text       TEXT         NOT NULL,
    history_title      VARCHAR(150),
    history_intro      VARCHAR(300),
    rules_title        VARCHAR(150),
    turkey_title       VARCHAR(150),
    turkey_words_title VARCHAR(150),
    food_title         VARCHAR(150),
    food_text          TEXT,
    book_title         VARCHAR(200),
    book_author        VARCHAR(150),
    song_title         VARCHAR(200),
    song_artist        VARCHAR(150),
    PRIMARY KEY (country_code, lang)
);

-- Listeler tek tabloda, kind alanıyla ayrılır. Sütunların anlamı türe göre:
--   HISTORY      label = yıl,    title, body
--   RULE         title, body
--   RHYTHM       label = saat,   body
--   WORD         label = kelime, body = anlam, extra = okunuş
--   TURKEY_WORD  label = yabancı kelime, title = Türkçe karşılığı
--   TURKEY_STORY title, body
CREATE TABLE country_items (
    id           BIGSERIAL    PRIMARY KEY,
    country_code VARCHAR(2)   NOT NULL REFERENCES countries (code) ON DELETE CASCADE,
    lang         VARCHAR(2)   NOT NULL CHECK (lang IN ('tr', 'en')),
    kind         VARCHAR(20)  NOT NULL CHECK (kind IN ('HISTORY', 'RULE', 'RHYTHM', 'WORD', 'TURKEY_WORD', 'TURKEY_STORY')),
    sort_order   INT          NOT NULL,
    label        VARCHAR(100),
    title        VARCHAR(200),
    body         TEXT,
    extra        VARCHAR(100),
    UNIQUE (country_code, lang, kind, sort_order)
);

CREATE INDEX idx_country_items_lookup ON country_items (country_code, lang, kind, sort_order);

-- İlk ülke: İtalya. Kültür ve tarih bilgileri yayından önce kaynaktan kontrol edilecek.

INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('IT', 'İtalya', 'Italy', 'it-IT');

INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('IT', 'tr', 'İtalya', 'Tek bir ülke değil, binlerce çan kulesi.', 'Campanilismo', 'kampanilizmo', 'Kendi kasabasının çan kulesine bağlılık. Bir İtalyan çoğu zaman önce Napolili ya da Floransalıdır, sonra İtalyan. Yemeğin, lehçenin, rekabetin her şehirde değişmesi bundan.', '5 dakikada İtalya', 'Bu kadar farklı şehir nasıl tek ülke oldu?', 'Kimsenin sana söylemediği kurallar', 'Sandığından daha yakınız', 'Her gün İtalyanca konuşuyorsun', 'Carbonara sandığın kadar eski değil', 'Yazılı izi savaş sonrasına, 1950''lere uzanıyor. Yaygın bir anlatıya göre Amerikan askerlerinin yumurta ve pastırması işin içinde.', 'Benim Olağanüstü Akıllı Arkadaşım', 'Elena Ferrante', 'Nel blu, dipinto di blu', 'Domenico Modugno');

INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('IT', 'en', 'Italy', 'Not one country, but a thousand bell towers.', 'Campanilismo', 'kam-pa-nee-LEEZ-mo', 'Loyalty to your own town''s bell tower. An Italian is often Neapolitan or Florentine first and Italian second. That is why food, dialect and rivalries change from town to town.', 'Italy in 5 minutes', 'How did so many different cities become one country?', 'The rules nobody tells you', 'Closer than you think', 'Turkish speakers use Italian every day', 'Carbonara is younger than you think', 'The first written traces date from after the war, the 1950s. A popular story says American soldiers’ eggs and bacon had something to do with it.', 'My Brilliant Friend', 'Elena Ferrante', 'Nel blu, dipinto di blu', 'Domenico Modugno');

INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('IT', 'tr', 'HISTORY', 1, '1861', 'Önce ülke, sonra İtalyanlar', 'Yüzyıllarca ayrı devletler vardı: Venedik, Floransa, Napoli, Papalık. 1861''de krallık ilan edildi ama Roma henüz içinde değildi, 1870''te katıldı. İnsanlar hâlâ kendi lehçesini konuşuyordu. Campanilismo''nun kökü burada.', NULL),
    ('IT', 'tr', 'HISTORY', 2, '1946', 'Kral gider, cumhuriyet gelir', 'Savaştan yıkılmış çıkan ülke 2 Haziran''da sandığa gitti. Kadınlar ilk kez ülke çapındaki bir seçimde oy kullandı. Cumhuriyet kazandı, 2 Haziran bugün hâlâ bayram.', NULL),
    ('IT', 'tr', 'HISTORY', 3, '1958', 'Vespa, buzdolabı ve kuzeye giden trenler', 'Fabrikalar büyüdü, evlere televizyon ve buzdolabı girdi. Çok sayıda güneyli iş için Torino ve Milano''ya taşındı. Bugünkü kuzey ve güney farkını anlamak için bu yıllara bakmak gerekir.', NULL),
    ('IT', 'tr', 'RULE', 1, NULL, 'Cappuccino sabah içilir', 'Öğleden sonra istersen getirirler ama turist olduğun anlaşılır. Yemekten sonra espresso.', NULL),
    ('IT', 'tr', 'RULE', 2, NULL, 'Hesapta "coperto" görürsen şaşırma', 'Birçok restoranda kişi başı alınan servis ve ekmek ücreti. Bahşiş değildir.', NULL),
    ('IT', 'tr', 'RULE', 3, NULL, 'Dükkâna girince "buongiorno" de', 'Selam vermeden soru sormak kaba bulunur.', NULL),
    ('IT', 'tr', 'RULE', 4, NULL, 'Kilisede omuz ve diz kapalı', 'Yazın bile. Çantanda ince bir şal bulunsun.', NULL),
    ('IT', 'tr', 'RHYTHM', 1, '08.00', NULL, 'Barda ayakta espresso ve cornetto', NULL),
    ('IT', 'tr', 'RHYTHM', 2, '13.00', NULL, 'Öğle yemeği, acele yok', NULL),
    ('IT', 'tr', 'RHYTHM', 3, '14.30', NULL, 'Riposo: küçük yerlerde kepenkler iner', NULL),
    ('IT', 'tr', 'RHYTHM', 4, '18.30', NULL, 'Passeggiata: herkes yürüyüşe çıkar', NULL),
    ('IT', 'tr', 'RHYTHM', 5, '20.30', NULL, 'Akşam yemeği, güneyde daha geç', NULL),
    ('IT', 'tr', 'WORD', 1, 'Abbiocco', NULL, 'Ağır yemekten sonra bastıran uyku.', 'abbyokko'),
    ('IT', 'tr', 'WORD', 2, 'Meriggiare', NULL, 'Öğle sıcağında gölgede dinlenmek.', 'mericcare'),
    ('IT', 'tr', 'WORD', 3, 'Culaccino', NULL, 'Islak bardağın masada bıraktığı iz.', 'kulaççino'),
    ('IT', 'tr', 'TURKEY_WORD', 1, 'piazza', 'piyasa', NULL, NULL),
    ('IT', 'tr', 'TURKEY_WORD', 2, 'bagno', 'banyo', NULL, NULL),
    ('IT', 'tr', 'TURKEY_WORD', 3, 'locanda', 'lokanta', NULL, NULL),
    ('IT', 'tr', 'TURKEY_WORD', 4, 'fattura', 'fatura', NULL, NULL),
    ('IT', 'tr', 'TURKEY_STORY', 1, NULL, 'Galata Kulesi Ceneviz işi', '1348''de buradaki Ceneviz kolonisi yaptırdı. Cenova''ya gidersen aynı denizci cumhuriyetin evini görmüş olursun.', NULL),
    ('IT', 'tr', 'TURKEY_STORY', 2, NULL, 'Bu kelime İstanbul''a da lazım', 'Gattara: sokak kedilerini besleyen kadın. İtalyancada bunun tek kelimelik karşılığı var, İstanbul''da ise her sokakta bir tane.', NULL);

INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('IT', 'en', 'HISTORY', 1, '1861', 'First a country, then Italians', 'For centuries there were separate states: Venice, Florence, Naples, the Papal States. The kingdom was proclaimed in 1861, but Rome was not part of it yet; it joined in 1870. People still spoke their own dialects. This is where campanilismo comes from.', NULL),
    ('IT', 'en', 'HISTORY', 2, '1946', 'The king goes, the republic comes', 'A country left in ruins by the war went to the polls on 2 June. Women voted in a nationwide election for the first time. The republic won, and 2 June is still a national holiday.', NULL),
    ('IT', 'en', 'HISTORY', 3, '1958', 'Vespas, fridges and trains to the north', 'Factories grew, televisions and fridges entered homes. Many southerners moved to Turin and Milan for work. To understand today’s north–south divide, look at these years.', NULL),
    ('IT', 'en', 'RULE', 1, NULL, 'Cappuccino is a morning drink', 'They will bring you one in the afternoon, but everyone will know you are a tourist. After a meal, espresso.', NULL),
    ('IT', 'en', 'RULE', 2, NULL, 'Don’t be surprised by "coperto" on the bill', 'Many restaurants charge a per-person cover for service and bread. It is not a tip.', NULL),
    ('IT', 'en', 'RULE', 3, NULL, 'Say "buongiorno" when you enter a shop', 'Asking a question without a greeting is considered rude.', NULL),
    ('IT', 'en', 'RULE', 4, NULL, 'Shoulders and knees covered in church', 'Even in summer. Keep a light scarf in your bag.', NULL),
    ('IT', 'en', 'RHYTHM', 1, '08.00', NULL, 'Espresso and cornetto, standing at the bar', NULL),
    ('IT', 'en', 'RHYTHM', 2, '13.00', NULL, 'Lunch, no hurry', NULL),
    ('IT', 'en', 'RHYTHM', 3, '14.30', NULL, 'Riposo: shutters come down in small towns', NULL),
    ('IT', 'en', 'RHYTHM', 4, '18.30', NULL, 'Passeggiata: everyone goes for a stroll', NULL),
    ('IT', 'en', 'RHYTHM', 5, '20.30', NULL, 'Dinner, later in the south', NULL),
    ('IT', 'en', 'WORD', 1, 'Abbiocco', NULL, 'The drowsiness that hits after a heavy meal.', 'ab-BYOK-ko'),
    ('IT', 'en', 'WORD', 2, 'Meriggiare', NULL, 'To rest in the shade in the midday heat.', 'me-rid-JA-re'),
    ('IT', 'en', 'WORD', 3, 'Culaccino', NULL, 'The mark a wet glass leaves on a table.', 'koo-lat-CHEE-no'),
    ('IT', 'en', 'TURKEY_WORD', 1, 'piazza', 'piyasa', NULL, NULL),
    ('IT', 'en', 'TURKEY_WORD', 2, 'bagno', 'banyo', NULL, NULL),
    ('IT', 'en', 'TURKEY_WORD', 3, 'locanda', 'lokanta', NULL, NULL),
    ('IT', 'en', 'TURKEY_WORD', 4, 'fattura', 'fatura', NULL, NULL),
    ('IT', 'en', 'TURKEY_STORY', 1, NULL, 'The Galata Tower is Genoese', 'The Genoese colony here built it in 1348. Visit Genoa and you see the home of the same maritime republic.', NULL),
    ('IT', 'en', 'TURKEY_STORY', 2, NULL, 'A word Istanbul needs too', 'Gattara: a woman who feeds street cats. Italian has a single word for her; Istanbul has one on every street.', NULL);
