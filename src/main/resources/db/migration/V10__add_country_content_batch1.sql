-- Ülkenin Ruhu: yeni ülkeler. Bilgiler yayından önce kaynaktan kontrol edilecek (reviewed = false).
-- Emin olunmayan bölümler bilerek boş bırakıldı; uygulama boş bölümü göstermez.

-- Yunanistan
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('GR', 'Yunanistan', 'Greece', 'el-GR');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('GR', 'tr', 'Yunanistan', 'Komşunun evi, ama başka bir hikâye.', 'Filotimo', 'filótimo', 'Kelimesi kelimesine ''onur sevgisi''. Ailene, misafirine ve kendine karşı doğru olanı yapma duygusu. Bir Yunan''ın hesabı ödemekte ısrar etmesi, yolunu kaybetmiş birini evine kadar götürmesi bununla açıklanır.', '5 dakikada Yunanistan', 'Bugünkü Yunanistan nasıl oluştu?', 'Kimsenin sana söylemediği kurallar', 'En yakın komşu', 'Ortak kelimeler', 'Musakanın beşamelli hali bir şefin işi', 'Bugün bildiğimiz, üstü beşamel soslu musaka 1920''lerde şef Nikolaos Tselementes''in yemek kitaplarıyla yaygınlaştı. Daha önce de patlıcanlı yemekler vardı ama bu hali yüz yıllık.', 'Zorba', 'Nikos Kazancakis', 'Ta Paidia tou Peiraia', 'Manos Hacidakis');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('GR', 'en', 'Greece', 'The neighbour''s house, with a different story.', 'Filotimo', 'fee-LO-tee-mo', 'Literally ''love of honour''. The sense of doing right by your family, your guest and yourself. It is why a Greek insists on paying the bill or walks a lost stranger all the way to the door.', 'Greece in 5 minutes', 'How did modern Greece come to be?', 'The rules nobody tells you', 'The closest neighbour', 'Shared words', 'Moussaka with béchamel is one chef''s idea', 'The moussaka we know today, topped with béchamel, spread in the 1920s through the cookbooks of chef Nikolaos Tselementes. Aubergine dishes are older, but this version is about a hundred years old.', 'Zorba the Greek', 'Nikos Kazantzakis', 'Ta Paidia tou Peiraia', 'Manos Hadjidakis');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('GR', 'tr', 'HISTORY', 1, '1830', 'Bağımsız bir devlet', 'Dokuz yıl süren ayaklanmanın ardından Londra Protokolü bağımsız Yunan devletini tanıdı. O günkü ülke bugünkünün yarısı kadardı; Selanik ve Girit sonradan katıldı.', NULL),
    ('GR', 'tr', 'HISTORY', 2, '1923', 'Mübadele', 'Lozan''da imzalanan sözleşmeyle Anadolu''daki Ortodoks Rumlar Yunanistan''a, Yunanistan''daki Müslümanlar Türkiye''ye gönderildi. İki tarafta da yüz binlerce aile evini bıraktı.', NULL),
    ('GR', 'tr', 'HISTORY', 3, '1981', 'Avrupa ailesine katılım', 'Yunanistan Avrupa Ekonomik Topluluğu''na girdi. Adalara gelen turist, yollar ve yeni limanlar bu dönemde hızla arttı.', NULL),
    ('GR', 'tr', 'RULE', 1, NULL, 'Avucunu açıp birine doğru uzatma', 'Bu el hareketinin adı ''mutza'' ve ağır bir hakaret sayılır. ''Beş'' derken bile dikkat et.', NULL),
    ('GR', 'tr', 'RULE', 2, NULL, 'Tuvalet kâğıdı çöpe atılır', 'Özellikle adalarda borular ince. Tuvaletin yanındaki kovayı görürsen nedeni bu.', NULL),
    ('GR', 'tr', 'RULE', 3, NULL, 'İsim günü doğum gününden önemli olabilir', 'Birçok kişi adını taşıdığı azizin gününü kutlar. O gün tanıdığın birini aramak hoş karşılanır.', NULL),
    ('GR', 'tr', 'RULE', 4, NULL, 'Öğleden sonra sessizlik saatleri', 'Mahallelerde öğleden sonra gürültü yapılmaz. Bu saatlerde apartmanda tadilat ya da yüksek müzik hoş karşılanmaz.', NULL),
    ('GR', 'tr', 'RHYTHM', 1, '09.00', NULL, 'Kahve, yazın buzlu freddo', NULL),
    ('GR', 'tr', 'RHYTHM', 2, '14.30', NULL, 'Öğle yemeği, ailece', NULL),
    ('GR', 'tr', 'RHYTHM', 3, '19.00', NULL, 'Volta: sahilde ya da meydanda yürüyüş', NULL),
    ('GR', 'tr', 'RHYTHM', 4, '21.30', NULL, 'Akşam yemeği, taverna dolmaya yeni başlar', NULL),
    ('GR', 'tr', 'WORD', 1, 'Meraki', NULL, 'Bir işi bütün ruhunla, sevgiyle yapmak.', 'meraki'),
    ('GR', 'tr', 'WORD', 2, 'Kefi', NULL, 'İçinden dans etmek gelen neşe hali.', 'kefi'),
    ('GR', 'tr', 'WORD', 3, 'Filoksenia', NULL, 'Yabancıyı misafir gibi ağırlamak.', 'filoksenia'),
    ('GR', 'tr', 'TURKEY_WORD', 1, 'limani', 'liman', NULL, NULL),
    ('GR', 'tr', 'TURKEY_WORD', 2, 'fanari', 'fener', NULL, NULL),
    ('GR', 'tr', 'TURKEY_WORD', 3, 'keramidi', 'kiremit', NULL, NULL),
    ('GR', 'tr', 'TURKEY_WORD', 4, 'giaourti', 'yoğurt', NULL, NULL),
    ('GR', 'tr', 'TURKEY_STORY', 1, NULL, 'Atatürk Selanik''te doğdu', '1881''de doğduğu ev bugün müze. Türkiye Başkonsolosluğu''nun hemen yanında, ziyaret ücretsiz.', NULL),
    ('GR', 'tr', 'TURKEY_STORY', 2, NULL, 'İki yakada aynı türküler', 'Mübadeleyle gelenler Anadolu''dan şarkılarını da getirdi. Rebetiko''da bugün hâlâ Türkçe kelimeler ve makamlar duyarsın.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('GR', 'en', 'HISTORY', 1, '1830', 'An independent state', 'After a nine-year uprising, the London Protocol recognised an independent Greek state. It was about half the size of today; Thessaloniki and Crete joined later.', NULL),
    ('GR', 'en', 'HISTORY', 2, '1923', 'The population exchange', 'Under the convention signed in Lausanne, Orthodox Greeks in Anatolia were sent to Greece and Muslims in Greece to Türkiye. Hundreds of thousands of families on both sides left their homes.', NULL),
    ('GR', 'en', 'HISTORY', 3, '1981', 'Joining the European family', 'Greece joined the European Economic Community. Tourists, roads and new harbours on the islands grew quickly in these years.', NULL),
    ('GR', 'en', 'RULE', 1, NULL, 'Never push an open palm towards someone', 'The gesture is called the ''moutza'' and it is a serious insult. Be careful even when showing ''five''.', NULL),
    ('GR', 'en', 'RULE', 2, NULL, 'Toilet paper goes in the bin', 'The pipes are narrow, especially on the islands. That is what the bin next to the toilet is for.', NULL),
    ('GR', 'en', 'RULE', 3, NULL, 'A name day can matter more than a birthday', 'Many people celebrate the day of the saint they are named after. Calling a friend on that day is a nice touch.', NULL),
    ('GR', 'en', 'RULE', 4, NULL, 'Quiet hours in the afternoon', 'Neighbourhoods keep quiet in the afternoon. Renovation or loud music in a block of flats at that time is frowned upon.', NULL),
    ('GR', 'en', 'RHYTHM', 1, '09.00', NULL, 'Coffee, iced freddo in summer', NULL),
    ('GR', 'en', 'RHYTHM', 2, '14.30', NULL, 'Lunch with the family', NULL),
    ('GR', 'en', 'RHYTHM', 3, '19.00', NULL, 'Volta: a stroll by the sea or in the square', NULL),
    ('GR', 'en', 'RHYTHM', 4, '21.30', NULL, 'Dinner, the taverna is only starting to fill', NULL),
    ('GR', 'en', 'WORD', 1, 'Meraki', NULL, 'Doing something with your whole soul and love.', 'meh-RAH-kee'),
    ('GR', 'en', 'WORD', 2, 'Kefi', NULL, 'A joyful mood that makes you want to dance.', 'KEH-fee'),
    ('GR', 'en', 'WORD', 3, 'Filoxenia', NULL, 'Welcoming a stranger as a guest.', 'fee-lo-kseh-NEE-a'),
    ('GR', 'en', 'TURKEY_WORD', 1, 'limani', 'liman', NULL, NULL),
    ('GR', 'en', 'TURKEY_WORD', 2, 'fanari', 'fener', NULL, NULL),
    ('GR', 'en', 'TURKEY_WORD', 3, 'keramidi', 'kiremit', NULL, NULL),
    ('GR', 'en', 'TURKEY_WORD', 4, 'giaourti', 'yoğurt', NULL, NULL),
    ('GR', 'en', 'TURKEY_STORY', 1, NULL, 'Atatürk was born in Thessaloniki', 'The house where he was born in 1881 is now a museum, right next to the Turkish Consulate General. Entry is free.', NULL),
    ('GR', 'en', 'TURKEY_STORY', 2, NULL, 'The same songs on both shores', 'People who came in the exchange brought their songs from Anatolia. In rebetiko you still hear Turkish words and makams.', NULL);

-- İspanya
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('ES', 'İspanya', 'Spain', 'es-ES');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('ES', 'tr', 'İspanya', 'Akşam yemeği saat onda, gece yeni başlıyor.', 'Sobremesa', 'sobremesa', 'Yemek bittikten sonra masadan kalkmadan sohbete devam edilen zaman. Bazen yemekten uzun sürer. Garson hesabı sen istemeden getirmez, çünkü acele ettirmek kabalıktır.', '5 dakikada İspanya', 'Bugünkü İspanya hangi yıllarda şekillendi?', 'Kimsenin sana söylemediği kurallar', 'Beş yüz yıllık bir bağ', 'Arapça üzerinden akraba kelimeler', 'Gerçek paella''da deniz ürünü yok', 'Paella''nın memleketi Valensiya. Oradaki klasik tarifte tavuk, tavşan ve fasulye var. Deniz ürünlü olan ayrı bir yemek sayılır.', 'Don Kişot', 'Miguel de Cervantes', 'Entre dos aguas', 'Paco de Lucía');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('ES', 'en', 'Spain', 'Dinner at ten, and the night is just starting.', 'Sobremesa', 'so-breh-MEH-sa', 'The time spent talking at the table after the meal is over. Sometimes it lasts longer than the meal. The waiter will not bring the bill until you ask, because rushing you would be rude.', 'Spain in 5 minutes', 'Which years shaped today’s Spain?', 'The rules nobody tells you', 'A bond of five hundred years', 'Cousin words through Arabic', 'Real paella has no seafood', 'Paella comes from Valencia. The classic recipe there has chicken, rabbit and beans. The seafood version counts as a different dish.', 'Don Quixote', 'Miguel de Cervantes', 'Entre dos aguas', 'Paco de Lucía');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('ES', 'tr', 'HISTORY', 1, '1492', 'Her şeyin değiştiği yıl', 'Gırnata düştü ve Endülüs''teki son Müslüman devlet sona erdi. Aynı yıl Yahudiler ülkeden çıkarıldı ve Kolomb Amerika''ya yelken açtı.', NULL),
    ('ES', 'tr', 'HISTORY', 2, '1939', 'İç savaşın sonu', 'Üç yıllık iç savaş Franco’nun zaferiyle bitti. Ardından gelen diktatörlük 1975’e kadar sürdü.', NULL),
    ('ES', 'tr', 'HISTORY', 3, '1978', 'Yeni anayasa', 'Franco''nun ölümünden sonra halkoylamasıyla kabul edilen anayasa İspanya''yı demokrasiye taşıdı ve bölgelere geniş yetki verdi.', NULL),
    ('ES', 'tr', 'RULE', 1, NULL, 'Akşam yemeği 21.00’den önce zor', 'Restoranlar çoğu zaman akşam dokuzda açılır. Saat dilimi de bunda payı var: ülke coğrafyasına göre bir saat ileride yaşıyor.', NULL),
    ('ES', 'tr', 'RULE', 2, NULL, 'Gırnata''da tapas bedava gelebilir', 'Birçok barda her içkinin yanında küçük bir tabak ikram edilir. İkinci içkide farklı bir tabak gelir.', NULL),
    ('ES', 'tr', 'RULE', 3, NULL, 'Barselona iki dilli', 'Tabelalarda Katalanca da göreceksin. Birkaç Katalanca kelime ("bon dia", "gràcies") hoş karşılanır.', NULL),
    ('ES', 'tr', 'RULE', 4, NULL, 'Bahşiş zorunlu değil', 'Memnun kaldıysan bozuklukları bırakmak yeter.', NULL),
    ('ES', 'tr', 'RHYTHM', 1, '08.00', NULL, 'Café con leche ve tostada', NULL),
    ('ES', 'tr', 'RHYTHM', 2, '14.00', NULL, 'Günün ana yemeği', NULL),
    ('ES', 'tr', 'RHYTHM', 3, '17.30', NULL, 'Merienda: çocuklarla ara öğün', NULL),
    ('ES', 'tr', 'RHYTHM', 4, '21.30', NULL, 'Akşam yemeği, sonra sokaklar dolar', NULL),
    ('ES', 'tr', 'WORD', 1, 'Madrugada', NULL, 'Gece yarısından şafağa kadar olan saatler.', 'madrugada'),
    ('ES', 'tr', 'WORD', 2, 'Estrenar', NULL, 'Bir şeyi ilk kez giymek ya da kullanmak.', 'estrenar'),
    ('ES', 'tr', 'WORD', 3, 'Tertulia', NULL, 'Düzenli toplanıp sohbet eden arkadaş meclisi.', 'tertulia'),
    ('ES', 'tr', 'TURKEY_WORD', 1, 'aceituna', 'zeytin', NULL, NULL),
    ('ES', 'tr', 'TURKEY_WORD', 2, 'tarifa', 'tarife', NULL, NULL),
    ('ES', 'tr', 'TURKEY_WORD', 3, 'jarabe', 'şurup', NULL, NULL),
    ('ES', 'tr', 'TURKEY_WORD', 4, 'café', 'kahve', NULL, NULL),
    ('ES', 'tr', 'TURKEY_STORY', 1, NULL, '1492''de kapı açan İstanbul', 'İspanya''dan çıkarılan Yahudilerin bir kısmını II. Bayezid Osmanlı topraklarına kabul etti. Selanik ve İstanbul büyük Sefarad şehirleri oldu.', NULL),
    ('ES', 'tr', 'TURKEY_STORY', 2, NULL, 'İstanbul''da 500 yıllık İspanyolca', 'Sefarad Yahudilerinin dili Ladino hâlâ yaşıyor. İstanbul''da Ladino bir gazete, El Amaneser, bugün de çıkıyor.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('ES', 'en', 'HISTORY', 1, '1492', 'The year everything changed', 'Granada fell and the last Muslim state in Al-Andalus came to an end. The same year Jews were expelled from the country and Columbus sailed to America.', NULL),
    ('ES', 'en', 'HISTORY', 2, '1939', 'The end of the civil war', 'Three years of civil war ended with Franco''s victory. The dictatorship that followed lasted until 1975.', NULL),
    ('ES', 'en', 'HISTORY', 3, '1978', 'A new constitution', 'Approved by referendum after Franco''s death, the constitution took Spain to democracy and gave its regions wide powers.', NULL),
    ('ES', 'en', 'RULE', 1, NULL, 'Dinner before 9 pm is hard to find', 'Many restaurants open for dinner at nine. The time zone plays a part: the country lives an hour ahead of its geography.', NULL),
    ('ES', 'en', 'RULE', 2, NULL, 'In Granada tapas can be free', 'Many bars serve a small plate with every drink. The second drink brings a different plate.', NULL),
    ('ES', 'en', 'RULE', 3, NULL, 'Barcelona is bilingual', 'You will see Catalan on the signs. A few Catalan words ("bon dia", "gràcies") are appreciated.', NULL),
    ('ES', 'en', 'RULE', 4, NULL, 'Tipping is not required', 'If you were happy, leaving some coins is enough.', NULL),
    ('ES', 'en', 'RHYTHM', 1, '08.00', NULL, 'Café con leche and tostada', NULL),
    ('ES', 'en', 'RHYTHM', 2, '14.00', NULL, 'The main meal of the day', NULL),
    ('ES', 'en', 'RHYTHM', 3, '17.30', NULL, 'Merienda: a snack with the kids', NULL),
    ('ES', 'en', 'RHYTHM', 4, '21.30', NULL, 'Dinner, then the streets fill up', NULL),
    ('ES', 'en', 'WORD', 1, 'Madrugada', NULL, 'The hours between midnight and dawn.', 'ma-droo-GA-da'),
    ('ES', 'en', 'WORD', 2, 'Estrenar', NULL, 'To wear or use something for the first time.', 'es-treh-NAR'),
    ('ES', 'en', 'WORD', 3, 'Tertulia', NULL, 'A circle of friends who meet regularly to talk.', 'ter-TOO-lya'),
    ('ES', 'en', 'TURKEY_WORD', 1, 'aceituna', 'zeytin', NULL, NULL),
    ('ES', 'en', 'TURKEY_WORD', 2, 'tarifa', 'tarife', NULL, NULL),
    ('ES', 'en', 'TURKEY_WORD', 3, 'jarabe', 'şurup', NULL, NULL),
    ('ES', 'en', 'TURKEY_WORD', 4, 'café', 'kahve', NULL, NULL),
    ('ES', 'en', 'TURKEY_STORY', 1, NULL, 'Istanbul opened its door in 1492', 'Bayezid II welcomed part of the Jews expelled from Spain into Ottoman lands. Thessaloniki and Istanbul became great Sephardic cities.', NULL),
    ('ES', 'en', 'TURKEY_STORY', 2, NULL, '500-year-old Spanish in Istanbul', 'Ladino, the language of the Sephardic Jews, is still alive. A Ladino newspaper, El Amaneser, is still published in Istanbul.', NULL);

-- Fransa
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('FR', 'Fransa', 'France', 'fr-FR');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('FR', 'tr', 'Fransa', 'Amaçsızca yürümenin bile bir adı var.', 'Flâner', 'flane', 'Şehirde hiçbir yere yetişmeden, bakarak, dinleyerek dolaşmak. Bunu yapana ''flâneur'' denir. Paris''in pasajları, kafe terasları bu bakış için yapılmış gibidir.', '5 dakikada Fransa', 'Fransa bugünkü haline hangi yıllarda geldi?', 'Kimsenin sana söylemediği kurallar', 'Eski bir dostluk', 'Her gün Fransızca konuşuyorsun', 'Kruvasan aslında Viyanalı', 'Hilal şeklinin 1683 Viyana kuşatmasından kaldığı hikâyesi bir efsane. Kruvasanın atası Viyana''nın ''kipferl''i; Paris''e 1830''larda açılan bir Viyana fırınıyla geldi.', 'Küçük Prens', 'Antoine de Saint-Exupéry', 'La Vie en rose', 'Édith Piaf');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('FR', 'en', 'France', 'There is even a word for wandering with no purpose.', 'Flâner', 'flah-NAY', 'To stroll around a city with nowhere to be, looking and listening. Someone who does it is a ''flâneur''. Paris''s arcades and café terraces seem made for this way of seeing.', 'France in 5 minutes', 'Which years made France what it is today?', 'The rules nobody tells you', 'An old friendship', 'Turkish speakers use French every day', 'The croissant is really Viennese', 'The story that its crescent shape dates from the 1683 siege of Vienna is a legend. The croissant''s ancestor is the Viennese ''kipferl''; it reached Paris with a Viennese bakery in the 1830s.', 'The Little Prince', 'Antoine de Saint-Exupéry', 'La Vie en rose', 'Édith Piaf');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('FR', 'tr', 'HISTORY', 1, '1789', 'Devrim', '14 Temmuz''da Bastille hapishanesi basıldı. Krallık birkaç yıl içinde yıkıldı ve ''özgürlük, eşitlik, kardeşlik'' bugün hâlâ okul kapılarında yazıyor.', NULL),
    ('FR', 'tr', 'HISTORY', 2, '1889', 'Geçici bir kule', 'Eyfel Kulesi devrimin yüzüncü yılı için açılan dünya fuarına yapıldı ve sonradan sökülmesi düşünülüyordu. Kalmasını biraz da radyo antenine borçlu.', NULL),
    ('FR', 'tr', 'HISTORY', 3, '1968', 'Mayıs ayı', 'Öğrenci eylemleri genel greve dönüştü ve ülke haftalarca durdu. Bugünkü Fransa’nın sokakla kurduğu ilişkiyi anlamak için bu aya bakmak gerekir.', NULL),
    ('FR', 'tr', 'RULE', 1, NULL, 'Dükkâna girince "bonjour" de', 'Selam vermeden doğrudan soru sormak kaba bulunur. Çıkarken "merci, au revoir".', NULL),
    ('FR', 'tr', 'RULE', 2, NULL, 'Musluk suyu bedava', 'Restoranda "une carafe d’eau" iste, sürahiyle ücretsiz gelir.', NULL),
    ('FR', 'tr', 'RULE', 3, NULL, 'Servis ücreti fiyata dahil', 'Menüdeki fiyatlarda servis zaten var. Bahşiş bırakmak zorunlu değil, birkaç euro yeter.', NULL),
    ('FR', 'tr', 'RULE', 4, NULL, 'Öğleden sonra mutfak kapanır', 'Birçok restoranda öğle servisi 14.00 civarında biter, akşam 19.00’a kadar sıcak yemek bulmak zor.', NULL),
    ('FR', 'tr', 'RHYTHM', 1, '08.00', NULL, 'Kahve ve tereyağlı ekmek', NULL),
    ('FR', 'tr', 'RHYTHM', 2, '12.30', NULL, 'Öğle yemeği, çoğu zaman bir saat', NULL),
    ('FR', 'tr', 'RHYTHM', 3, '16.30', NULL, 'Goûter: çocukların ikindi atıştırması', NULL),
    ('FR', 'tr', 'RHYTHM', 4, '19.00', NULL, 'Apéro: yemekten önce bir içki', NULL),
    ('FR', 'tr', 'RHYTHM', 5, '20.00', NULL, 'Akşam yemeği', NULL),
    ('FR', 'tr', 'WORD', 1, 'Dépaysement', NULL, 'Yabancı bir yerde olmanın verdiği o şaşkın, tazeleyen his.', 'depeyzman'),
    ('FR', 'tr', 'WORD', 2, 'L''esprit de l''escalier', NULL, 'Verilecek en iyi cevabın iş işten geçtikten sonra aklına gelmesi.', 'lespri dö leskalye'),
    ('FR', 'tr', 'WORD', 3, 'Retrouvailles', NULL, 'Uzun ayrılıktan sonra yeniden kavuşmanın sevinci.', 'rötruvay'),
    ('FR', 'tr', 'TURKEY_WORD', 1, 'ascenseur', 'asansör', NULL, NULL),
    ('FR', 'tr', 'TURKEY_WORD', 2, 'coiffeur', 'kuaför', NULL, NULL),
    ('FR', 'tr', 'TURKEY_WORD', 3, 'chauffeur', 'şoför', NULL, NULL),
    ('FR', 'tr', 'TURKEY_WORD', 4, 'pantalon', 'pantolon', NULL, NULL),
    ('FR', 'tr', 'TURKEY_STORY', 1, NULL, 'Esir kralın mektubu', '1525''te savaşta esir düşen I. François, Kanuni Sultan Süleyman''dan yardım istedi. Kanuni''nin ona yazdığı cevap bugün de en ünlü Osmanlı mektuplarından biri; iki ülke kısa süre sonra müttefik oldu.', NULL),
    ('FR', 'tr', 'TURKEY_STORY', 2, NULL, 'Eyüp''teki Fransız', 'Pierre Loti İstanbul''a âşık bir Fransız yazardı. Eyüp sırtında oturduğu söylenen kahvehane ve tepe bugün onun adını taşıyor.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('FR', 'en', 'HISTORY', 1, '1789', 'The Revolution', 'On 14 July the Bastille prison was stormed. Within a few years the monarchy fell, and ''liberty, equality, fraternity'' is still written above school doors.', NULL),
    ('FR', 'en', 'HISTORY', 2, '1889', 'A temporary tower', 'The Eiffel Tower was built for the world fair marking the Revolution’s centenary, and it was meant to come down later. It partly owes its survival to its use as a radio antenna.', NULL),
    ('FR', 'en', 'HISTORY', 3, '1968', 'May', 'Student protests turned into a general strike and the country stood still for weeks. To understand how France relates to the street today, look at this month.', NULL),
    ('FR', 'en', 'RULE', 1, NULL, 'Say "bonjour" when you enter a shop', 'Asking a question without a greeting is considered rude. On the way out: "merci, au revoir".', NULL),
    ('FR', 'en', 'RULE', 2, NULL, 'Tap water is free', 'Ask for "une carafe d’eau" in a restaurant and you will get a free jug.', NULL),
    ('FR', 'en', 'RULE', 3, NULL, 'Service is included in the price', 'Menu prices already include service. Tipping is not required; a few euros is plenty.', NULL),
    ('FR', 'en', 'RULE', 4, NULL, 'Kitchens close in the afternoon', 'In many restaurants lunch service ends around 2 pm, and a hot meal is hard to find before 7 pm.', NULL),
    ('FR', 'en', 'RHYTHM', 1, '08.00', NULL, 'Coffee and bread with butter', NULL),
    ('FR', 'en', 'RHYTHM', 2, '12.30', NULL, 'Lunch, often a full hour', NULL),
    ('FR', 'en', 'RHYTHM', 3, '16.30', NULL, 'Goûter: the children’s afternoon snack', NULL),
    ('FR', 'en', 'RHYTHM', 4, '19.00', NULL, 'Apéro: a drink before dinner', NULL),
    ('FR', 'en', 'RHYTHM', 5, '20.00', NULL, 'Dinner', NULL),
    ('FR', 'en', 'WORD', 1, 'Dépaysement', NULL, 'The disorienting, refreshing feeling of being somewhere foreign.', 'day-pay-eez-MAHN'),
    ('FR', 'en', 'WORD', 2, 'L''esprit de l''escalier', NULL, 'Thinking of the perfect reply only when it is too late.', 'les-PREE duh les-kal-YAY'),
    ('FR', 'en', 'WORD', 3, 'Retrouvailles', NULL, 'The joy of meeting again after a long time apart.', 'ruh-troo-VYE'),
    ('FR', 'en', 'TURKEY_WORD', 1, 'ascenseur', 'asansör', NULL, NULL),
    ('FR', 'en', 'TURKEY_WORD', 2, 'coiffeur', 'kuaför', NULL, NULL),
    ('FR', 'en', 'TURKEY_WORD', 3, 'chauffeur', 'şoför', NULL, NULL),
    ('FR', 'en', 'TURKEY_WORD', 4, 'pantalon', 'pantolon', NULL, NULL),
    ('FR', 'en', 'TURKEY_STORY', 1, NULL, 'The captive king''s letter', 'Captured in battle in 1525, Francis I asked Suleiman the Magnificent for help. Suleiman''s reply is still one of the most famous Ottoman letters, and the two countries soon became allies.', NULL),
    ('FR', 'en', 'TURKEY_STORY', 2, NULL, 'The Frenchman of Eyüp', 'Pierre Loti was a French writer in love with Istanbul. The café and hill in Eyüp where he is said to have sat now bear his name.', NULL);

-- Japonya
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('JP', 'Japonya', 'Japan', 'ja-JP');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('JP', 'tr', 'Japonya', 'Boşluk da bir şeydir.', 'Ma', 'ma', 'İki şeyin arasındaki anlamlı boşluk: müzikte bir sessizlik, bahçede taşların arası, konuşmada bir duraklama. Japonya’da boşluk eksiklik değil, bilerek bırakılmış bir alan.', '5 dakikada Japonya', 'Kapılarını kapatan bir ülke nasıl bu kadar hızlı değişti?', 'Kimsenin sana söylemediği kurallar', 'Bir gemiyle başlayan dostluk', 'Türkçeye yerleşmiş Japonca', 'Ramen Japonya''ya Çin''den geldi', 'Ramen ilk olarak Çin usulü erişte çorbası olarak yayıldı. Hazır ramen ise 1958''de Momofuku Ando''nun icadı.', 'İmkânsızın Şarkısı', 'Haruki Murakami', 'Ue o Muite Arukō', 'Kyu Sakamoto');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('JP', 'en', 'Japan', 'Empty space is something too.', 'Ma', 'mah', 'The meaningful gap between two things: a silence in music, the space between stones in a garden, a pause in conversation. In Japan emptiness is not a lack; it is space left on purpose.', 'Japan in 5 minutes', 'How did a country that closed its doors change so fast?', 'The rules nobody tells you', 'A friendship that began with a ship', 'Japanese words at home in Turkish', 'Ramen came to Japan from China', 'Ramen first spread as a Chinese-style noodle soup. Instant ramen was invented by Momofuku Ando in 1958.', 'Norwegian Wood', 'Haruki Murakami', 'Ue o Muite Arukō', 'Kyu Sakamoto');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('JP', 'tr', 'HISTORY', 1, '1603', 'Edo dönemi', 'Tokugawa ailesi yönetimi ele aldı ve 250 yılı aşkın bir barış dönemi başladı. Ülke dış dünyaya büyük ölçüde kapandı; Tokyo’nun eski adı Edo bu dönemden.', NULL),
    ('JP', 'tr', 'HISTORY', 2, '1868', 'Meiji Restorasyonu', 'İmparator yeniden yönetimin başına geçti ve ülke birkaç on yılda demiryolları, fabrikaları ve yeni okullarıyla baştan sona değişti.', NULL),
    ('JP', 'tr', 'HISTORY', 3, '1964', 'Olimpiyat ve hızlı tren', 'Tokyo Olimpiyatları savaş sonrası Japonya''nın dünyaya dönüşüydü. Aynı yıl ilk Shinkansen, Tokyo ile Osaka arasında çalışmaya başladı.', NULL),
    ('JP', 'tr', 'RULE', 1, NULL, 'Bahşiş verilmez', 'Bırakırsan peşinden koşup geri getirebilirler. İyi hizmet zaten fiyata dahil sayılır.', NULL),
    ('JP', 'tr', 'RULE', 2, NULL, 'Ayakkabılar girişte çıkar', 'Evlerde, geleneksel otellerde ve bazı restoranlarda. Temiz çorap giy.', NULL),
    ('JP', 'tr', 'RULE', 3, NULL, 'Trende telefonla konuşulmaz', 'Telefon sessizde kalır, konuşmalar da alçak sesle yapılır.', NULL),
    ('JP', 'tr', 'RULE', 4, NULL, 'Çöpünü yanında taşı', 'Sokakta çöp kutusu çok az. Çöpünü otele ya da bir markete kadar götürmen beklenir.', NULL),
    ('JP', 'tr', 'RHYTHM', 1, '07.30', NULL, 'Tıklım tıklım sabah trenleri', NULL),
    ('JP', 'tr', 'RHYTHM', 2, '12.00', NULL, 'Öğle arası: ofisler bir saatte boşalıp dolar', NULL),
    ('JP', 'tr', 'RHYTHM', 3, '18.30', NULL, 'İşten sonra izakaya', NULL),
    ('JP', 'tr', 'RHYTHM', 4, '22.00', NULL, 'Gece yarısı açık konbini marketleri', NULL),
    ('JP', 'tr', 'WORD', 1, 'Komorebi', NULL, 'Yaprakların arasından süzülen güneş ışığı.', 'komorebi'),
    ('JP', 'tr', 'WORD', 2, 'Tsundoku', NULL, 'Kitap alıp okumadan üst üste biriktirmek.', 'tsundoku'),
    ('JP', 'tr', 'WORD', 3, 'Shinrin-yoku', NULL, 'Orman banyosu: ağaçların arasında yavaşça vakit geçirmek.', 'şinrin yoku'),
    ('JP', 'tr', 'TURKEY_WORD', 1, 'tsunami', 'tsunami', NULL, NULL),
    ('JP', 'tr', 'TURKEY_WORD', 2, 'karaoke', 'karaoke', NULL, NULL),
    ('JP', 'tr', 'TURKEY_WORD', 3, 'origami', 'origami', NULL, NULL),
    ('JP', 'tr', 'TURKEY_WORD', 4, 'emoji', 'emoji', NULL, NULL),
    ('JP', 'tr', 'TURKEY_STORY', 1, NULL, 'Ertuğrul Fırkateyni', '1890''da Japonya dönüşü Kushimoto açıklarında fırtınaya yakalanan gemide 500''den fazla denizci öldü. Köylülerin kurtardığı 69 kişi Japon gemileriyle İstanbul''a getirildi. Kushimoto''da bugün bir anıt ve müze var.', NULL),
    ('JP', 'tr', 'TURKEY_STORY', 2, NULL, '1985''te Tahran', 'İran-Irak savaşında Tahran''da mahsur kalan 200''den fazla Japon''u Türk Hava Yolları uçakları çıkardı. Japonya''da bu, Ertuğrul''un karşılığı olarak anlatılır.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('JP', 'en', 'HISTORY', 1, '1603', 'The Edo period', 'The Tokugawa family took power and more than 250 years of peace began. The country largely closed itself off; Edo is the old name of Tokyo.', NULL),
    ('JP', 'en', 'HISTORY', 2, '1868', 'The Meiji Restoration', 'The emperor was restored to power and within a few decades the country was transformed by railways, factories and new schools.', NULL),
    ('JP', 'en', 'HISTORY', 3, '1964', 'The Olympics and the bullet train', 'The Tokyo Olympics marked post-war Japan''s return to the world. The same year the first Shinkansen started running between Tokyo and Osaka.', NULL),
    ('JP', 'en', 'RULE', 1, NULL, 'No tipping', 'If you leave one, staff may run after you to return it. Good service is considered part of the price.', NULL),
    ('JP', 'en', 'RULE', 2, NULL, 'Shoes come off at the entrance', 'In homes, traditional inns and some restaurants. Wear clean socks.', NULL),
    ('JP', 'en', 'RULE', 3, NULL, 'No phone calls on the train', 'Phones stay on silent and conversations are kept quiet.', NULL),
    ('JP', 'en', 'RULE', 4, NULL, 'Carry your rubbish with you', 'There are very few bins on the street. You are expected to take your rubbish back to your hotel or a shop.', NULL),
    ('JP', 'en', 'RHYTHM', 1, '07.30', NULL, 'Packed morning trains', NULL),
    ('JP', 'en', 'RHYTHM', 2, '12.00', NULL, 'Lunch: offices empty and refill within an hour', NULL),
    ('JP', 'en', 'RHYTHM', 3, '18.30', NULL, 'An izakaya after work', NULL),
    ('JP', 'en', 'RHYTHM', 4, '22.00', NULL, 'Convenience stores open all night', NULL),
    ('JP', 'en', 'WORD', 1, 'Komorebi', NULL, 'Sunlight filtering through the leaves.', 'ko-mo-REH-bee'),
    ('JP', 'en', 'WORD', 2, 'Tsundoku', NULL, 'Buying books and letting them pile up unread.', 'tsoon-DOH-koo'),
    ('JP', 'en', 'WORD', 3, 'Shinrin-yoku', NULL, 'Forest bathing: spending slow time among trees.', 'SHIN-rin YO-koo'),
    ('JP', 'en', 'TURKEY_WORD', 1, 'tsunami', 'tsunami', NULL, NULL),
    ('JP', 'en', 'TURKEY_WORD', 2, 'karaoke', 'karaoke', NULL, NULL),
    ('JP', 'en', 'TURKEY_WORD', 3, 'origami', 'origami', NULL, NULL),
    ('JP', 'en', 'TURKEY_WORD', 4, 'emoji', 'emoji', NULL, NULL),
    ('JP', 'en', 'TURKEY_STORY', 1, NULL, 'The frigate Ertuğrul', 'In 1890 the Ottoman frigate was caught in a storm off Kushimoto on its way home and more than 500 sailors died. The 69 survivors rescued by villagers were taken to Istanbul on Japanese ships. Kushimoto has a memorial and a museum today.', NULL),
    ('JP', 'en', 'TURKEY_STORY', 2, NULL, 'Tehran, 1985', 'During the Iran–Iraq war, Turkish Airlines planes flew out more than 200 Japanese stranded in Tehran. In Japan this is told as the return of Ertuğrul’s favour.', NULL);

-- Gürcistan
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('GE', 'Gürcistan', 'Georgia', 'ka-GE');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('GE', 'tr', 'Gürcistan', 'Sofrada bir tamada, her kadehte bir hikâye.', 'Supra', 'supra', 'Gürcü ziyafeti. Sofrayı ''tamada'' denen biri yönetir; sırayla ülkeye, ölülere, dostluğa, misafire kadeh kaldırır. Supra bir yemekten çok, saatler süren bir tören.', '5 dakikada Gürcistan', 'Küçük bir ülke dilini ve alfabesini nasıl korudu?', 'Kimsenin sana söylemediği kurallar', 'Sınırın iki yanı', NULL, 'Hinkalinin tepesi yenmez', 'Hinkaliyi tepesindeki hamur düğümünden tutup ısırırsın, önce suyunu içersin. Düğüm tabakta bırakılır; masadaki düğümler kaç tane yediğini gösterir.', 'Kaplan Postlu Şövalye', 'Şota Rustaveli', 'Suliko', 'Varinka Tsereteli');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('GE', 'en', 'Georgia', 'A tamada at the table, a story in every glass.', 'Supra', 'SOO-pra', 'A Georgian feast. The table is led by a ''tamada'' who raises toasts in turn: to the country, to the dead, to friendship, to the guest. A supra is less a meal than a ceremony that lasts for hours.', 'Georgia in 5 minutes', 'How did a small country keep its language and alphabet?', 'The rules nobody tells you', 'Both sides of the border', NULL, 'You don''t eat the top of a khinkali', 'Hold the khinkali by the knot of dough on top, bite and drink the broth first. The knot is left on the plate; the knots on the table show how many you ate.', 'The Knight in the Panther’s Skin', 'Shota Rustaveli', 'Suliko', 'Varinka Tsereteli');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('GE', 'tr', 'HISTORY', 1, '1184', 'Kraliçe Tamar', 'Tamar''ın hükümdarlığı Gürcistan''ın altın çağı sayılır. Ülkenin en ünlü destanı Kaplan Postlu Şövalye bu dönemde yazıldı ve ona ithaf edildi.', NULL),
    ('GE', 'tr', 'HISTORY', 2, '1801', 'Rus İmparatorluğu', 'Doğu Gürcistan krallığı Rus İmparatorluğu’na katıldı. Ülke yaklaşık iki yüz yıl Rus ve sonra Sovyet yönetiminde kaldı.', NULL),
    ('GE', 'tr', 'HISTORY', 3, '1991', 'Bağımsızlık', '9 Nisan''da bağımsızlık ilan edildi. Tarih bilerek seçildi: 1989''da aynı gün Tiflis''teki gösteri kanla bastırılmıştı.', NULL),
    ('GE', 'tr', 'RULE', 1, NULL, 'Kadehi tamada kaldırır', 'Kadeh kaldırma sırası tamadadadır. Kendi başına kadeh kaldırmak için önce onun iznini almak gerekir.', NULL),
    ('GE', 'tr', 'RULE', 2, NULL, 'Misafir Tanrı’dan gelir', 'Bu bir Gürcü atasözü. Ev sahibi tabağını boş görmek istemez; doyduğunu kibarca ama net söyle.', NULL),
    ('GE', 'tr', 'RULE', 3, NULL, 'Kilisede baş ve bacaklar kapalı', 'Kadınlar başını örter ve etek giyer. Birçok kilisenin girişinde örtü ve etek bulunur.', NULL),
    ('GE', 'tr', 'RULE', 4, NULL, 'Alfabe yalnızca Gürcülerin', 'Gürcü alfabesi dünyada başka hiçbir dilde kullanılmaz. Birkaç harfi tanımak tabelalarda çok işine yarar.', NULL),
    ('GE', 'tr', 'WORD', 1, 'Şemomeçamo', NULL, 'Doyduğun halde, çok lezzetli olduğu için yemeye devam etmek.', 'şemomeçamo'),
    ('GE', 'tr', 'WORD', 2, 'Gaumarjos', NULL, 'Şerefe. Kelimesi kelimesine ''zafere''.', 'gaumarcos'),
    ('GE', 'tr', 'WORD', 3, 'Genatsvale', NULL, 'Canım, dostum. Sevgiyle hitap ederken söylenir.', 'genatsvale'),
    ('GE', 'tr', 'TURKEY_STORY', 1, NULL, 'Batum''un Osmanlı yılları', 'Batum 1878''e kadar Osmanlı''daydı; Berlin Antlaşması''yla Rusya''ya bırakıldı. Eski şehirde bugün hâlâ Osmanlı döneminden bir cami var.', NULL),
    ('GE', 'tr', 'TURKEY_STORY', 2, NULL, 'Türkiye''de Gürcüce konuşan köyler', 'Artvin''den Ordu''ya, Sakarya''dan Bursa''ya Gürcüce konuşan aileler yaşıyor. Hinkali ve haçapuri Türkiye''ye de onlarla geldi.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('GE', 'en', 'HISTORY', 1, '1184', 'Queen Tamar', 'Tamar''s reign is considered Georgia''s golden age. The country''s most famous epic, The Knight in the Panther''s Skin, was written in this period and dedicated to her.', NULL),
    ('GE', 'en', 'HISTORY', 2, '1801', 'The Russian Empire', 'The eastern Georgian kingdom was annexed by the Russian Empire. The country stayed under Russian and then Soviet rule for about two hundred years.', NULL),
    ('GE', 'en', 'HISTORY', 3, '1991', 'Independence', 'Independence was declared on 9 April. The date was chosen on purpose: on the same day in 1989 a demonstration in Tbilisi had been crushed.', NULL),
    ('GE', 'en', 'RULE', 1, NULL, 'The tamada raises the toasts', 'Toasts are the tamada’s job. To raise your own, ask for permission first.', NULL),
    ('GE', 'en', 'RULE', 2, NULL, 'A guest is sent by God', 'This is a Georgian proverb. Hosts do not like to see an empty plate; say politely but clearly when you are full.', NULL),
    ('GE', 'en', 'RULE', 3, NULL, 'Head and legs covered in church', 'Women cover their heads and wear a skirt. Many churches have scarves and skirts at the entrance.', NULL),
    ('GE', 'en', 'RULE', 4, NULL, 'An alphabet all their own', 'The Georgian alphabet is not used for any other language in the world. Recognising a few letters helps a lot with signs.', NULL),
    ('GE', 'en', 'WORD', 1, 'Shemomechamo', NULL, 'Eating past being full because it is just too tasty.', 'sheh-mo-meh-CHAH-mo'),
    ('GE', 'en', 'WORD', 2, 'Gaumarjos', NULL, 'Cheers. Literally ''to victory''.', 'gow-mar-JOS'),
    ('GE', 'en', 'WORD', 3, 'Genatsvale', NULL, 'Dear, my friend. Said with affection.', 'geh-nats-VAH-leh'),
    ('GE', 'en', 'TURKEY_STORY', 1, NULL, 'Batumi''s Ottoman years', 'Batumi was Ottoman until 1878, when the Treaty of Berlin gave it to Russia. The old town still has a mosque from the Ottoman period.', NULL),
    ('GE', 'en', 'TURKEY_STORY', 2, NULL, 'Georgian-speaking villages in Türkiye', 'From Artvin to Ordu and from Sakarya to Bursa, Georgian-speaking families live in Türkiye. Khinkali and khachapuri came to Türkiye with them too.', NULL);
