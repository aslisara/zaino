-- Ülkenin Ruhu: yeni ülkeler. Bilgiler yayından önce kaynaktan kontrol edilecek (reviewed = false).
-- Emin olunmayan bölümler bilerek boş bırakıldı; uygulama boş bölümü göstermez.

-- Almanya
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('DE', 'Almanya', 'Germany', 'de-DE');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('DE', 'tr', 'Almanya', 'İş bitince iş biter.', 'Feierabend', 'fayırabent', 'İş gününün bittiği an ve ondan sonraki saatler. Bu zaman kutsaldır: mesai bitince e-postaya bakılmaz, telefon açılmaz. Biri sana ''Schönen Feierabend'' diyorsa iyi akşamlar diliyor.', '5 dakikada Almanya', 'Bir ülke nasıl iki kez kuruldu?', 'Kimsenin sana söylemediği kurallar', 'Altmış yıllık komşuluk', 'Her gün Almanca konuşuyorsun', 'Ekmek arası döner Berlin''de doğdu', 'Döner Türkiye''den geldi ama ekmek arasında, salata ve sosla sunulan hali 1970''lerin Berlin''inde Türk göçmenlerin işi. Bugün Almanya''nın en sevilen sokak yemeklerinden biri.', 'Genç Werther''in Acıları', 'Johann Wolfgang von Goethe', '99 Luftballons', 'Nena');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('DE', 'en', 'Germany', 'When work is over, work is over.', 'Feierabend', 'FY-er-ah-bent', 'The moment the working day ends and the hours after it. This time is sacred: after work, nobody checks email or answers the phone. When someone says ''Schönen Feierabend'', they are wishing you a good evening off.', 'Germany in 5 minutes', 'How was one country founded twice?', 'The rules nobody tells you', 'Sixty years as neighbours', 'Turkish speakers use German every day', 'The döner sandwich was born in Berlin', 'Döner came from Türkiye, but serving it in bread with salad and sauce was the work of Turkish immigrants in 1970s Berlin. Today it is one of Germany’s favourite street foods.', 'The Sorrows of Young Werther', 'Johann Wolfgang von Goethe', '99 Luftballons', 'Nena');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('DE', 'tr', 'HISTORY', 1, '1871', 'Tek bir Almanya', 'Onlarca küçük devlet Prusya''nın önderliğinde birleşti ve Alman İmparatorluğu ilan edildi. O güne kadar ''Almanya'' bir ülkeden çok bir dil ve kültürdü.', NULL),
    ('DE', 'tr', 'HISTORY', 2, '1961', 'Duvar', 'Berlin''in ortasına bir gecede duvar örüldü. Şehir ve aileler 28 yıl boyunca ikiye bölündü.', NULL),
    ('DE', 'tr', 'HISTORY', 3, '1990', 'Yeniden birleşme', 'Duvar 1989''da yıkıldı, 3 Ekim 1990''da iki Almanya yeniden tek ülke oldu. 3 Ekim bugün ulusal bayram.', NULL),
    ('DE', 'tr', 'RULE', 1, NULL, 'Pazar günü dükkânlar kapalı', 'Market alışverişini cumartesiden yap. Pazar dinlenme günü; açık olan çoğunlukla istasyon ve fırınlar.', NULL),
    ('DE', 'tr', 'RULE', 2, NULL, 'Şişeyi atma, geri ver', 'Birçok şişe ve kutunun fiyatına depozito (Pfand) eklenir. Marketteki makineye verince paranı geri alırsın.', NULL),
    ('DE', 'tr', 'RULE', 3, NULL, 'Kırmızıda beklenir', 'Yol boş olsa bile. Özellikle yanında çocuk varken karşıya geçersen ters bakışlar alırsın.', NULL),
    ('DE', 'tr', 'RULE', 4, NULL, 'Nakit hâlâ geçerli', 'Küçük kafe ve dükkânların bir kısmı kart almaz. Yanında biraz nakit bulunsun.', NULL),
    ('DE', 'tr', 'RHYTHM', 1, '07.00', NULL, 'Kahvaltı: ekmek, peynir, reçel', NULL),
    ('DE', 'tr', 'RHYTHM', 2, '12.00', NULL, 'Öğle yemeği, çoğu zaman sıcak', NULL),
    ('DE', 'tr', 'RHYTHM', 3, '15.00', NULL, 'Kaffee und Kuchen: kahve ve pasta, özellikle pazar', NULL),
    ('DE', 'tr', 'RHYTHM', 4, '18.30', NULL, 'Abendbrot: ekmekli, soğuk akşam yemeği', NULL),
    ('DE', 'tr', 'WORD', 1, 'Fernweh', NULL, 'Hiç görmediğin uzak yerlere duyulan özlem.', 'fernvey'),
    ('DE', 'tr', 'WORD', 2, 'Waldeinsamkeit', NULL, 'Ormanda tek başınayken duyulan huzurlu yalnızlık.', 'valdaynzamkayt'),
    ('DE', 'tr', 'WORD', 3, 'Kummerspeck', NULL, 'Üzüntüden yemek yiyerek alınan kilolar. Kelimesi kelimesine ''keder pastırması''.', 'kummerşpek'),
    ('DE', 'tr', 'TURKEY_WORD', 1, 'Autobahn', 'otoban', NULL, NULL),
    ('DE', 'tr', 'TURKEY_WORD', 2, 'Schalter', 'şalter', NULL, NULL),
    ('DE', 'tr', 'TURKEY_WORD', 3, 'Föhn', 'fön', NULL, NULL),
    ('DE', 'tr', 'TURKEY_WORD', 4, 'Schnitzel', 'şnitzel', NULL, NULL),
    ('DE', 'tr', 'TURKEY_STORY', 1, NULL, '1961 anlaşması', 'Türkiye ile Almanya arasında imzalanan işgücü anlaşmasıyla yüz binlerce kişi çalışmak için Almanya''ya gitti. Bugün Almanya''da milyonlarca Türkiye kökenli insan yaşıyor.', NULL),
    ('DE', 'tr', 'TURKEY_STORY', 2, NULL, 'Sultanahmet''teki Alman Çeşmesi', 'Kaiser II. Wilhelm''in İstanbul ziyaretinin anısına 1901''de yapılıp hediye edildi. Kubbesinin içindeki mozaikleri görmek için başını kaldır.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('DE', 'en', 'HISTORY', 1, '1871', 'One Germany', 'Dozens of small states united under Prussia and the German Empire was proclaimed. Until then ''Germany'' was more a language and a culture than a country.', NULL),
    ('DE', 'en', 'HISTORY', 2, '1961', 'The Wall', 'A wall went up through the middle of Berlin overnight. The city and its families were split in two for 28 years.', NULL),
    ('DE', 'en', 'HISTORY', 3, '1990', 'Reunification', 'The Wall fell in 1989, and on 3 October 1990 the two Germanys became one country again. 3 October is now a national holiday.', NULL),
    ('DE', 'en', 'RULE', 1, NULL, 'Shops are closed on Sunday', 'Do your shopping on Saturday. Sunday is a day of rest; mostly stations and bakeries stay open.', NULL),
    ('DE', 'en', 'RULE', 2, NULL, 'Don''t throw the bottle away, return it', 'Many bottles and cans carry a deposit (Pfand). Put them in the machine at the supermarket and you get your money back.', NULL),
    ('DE', 'en', 'RULE', 3, NULL, 'People wait at red lights', 'Even when the road is empty. Cross with children around and you will get disapproving looks.', NULL),
    ('DE', 'en', 'RULE', 4, NULL, 'Cash still matters', 'Some small cafés and shops do not take cards. Keep a little cash with you.', NULL),
    ('DE', 'en', 'RHYTHM', 1, '07.00', NULL, 'Breakfast: bread, cheese, jam', NULL),
    ('DE', 'en', 'RHYTHM', 2, '12.00', NULL, 'Lunch, often the hot meal', NULL),
    ('DE', 'en', 'RHYTHM', 3, '15.00', NULL, 'Kaffee und Kuchen: coffee and cake, especially on Sunday', NULL),
    ('DE', 'en', 'RHYTHM', 4, '18.30', NULL, 'Abendbrot: a cold supper with bread', NULL),
    ('DE', 'en', 'WORD', 1, 'Fernweh', NULL, 'Longing for faraway places you have never seen.', 'FERN-vay'),
    ('DE', 'en', 'WORD', 2, 'Waldeinsamkeit', NULL, 'The peaceful solitude of being alone in the woods.', 'VALD-ine-zahm-kite'),
    ('DE', 'en', 'WORD', 3, 'Kummerspeck', NULL, 'Weight gained from eating when sad. Literally ''grief bacon''.', 'KOOM-er-shpek'),
    ('DE', 'en', 'TURKEY_WORD', 1, 'Autobahn', 'otoban', NULL, NULL),
    ('DE', 'en', 'TURKEY_WORD', 2, 'Schalter', 'şalter', NULL, NULL),
    ('DE', 'en', 'TURKEY_WORD', 3, 'Föhn', 'fön', NULL, NULL),
    ('DE', 'en', 'TURKEY_WORD', 4, 'Schnitzel', 'şnitzel', NULL, NULL),
    ('DE', 'en', 'TURKEY_STORY', 1, NULL, 'The 1961 agreement', 'Under the labour agreement signed by Türkiye and Germany, hundreds of thousands of people went to work in Germany. Today millions of people of Turkish origin live there.', NULL),
    ('DE', 'en', 'TURKEY_STORY', 2, NULL, 'The German Fountain in Sultanahmet', 'It was built in 1901 to mark Kaiser Wilhelm II''s visit to Istanbul and given as a gift. Look up to see the mosaics inside its dome.', NULL);

-- Macaristan
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('HU', 'Macaristan', 'Hungary', 'hu-HU');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('HU', 'tr', 'Macaristan', 'Avrupa’nın ortasında, dili kimseye benzemeyen bir ülke.', 'Fürdő', 'fürdö', 'Kaplıca. Budapeşte''nin altından yüzü aşkın termal kaynak çıkar ve kaplıcaya gitmek burada gündelik hayatın parçası. Sıcak suyun içinde satranç oynayan yaşlılar şehrin en tanıdık görüntülerinden.', '5 dakikada Macaristan', 'Bu topraklar hangi yıllarda el değiştirdi?', 'Kimsenin sana söylemediği kurallar', 'Mohaç’tan bugüne', 'Bir zamanlar aynı kelimeler', 'Gulaş aslında bir çorba', 'Macaristan''da ''gulyás'' koyu bir yahni değil, kırmızı biberli bir çorba. Adı sığır çobanlarından geliyor; çobanlar bu yemeği açık havada kazanda pişirirdi.', 'Kadersizlik', 'İmre Kertész', 'Szomorú vasárnap', 'Rezső Seress');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('HU', 'en', 'Hungary', 'In the middle of Europe, with a language like no other.', 'Fürdő', 'FUR-duh', 'The bath. More than a hundred thermal springs rise beneath Budapest, and going to the baths is part of everyday life. Old men playing chess in the hot water are one of the city’s most familiar sights.', 'Hungary in 5 minutes', 'In which years did this land change hands?', 'The rules nobody tells you', 'From Mohács to today', 'Words that were once the same', 'Goulash is really a soup', 'In Hungary ''gulyás'' is not a thick stew but a paprika soup. Its name comes from cattle herders, who cooked it in a cauldron in the open air.', 'Fatelessness', 'Imre Kertész', 'Szomorú vasárnap (Gloomy Sunday)', 'Rezső Seress');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('HU', 'tr', 'HISTORY', 1, '1526', 'Mohaç', 'Kanuni Sultan Süleyman''ın ordusu Mohaç''ta Macar ordusunu yendi. Budin 1541''de Osmanlı''ya geçti ve yaklaşık 150 yıl Osmanlı şehri olarak kaldı.', NULL),
    ('HU', 'tr', 'HISTORY', 2, '1867', 'İkili monarşi', 'Avusturya ile yapılan uzlaşmayla Avusturya-Macaristan kuruldu. Budapeşte''nin bugünkü görkemli binalarının çoğu bu dönemin eseri.', NULL),
    ('HU', 'tr', 'HISTORY', 3, '1956', 'Ayaklanma', 'Sovyet yönetimine karşı başlayan halk ayaklanması bastırıldı. 23 Ekim bugün ulusal bayram.', NULL),
    ('HU', 'tr', 'RULE', 1, NULL, 'Birayla kadeh tokuşturulmaz', 'Eski bir inanışa göre 1849''da Avusturyalılar Macar generallerin idamını birayla kadeh tokuşturarak kutlamış. Şarap ve pálinka ile tokuşturabilirsin.', NULL),
    ('HU', 'tr', 'RULE', 2, NULL, 'Soyadı önce gelir', 'Macarlar adı soyadından sonra söyler: Bartók Béla gibi. Tabelalarda ve belgelerde bu sırayı göreceksin.', NULL),
    ('HU', 'tr', 'RULE', 3, NULL, 'Hesapta servis ücreti olabilir', 'Bazı restoranlar hesaba servis ücreti ekler. Eklenmemişse yüzde 10 civarı bahşiş yaygındır.', NULL),
    ('HU', 'tr', 'WORD', 1, 'Elvágyódás', NULL, 'Bulunduğun yerden uzaklara gitme özlemi.', 'elvaagyoodaaş'),
    ('HU', 'tr', 'WORD', 2, 'Szöszmötöl', NULL, 'Küçük işlerle ağır ağır, keyifle oyalanmak.', 'sösmötöl'),
    ('HU', 'tr', 'TURKEY_WORD', 1, 'alma', 'alma', NULL, NULL),
    ('HU', 'tr', 'TURKEY_WORD', 2, 'szakáll', 'sakal', NULL, NULL),
    ('HU', 'tr', 'TURKEY_WORD', 3, 'kecske', 'keçi', NULL, NULL),
    ('HU', 'tr', 'TURKEY_WORD', 4, 'bika', 'boğa', NULL, NULL),
    ('HU', 'tr', 'TURKEY_STORY', 1, NULL, 'Budapeşte''deki Gül Baba', 'Bir Osmanlı dervişi olan Gül Baba''nın türbesi Budapeşte''de bir tepenin üstünde. Çevresindeki gül bahçesiyle şehrin sakin köşelerinden biri.', NULL),
    ('HU', 'tr', 'TURKEY_STORY', 2, NULL, 'Tekirdağ''daki Macar prens', 'Macar prensi II. Rákóczi Ferenc sürgün yıllarını Tekirdağ''da geçirdi ve orada öldü. Kaldığı ev bugün Rákóczi Müzesi.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('HU', 'en', 'HISTORY', 1, '1526', 'Mohács', 'Suleiman the Magnificent''s army defeated the Hungarian army at Mohács. Buda fell to the Ottomans in 1541 and stayed an Ottoman city for about 150 years.', NULL),
    ('HU', 'en', 'HISTORY', 2, '1867', 'The dual monarchy', 'A compromise with Austria created Austria-Hungary. Most of Budapest’s grand buildings date from this period.', NULL),
    ('HU', 'en', 'HISTORY', 3, '1956', 'The uprising', 'A popular uprising against Soviet rule was crushed. 23 October is now a national holiday.', NULL),
    ('HU', 'en', 'RULE', 1, NULL, 'Don''t clink beer glasses', 'An old belief says that in 1849 the Austrians celebrated the execution of Hungarian generals by clinking beer glasses. Clink with wine or pálinka instead.', NULL),
    ('HU', 'en', 'RULE', 2, NULL, 'The family name comes first', 'Hungarians say the family name before the given name: Bartók Béla. You will see this order on signs and documents.', NULL),
    ('HU', 'en', 'RULE', 3, NULL, 'Service may be on the bill', 'Some restaurants add a service charge. If not, a tip of about 10 percent is common.', NULL),
    ('HU', 'en', 'WORD', 1, 'Elvágyódás', NULL, 'The longing to get away from where you are.', 'EL-vah-dyo-dahsh'),
    ('HU', 'en', 'WORD', 2, 'Szöszmötöl', NULL, 'Pottering about slowly and happily with small tasks.', 'SUS-muh-tul'),
    ('HU', 'en', 'TURKEY_WORD', 1, 'alma', 'alma', NULL, NULL),
    ('HU', 'en', 'TURKEY_WORD', 2, 'szakáll', 'sakal', NULL, NULL),
    ('HU', 'en', 'TURKEY_WORD', 3, 'kecske', 'keçi', NULL, NULL),
    ('HU', 'en', 'TURKEY_WORD', 4, 'bika', 'boğa', NULL, NULL),
    ('HU', 'en', 'TURKEY_STORY', 1, NULL, 'Gül Baba in Budapest', 'The tomb of Gül Baba, an Ottoman dervish, stands on a hill in Budapest. With its rose garden it is one of the city’s quiet corners.', NULL),
    ('HU', 'en', 'TURKEY_STORY', 2, NULL, 'The Hungarian prince of Tekirdağ', 'The Hungarian prince Francis II Rákóczi spent his years of exile in Tekirdağ and died there. His house is now the Rákóczi Museum.', NULL);

-- Bosna Hersek
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('BA', 'Bosna Hersek', 'Bosnia and Herzegovina', 'bs-BA');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('BA', 'tr', 'Bosna Hersek', 'Kahvenin yavaş içildiği yer.', 'Merak', 'merak', 'Türkçeden geçmiş ama anlamı değişmiş: Bosna''da ''merak'' küçük şeylerden derin keyif almak demek. Bir fincan kahveyi acele etmeden, sohbet ederek içmek tam olarak budur.', '5 dakikada Bosna Hersek', 'Doğu ile Batı burada nasıl buluştu?', 'Kimsenin sana söylemediği kurallar', 'Aynı kelimeler, aynı köprüler', 'Bosnakçada Türkçe', 'Ćevapi tane hesabıyla yenir', 'Saraybosna''da ćevapi 5 ya da 10 tane diye sipariş edilir. Somun denen yumuşak ekmeğin içinde, çiğ soğanla gelir.', 'Drina Köprüsü', 'İvo Andriç', 'Emina', 'Halk şarkısı (söz: Aleksa Šantić)');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('BA', 'en', 'Bosnia and Herzegovina', 'Where coffee is drunk slowly.', 'Merak', 'MEH-rak', 'Borrowed from Turkish but with a new meaning: in Bosnia ''merak'' is taking deep pleasure in small things. Drinking a cup of coffee slowly, over a long conversation, is exactly that.', 'Bosnia and Herzegovina in 5 minutes', 'How did East and West meet here?', 'The rules nobody tells you', 'The same words, the same bridges', 'Turkish in Bosnian', 'Ćevapi are counted by the piece', 'In Sarajevo you order ćevapi by fives or tens. They come in soft somun bread with raw onion.', 'The Bridge on the Drina', 'Ivo Andrić', 'Emina', 'Folk song (lyrics: Aleksa Šantić)');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('BA', 'tr', 'HISTORY', 1, '1463', 'Osmanlı dönemi', 'Bosna Osmanlı topraklarına katıldı ve yaklaşık dört yüz yıl öyle kaldı. Saraybosna''nın çarşısı, camileri ve köprüleri bu dönemden.', NULL),
    ('BA', 'tr', 'HISTORY', 2, '1914', 'Latin Köprüsü', 'Avusturya-Macaristan veliahtı Franz Ferdinand, Saraybosna''da Latin Köprüsü''nün yanında vuruldu. Bu suikast Birinci Dünya Savaşı''nı başlatan olaylardan biri oldu.', NULL),
    ('BA', 'tr', 'HISTORY', 3, '1995', 'Savaşın sonu', '1992''de başlayan savaş ve Saraybosna kuşatması Dayton Antlaşması''yla sona erdi. Şehirdeki kırmızı reçine dolu mermi izlerine ''Saraybosna gülleri'' denir.', NULL),
    ('BA', 'tr', 'RULE', 1, NULL, 'Bosna kahvesi Türk kahvesi değil', 'Cezvede, yanında küp şeker ve lokumla gelir. Türk kahvesi dersen gülümseyerek düzeltilebilirsin.', NULL),
    ('BA', 'tr', 'RULE', 2, NULL, 'Kırsalda yoldan çıkma', 'Savaştan kalma mayınlar hâlâ tamamen temizlenmedi. Dağda ve kırda işaretli yollardan ayrılma.', NULL),
    ('BA', 'tr', 'RULE', 3, NULL, 'Camide ayakkabı çıkarılır', 'Kadınlar başını örter. Namaz vakitlerinde ziyaretten kaçın.', NULL),
    ('BA', 'tr', 'WORD', 1, 'Sevdah', NULL, 'Aşk acısıyla karışık, tatlı bir hüzün. Sevdalinka şarkılarının ruhu.', 'sevdah'),
    ('BA', 'tr', 'WORD', 2, 'Ćeif', NULL, 'Keyif: canının istediği gibi, hiç acele etmeden yaşamak.', 'çeyif'),
    ('BA', 'tr', 'TURKEY_WORD', 1, 'ćuprija', 'köprü', NULL, NULL),
    ('BA', 'tr', 'TURKEY_WORD', 2, 'čarapa', 'çorap', NULL, NULL),
    ('BA', 'tr', 'TURKEY_WORD', 3, 'kašika', 'kaşık', NULL, NULL),
    ('BA', 'tr', 'TURKEY_WORD', 4, 'komšija', 'komşu', NULL, NULL),
    ('BA', 'tr', 'TURKEY_STORY', 1, NULL, 'Mostar Köprüsü', '1566''da Mimar Hayreddin''in yaptığı köprü 1993''te savaşta yıkıldı. 2004''te aslına uygun olarak yeniden yapıldı; gençler hâlâ Neretva''ya ondan atlıyor.', NULL),
    ('BA', 'tr', 'TURKEY_STORY', 2, NULL, 'Gazi Hüsrev Bey', 'Saraybosna''nın kalbindeki cami, bedesten ve medrese 16. yüzyılda onun vakfıyla yapıldı. Başçarşı''da dolaşırken çoğu zaman onun eserlerinin arasındasın.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('BA', 'en', 'HISTORY', 1, '1463', 'The Ottoman period', 'Bosnia became part of the Ottoman Empire and stayed so for about four hundred years. Sarajevo’s bazaar, mosques and bridges date from this period.', NULL),
    ('BA', 'en', 'HISTORY', 2, '1914', 'The Latin Bridge', 'Archduke Franz Ferdinand of Austria-Hungary was shot in Sarajevo next to the Latin Bridge. The assassination was one of the events that started the First World War.', NULL),
    ('BA', 'en', 'HISTORY', 3, '1995', 'The end of the war', 'The war that began in 1992, and the siege of Sarajevo, ended with the Dayton Agreement. Shell scars in the city filled with red resin are called ''Sarajevo roses''.', NULL),
    ('BA', 'en', 'RULE', 1, NULL, 'Bosnian coffee is not Turkish coffee', 'It comes in a džezva with sugar cubes and Turkish delight. Call it Turkish coffee and you may be corrected with a smile.', NULL),
    ('BA', 'en', 'RULE', 2, NULL, 'Stay on the path in the countryside', 'Landmines from the war have still not been fully cleared. In the hills and fields, stick to marked paths.', NULL),
    ('BA', 'en', 'RULE', 3, NULL, 'Shoes off in the mosque', 'Women cover their heads. Avoid visiting during prayer times.', NULL),
    ('BA', 'en', 'WORD', 1, 'Sevdah', NULL, 'A sweet melancholy mixed with lovesickness. The soul of sevdalinka songs.', 'SEV-dah'),
    ('BA', 'en', 'WORD', 2, 'Ćeif', NULL, 'Doing things just as you please, with no hurry at all.', 'CHEH-eef'),
    ('BA', 'en', 'TURKEY_WORD', 1, 'ćuprija', 'köprü', NULL, NULL),
    ('BA', 'en', 'TURKEY_WORD', 2, 'čarapa', 'çorap', NULL, NULL),
    ('BA', 'en', 'TURKEY_WORD', 3, 'kašika', 'kaşık', NULL, NULL),
    ('BA', 'en', 'TURKEY_WORD', 4, 'komšija', 'komşu', NULL, NULL),
    ('BA', 'en', 'TURKEY_STORY', 1, NULL, 'The bridge of Mostar', 'Built in 1566 by the architect Hayruddin, the bridge was destroyed in the war in 1993. It was faithfully rebuilt in 2004, and young men still dive from it into the Neretva.', NULL),
    ('BA', 'en', 'TURKEY_STORY', 2, NULL, 'Gazi Husrev-beg', 'The mosque, covered market and madrasa at the heart of Sarajevo were built in the 16th century through his endowment. Walking around Baščaršija, you are mostly among his works.', NULL);

-- Mısır
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('EG', 'Mısır', 'Egypt', 'ar-EG');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('EG', 'tr', 'Mısır', 'Nil kıyısında yedi bin yıllık bir sabır.', 'Ma''aleş', 'maaleş', '''Boş ver, olur böyle.'' Kahire trafiğinde, geciken trende, dökülen çayda duyacağın kelime. Bir özür, bir teselli ve hayatın akışına bir teslimiyet aynı anda.', '5 dakikada Mısır', 'Firavunlardan sonra Mısır’ı ne değiştirdi?', 'Kimsenin sana söylemediği kurallar', 'Kavala’dan Kahire’ye', 'Arapçadan ortak kelimeler', 'Koşari''de makarna da var', 'Mısırın sokak yemeği koşaride pirinç, mercimek, makarna ve nohut aynı tabakta buluşur; üstüne domates sosu ve çıtır soğan gelir.', 'Kahire Üçlemesi', 'Necib Mahfuz', 'Enta Omri', 'Ümmü Gülsüm');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('EG', 'en', 'Egypt', 'Seven thousand years of patience on the Nile.', 'Ma''alesh', 'mah-AH-lesh', '''Never mind, it happens.'' The word you will hear in Cairo traffic, on a late train, over spilt tea. An apology, a comfort and a surrender to the flow of life, all at once.', 'Egypt in 5 minutes', 'What changed Egypt after the pharaohs?', 'The rules nobody tells you', 'From Kavala to Cairo', 'Shared words from Arabic', 'Koshari has pasta in it too', 'In koshari, Egypt''s street food, rice, lentils, pasta and chickpeas meet on one plate, topped with tomato sauce and crispy onions.', 'The Cairo Trilogy', 'Naguib Mahfouz', 'Enta Omri', 'Umm Kulthum');
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('EG', 'tr', 'HISTORY', 1, '1869', 'Süveyş Kanalı', 'Akdeniz''i Kızıldeniz''e bağlayan kanal açıldı. Avrupa ile Asya arasındaki deniz yolu Afrika''yı dolaşmaktan kurtuldu.', NULL),
    ('EG', 'tr', 'HISTORY', 2, '1922', 'Tutankamon', 'Howard Carter, Krallar Vadisi''nde neredeyse el değmemiş Tutankamon mezarını buldu. Aynı yıl Mısır İngiltere''den resmen bağımsızlığını aldı.', NULL),
    ('EG', 'tr', 'HISTORY', 3, '1952', 'Devrim', 'Subayların yaptığı darbe krallığı sona erdirdi ve bir yıl sonra cumhuriyet ilan edildi.', NULL),
    ('EG', 'tr', 'RULE', 1, NULL, 'Çarşıda pazarlık beklenir', 'Kahire''deki Han el-Halili gibi çarşılarda ilk söylenen fiyat bir başlangıçtır. Gülümseyerek pazarlık et.', NULL),
    ('EG', 'tr', 'RULE', 2, NULL, 'Bahşiş her yerde', 'Yol gösteren, valizini taşıyan, tuvaleti temizleyen herkes küçük bir bahşiş (bakşiş) bekler. Yanında bozuk para bulundur.', NULL),
    ('EG', 'tr', 'RULE', 3, NULL, 'Cuma tatil günü', 'Hafta sonu cuma ve cumartesidir. Resmî daireler ve birçok dükkân cuma günü kapalıdır.', NULL),
    ('EG', 'tr', 'RULE', 4, NULL, 'Camide omuz ve diz kapalı', 'Kadınlar başını örter. Ayakkabılar girişte çıkarılır.', NULL),
    ('EG', 'tr', 'WORD', 1, 'Yalla', NULL, 'Haydi, hadi gidelim. Günde yüz kere duyarsın.', 'yalla'),
    ('EG', 'tr', 'WORD', 2, 'İnşallah', NULL, 'Allah izin verirse. Bazen de nazik bir ''belki''.', 'inşallah'),
    ('EG', 'tr', 'TURKEY_WORD', 1, 'kitab', 'kitap', NULL, NULL),
    ('EG', 'tr', 'TURKEY_WORD', 2, 'kalam', 'kalem', NULL, NULL),
    ('EG', 'tr', 'TURKEY_WORD', 3, 'hisab', 'hesap', NULL, NULL),
    ('EG', 'tr', 'TURKEY_WORD', 4, 'maktab', 'mektep', NULL, NULL),
    ('EG', 'tr', 'TURKEY_STORY', 1, NULL, 'Kavalalı Mehmed Ali Paşa', 'Kavala''da doğan Mehmed Ali Paşa 1805''te Mısır valisi oldu ve kurduğu hanedan 1952''ye kadar ülkeyi yönetti. Kahire''deki kalede Osmanlı tarzı kubbeli camisi şehrin her yerinden görünür.', NULL),
    ('EG', 'tr', 'TURKEY_STORY', 2, NULL, '1517', 'Yavuz Sultan Selim Kahire''yi aldı ve Mısır yaklaşık üç yüz yıl Osmanlı yönetiminde kaldı.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('EG', 'en', 'HISTORY', 1, '1869', 'The Suez Canal', 'The canal linking the Mediterranean and the Red Sea opened. The sea route between Europe and Asia no longer had to go around Africa.', NULL),
    ('EG', 'en', 'HISTORY', 2, '1922', 'Tutankhamun', 'Howard Carter found Tutankhamun''s almost untouched tomb in the Valley of the Kings. The same year Egypt formally gained independence from Britain.', NULL),
    ('EG', 'en', 'HISTORY', 3, '1952', 'The revolution', 'A coup by army officers ended the monarchy, and a republic was declared a year later.', NULL),
    ('EG', 'en', 'RULE', 1, NULL, 'Bargaining is expected in the bazaar', 'In bazaars like Cairo''s Khan el-Khalili the first price is a starting point. Haggle with a smile.', NULL),
    ('EG', 'en', 'RULE', 2, NULL, 'Tips everywhere', 'Anyone who shows you the way, carries your bag or cleans the toilet expects a small tip (baksheesh). Keep small change.', NULL),
    ('EG', 'en', 'RULE', 3, NULL, 'Friday is the day off', 'The weekend is Friday and Saturday. Government offices and many shops are closed on Friday.', NULL),
    ('EG', 'en', 'RULE', 4, NULL, 'Shoulders and knees covered in mosques', 'Women cover their heads. Shoes come off at the entrance.', NULL),
    ('EG', 'en', 'WORD', 1, 'Yalla', NULL, 'Come on, let''s go. You will hear it a hundred times a day.', 'YAL-la'),
    ('EG', 'en', 'WORD', 2, 'Inshallah', NULL, 'God willing. Sometimes a polite ''maybe''.', 'in-SHAL-lah'),
    ('EG', 'en', 'TURKEY_WORD', 1, 'kitab', 'kitap', NULL, NULL),
    ('EG', 'en', 'TURKEY_WORD', 2, 'kalam', 'kalem', NULL, NULL),
    ('EG', 'en', 'TURKEY_WORD', 3, 'hisab', 'hesap', NULL, NULL),
    ('EG', 'en', 'TURKEY_WORD', 4, 'maktab', 'mektep', NULL, NULL),
    ('EG', 'en', 'TURKEY_STORY', 1, NULL, 'Muhammad Ali Pasha of Kavala', 'Born in Kavala, Muhammad Ali Pasha became governor of Egypt in 1805, and his dynasty ruled the country until 1952. His Ottoman-style domed mosque in Cairo''s Citadel can be seen from all over the city.', NULL),
    ('EG', 'en', 'TURKEY_STORY', 2, NULL, '1517', 'Selim I took Cairo, and Egypt stayed under Ottoman rule for about three hundred years.', NULL);

-- Fas
INSERT INTO countries (code, name_tr, name_en, speech_lang) VALUES ('MA', 'Fas', 'Morocco', 'ar-MA');
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('MA', 'tr', 'Fas', 'Medinede kaybolmak bir kaza değil, bir davet.', 'Atay', 'atay', 'Naneli yeşil çay ve onun etrafındaki tören. Çay yüksekten, köpürsün diye dökülür; misafire ikram edilen ilk bardağı geri çevirmek kaba sayılır.', '5 dakikada Fas', 'Fas nasıl hep kendi yolunu çizdi?', 'Kimsenin sana söylemediği kurallar', 'Bir istisna', NULL, 'Tajin bir tencerenin adı', 'Tajin aslında yemeğin piştiği konik kapaklı toprak kabın adı. Kapak buharı toplayıp geri damlatır, et ve sebze kendi suyunda yavaşça pişer.', 'Çıplak Ekmek', 'Muhammed Şükrü', NULL, NULL);
INSERT INTO country_profiles (country_code, lang, name, tagline, concept_word, concept_pron, concept_text, history_title, history_intro, rules_title, turkey_title, turkey_words_title, food_title, food_text, book_title, book_author, song_title, song_artist) VALUES
    ('MA', 'en', 'Morocco', 'Getting lost in the medina is not an accident, it is an invitation.', 'Atay', 'ah-TAI', 'Green mint tea and the ritual around it. The tea is poured from high up so that it froths, and refusing the first glass offered to a guest is considered rude.', 'Morocco in 5 minutes', 'How has Morocco always gone its own way?', 'The rules nobody tells you', 'An exception', NULL, 'Tagine is the name of a pot', 'A tagine is really the clay pot with a conical lid that the food is cooked in. The lid catches the steam and drips it back, so meat and vegetables cook slowly in their own juices.', 'For Bread Alone', 'Mohamed Choukri', NULL, NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('MA', 'tr', 'HISTORY', 1, '859', 'Dünyanın en eski üniversitelerinden biri', 'Fatıma el-Fihri Fes''te Karaviyyin''i kurdu. Bugün hâlâ eğitim veren en eski kurumlardan biri sayılıyor.', NULL),
    ('MA', 'tr', 'HISTORY', 2, '1912', 'Fransız himayesi', 'Fas, Fransa ve İspanya arasında paylaşılan bir himaye yönetimine girdi. Rabat ve Kazablanka’nın yeni şehir mahalleleri bu dönemde kuruldu.', NULL),
    ('MA', 'tr', 'HISTORY', 3, '1956', 'Bağımsızlık', 'Fas bağımsızlığını kazandı ve krallık olarak devam etti. Fransızca bugün hâlâ iş hayatında ve tabelalarda yaygın.', NULL),
    ('MA', 'tr', 'RULE', 1, NULL, 'Camilerin çoğuna Müslüman olmayanlar giremez', 'İstisna Kazablanka''daki Hasan II Camii; rehberli turla gezilebilir.', NULL),
    ('MA', 'tr', 'RULE', 2, NULL, 'Fotoğraf çekmeden önce sor', 'İnsanların, özellikle kadınların fotoğrafını izinsiz çekme. Bazıları karşılığında para isteyebilir.', NULL),
    ('MA', 'tr', 'RULE', 3, NULL, 'Çarşıda pazarlık oyunun parçası', 'Acele etme, çay teklif edilirse kabul et. İlk fiyat neredeyse hiçbir zaman son fiyat değildir.', NULL),
    ('MA', 'tr', 'RULE', 4, NULL, 'Ortak tabaktan sağ elle', 'Ekmekle sağ elinle al. Cuma öğlen birçok evde kuskus pişer.', NULL),
    ('MA', 'tr', 'WORD', 1, 'Hşuma', NULL, 'Ayıp, utanılacak şey. Toplum içinde yapılmaması gerekenlerin hepsi.', 'hşuma'),
    ('MA', 'tr', 'WORD', 2, 'Baraka', NULL, 'Bereket, kutsanmışlık. İnsanlara, yerlere ve yemeğe atfedilir.', 'baraka'),
    ('MA', 'tr', 'TURKEY_STORY', 1, NULL, 'Osmanlı''nın girmediği ülke', 'Kuzey Afrika''nın büyük bölümü Osmanlı yönetimine girdi ama Fas hiçbir zaman girmedi. Bu yüzden Cezayir ve Tunus''ta gördüğün Osmanlı izlerini burada pek görmezsin.', NULL);
INSERT INTO country_items (country_code, lang, kind, sort_order, label, title, body, extra) VALUES
    ('MA', 'en', 'HISTORY', 1, '859', 'One of the oldest universities in the world', 'Fatima al-Fihri founded al-Qarawiyyin in Fez. It is considered one of the oldest institutions still teaching today.', NULL),
    ('MA', 'en', 'HISTORY', 2, '1912', 'The French protectorate', 'Morocco came under a protectorate shared between France and Spain. The new-town districts of Rabat and Casablanca were built in this period.', NULL),
    ('MA', 'en', 'HISTORY', 3, '1956', 'Independence', 'Morocco won independence and remained a kingdom. French is still common in business and on signs.', NULL),
    ('MA', 'en', 'RULE', 1, NULL, 'Most mosques are closed to non-Muslims', 'The exception is the Hassan II Mosque in Casablanca, which you can visit on a guided tour.', NULL),
    ('MA', 'en', 'RULE', 2, NULL, 'Ask before taking photos', 'Do not photograph people, especially women, without permission. Some may ask for money in return.', NULL),
    ('MA', 'en', 'RULE', 3, NULL, 'Bargaining is part of the game', 'Take your time, and accept tea if it is offered. The first price is almost never the last.', NULL),
    ('MA', 'en', 'RULE', 4, NULL, 'Eat from the shared dish with your right hand', 'Use bread and your right hand. Many homes cook couscous at Friday lunchtime.', NULL),
    ('MA', 'en', 'WORD', 1, 'Hshouma', NULL, 'Shame; anything that should not be done in public.', 'HSHOO-ma'),
    ('MA', 'en', 'WORD', 2, 'Baraka', NULL, 'Blessing, grace. Attributed to people, places and food.', 'BA-ra-ka'),
    ('MA', 'en', 'TURKEY_STORY', 1, NULL, 'The country the Ottomans never entered', 'Most of North Africa came under Ottoman rule, but Morocco never did. That is why you see few of the Ottoman traces found in Algeria and Tunisia.', NULL);
