-- Ülkenin Ruhu: yeni ülkeler. Bilgiler yayından önce kaynaktan kontrol edilecek (reviewed = false).
-- Emin olunmayan bölümler bilerek boş bırakıldı; uygulama boş bölümü göstermez.

-- Avusturya
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('AT', 'Avusturya', 'Austria', 'de-AT');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('AT', 'tr', 'Avusturya', 'Bir kahveyle saatlerce oturmanın serbest olduğu yer.', 'Gemütlichkeit', 'gemütlihkayt', 'Sıcaklık, rahatlık ve iyi bir sohbetin verdiği huzur bir arada. Viyana kahvehanesinde gazete okuyarak geçen bir öğleden sonra bu kelimenin tam karşılığıdır.', '5 dakikada Avusturya', 'Bir imparatorluk nasıl küçük ve tarafsız bir ülkeye dönüştü?', 'Kimsenin sana söylemediği kurallar', 'Viyana kapılarından bugüne', 'Türkçeden Almancaya geçenler', 'Wiener Schnitzel dana etinden olur', 'Gerçek Wiener Schnitzel dana etinden yapılır. Domuz etinden olana ''Schnitzel Wiener Art'', yani Viyana usulü şnitzel denir.', 'Dünün Dünyası', 'Stefan Zweig', 'An der schönen blauen Donau', 'Johann Strauss II');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('AT', 'en', 'Austria', 'Where you may sit for hours over one coffee.', 'Gemütlichkeit', 'geh-MOOT-lish-kite', 'Warmth, comfort and the ease of good company, all at once. An afternoon reading the paper in a Viennese coffee house is exactly what the word means.', 'Austria in 5 minutes', 'How did an empire become a small, neutral country?', 'The rules nobody tells you', 'From the gates of Vienna to today', 'Turkish words in German', 'Wiener Schnitzel is made of veal', 'A real Wiener Schnitzel is made of veal. The pork version is called ''Schnitzel Wiener Art'', Viennese-style schnitzel.', 'The World of Yesterday', 'Stefan Zweig', 'The Blue Danube', 'Johann Strauss II');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('AT', 'tr', 'HISTORY', 1, '1683', 'Viyana Kuşatması', 'Osmanlı ordusunun Viyana''yı ikinci kuşatması başarısız oldu. Bu yenilgi Osmanlı''nın Orta Avrupa''daki ilerleyişinin sonu sayılır.', NULL),
    ('AT', 'tr', 'HISTORY', 2, '1918', 'İmparatorluğun sonu', 'Birinci Dünya Savaşı’nın sonunda Habsburg monarşisi çöktü ve Avusturya cumhuriyet oldu. Koca imparatorluktan küçük bir ülke kaldı.', NULL),
    ('AT', 'tr', 'HISTORY', 3, '1955', 'Tarafsızlık', 'Savaş sonrası işgal sona erdi ve Avusturya kalıcı tarafsızlığını ilan etti. 26 Ekim bugün ulusal bayram.', NULL),
    ('AT', 'tr', 'RULE', 1, NULL, 'Kahvehanede acele yok', 'Bir kahve söyleyip saatlerce oturabilirsin; kahvenin yanında bir bardak su gelir. Garson seni kaldırmaz.', NULL),
    ('AT', 'tr', 'RULE', 2, NULL, '"Grüß Gott" de', 'Dükkâna ya da asansöre girerken kullanılan günlük selam. Almanya’daki "Guten Tag" burada daha az duyulur.', NULL),
    ('AT', 'tr', 'RULE', 3, NULL, 'Pazar günü dükkânlar kapalı', 'İstasyonlar dışında çoğu market kapalıdır. Alışverişi cumartesiden yap.', NULL),
    ('AT', 'tr', 'WORD', 1, 'Schmäh', NULL, 'Viyanalılara özgü, iğneleyici ve ciddi mi şaka mı anlaşılmayan mizah.', 'şmeh'),
    ('AT', 'tr', 'WORD', 2, 'Grantig', NULL, 'Huysuz, söylenen. Viyanalıların sevdiği bir ruh hali.', 'grantih'),
    ('AT', 'tr', 'TURKEY_WORD', 1, 'Kiosk', 'köşk', NULL, NULL),
    ('AT', 'tr', 'TURKEY_WORD', 2, 'Joghurt', 'yoğurt', NULL, NULL),
    ('AT', 'tr', 'TURKEY_WORD', 3, 'Diwan', 'divan', NULL, NULL),
    ('AT', 'tr', 'TURKEY_WORD', 4, 'Horde', 'ordu', NULL, NULL),
    ('AT', 'tr', 'TURKEY_STORY', 1, NULL, 'Viyana kahvesinin efsanesi', 'Anlatılan efsaneye göre 1683''te Osmanlı ordusunun geride bıraktığı kahve çuvalları Viyana''nın ilk kahvehanelerinden birine dönüştü. Kahvenin Viyana''ya gelişi bundan biraz daha karmaşık ama hikâye hâlâ sevilir.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('AT', 'en', 'HISTORY', 1, '1683', 'The Siege of Vienna', 'The Ottoman army''s second siege of Vienna failed. The defeat is seen as the end of the Ottoman advance into Central Europe.', NULL),
    ('AT', 'en', 'HISTORY', 2, '1918', 'The end of the empire', 'At the end of the First World War the Habsburg monarchy collapsed and Austria became a republic. A small country was left of a vast empire.', NULL),
    ('AT', 'en', 'HISTORY', 3, '1955', 'Neutrality', 'The post-war occupation ended and Austria declared permanent neutrality. 26 October is now a national holiday.', NULL),
    ('AT', 'en', 'RULE', 1, NULL, 'No hurry in the coffee house', 'You can order one coffee and stay for hours; a glass of water comes with it. Nobody will move you on.', NULL),
    ('AT', 'en', 'RULE', 2, NULL, 'Say "Grüß Gott"', 'The everyday greeting when you enter a shop or a lift. The German "Guten Tag" is heard less here.', NULL),
    ('AT', 'en', 'RULE', 3, NULL, 'Shops are closed on Sunday', 'Apart from stations, most supermarkets are closed. Do your shopping on Saturday.', NULL),
    ('AT', 'en', 'WORD', 1, 'Schmäh', NULL, 'A Viennese kind of humour: teasing, and never quite clear whether it is a joke.', 'shmeh'),
    ('AT', 'en', 'WORD', 2, 'Grantig', NULL, 'Grumpy and grumbling. A mood the Viennese are fond of.', 'GRAN-tish'),
    ('AT', 'en', 'TURKEY_WORD', 1, 'Kiosk', 'köşk', NULL, NULL),
    ('AT', 'en', 'TURKEY_WORD', 2, 'Joghurt', 'yoğurt', NULL, NULL),
    ('AT', 'en', 'TURKEY_WORD', 3, 'Diwan', 'divan', NULL, NULL),
    ('AT', 'en', 'TURKEY_WORD', 4, 'Horde', 'ordu', NULL, NULL),
    ('AT', 'en', 'TURKEY_STORY', 1, NULL, 'The legend of Viennese coffee', 'Legend has it that sacks of coffee left behind by the Ottoman army in 1683 became one of Vienna’s first coffee houses. How coffee really reached Vienna is more complicated, but the story is still loved.', NULL);

-- Hollanda
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('NL', 'Hollanda', 'Netherlands', 'nl-NL');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('NL', 'tr', 'Hollanda', 'Bisikletin yayadan önce geldiği ülke.', 'Gezellig', 'hezelih', 'Sıcak, samimi, keyifli. Mum ışığında arkadaşlarla bir akşam, kalabalık bir kafe, hatta iyi geçen bir toplantı ''gezellig'' olabilir. Hollandaca dışında tek kelimelik karşılığı yok.', '5 dakikada Hollanda', 'Denizden kazanılmış bir ülke nasıl dünyaya açıldı?', 'Kimsenin sana söylemediği kurallar', 'Laleyle başlayan bir hikâye', 'Lalenin adı', 'Stroopwafel Gouda''dan çıktı', 'İki ince waffle arasında karamel şurubu. Gouda şehrinden yayıldı; Hollandalılar onu sıcak çay ya da kahve bardağının üstüne koyup yumuşatarak yer.', 'Anne Frank''in Hatıra Defteri', 'Anne Frank', 'Tulpen uit Amsterdam', 'Herman Emmink');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('NL', 'en', 'Netherlands', 'The country where bikes come before pedestrians.', 'Gezellig', 'heh-ZEL-ikh', 'Warm, cosy, convivial. An evening with friends by candlelight, a busy café, even a good meeting can be ''gezellig''. No other language has a one-word equivalent.', 'The Netherlands in 5 minutes', 'How did a country won from the sea open up to the world?', 'The rules nobody tells you', 'A story that began with a tulip', 'The name of the tulip', 'The stroopwafel comes from Gouda', 'Caramel syrup between two thin waffles. It spread from the town of Gouda; the Dutch put it on top of a hot cup of tea or coffee to soften it.', 'The Diary of a Young Girl', 'Anne Frank', 'Tulpen uit Amsterdam', 'Herman Emmink');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('NL', 'tr', 'HISTORY', 1, '1602', 'Doğu Hindistan Şirketi', 'Dünyanın ilk büyük anonim şirketlerinden biri kuruldu. Amsterdam kısa sürede dünya ticaretinin merkezlerinden biri oldu.', NULL),
    ('NL', 'tr', 'HISTORY', 2, '1648', 'Bağımsızlık', 'Seksen yıl süren savaşın sonunda İspanya, Hollanda Cumhuriyeti’nin bağımsızlığını tanıdı.', NULL),
    ('NL', 'tr', 'HISTORY', 3, '1953', 'Büyük sel', 'Kuzey Denizi''nden gelen sel 1800''den fazla kişinin ölümüne yol açtı. Ardından dünyanın en büyük kıyı koruma sistemlerinden Delta Projesi yapıldı.', NULL),
    ('NL', 'tr', 'RULE', 1, NULL, 'Kırmızı yol bisikletin', 'Kırmızı asfaltlı şeritte yürüme; bisikletliler hızlı ve zil çalmadan geçebilir.', NULL),
    ('NL', 'tr', 'RULE', 2, NULL, 'Açık sözlülük kabalık değil', 'Hollandalılar düşündüğünü doğrudan söyler. Bunu kişisel alma.', NULL),
    ('NL', 'tr', 'RULE', 3, NULL, 'Doğum gününde herkesi kutla', 'Bir doğum günü partisinde yalnızca doğum günü olanı değil, annesini, eşini, arkadaşını da kutlarsın.', NULL),
    ('NL', 'tr', 'RHYTHM', 1, '12.30', NULL, 'Öğle yemeği: ekmek arası, çoğu zaman masa başında', NULL),
    ('NL', 'tr', 'RHYTHM', 2, '18.00', NULL, 'Akşam yemeği erken yenir', NULL),
    ('NL', 'tr', 'WORD', 1, 'Uitwaaien', NULL, 'Kafanı boşaltmak için rüzgârda yürüyüşe çıkmak.', 'öytvayen'),
    ('NL', 'tr', 'WORD', 2, 'Gedogen', NULL, 'Resmen yasak ama göz yumulan şey.', 'hedohen'),
    ('NL', 'tr', 'TURKEY_WORD', 1, 'tulp', 'tülbent', NULL, NULL),
    ('NL', 'tr', 'TURKEY_STORY', 1, NULL, 'Lale Osmanlı’dan geldi', 'Lale Avrupa''ya 16. yüzyılda Osmanlı''dan ulaştı. Adı da çiçeğin sarığa benzetilmesinden, ''tülbent'' kelimesinden geliyor. 1630''larda Hollanda''da lale soğanları ev fiyatına satıldı.', NULL),
    ('NL', 'tr', 'TURKEY_STORY', 2, NULL, '1612', 'Osmanlı Devleti Hollanda''ya ticaret ayrıcalıkları tanıdı ve ilk Hollanda elçisi Cornelis Haga İstanbul''a geldi. İki ülkenin resmî ilişkileri o zamandan beri sürüyor.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('NL', 'en', 'HISTORY', 1, '1602', 'The East India Company', 'One of the world''s first great joint-stock companies was founded. Amsterdam soon became one of the centres of world trade.', NULL),
    ('NL', 'en', 'HISTORY', 2, '1648', 'Independence', 'At the end of the Eighty Years’ War, Spain recognised the independence of the Dutch Republic.', NULL),
    ('NL', 'en', 'HISTORY', 3, '1953', 'The great flood', 'A North Sea flood killed more than 1,800 people. It led to the Delta Works, one of the largest coastal defence systems in the world.', NULL),
    ('NL', 'en', 'RULE', 1, NULL, 'The red path is for bikes', 'Do not walk on the red asphalt lane; cyclists are fast and may pass without ringing.', NULL),
    ('NL', 'en', 'RULE', 2, NULL, 'Directness is not rudeness', 'The Dutch say what they think. Do not take it personally.', NULL),
    ('NL', 'en', 'RULE', 3, NULL, 'Congratulate everyone at a birthday', 'At a birthday party you congratulate not only the birthday person but also their mother, partner and friends.', NULL),
    ('NL', 'en', 'RHYTHM', 1, '12.30', NULL, 'Lunch: a sandwich, often at the desk', NULL),
    ('NL', 'en', 'RHYTHM', 2, '18.00', NULL, 'Dinner is early', NULL),
    ('NL', 'en', 'WORD', 1, 'Uitwaaien', NULL, 'Going for a walk in the wind to clear your head.', 'OUT-vy-en'),
    ('NL', 'en', 'WORD', 2, 'Gedogen', NULL, 'Officially forbidden but tolerated.', 'kheh-DOH-khen'),
    ('NL', 'en', 'TURKEY_WORD', 1, 'tulp', 'tülbent', NULL, NULL),
    ('NL', 'en', 'TURKEY_STORY', 1, NULL, 'The tulip came from the Ottomans', 'The tulip reached Europe from the Ottoman Empire in the 16th century. Its name comes from the Turkish ''tülbent'' (turban), which the flower was said to resemble. In the 1630s tulip bulbs sold in Holland for the price of a house.', NULL),
    ('NL', 'en', 'TURKEY_STORY', 2, NULL, '1612', 'The Ottoman Empire granted the Dutch trading privileges and the first Dutch envoy, Cornelis Haga, arrived in Istanbul. Official relations have continued ever since.', NULL);

-- Portekiz
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('PT', 'Portekiz', 'Portugal', 'pt-PT');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('PT', 'tr', 'Portekiz', 'Okyanusa bakan tatlı bir hüzün.', 'Saudade', 'saudade', 'Bir yere, birine ya da bir zamana duyulan, geri gelmeyeceğini bildiğin halde içini ısıtan özlem. Fado şarkılarının kalbi bu kelime.', '5 dakikada Portekiz', 'Küçük bir ülke nasıl okyanusları aştı?', 'Kimsenin sana söylemediği kurallar', NULL, NULL, 'Pastel de nata manastırda doğdu', 'Lizbon''un Belém semtindeki Jerónimos Manastırı''nın keşişlerinin tarifi. Manastırlar kapanınca tarif bir şeker fabrikasına satıldı; 1837''den beri aynı semtte satılıyor. Üstüne tarçın serpilerek yenir.', 'Huzursuzluğun Kitabı', 'Fernando Pessoa', 'Barco Negro', 'Amália Rodrigues');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('PT', 'en', 'Portugal', 'A sweet melancholy facing the ocean.', 'Saudade', 'sow-DAH-deh', 'A longing for a place, a person or a time that warms you even though you know it will not come back. It is the heart of fado songs.', 'Portugal in 5 minutes', 'How did a small country cross the oceans?', 'The rules nobody tells you', NULL, NULL, 'Pastel de nata was born in a monastery', 'The recipe belonged to the monks of the Jerónimos Monastery in Lisbon''s Belém. When the monasteries closed it was sold to a sugar refinery, and it has been sold in the same district since 1837. Eat it with a dusting of cinnamon.', 'The Book of Disquiet', 'Fernando Pessoa', 'Barco Negro', 'Amália Rodrigues');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('PT', 'tr', 'HISTORY', 1, '1498', 'Hindistan''a deniz yolu', 'Vasco da Gama Afrika''yı dolaşarak Hindistan''a ulaştı. Lizbon baharat ticaretinin merkezlerinden biri oldu.', NULL),
    ('PT', 'tr', 'HISTORY', 2, '1755', 'Lizbon depremi', '1 Kasım sabahı gelen deprem, tsunami ve yangınlar şehrin büyük kısmını yok etti. Bugünkü düzenli Baixa semti yeniden yapılan şehirdir.', NULL),
    ('PT', 'tr', 'HISTORY', 3, '1974', 'Karanfil Devrimi', '25 Nisan’da neredeyse kansız bir askerî hareket diktatörlüğü sona erdirdi. Askerlerin tüfeklerine karanfil takılmıştı.', NULL),
    ('PT', 'tr', 'RULE', 1, NULL, 'Masadaki zeytin ve ekmek ücretli', 'Oturunca gelen ''couvert'' ikram değildir. İstemiyorsan nazikçe geri gönderebilirsin.', NULL),
    ('PT', 'tr', 'RULE', 2, NULL, 'İspanyolca konuşma', 'Portekizce başka bir dil. Birkaç Portekizce kelime ("obrigado/obrigada") çok daha iyi karşılanır.', NULL),
    ('PT', 'tr', 'RULE', 3, NULL, 'Akşam yemeği geç', 'Restoranlar akşam 19.30-20.00 civarında dolmaya başlar.', NULL),
    ('PT', 'tr', 'WORD', 1, 'Desenrascanço', NULL, 'Elde ne varsa onunla, son anda bir çıkış yolu bulmak.', 'dezenraşkanso'),
    ('PT', 'tr', 'WORD', 2, 'Petiscar', NULL, 'Küçük tabaklardan atıştırarak yemek.', 'petişkar');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('PT', 'en', 'HISTORY', 1, '1498', 'The sea route to India', 'Vasco da Gama sailed around Africa and reached India. Lisbon became one of the centres of the spice trade.', NULL),
    ('PT', 'en', 'HISTORY', 2, '1755', 'The Lisbon earthquake', 'On the morning of 1 November an earthquake, a tsunami and fires destroyed much of the city. Today’s orderly Baixa district is the rebuilt city.', NULL),
    ('PT', 'en', 'HISTORY', 3, '1974', 'The Carnation Revolution', 'On 25 April an almost bloodless military movement ended the dictatorship. Soldiers had carnations in their rifles.', NULL),
    ('PT', 'en', 'RULE', 1, NULL, 'The olives and bread are not free', 'The ''couvert'' that arrives when you sit down is not complimentary. If you do not want it, you can politely send it back.', NULL),
    ('PT', 'en', 'RULE', 2, NULL, 'Don''t speak Spanish', 'Portuguese is a different language. A few Portuguese words ("obrigado/obrigada") go down much better.', NULL),
    ('PT', 'en', 'RULE', 3, NULL, 'Dinner is late', 'Restaurants start to fill around 7.30 to 8 pm.', NULL),
    ('PT', 'en', 'WORD', 1, 'Desenrascanço', NULL, 'Finding a last-minute way out with whatever you have.', 'deh-zen-rash-KAN-so'),
    ('PT', 'en', 'WORD', 2, 'Petiscar', NULL, 'Eating by nibbling from small plates.', 'peh-tish-KAR');

-- Çekya
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('CZ', 'Çekya', 'Czechia', 'cs-CZ');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('CZ', 'tr', 'Çekya', 'Yüz kuleli şehrin ülkesi.', 'Chata', 'hata', 'Şehir dışındaki küçük hafta sonu evi. Cuma akşamı Prag yollarında trafik varsa herkes ''chata''sına gidiyordur: bahçe, mantar toplama, soba başında bira.', '5 dakikada Çekya', 'Avrupa’nın ortasındaki bu ülke hangi kırılmalardan geçti?', 'Kimsenin sana söylemediği kurallar', NULL, NULL, 'Trdelník aslında Çek değil', 'Prag''ın her köşesinde satılan, çubuğa sarılıp pişirilen bu tatlı turistlere geleneksel Çek tatlısı diye sunulur. Oysa kökeni Slovakya ve Macaristan taraflarında.', 'Varolmanın Dayanılmaz Hafifliği', 'Milan Kundera', 'Vltava (Moldau)', 'Bedřich Smetana');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('CZ', 'en', 'Czechia', 'Home of the city of a hundred spires.', 'Chata', 'KHAH-ta', 'The little weekend cottage outside the city. If the roads out of Prague are jammed on Friday evening, everyone is heading to their ''chata'': the garden, mushroom picking, a beer by the stove.', 'Czechia in 5 minutes', 'What turning points has this country at the heart of Europe been through?', 'The rules nobody tells you', NULL, NULL, 'Trdelník is not really Czech', 'The pastry wrapped around a stick and sold on every corner of Prague is presented to tourists as a traditional Czech sweet. Its roots are actually in Slovakia and Hungary.', 'The Unbearable Lightness of Being', 'Milan Kundera', 'Vltava (Moldau)', 'Bedřich Smetana');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('CZ', 'tr', 'HISTORY', 1, '1348', 'Karl Üniversitesi', 'IV. Karl Prag''da Orta Avrupa''nın ilk üniversitesini kurdu. Ünlü Karl Köprüsü de onun adını taşıyor.', NULL),
    ('CZ', 'tr', 'HISTORY', 2, '1968', 'Prag Baharı', 'Daha özgür bir sosyalizm denemesi Varşova Paktı tanklarıyla sona erdi.', NULL),
    ('CZ', 'tr', 'HISTORY', 3, '1993', 'Kadife Boşanma', '1989''daki Kadife Devrim''den sonra Çekoslovakya 1 Ocak 1993''te barışçıl biçimde ikiye ayrıldı: Çekya ve Slovakya.', NULL),
    ('CZ', 'tr', 'RULE', 1, NULL, 'Bira bardağın boşalınca yenisi gelir', 'Birçok birahanede garson, sen "yeter" diyene kadar yenisini getirir ve içtiklerini masadaki kâğıda çizer.', NULL),
    ('CZ', 'tr', 'RULE', 2, NULL, 'Kadeh kaldırırken göz göze', '"Na zdraví" derken karşındakinin gözüne bakılır.', NULL),
    ('CZ', 'tr', 'RULE', 3, NULL, 'Evde ayakkabı çıkar', 'Misafirliğe gidince kapıda ayakkabını çıkarman beklenir; çoğu zaman sana terlik verilir.', NULL),
    ('CZ', 'tr', 'WORD', 1, 'Litost', NULL, 'Kendi zavallılığını birden fark etmenin verdiği acı. Kundera bunu çevrilemez diye anlatır.', 'litost'),
    ('CZ', 'tr', 'WORD', 2, 'Prozvonit', NULL, 'Birini arayıp hemen kapatmak, o seni geri arasın diye.', 'prozvonit');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('CZ', 'en', 'HISTORY', 1, '1348', 'Charles University', 'Charles IV founded the first university in Central Europe in Prague. The famous Charles Bridge is named after him too.', NULL),
    ('CZ', 'en', 'HISTORY', 2, '1968', 'The Prague Spring', 'An attempt at a freer socialism was ended by Warsaw Pact tanks.', NULL),
    ('CZ', 'en', 'HISTORY', 3, '1993', 'The Velvet Divorce', 'After the Velvet Revolution of 1989, Czechoslovakia split peacefully in two on 1 January 1993: Czechia and Slovakia.', NULL),
    ('CZ', 'en', 'RULE', 1, NULL, 'An empty beer glass gets refilled', 'In many pubs the waiter keeps bringing beer until you say stop, marking what you drank on a slip of paper on the table.', NULL),
    ('CZ', 'en', 'RULE', 2, NULL, 'Eye contact when you toast', 'When saying "Na zdraví", look the other person in the eye.', NULL),
    ('CZ', 'en', 'RULE', 3, NULL, 'Shoes off at home', 'When visiting, you are expected to take your shoes off at the door; you will often be given slippers.', NULL),
    ('CZ', 'en', 'WORD', 1, 'Litost', NULL, 'The torment of suddenly seeing your own misery. Kundera calls it untranslatable.', 'LEE-tost'),
    ('CZ', 'en', 'WORD', 2, 'Prozvonit', NULL, 'To call someone and hang up at once, so that they call you back.', 'PRO-zvo-nit');

-- Hırvatistan
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('HR', 'Hırvatistan', 'Croatia', 'hr-HR');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('HR', 'tr', 'Hırvatistan', 'Bin adalı bir kıyı.', 'Fjaka', 'fyaka', 'Dalmaçya kıyısında, öğle sıcağında üstüne çöken tatlı tembellik. Hiçbir şey yapmamak değil; hiçbir şey yapmak istememenin huzuru.', '5 dakikada Hırvatistan', 'Bu kıyılar hangi yıllarda şekillendi?', 'Kimsenin sana söylemediği kurallar', 'Sigetvar’dan kalan', 'Hırvatçada Türkçe', 'Peka sabır ister', 'Et ya da ahtapot, patatesle birlikte demir bir kapağın altına konur ve kapağın üstü korla örtülür. Saatlerce kendi buharında pişer.', NULL, NULL, NULL, NULL);
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('HR', 'en', 'Croatia', 'A coast of a thousand islands.', 'Fjaka', 'FYAH-ka', 'The sweet idleness that settles over you on the Dalmatian coast in the midday heat. Not doing nothing, but the peace of not wanting to do anything.', 'Croatia in 5 minutes', 'Which years shaped this coast?', 'The rules nobody tells you', 'What Szigetvár left behind', 'Turkish in Croatian', 'Peka takes patience', 'Meat or octopus goes under an iron bell with potatoes, and the lid is covered with embers. It cooks for hours in its own steam.', NULL, NULL, NULL, NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('HR', 'tr', 'HISTORY', 1, '1102', 'Macar tacı altında', 'Hırvatistan Macar krallığıyla birleşti. Bu bağ farklı biçimlerde 1918’e kadar sürdü.', NULL),
    ('HR', 'tr', 'HISTORY', 2, '1991', 'Bağımsızlık', 'Yugoslavya dağılırken 25 Haziran’da bağımsızlık ilan edildi; ardından dört yıllık bir savaş geldi.', NULL),
    ('HR', 'tr', 'HISTORY', 3, '2013', 'Avrupa Birliği', 'Hırvatistan Avrupa Birliği''ne katıldı; 2023''te euroya geçti.', NULL),
    ('HR', 'tr', 'RULE', 1, NULL, 'Şehirde mayoyla dolaşma', 'Split ve Hvar gibi yerlerde şehir merkezinde mayoyla ya da üstsüz dolaşmanın cezası var.', NULL),
    ('HR', 'tr', 'RULE', 2, NULL, 'Kahve bir saat sürer', '''Kave'' içmeye çağırmak sohbet etmeye çağırmaktır. Kafede bir kahveyle uzun oturmak normal.', NULL),
    ('HR', 'tr', 'RULE', 3, NULL, 'Adalar arası feribotu önceden planla', 'Yazın feribotlar dolar; araba ile geçeceksen erken git.', NULL),
    ('HR', 'tr', 'WORD', 1, 'Pomalo', NULL, 'Yavaş yavaş, acele etme. Dalmaçya''nın yaşam felsefesi.', 'pomalo'),
    ('HR', 'tr', 'TURKEY_WORD', 1, 'jastuk', 'yastık', NULL, NULL),
    ('HR', 'tr', 'TURKEY_WORD', 2, 'čarapa', 'çorap', NULL, NULL),
    ('HR', 'tr', 'TURKEY_WORD', 3, 'šećer', 'şeker', NULL, NULL),
    ('HR', 'tr', 'TURKEY_STORY', 1, NULL, 'Kanuni’nin son seferi', '1566''da Kanuni Sultan Süleyman, Hırvat komutan Nikola Zrinski''nin savunduğu Sigetvar kalesini kuşatırken öldü. Zrinski bugün Hırvatistan''da bir kahraman olarak anılır.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('HR', 'en', 'HISTORY', 1, '1102', 'Under the Hungarian crown', 'Croatia entered a union with the Kingdom of Hungary. In different forms the tie lasted until 1918.', NULL),
    ('HR', 'en', 'HISTORY', 2, '1991', 'Independence', 'As Yugoslavia broke up, independence was declared on 25 June; four years of war followed.', NULL),
    ('HR', 'en', 'HISTORY', 3, '2013', 'The European Union', 'Croatia joined the European Union and adopted the euro in 2023.', NULL),
    ('HR', 'en', 'RULE', 1, NULL, 'Don''t walk around town in swimwear', 'In places like Split and Hvar you can be fined for walking around the town centre in swimwear or shirtless.', NULL),
    ('HR', 'en', 'RULE', 2, NULL, 'A coffee lasts an hour', 'An invitation for ''kava'' is an invitation to talk. Sitting a long time over one coffee is normal.', NULL),
    ('HR', 'en', 'RULE', 3, NULL, 'Plan island ferries ahead', 'Ferries fill up in summer; if you are taking a car, be there early.', NULL),
    ('HR', 'en', 'WORD', 1, 'Pomalo', NULL, 'Slowly, take it easy. The Dalmatian philosophy of life.', 'POH-ma-lo'),
    ('HR', 'en', 'TURKEY_WORD', 1, 'jastuk', 'yastık', NULL, NULL),
    ('HR', 'en', 'TURKEY_WORD', 2, 'čarapa', 'çorap', NULL, NULL),
    ('HR', 'en', 'TURKEY_WORD', 3, 'šećer', 'şeker', NULL, NULL),
    ('HR', 'en', 'TURKEY_STORY', 1, NULL, 'Suleiman''s last campaign', 'In 1566 Suleiman the Magnificent died while besieging the fortress of Szigetvár, defended by the Croatian commander Nikola Zrinski. Zrinski is remembered as a hero in Croatia today.', NULL);

-- Azerbaycan
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('AZ', 'Azerbaycan', 'Azerbaijan', 'az-AZ');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('AZ', 'tr', 'Azerbaycan', 'Ateşin hiç sönmediği topraklar.', 'Çayxana', 'çayhana', 'Çayhane. Armudu bardakta çay, yanında reçel ya da kesme şeker, karşında tavla ve uzun bir sohbet. Azerbaycan''da çay yemekten sonra değil, çoğu zaman yemekten önce de gelir.', '5 dakikada Azerbaycan', 'Petrol ve ipek yolu bu ülkeyi nasıl şekillendirdi?', 'Kimsenin sana söylemediği kurallar', 'Bir millet', NULL, 'Plovun yüzlerce çeşidi var', 'Azerbaycan pilavı safranlı pirinçle, et, kestane ve kurutulmuş meyveyle ayrı pişirilip birlikte sunulur. Tencerenin dibindeki çıtır kabuğa ''qazmaq'' denir ve en çok o kapışılır.', 'Ali ile Nino', 'Kurban Said', 'Sarı Gəlin', 'Halk şarkısı');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('AZ', 'en', 'Azerbaijan', 'The land where the fire never goes out.', 'Çayxana', 'chai-kha-NA', 'The tea house. Tea in a pear-shaped glass, jam or sugar lumps on the side, a backgammon board and a long conversation. In Azerbaijan tea often comes before the meal as well as after.', 'Azerbaijan in 5 minutes', 'How did oil and the Silk Road shape this country?', 'The rules nobody tells you', 'One nation', NULL, 'Plov comes in hundreds of varieties', 'Azerbaijani plov is saffron rice served with meat, chestnuts and dried fruit cooked separately. The crispy crust at the bottom of the pot is called ''qazmaq'', and everyone goes for it.', 'Ali and Nino', 'Kurban Said', 'Sarı Gəlin', 'Folk song');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('AZ', 'tr', 'HISTORY', 1, '1846', 'İlk petrol kuyusu', 'Bakü yakınlarındaki Bibiheybət''te sanayi tipi ilk petrol kuyularından biri açıldı. Birkaç on yıl içinde Bakü dünyanın petrol merkezlerinden biri oldu.', NULL),
    ('AZ', 'tr', 'HISTORY', 2, '1918', 'Demokratik Cumhuriyet', 'Azerbaycan Halk Cumhuriyeti kuruldu ve kadınlara oy hakkı tanıdı. Cumhuriyet iki yıl sonra Sovyet işgaliyle sona erdi.', NULL),
    ('AZ', 'tr', 'HISTORY', 3, '1991', 'Bağımsızlık', 'Sovyetler Birliği dağılırken Azerbaycan bağımsızlığını ilan etti.', NULL),
    ('AZ', 'tr', 'RULE', 1, NULL, 'Misafir aç kalkmaz', 'Ev sahibi ikramda ısrar eder. Doyduysan nazikçe ama birkaç kez söylemen gerekebilir.', NULL),
    ('AZ', 'tr', 'RULE', 2, NULL, 'Büyüklere önce', 'Masada, toplu taşımada ve selamlaşırken yaşlılara öncelik verilir.', NULL),
    ('AZ', 'tr', 'RULE', 3, NULL, 'Camide baş örtülür', 'Kadınlar başını örter; omuz ve diz kapalı olmalı.', NULL),
    ('AZ', 'tr', 'WORD', 1, 'Sağ ol', NULL, 'Teşekkür ederim. Türkiye Türkçesindeki gibi ama çok daha sık.', 'sağol'),
    ('AZ', 'tr', 'WORD', 2, 'Can', NULL, 'Sevgiyle hitap: ''Aslı can'', ''qardaş can''.', 'can'),
    ('AZ', 'tr', 'TURKEY_STORY', 1, NULL, '1918''de Bakü', 'Nuri Paşa komutasındaki Kafkas İslam Ordusu 15 Eylül 1918''de Bakü''ye girdi. Bakü''deki Türk Şehitliği bu askerlerin anısına.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('AZ', 'en', 'HISTORY', 1, '1846', 'The first oil well', 'One of the first industrial oil wells was drilled at Bibiheybət near Baku. Within a few decades Baku became one of the world’s oil centres.', NULL),
    ('AZ', 'en', 'HISTORY', 2, '1918', 'The Democratic Republic', 'The Azerbaijan Democratic Republic was founded and gave women the vote. It ended two years later with the Soviet takeover.', NULL),
    ('AZ', 'en', 'HISTORY', 3, '1991', 'Independence', 'As the Soviet Union collapsed, Azerbaijan declared independence.', NULL),
    ('AZ', 'en', 'RULE', 1, NULL, 'No guest leaves hungry', 'Hosts insist on offering more food. If you are full, you may need to say so politely several times.', NULL),
    ('AZ', 'en', 'RULE', 2, NULL, 'Elders first', 'At the table, on public transport and when greeting, older people come first.', NULL),
    ('AZ', 'en', 'RULE', 3, NULL, 'Heads covered in mosques', 'Women cover their heads; shoulders and knees should be covered.', NULL),
    ('AZ', 'en', 'WORD', 1, 'Sağ ol', NULL, 'Thank you. Used far more often than in Türkiye.', 'SAH-ol'),
    ('AZ', 'en', 'WORD', 2, 'Can', NULL, 'An affectionate form of address: ''Aslı can'', ''qardaş can''.', 'jan'),
    ('AZ', 'en', 'TURKEY_STORY', 1, NULL, 'Baku, 1918', 'The Ottoman Army of Islam under Nuri Pasha entered Baku on 15 September 1918. The Turkish Martyrs’ Memorial in Baku honours these soldiers.', NULL);

-- Güney Kore
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('KR', 'Güney Kore', 'South Korea', 'ko-KR');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('KR', 'tr', 'Güney Kore', 'Gece yarısı bile ışıkları sönmeyen şehirler.', 'Jeong', 'cong', 'Zamanla insanlar, yerler, hatta eşyalar arasında oluşan derin bağ ve şefkat. Mahalle esnafının fazladan koyduğu bir avuç yemek de jeong''dur, yıllardır görüşmediğin arkadaşa duyduğun sıcaklık da.', '5 dakikada Güney Kore', 'Savaştan çıkmış bir ülke nasıl bu kadar hızlı değişti?', 'Kimsenin sana söylemediği kurallar', 'Kan kardeşi', NULL, 'Kimçi eskiden kırmızı değildi', 'Kırmızı biber Kore''ye Amerika''dan, 16. yüzyıldan sonra geldi. Ondan önce kimçi tuzlu ve beyazdı; bugün de acısız ''beyaz kimçi'' yapılıyor.', 'Vejetaryen', 'Han Kang', 'Arirang', 'Halk şarkısı');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('KR', 'en', 'South Korea', 'Cities whose lights stay on past midnight.', 'Jeong', 'jung', 'The deep bond and affection that grows over time between people, places, even objects. The extra handful of food from the corner shop owner is jeong, and so is the warmth you feel for a friend you have not seen for years.', 'South Korea in 5 minutes', 'How did a country that came out of war change so fast?', 'The rules nobody tells you', 'Blood brothers', NULL, 'Kimchi was not always red', 'Chilli pepper reached Korea from the Americas after the 16th century. Before that kimchi was salty and white; mild ''white kimchi'' is still made today.', 'The Vegetarian', 'Han Kang', 'Arirang', 'Folk song');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('KR', 'tr', 'HISTORY', 1, '1443', 'Hangıl', 'Kral Sejong, halkın kolayca okuyup yazabilmesi için Kore alfabesi Hangıl''ı oluşturdu. 9 Ekim bugün Hangıl Günü olarak kutlanıyor.', NULL),
    ('KR', 'tr', 'HISTORY', 2, '1953', 'Ateşkes', 'Kore Savaşı ateşkesle durdu ama barış antlaşması hiç imzalanmadı. Yarımada hâlâ ikiye bölünmüş durumda.', NULL),
    ('KR', 'tr', 'HISTORY', 3, '1988', 'Seul Olimpiyatları', 'Olimpiyatlar, hızla büyüyen ve demokrasiye geçen Güney Kore’nin dünyaya kendini gösterdiği an oldu.', NULL),
    ('KR', 'tr', 'RULE', 1, NULL, 'İki elle ver, iki elle al', 'Özellikle büyüklere bir şey verirken ya da alırken iki elini kullan.', NULL),
    ('KR', 'tr', 'RULE', 2, NULL, 'Kendi kadehini doldurma', 'Masada herkes birbirinin kadehini doldurur. Büyüklerle içerken başını hafifçe yana çevir.', NULL),
    ('KR', 'tr', 'RULE', 3, NULL, 'Çubukları pilava dikme', 'Pirince dikine saplanmış çubuklar cenaze törenlerini çağrıştırır.', NULL),
    ('KR', 'tr', 'RULE', 4, NULL, 'Bahşiş verilmez', 'Restoranlarda ve taksilerde bahşiş beklenmez.', NULL),
    ('KR', 'tr', 'WORD', 1, 'Nunchi', NULL, 'Ortamı okumak; kimsenin söylemediğini sezmek. ''Nunchi''si yok'' demek kabaca ''patavatsız'' demektir.', 'nunçi'),
    ('KR', 'tr', 'WORD', 2, 'Han', NULL, 'Kuşaktan kuşağa geçen, içe dönük derin bir hüzün ve özlem.', 'han'),
    ('KR', 'tr', 'TURKEY_STORY', 1, NULL, 'Kore Savaşı', 'Türkiye Kore Savaşı''na binlerce askerle katıldı ve Kunuri''de ağır kayıplar verdi. Korelilerin çoğu Türkiye''den ''kardeş ülke'' diye söz eder.', NULL),
    ('KR', 'tr', 'TURKEY_STORY', 2, NULL, 'Ayla', 'Bir Türk astsubayın savaşta bulduğu Koreli bir kız çocuğuna bakmasının gerçek hikâyesi. 2017''de ''Ayla'' adıyla filme çekildi; ikisi 60 yıl sonra yeniden buluştu.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('KR', 'en', 'HISTORY', 1, '1443', 'Hangul', 'King Sejong created the Korean alphabet, Hangul, so that ordinary people could read and write easily. 9 October is celebrated as Hangul Day.', NULL),
    ('KR', 'en', 'HISTORY', 2, '1953', 'The armistice', 'The Korean War stopped with an armistice, but no peace treaty was ever signed. The peninsula is still divided.', NULL),
    ('KR', 'en', 'HISTORY', 3, '1988', 'The Seoul Olympics', 'The Olympics were the moment a fast-growing, newly democratic South Korea showed itself to the world.', NULL),
    ('KR', 'en', 'RULE', 1, NULL, 'Give and receive with both hands', 'Especially with older people, use both hands when giving or receiving something.', NULL),
    ('KR', 'en', 'RULE', 2, NULL, 'Don''t fill your own glass', 'At the table everyone fills each other’s glasses. When drinking with elders, turn your head slightly away.', NULL),
    ('KR', 'en', 'RULE', 3, NULL, 'Don''t stand chopsticks in rice', 'Chopsticks stuck upright in rice recall funeral rites.', NULL),
    ('KR', 'en', 'RULE', 4, NULL, 'No tipping', 'Tips are not expected in restaurants or taxis.', NULL),
    ('KR', 'en', 'WORD', 1, 'Nunchi', NULL, 'Reading the room; sensing what nobody says. Having ''no nunchi'' roughly means being tactless.', 'NOON-chee'),
    ('KR', 'en', 'WORD', 2, 'Han', NULL, 'A deep, inward sorrow and longing passed down through generations.', 'hahn'),
    ('KR', 'en', 'TURKEY_STORY', 1, NULL, 'The Korean War', 'Türkiye sent thousands of soldiers to the Korean War and suffered heavy losses at Kunu-ri. Many Koreans call Türkiye a ''brother country''.', NULL),
    ('KR', 'en', 'TURKEY_STORY', 2, NULL, 'Ayla', 'The true story of a Turkish sergeant who cared for a Korean girl he found during the war. It was filmed as ''Ayla'' in 2017; the two met again 60 years later.', NULL);

-- Tayland
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('TH', 'Tayland', 'Thailand', 'th-TH');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('TH', 'tr', 'Tayland', 'Gülümsemenin de bir dil olduğu ülke.', 'Mai pen rai', 'may pen ray', '''Sorun değil, boş ver.'' Bir aksilik olduğunda sesini yükseltmek yerine gülümseyip geçmek. Tayland''da öfkeyi açıkça göstermek yüzünü kaybetmek sayılır.', '5 dakikada Tayland', 'Hiç sömürge olmamış bir Güneydoğu Asya ülkesi.', 'Kimsenin sana söylemediği kurallar', NULL, NULL, 'Pad thai bir hükümet kampanyasıydı', '1930''lar ve 40''larda başbakan Plaek Phibunsongkhram ulusal kimliği güçlendirmek için pad thai''yi ulusal yemek olarak yaydı. Bugün ülkenin en tanınan yemeği.', NULL, NULL, NULL, NULL);
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('TH', 'en', 'Thailand', 'Where a smile is a language too.', 'Mai pen rai', 'my pen rye', '''No problem, never mind.'' Smiling and moving on when something goes wrong instead of raising your voice. In Thailand showing anger openly means losing face.', 'Thailand in 5 minutes', 'A Southeast Asian country that was never colonised.', 'The rules nobody tells you', NULL, NULL, 'Pad thai was a government campaign', 'In the 1930s and 40s Prime Minister Plaek Phibunsongkhram promoted pad thai as a national dish to strengthen national identity. Today it is the country’s best-known dish.', NULL, NULL, NULL, NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('TH', 'tr', 'HISTORY', 1, '1782', 'Bangkok başkent oldu', 'Bugün de hüküm süren Çakri hanedanı kuruldu ve başkent Bangkok’a taşındı.', NULL),
    ('TH', 'tr', 'HISTORY', 2, '1932', 'Anayasal monarşi', 'Kansız bir darbe mutlak monarşiyi sona erdirdi ve ilk anayasa yapıldı.', NULL),
    ('TH', 'tr', 'HISTORY', 3, '1939', 'Siyam’dan Tayland’a', 'Ülkenin adı Siyam''dan Tayland''a, yani ''özgürlerin ülkesi''ne çevrildi.', NULL),
    ('TH', 'tr', 'RULE', 1, NULL, 'Kraliyet ailesine saygı', 'Kral ve kraliyet ailesi hakkında olumsuz konuşmak yasal olarak suçtur. Sinemada film öncesi kral marşında herkes ayağa kalkar.', NULL),
    ('TH', 'tr', 'RULE', 2, NULL, 'Başa dokunma, ayakla gösterme', 'Baş kutsal, ayak en aşağı sayılır. Kimsenin başına dokunma, ayağını kimseye ya da Buda heykeline doğru uzatma.', NULL),
    ('TH', 'tr', 'RULE', 3, NULL, 'Tapınakta ayakkabı çıkar', 'Omuz ve diz kapalı olmalı. Kadınlar keşişlere dokunmamalı.', NULL),
    ('TH', 'tr', 'WORD', 1, 'Sanuk', NULL, 'Eğlence, keyif. Bir iş sanuk değilse, yapmaya pek değmez.', 'sanuk'),
    ('TH', 'tr', 'WORD', 2, 'Kreng jai', NULL, 'Başkasını rahatsız etmekten çekinmek; yük olmamak için isteğini söylememek.', 'kreng cay');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('TH', 'en', 'HISTORY', 1, '1782', 'Bangkok becomes the capital', 'The Chakri dynasty, which still reigns today, was founded and the capital moved to Bangkok.', NULL),
    ('TH', 'en', 'HISTORY', 2, '1932', 'Constitutional monarchy', 'A bloodless coup ended absolute monarchy and the first constitution was written.', NULL),
    ('TH', 'en', 'HISTORY', 3, '1939', 'From Siam to Thailand', 'The country''s name was changed from Siam to Thailand, ''land of the free''.', NULL),
    ('TH', 'en', 'RULE', 1, NULL, 'Respect the royal family', 'Speaking badly of the king or the royal family is a crime. In cinemas everyone stands for the royal anthem before the film.', NULL),
    ('TH', 'en', 'RULE', 2, NULL, 'Don''t touch heads, don''t point with feet', 'The head is sacred and the feet are the lowest part of the body. Do not touch anyone’s head or point your feet at anyone or at a Buddha image.', NULL),
    ('TH', 'en', 'RULE', 3, NULL, 'Shoes off in temples', 'Shoulders and knees covered. Women should not touch monks.', NULL),
    ('TH', 'en', 'WORD', 1, 'Sanuk', NULL, 'Fun, enjoyment. If something is not sanuk, it is hardly worth doing.', 'SA-nook'),
    ('TH', 'en', 'WORD', 2, 'Kreng jai', NULL, 'Reluctance to bother others; not asking for what you want so as not to be a burden.', 'kreng jai');

-- Meksika
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('MX', 'Meksika', 'Mexico', 'es-MX');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('MX', 'tr', 'Meksika', 'Ölüleri bile yılda bir kez eve davet eden ülke.', 'Ahorita', 'aorita', 'Kelimesi kelimesine ''hemen şimdi''. Ama Meksika''da ''ahorita'' birazdan da olabilir, bir saat sonra da, hiç de. Zamanla kurulan esnek ilişkinin en güzel özeti.', '5 dakikada Meksika', 'Aztek başkentinin üstüne kurulan bir ülke.', 'Kimsenin sana söylemediği kurallar', 'Dönerin Meksika yolculuğu', NULL, 'Domates, çikolata ve mısır buradan yayıldı', 'Mısır, domates, acı biber, kakao ve avokado Meksika topraklarında yetiştirildi ve dünyaya buradan yayıldı. Akdeniz mutfağının domatesi de aslında buralı.', 'Pedro Páramo', 'Juan Rulfo', 'Cielito Lindo', 'Halk şarkısı');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('MX', 'en', 'Mexico', 'A country that invites even its dead home once a year.', 'Ahorita', 'ah-oh-REE-ta', 'Literally ''right now''. But in Mexico ''ahorita'' can mean in a moment, in an hour, or never. The perfect summary of a flexible relationship with time.', 'Mexico in 5 minutes', 'A country built on top of the Aztec capital.', 'The rules nobody tells you', 'The döner''s journey to Mexico', NULL, 'Tomatoes, chocolate and corn spread from here', 'Corn, tomatoes, chilli, cacao and avocado were grown in what is now Mexico and spread to the world from here. Even the Mediterranean tomato comes from here.', 'Pedro Páramo', 'Juan Rulfo', 'Cielito Lindo', 'Folk song');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('MX', 'tr', 'HISTORY', 1, '1521', 'Tenochtitlan düştü', 'İspanyollar Aztek başkenti Tenochtitlan''ı aldı. Bugünkü Mexico City bu şehrin üstüne, kurutulmuş bir gölün yatağına kuruldu.', NULL),
    ('MX', 'tr', 'HISTORY', 2, '1810', 'Bağımsızlık çağrısı', '16 Eylül''de rahip Miguel Hidalgo''nun çağrısıyla bağımsızlık savaşı başladı. Bağımsızlık günü 5 Mayıs değil, 16 Eylül''dür.', NULL),
    ('MX', 'tr', 'HISTORY', 3, '1910', 'Devrim', 'On yıl süren devrim toprak reformunu ve bugünkü anayasayı getirdi. Pancho Villa ve Emiliano Zapata bu dönemin isimleri.', NULL),
    ('MX', 'tr', 'RULE', 1, NULL, 'Musluk suyunu içme', 'Şişe ya da arıtılmış su iç. Restoranlarda verilen buz genellikle arıtılmış sudan yapılır.', NULL),
    ('MX', 'tr', 'RULE', 2, NULL, 'Bahşiş yüzde 10-15', 'Restoranlarda bahşiş beklenir ve genellikle hesaba eklenmez.', NULL),
    ('MX', 'tr', 'RULE', 3, NULL, 'Ölüler Günü bir yas günü değil', '1-2 Kasım’da aileler mezarlıkları çiçek, mum ve yemekle süsleyip ölüleriyle kutlama yapar.', NULL),
    ('MX', 'tr', 'WORD', 1, 'Antojo', NULL, 'Aniden canının bir şey çekmesi.', 'antoho'),
    ('MX', 'tr', 'WORD', 2, 'Sobremesa', NULL, 'Yemekten sonra masadan kalkmadan sohbete devam etmek.', 'sobremesa'),
    ('MX', 'tr', 'TURKEY_STORY', 1, NULL, 'Tacos al pastor', '1930''larda Meksika''ya gelen Lübnanlı göçmenler dikey şişte et pişirme usulünü getirdi. Domuz eti ve ananasla birleşince bugünkü tacos al pastor doğdu; yani dönerin uzak bir akrabası.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('MX', 'en', 'HISTORY', 1, '1521', 'Tenochtitlan falls', 'The Spanish took the Aztec capital, Tenochtitlan. Today’s Mexico City was built on top of it, on the bed of a drained lake.', NULL),
    ('MX', 'en', 'HISTORY', 2, '1810', 'The cry for independence', 'On 16 September the war of independence began with a call from the priest Miguel Hidalgo. Independence Day is 16 September, not 5 May.', NULL),
    ('MX', 'en', 'HISTORY', 3, '1910', 'The Revolution', 'A revolution lasting ten years brought land reform and today’s constitution. Pancho Villa and Emiliano Zapata are names from this period.', NULL),
    ('MX', 'en', 'RULE', 1, NULL, 'Don''t drink tap water', 'Drink bottled or filtered water. Ice in restaurants is usually made from filtered water.', NULL),
    ('MX', 'en', 'RULE', 2, NULL, 'Tip 10 to 15 percent', 'Tips are expected in restaurants and are usually not added to the bill.', NULL),
    ('MX', 'en', 'RULE', 3, NULL, 'The Day of the Dead is not a day of mourning', 'On 1 and 2 November families decorate cemeteries with flowers, candles and food and celebrate with their dead.', NULL),
    ('MX', 'en', 'WORD', 1, 'Antojo', NULL, 'A sudden craving for something.', 'an-TOH-ho'),
    ('MX', 'en', 'WORD', 2, 'Sobremesa', NULL, 'Staying at the table to talk after the meal.', 'so-breh-MEH-sa'),
    ('MX', 'en', 'TURKEY_STORY', 1, NULL, 'Tacos al pastor', 'Lebanese immigrants who came to Mexico in the 1930s brought the vertical spit. Combined with pork and pineapple it became today’s tacos al pastor: a distant cousin of the döner.', NULL);

-- Birleşik Krallık
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('GB', 'Birleşik Krallık', 'United Kingdom', 'en-GB');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('GB', 'tr', 'Birleşik Krallık', 'Sıranın kutsal olduğu ada.', 'Queue', 'kyu', 'Sıra. Otobüs durağında, kasada, hatta bir dostun yanına gitmek için bile. Sırayı kaynatmak burada sesli bir tartışmaya değil, sessiz ama çok ağır bir bakışa yol açar.', '5 dakikada Birleşik Krallık', 'Bir ada nasıl dünyanın dörtte birini yönetti?', 'Kimsenin sana söylemediği kurallar', 'Üsküdar’daki lamba', 'Futbolun dili', 'Fish and chips’in balığı göçmenlerden', 'Kızarmış balığı İngiltere''ye 16. ve 17. yüzyıllarda Portekiz''den gelen Sefarad Yahudilerinin getirdiği anlatılır. 1860''larda patates kızartmasıyla buluştu ve işçi sınıfının yemeği oldu.', 'Gurur ve Önyargı', 'Jane Austen', 'Yesterday', 'The Beatles');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('GB', 'en', 'United Kingdom', 'The island where the queue is sacred.', 'Queue', 'kyoo', 'The queue. At the bus stop, at the till, even to talk to a friend. Jumping it leads not to a loud argument but to a silent, very heavy look.', 'The United Kingdom in 5 minutes', 'How did an island come to rule a quarter of the world?', 'The rules nobody tells you', 'The lamp of Üsküdar', 'The language of football', 'The fish in fish and chips came with immigrants', 'Fried fish is said to have been brought to England by Sephardic Jews from Portugal in the 16th and 17th centuries. In the 1860s it met chips and became a working-class meal.', 'Pride and Prejudice', 'Jane Austen', 'Yesterday', 'The Beatles');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('GB', 'tr', 'HISTORY', 1, '1066', 'Norman fethi', 'Normandiyalı William, Hastings''te kazandı ve İngiltere''nin kralı oldu. İngilizcedeki binlerce Fransızca kökenli kelime bu dönemden.', NULL),
    ('GB', 'tr', 'HISTORY', 2, '1215', 'Magna Carta', 'Kral John, gücünü sınırlayan bir belgeyi imzalamak zorunda kaldı. Hukukun üstünlüğü fikrinin simgelerinden biri.', NULL),
    ('GB', 'tr', 'HISTORY', 3, '1863', 'İlk metro', 'Dünyanın ilk yeraltı treni Londra''da çalışmaya başladı. Londralılar ona hâlâ ''the Tube'' der.', NULL),
    ('GB', 'tr', 'RULE', 1, NULL, 'Yürüyen merdivende sağda dur', 'Londra metrosunda sol taraf yürüyenler içindir. Solda durursan arkandan ''excuse me'' duyarsın.', NULL),
    ('GB', 'tr', 'RULE', 2, NULL, 'Pubda siparişi bara ver', 'Masaya garson gelmez; içkini bardan alır, hemen ödersin. Barda bahşiş beklenmez.', NULL),
    ('GB', 'tr', 'RULE', 3, NULL, '"Sorry" her şey demek', 'Özür, rica, "anlamadım" ve hatta "yolumdan çekil" anlamına gelebilir.', NULL),
    ('GB', 'tr', 'RHYTHM', 1, '08.00', NULL, 'Çay, sütlü', NULL),
    ('GB', 'tr', 'RHYTHM', 2, '13.00', NULL, 'Öğle: sandviç', NULL),
    ('GB', 'tr', 'RHYTHM', 3, '17.30', NULL, 'İş çıkışı pub', NULL),
    ('GB', 'tr', 'WORD', 1, 'Gutted', NULL, 'Büyük hayal kırıklığına uğramış.', 'gatıd'),
    ('GB', 'tr', 'WORD', 2, 'Faff', NULL, 'Gereksiz yere oyalanmak, işi uzatmak.', 'faf'),
    ('GB', 'tr', 'TURKEY_WORD', 1, 'football', 'futbol', NULL, NULL),
    ('GB', 'tr', 'TURKEY_WORD', 2, 'penalty', 'penaltı', NULL, NULL),
    ('GB', 'tr', 'TURKEY_WORD', 3, 'corner', 'korner', NULL, NULL),
    ('GB', 'tr', 'TURKEY_WORD', 4, 'offside', 'ofsayt', NULL, NULL),
    ('GB', 'tr', 'TURKEY_STORY', 1, NULL, 'Florence Nightingale', 'Kırım Savaşı''nda (1854) İngiliz hemşire Florence Nightingale yaralı askerlere Üsküdar''daki Selimiye Kışlası''nda baktı. Kaldığı kule bugün müze.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('GB', 'en', 'HISTORY', 1, '1066', 'The Norman Conquest', 'William of Normandy won at Hastings and became King of England. Thousands of English words of French origin date from this period.', NULL),
    ('GB', 'en', 'HISTORY', 2, '1215', 'Magna Carta', 'King John was forced to sign a document limiting his power. It is one of the symbols of the rule of law.', NULL),
    ('GB', 'en', 'HISTORY', 3, '1863', 'The first underground', 'The world''s first underground railway opened in London. Londoners still call it ''the Tube''.', NULL),
    ('GB', 'en', 'RULE', 1, NULL, 'Stand on the right on escalators', 'On the London Underground the left side is for walking. Stand on the left and you will hear ''excuse me'' behind you.', NULL),
    ('GB', 'en', 'RULE', 2, NULL, 'Order at the bar in a pub', 'There is no table service; you get your drink at the bar and pay straight away. No tip is expected at the bar.', NULL),
    ('GB', 'en', 'RULE', 3, NULL, '"Sorry" means everything', 'It can be an apology, a request, "I didn’t catch that", or even "get out of my way".', NULL),
    ('GB', 'en', 'RHYTHM', 1, '08.00', NULL, 'Tea, with milk', NULL),
    ('GB', 'en', 'RHYTHM', 2, '13.00', NULL, 'Lunch: a sandwich', NULL),
    ('GB', 'en', 'RHYTHM', 3, '17.30', NULL, 'The pub after work', NULL),
    ('GB', 'en', 'WORD', 1, 'Gutted', NULL, 'Bitterly disappointed.', 'GUT-id'),
    ('GB', 'en', 'WORD', 2, 'Faff', NULL, 'Wasting time on unnecessary fuss.', 'faff'),
    ('GB', 'en', 'TURKEY_WORD', 1, 'football', 'futbol', NULL, NULL),
    ('GB', 'en', 'TURKEY_WORD', 2, 'penalty', 'penaltı', NULL, NULL),
    ('GB', 'en', 'TURKEY_WORD', 3, 'corner', 'korner', NULL, NULL),
    ('GB', 'en', 'TURKEY_WORD', 4, 'offside', 'ofsayt', NULL, NULL),
    ('GB', 'en', 'TURKEY_STORY', 1, NULL, 'Florence Nightingale', 'During the Crimean War (1854) the British nurse Florence Nightingale cared for wounded soldiers at the Selimiye Barracks in Üsküdar. The tower where she stayed is now a museum.', NULL);

-- Fas: 'medine' kelimesi Suudi Arabistan'daki Medine şehriyle karışıyordu.
UPDATE country_profiles SET tagline = 'Eski şehrin dar sokaklarında kaybolmak bir kaza değil, bir davet.' WHERE country_code = 'MA' AND lang = 'tr';
UPDATE country_profiles SET tagline = 'Getting lost in the old town''s narrow streets is not an accident, it is an invitation.' WHERE country_code = 'MA' AND lang = 'en';
