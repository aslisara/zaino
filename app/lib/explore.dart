import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'country_soul.dart';
import 'country_tone.dart';
import 'daily_place.dart';
import 'l10n.dart';
import 'main.dart' show AiGuidePage, baseUrl, authHeaders, kBodyFont;
import 'names_en.dart';
import 'region_paint.dart';
import 'retry.dart';
import 'stickers.dart';
import 'world_data.dart';

// ---------------- VERİ ----------------
class Country {
  final String name;
  final double lat;
  final double lon;
  final List<String> cities;
  const Country(this.name, this.lat, this.lon, this.cities);
}

const List<Country> kCountries = [
  Country('Türkiye', 39.0, 35.0, ['İstanbul', 'Ankara', 'İzmir', 'Antalya', 'Kapadokya', 'Bodrum', 'Trabzon', 'Bursa', 'Pamukkale', 'Mardin', 'Marmaris', 'Çanakkale']),
  Country('İtalya', 42.8, 12.5, ['Roma', 'Venedik', 'Floransa', 'Milano', 'Napoli', 'Amalfi', 'Cenova', 'Bologna', 'Torino', 'Verona', 'Pisa', 'Palermo']),
  Country('Fransa', 46.6, 2.3, ['Paris', 'Nice', 'Lyon', 'Marsilya', 'Bordeaux', 'Strazburg', 'Toulouse', 'Cannes', 'Mont Saint-Michel', 'Chamonix']),
  Country('İspanya', 40.4, -3.7, ['Barselona', 'Madrid', 'Sevilla', 'Valensiya', 'Granada', 'Malaga', 'Bilbao', 'San Sebastian', 'Palma', 'Toledo']),
  Country('Almanya', 51.1, 10.4, ['Berlin', 'Münih', 'Hamburg', 'Köln', 'Frankfurt', 'Dresden', 'Heidelberg', 'Stuttgart', 'Nürnberg', 'Düsseldorf']),
  Country('Yunanistan', 39.0, 22.0, ['Atina', 'Santorini', 'Selanik', 'Girit', 'Mikonos', 'Rodos', 'Korfu', 'Meteora', 'Nafplio']),
  Country('Birleşik Krallık', 54.0, -2.5, ['Londra', 'Edinburgh', 'Manchester', 'Liverpool', 'Oxford', 'Cambridge', 'Bath', 'Glasgow', 'Cardiff', 'York']),
  Country('Hollanda', 52.2, 5.3, ['Amsterdam', 'Rotterdam', 'Lahey', 'Utrecht', 'Eindhoven', 'Haarlem', 'Delft', 'Leiden']),
  Country('Portekiz', 39.5, -8.0, ['Lizbon', 'Porto', 'Faro', 'Sintra', 'Madeira', 'Coimbra', 'Lagos', 'Azor Adaları']),
  Country('İsviçre', 46.8, 8.2, ['Zürih', 'Cenevre', 'Luzern', 'Interlaken', 'Bern', 'Basel', 'Zermatt', 'Lozan']),
  Country('Avusturya', 47.5, 14.5, ['Viyana', 'Salzburg', 'Innsbruck', 'Hallstatt', 'Graz', 'Linz']),
  Country('Belçika', 50.6, 4.6, ['Brüksel', 'Brugge', 'Anvers', 'Gent']),
  Country('Çekya', 49.8, 15.5, ['Prag', 'Brno', 'Karlovy Vary', 'Český Krumlov', 'Olomouc', 'Pilsen']),
  Country('Macaristan', 47.2, 19.5, ['Budapeşte', 'Eger', 'Szeged', 'Pécs', 'Debrecen', 'Balaton']),
  Country('Polonya', 52.0, 19.1, ['Varşova', 'Krakov', 'Gdansk', 'Wroclaw', 'Poznan', 'Zakopane', 'Lublin']),
  Country('Hırvatistan', 45.1, 15.2, ['Dubrovnik', 'Split', 'Zagreb', 'Hvar', 'Zadar', 'Rovinj', 'Pula', 'Plitvice']),
  Country('İsveç', 62.0, 15.0, ['Stockholm', 'Göteborg', 'Malmö', 'Uppsala', 'Kiruna', 'Visby']),
  Country('Norveç', 61.0, 9.0, ['Oslo', 'Bergen', 'Tromsø', 'Stavanger', 'Lofoten', 'Trondheim']),
  Country('Danimarka', 56.0, 9.5, ['Kopenhag', 'Aarhus', 'Odense']),
  Country('Finlandiya', 64.0, 26.0, ['Helsinki', 'Rovaniemi', 'Tampere']),
  Country('İrlanda', 53.2, -8.2, ['Dublin', 'Galway', 'Cork']),
  Country('İzlanda', 64.9, -18.5, ['Reykjavik', 'Akureyri', 'Vik']),
  Country('Romanya', 45.9, 25.0, ['Bükreş', 'Brașov', 'Sibiu', 'Cluj-Napoca']),
  Country('Bulgaristan', 42.7, 25.3, ['Sofya', 'Plovdiv', 'Varna']),
  Country('Sırbistan', 44.0, 21.0, ['Belgrad', 'Novi Sad', 'Niş']),
  Country('Bosna Hersek', 44.0, 17.8, ['Saraybosna', 'Mostar', 'Banja Luka']),
  Country('Karadağ', 42.7, 19.3, ['Kotor', 'Budva', 'Podgorica']),
  Country('Arnavutluk', 41.1, 20.0, ['Tiran', 'Saranda', 'Berat']),
  Country('Malta', 35.9, 14.4, ['Valletta', 'Sliema', 'Mdina']),
  Country('Kıbrıs', 35.0, 33.3, ['Larnaka', 'Baf', 'Limasol']),
  Country('Rusya', 60.0, 90.0, ['Moskova', 'St. Petersburg', 'Kazan', 'Soçi', 'Yekaterinburg', 'Novosibirsk', 'Vladivostok']),
  Country('Gürcistan', 42.3, 43.4, ['Tiflis', 'Batum', 'Kazbegi', 'Kutaisi', 'Mestia', 'Signagi']),
  Country('Azerbaycan', 40.4, 47.7, ['Bakü', 'Şeki', 'Gabala']),
  Country('Japonya', 36.0, 138.0, ['Tokyo', 'Kyoto', 'Osaka', 'Nara', 'Hiroşima', 'Sapporo', 'Fukuoka', 'Kanazawa', 'Nagoya', 'Okinawa']),
  Country('Güney Kore', 36.5, 127.9, ['Seul', 'Busan', 'Jeju', 'Gyeongju', 'Incheon', 'Daegu', 'Jeonju']),
  Country('Çin', 35.0, 103.0, ['Pekin', 'Şanghay', 'Şian', 'Hong Kong', 'Chengdu', 'Guangzhou', 'Guilin', 'Hangzhou', 'Makao', 'Shenzhen']),
  Country('Tayland', 15.0, 101.0, ['Bangkok', 'Phuket', 'Chiang Mai', 'Krabi', 'Pattaya', 'Koh Samui', 'Ayutthaya', 'Hua Hin']),
  Country('Vietnam', 16.0, 107.8, ['Hanoi', 'Ho Chi Minh', 'Da Nang', 'Hoi An', 'Hue', 'Nha Trang', 'Ha Long', 'Sapa']),
  Country('Kamboçya', 12.6, 104.9, ['Siem Reap', 'Phnom Penh', 'Sihanoukville']),
  Country('Endonezya', -2.0, 118.0, ['Bali', 'Cakarta', 'Yogyakarta', 'Lombok', 'Bandung', 'Komodo', 'Surabaya']),
  Country('Malezya', 4.2, 102.0, ['Kuala Lumpur', 'Penang', 'Langkawi', 'Malakka', 'Kota Kinabalu', 'Johor Bahru']),
  Country('Filipinler', 12.9, 122.0, ['Manila', 'Cebu', 'Palawan', 'Boracay', 'Davao', 'Bohol', 'Siargao']),
  Country('Hindistan', 22.0, 79.0, ['Delhi', 'Mumbai', 'Jaipur', 'Agra', 'Goa', 'Varanasi', 'Kerala', 'Udaipur', 'Bangalore', 'Kolkata']),
  Country('Nepal', 28.4, 84.0, ['Katmandu', 'Pokhara', 'Lumbini']),
  Country('Sri Lanka', 7.9, 80.7, ['Kolombo', 'Kandy', 'Galle', 'Ella']),
  Country('Özbekistan', 41.4, 64.6, ['Semerkant', 'Buhara', 'Taşkent', 'Hive', 'Fergana']),
  Country('Kazakistan', 48.0, 67.0, ['Astana', 'Almatı', 'Şımkent']),
  Country('BAE', 24.3, 54.0, ['Dubai', 'Abu Dabi', 'Şarika', 'Ras El-Hayme', 'Fujeyra', 'Al Ain']),
  Country('Katar', 25.3, 51.2, ['Doha']),
  Country('Suudi Arabistan', 24.0, 45.0, ['Riyad', 'Cidde', 'AlUla', 'Mekke', 'Medine', 'Dammam']),
  Country('İsrail', 31.0, 34.9, ['Kudüs', 'Tel Aviv', 'Hayfa']),
  Country('Ürdün', 31.0, 36.5, ['Amman', 'Petra', 'Akabe', 'Wadi Rum', 'Cerş', 'Ölü Deniz']),
  Country('Mısır', 26.8, 30.8, ['Kahire', 'Luksor', 'Aswan', 'Hurghada', 'İskenderiye', 'Şarm El-Şeyh', 'Dahab']),
  Country('Fas', 31.8, -7.1, ['Marakeş', 'Fes', 'Kazablanka', 'Şefşaven', 'Rabat', 'Tanca', 'Essaouira', 'Agadir']),
  Country('Tunus', 34.0, 9.5, ['Tunus', 'Sidi Bu Said', 'Hammamet', 'Cerbe']),
  Country('Kenya', 0.2, 37.9, ['Nairobi', 'Mombasa', 'Maasai Mara', 'Diani', 'Nakuru']),
  Country('Tanzanya', -6.4, 34.9, ['Zanzibar', 'Arusha', 'Dar es Salaam', 'Serengeti', 'Kilimanjaro']),
  Country('Güney Afrika', -29.0, 24.0, ['Cape Town', 'Johannesburg', 'Durban', 'Pretoria', 'Port Elizabeth', 'Stellenbosch', 'Kruger']),
  Country('ABD', 39.8, -98.5, ['New York', 'Los Angeles', 'San Francisco', 'Chicago', 'Las Vegas', 'Miami', 'Washington', 'Boston', 'Seattle', 'New Orleans', 'Orlando', 'San Diego']),
  Country('Kanada', 56.0, -96.0, ['Toronto', 'Vancouver', 'Montreal', 'Quebec', 'Calgary', 'Ottawa', 'Banff', 'Niagara', 'Victoria']),
  Country('Meksika', 23.6, -102.5, ['Mexico City', 'Cancún', 'Tulum', 'Oaxaca', 'Guadalajara', 'Playa del Carmen', 'Puerto Vallarta', 'Merida']),
  Country('Küba', 21.5, -79.0, ['Havana', 'Varadero', 'Trinidad']),
  Country('Kosta Rika', 9.9, -84.0, ['San José', 'Arenal', 'Manuel Antonio']),
  Country('Kolombiya', 4.6, -74.3, ['Bogota', 'Medellín', 'Cartagena', 'Cali', 'Santa Marta', 'Salento']),
  Country('Peru', -9.2, -75.0, ['Lima', 'Cusco', 'Machu Picchu', 'Arequipa', 'Puno', 'Huacachina']),
  Country('Brezilya', -10.0, -52.0, ['Rio de Janeiro', 'São Paulo', 'Salvador', 'Florianópolis', 'Brasília', 'Recife', 'Foz do Iguaçu', 'Manaus']),
  Country('Şili', -35.7, -71.5, ['Santiago', 'Valparaíso', 'Patagonya', 'Atacama', 'Paskalya Adası', 'Punta Arenas']),
  Country('Arjantin', -34.0, -64.0, ['Buenos Aires', 'Mendoza', 'Bariloche', 'Ushuaia', 'Córdoba', 'Salta', 'El Calafate']),
  Country('Avustralya', -25.0, 134.0, ['Sidney', 'Melbourne', 'Brisbane', 'Perth', 'Adelaide', 'Gold Coast', 'Cairns', 'Canberra', 'Hobart']),
  Country('Yeni Zelanda', -41.0, 172.5, ['Auckland', 'Queenstown', 'Wellington', 'Christchurch', 'Rotorua', 'Milford Sound']),
  Country('Andorra', 42.5, 1.6, ['Andorra la Vella', 'Ordino']),
  Country('Belarus', 53.7, 27.9, ['Minsk', 'Brest', 'Grodno']),
  Country('Estonya', 58.6, 25.0, ['Tallinn', 'Tartu', 'Pärnu']),
  Country('Letonya', 56.9, 24.6, ['Riga', 'Jūrmala', 'Cēsis']),
  Country('Litvanya', 55.2, 23.9, ['Vilnius', 'Kaunas', 'Klaipėda']),
  Country('Lüksemburg', 49.8, 6.1, ['Lüksemburg', 'Vianden']),
  Country('Moldova', 47.4, 28.4, ['Kişinev', 'Orhei']),
  Country('Monako', 43.74, 7.42, ['Monako', 'Monte Carlo']),
  Country('Kuzey Makedonya', 41.6, 21.7, ['Üsküp', 'Ohrid', 'Bitola']),
  Country('Slovakya', 48.7, 19.7, ['Bratislava', 'Košice', 'Poprad']),
  Country('Slovenya', 46.1, 14.8, ['Ljubljana', 'Bled', 'Piran']),
  Country('Ukrayna', 49.0, 32.0, ['Kiev', 'Lviv', 'Odessa']),
  Country('San Marino', 43.94, 12.46, ['San Marino']),
  Country('Liechtenstein', 47.17, 9.55, ['Vaduz']),
  Country('Vatikan', 41.9, 12.45, ['Vatikan']),
  Country('Kosova', 42.6, 20.9, ['Priştine', 'Prizren', 'Peja']),
  Country('Afganistan', 33.9, 67.7, ['Kabil', 'Herat', 'Mezar-ı Şerif']),
  Country('Bahreyn', 26.0, 50.55, ['Manama', 'Muharrak']),
  Country('Bangladeş', 23.7, 90.4, ['Dakka', 'Chittagong', 'Cox Bazar']),
  Country('Butan', 27.5, 90.4, ['Thimphu', 'Paro', 'Punakha']),
  Country('Brunei', 4.5, 114.7, ['Bandar Seri Begawan']),
  Country('Doğu Timor', -8.8, 125.7, ['Dili', 'Baucau']),
  Country('Ermenistan', 40.1, 45.0, ['Erivan', 'Gümrü', 'Dilican']),
  Country('Irak', 33.2, 43.7, ['Bağdat', 'Erbil', 'Basra']),
  Country('İran', 32.4, 53.7, ['Tahran', 'İsfahan', 'Şiraz']),
  Country('Kuveyt', 29.3, 47.5, ['Kuveyt']),
  Country('Kırgızistan', 41.2, 74.8, ['Bişkek', 'Issık Göl', 'Oş']),
  Country('Laos', 19.9, 102.5, ['Vientiane', 'Luang Prabang', 'Vang Vieng']),
  Country('Lübnan', 33.9, 35.9, ['Beyrut', 'Baalbek', 'Byblos']),
  Country('Maldivler', 3.2, 73.2, ['Male', 'Maafushi']),
  Country('Moğolistan', 46.9, 103.8, ['Ulan Batur', 'Karakurum']),
  Country('Myanmar', 21.9, 96.0, ['Yangon', 'Bagan', 'Mandalay']),
  Country('Kuzey Kore', 40.3, 127.5, ['Pyongyang']),
  Country('Umman', 21.5, 55.9, ['Maskat', 'Salala', 'Nizva']),
  Country('Pakistan', 30.4, 69.3, ['İslamabad', 'Lahor', 'Karaçi']),
  Country('Singapur', 1.35, 103.8, ['Singapur']),
  Country('Suriye', 34.8, 38.9, ['Şam', 'Halep', 'Palmira']),
  Country('Tacikistan', 38.9, 71.3, ['Duşanbe', 'Hocent']),
  Country('Türkmenistan', 39.0, 59.6, ['Aşkabat', 'Merv']),
  Country('Yemen', 15.6, 48.5, ['Sana', 'Aden', 'Sokotra']),
  Country('Tayvan', 23.7, 121.0, ['Taipei', 'Kaohsiung', 'Taichung']),
  Country('Cezayir', 28.0, 2.6, ['Cezayir', 'Oran', 'Konstantin']),
  Country('Angola', -11.2, 17.9, ['Luanda', 'Lubango']),
  Country('Benin', 9.3, 2.3, ['Porto-Novo', 'Cotonou']),
  Country('Botsvana', -22.3, 24.7, ['Gaborone', 'Maun', 'Kasane']),
  Country('Burkina Faso', 12.2, -1.6, ['Wagadugu', 'Bobo-Dioulasso']),
  Country('Burundi', -3.4, 29.9, ['Gitega', 'Bujumbura']),
  Country('Kamerun', 7.4, 12.4, ['Yaoundé', 'Douala']),
  Country('Yeşil Burun', 16.0, -24.0, ['Praia', 'Mindelo', 'Sal']),
  Country('Orta Afrika Cumhuriyeti', 6.6, 20.9, ['Bangui']),
  Country('Çad', 15.5, 18.7, ['Encamina']),
  Country('Komorlar', -11.9, 43.9, ['Moroni']),
  Country('Kongo', -0.7, 15.2, ['Brazzaville', 'Pointe-Noire']),
  Country('Kongo Demokratik Cumhuriyeti', -2.9, 23.7, ['Kinşasa', 'Goma', 'Lubumbashi']),
  Country('Cibuti', 11.8, 42.6, ['Cibuti', 'Tacura']),
  Country('Ekvator Ginesi', 1.6, 10.5, ['Malabo', 'Bata']),
  Country('Eritre', 15.2, 39.8, ['Asmara', 'Massawa']),
  Country('Esvatini', -26.5, 31.5, ['Mbabane', 'Lobamba']),
  Country('Etiyopya', 9.1, 40.5, ['Addis Ababa', 'Lalibela', 'Gondar']),
  Country('Gabon', -0.8, 11.6, ['Librevil', 'Port-Gentil']),
  Country('Gambiya', 13.4, -15.3, ['Banjul', 'Serekunda']),
  Country('Gana', 7.9, -1.0, ['Akra', 'Kumasi', 'Cape Coast']),
  Country('Gine', 9.9, -11.0, ['Konakri']),
  Country('Gine-Bissau', 12.0, -15.2, ['Bissau', 'Bijagos']),
  Country('Fildişi Sahili', 7.5, -5.5, ['Abidjan', 'Yamusukro']),
  Country('Lesotho', -29.6, 28.2, ['Maseru', 'Thaba-Bosiu']),
  Country('Liberya', 6.4, -9.4, ['Monrovya']),
  Country('Libya', 27.0, 17.0, ['Trablus', 'Bingazi', 'Leptis Magna']),
  Country('Madagaskar', -19.0, 46.7, ['Antananarivo', 'Nosy Be']),
  Country('Malavi', -13.3, 34.3, ['Lilongwe', 'Blantyre']),
  Country('Mali', 17.6, -3.5, ['Bamako', 'Timbuktu', 'Djenné']),
  Country('Moritanya', 20.3, -10.9, ['Nuakşot', 'Şinguetti']),
  Country('Mauritius', -20.3, 57.6, ['Port Louis', 'Grand Baie']),
  Country('Mozambik', -18.7, 35.5, ['Maputo', 'Vilankulo', 'Tofo']),
  Country('Namibya', -22.6, 17.1, ['Windhoek', 'Swakopmund', 'Sossusvlei']),
  Country('Nijer', 17.6, 8.1, ['Niamey', 'Agadez']),
  Country('Nijerya', 9.1, 8.7, ['Abuja', 'Lagos', 'Kano']),
  Country('Ruanda', -1.9, 29.9, ['Kigali', 'Musanze']),
  Country('Sao Tome ve Principe', 0.2, 6.6, ['Sao Tome']),
  Country('Senegal', 14.5, -14.5, ['Dakar', 'Saint-Louis', 'Saly']),
  Country('Seyşeller', -4.7, 55.5, ['Victoria', 'Praslin', 'La Digue']),
  Country('Sierra Leone', 8.5, -11.8, ['Freetown', 'Bo']),
  Country('Somali', 5.2, 46.2, ['Mogadişu', 'Hargeisa']),
  Country('Güney Sudan', 7.9, 29.7, ['Cuba', 'Wau']),
  Country('Sudan', 15.6, 30.2, ['Hartum', 'Meroe']),
  Country('Togo', 8.6, 0.8, ['Lome', 'Kpalimé']),
  Country('Uganda', 1.4, 32.3, ['Kampala', 'Entebbe', 'Jinja']),
  Country('Zambiya', -13.1, 27.8, ['Lusaka', 'Livingstone']),
  Country('Zimbabve', -19.0, 29.2, ['Harare', 'Victoria Şelalesi', 'Bulawayo']),
  Country('Antigua ve Barbuda', 17.1, -61.8, ['Saint John']),
  Country('Bahamalar', 25.0, -77.4, ['Nassau', 'Exuma']),
  Country('Barbados', 13.2, -59.5, ['Bridgetown', 'Holetown']),
  Country('Belize', 17.2, -88.5, ['Belize City', 'San Pedro', 'Placencia']),
  Country('Bolivya', -16.3, -63.6, ['La Paz', 'Sucre', 'Uyuni']),
  Country('Dominika', 15.4, -61.4, ['Roseau']),
  Country('Dominik Cumhuriyeti', 18.7, -70.2, ['Santo Domingo', 'Punta Cana', 'Puerto Plata']),
  Country('Ekvador', -1.8, -78.2, ['Quito', 'Guayaquil', 'Galápagos']),
  Country('El Salvador', 13.8, -88.9, ['San Salvador', 'El Tunco']),
  Country('Grenada', 12.1, -61.7, ['St. George']),
  Country('Guatemala', 15.8, -90.2, ['Guatemala City', 'Antigua', 'Flores']),
  Country('Guyana', 4.9, -58.9, ['Georgetown', 'Kaieteur']),
  Country('Haiti', 19.1, -72.3, ['Port-au-Prince', 'Cap-Haïtien']),
  Country('Honduras', 15.2, -86.2, ['Tegucigalpa', 'Roatán', 'Copán']),
  Country('Jamaika', 18.1, -77.3, ['Kingston', 'Montego Bay', 'Negril']),
  Country('Nikaragua', 12.9, -85.2, ['Managua', 'Granada', 'León']),
  Country('Panama', 8.5, -80.8, ['Panama City', 'Bocas del Toro']),
  Country('Paraguay', -23.4, -58.4, ['Asunción', 'Encarnación']),
  Country('Surinam', 3.9, -56.0, ['Paramaribo']),
  Country('Trinidad ve Tobago', 10.7, -61.2, ['Port of Spain', 'Tobago']),
  Country('Uruguay', -32.5, -55.8, ['Montevideo', 'Punta del Este', 'Colonia']),
  Country('Venezuela', 6.4, -66.6, ['Karakas', 'Mérida', 'Angel Şelalesi']),
  Country('Saint Kitts ve Nevis', 17.3, -62.7, ['Basseterre']),
  Country('Saint Lucia', 13.9, -60.98, ['Castries', 'Soufrière']),
  Country('Saint Vincent ve Grenadinler', 13.25, -61.2, ['Kingstown', 'Bequia']),
  Country('Fiji', -17.7, 178.1, ['Suva', 'Nadi', 'Denarau']),
  Country('Papua Yeni Gine', -6.3, 143.9, ['Port Moresby', 'Madang']),
  Country('Samoa', -13.76, -172.1, ['Apia']),
  Country('Solomon Adaları', -9.6, 160.2, ['Honiara']),
  Country('Tonga', -21.2, -175.2, ['Nukuʻalofa']),
  Country('Vanuatu', -15.4, 166.96, ['Port Vila', 'Espiritu Santo']),
  Country('Kiribati', 1.9, -157.4, ['Tarawa', 'Kiritimati']),
  Country('Mikronezya', 6.9, 158.2, ['Palikir', 'Pohnpei']),
  Country('Marshall Adaları', 7.1, 171.2, ['Majuro']),
  Country('Nauru', -0.53, 166.93, ['Yaren']),
  Country('Palau', 7.5, 134.6, ['Koror', 'Rock Islands']),
  Country('Tuvalu', -7.1, 177.6, ['Funafuti']),
];

// ---------------- EKRAN ----------------
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});
  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> with TickerProviderStateMixin {
  double _lon0 = 35; // küre merkezinin boylamı
  double _lat0 = 25; // küre merkezinin enlemi
  Country? _selected;
  bool _auto = true;
  String _query = '';
  double _zoom = 1;
  double _zoom0 = 1;
  bool _handZoom = false; // yakınlığı kullanıcı seçti
  bool _flyMoves = false; // süzülme sürüyor, kullanıcı küreye dokunmadı
  double _spread = 1; // rengin seçili ülkeye yayılma oranı
  Color _skyCenter = _GlobePainter.spaceCenter; // seçili ülkenin rengine yavaşça döner
  Color _skyEdge = _GlobePainter.spaceEdge;
  final Map<String, List<String>> _extra = {}; // ülke -> yapay zekâdan gelen ek şehirler
  String? _loadingMore;
  String? _moreError;
  final _cityInput = TextEditingController();
  final Map<String, List<List<double>>?> _shapeCache = {};
  final Map<String, Map<String, dynamic>> _culture = {}; // ülke -> {book, song}
  String? _loadingCulture;
  String? _cultureError;

  /// Seçili ülkenin sınır şekli (küçük ada ülkelerinde yoktur).
  List<List<double>>? _shapeFor(Country? c) {
    if (c == null) return null;
    return countryShape(c.name);
  }

  List<List<List<double>>> _visited = const [];

  void _syncVisited() {
    _visited = [
      for (final n in visitedCountryNames())
        if (countryShape(n) != null) countryShape(n)!,
    ];
  }

  List<VisitedRegion> _regions = const [];

  /// Gidilen şehirlerin bölgeleri; veri yüklenince küreye eklenir.
  Future<void> _syncRegions() async {
    final stickers = myStickers.value;
    final regions = await visitedRegions(stickers);
    if (mounted && identical(stickers, myStickers.value)) setState(() => _regions = regions);
  }

  void _onStickers() {
    if (!mounted) return;
    setState(_syncVisited);
    _syncRegions();
  }

  late final AnimationController _spin;
  AnimationController? _fly;

  @override
  void initState() {
    super.initState();
    loadSoulCountries();
    retryUntilLoaded(loadDailyPlace);
    _syncVisited();
    _syncRegions();
    myStickers.addListener(_onStickers);
    _spin = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..addListener(() {
        if (_auto && mounted) setState(() => _lon0 = _wrap(_lon0 + 0.12));
      })
      ..repeat();
  }

  @override
  void dispose() {
    myStickers.removeListener(_onStickers);
    _spin.dispose();
    _cityInput.dispose();
    _fly?.dispose();
    super.dispose();
  }

  double _wrap(double lon) {
    var l = lon;
    while (l > 180) {
      l -= 360;
    }
    while (l < -180) {
      l += 360;
    }
    return l;
  }

  // Türkçe harfleri sadeleştirir: "İtalya" ve "italya" aynı sayılır
  String _fold(String t) {
    const from = 'İIıÇçĞğÖöŞşÜü';
    const to = 'iiiccggoossuu';
    final b = StringBuffer();
    for (final r in t.runes) {
      final ch = String.fromCharCode(r);
      final i = from.indexOf(ch);
      b.write(i >= 0 ? to[i] : ch.toLowerCase());
    }
    return b.toString();
  }

  void _select(Country c) {
    loadSoulCountries(); // açılışta alınamadıysa yeniden dener
    final again = identical(c, _selected);
    _auto = false;
    setState(() => _selected = c);
    _fly?.dispose();
    _flyMoves = true;
    final fromLon = _lon0;
    final fromLat = _lat0;
    final fromZoom = _zoom;
    // Küçük ülkeye biraz yaklaşılır ki rengi seçilsin; kullanıcının yakınlığı bozulmaz.
    final toZoom = _handZoom ? math.max(fromZoom, _zoomFor(c)) : _zoomFor(c);
    var dLon = c.lon - fromLon;
    while (dLon > 180) {
      dLon -= 360;
    }
    while (dLon < -180) {
      dLon += 360;
    }
    final dLat = c.lat.clamp(-60.0, 60.0) - fromLat;
    final fromCenter = _skyCenter;
    final fromEdge = _skyEdge;
    final tone = kCountryTones[c.name];
    final toCenter = tone?.skyCenter ?? _GlobePainter.spaceCenter;
    final toEdge = tone?.skyEdge ?? _GlobePainter.spaceEdge;

    // Uzak ülkeye daha uzun sürer; yolun ortasında küre biraz geri çekilir.
    final far = (math.sqrt(dLon * dLon + dLat * dLat) / 120).clamp(0.0, 1.0);
    final still = MediaQuery.of(context).disableAnimations;
    final ctrl = AnimationController(
        vsync: this, duration: still ? Duration.zero : Duration(milliseconds: 1100 + (900 * far).round()));
    final glide = CurvedAnimation(parent: ctrl, curve: const Interval(0, 0.75, curve: Curves.easeInOutCubic));
    // Renk, küre ülkeye yaklaşırken yayılmaya başlar.
    final spread = CurvedAnimation(parent: ctrl, curve: const Interval(0.45, 1, curve: Curves.easeInOut));
    void step() {
      if (!mounted) return;
      setState(() {
        if (_flyMoves) {
          _lon0 = _wrap(fromLon + dLon * glide.value);
          _lat0 = fromLat + dLat * glide.value;
          _zoom = (fromZoom + (toZoom - fromZoom) * glide.value) * (1 - 0.22 * far * math.sin(math.pi * glide.value));
        }
        _spread = again ? 1 : spread.value;
        _skyCenter = Color.lerp(fromCenter, toCenter, spread.value)!;
        _skyEdge = Color.lerp(fromEdge, toEdge, spread.value)!;
      });
    }

    _spread = again ? 1 : 0;
    ctrl.addListener(step);
    _fly = ctrl;
    ctrl.forward();
  }

  /// Ülkenin ana karasını seçilir büyüklükte gösteren yakınlık. Üst sınır, kürenin
  /// kenarında ülkenin rengindeki gökyüzünü görünür bırakır.
  double _zoomFor(Country c) {
    final ring = _mainRing(countryShape(c.name));
    if (ring == null) return 1.6;
    var south = 90.0, north = -90.0, west = 180.0, east = -180.0;
    for (var i = 0; i < ring.length; i += 2) {
      south = math.min(south, ring[i]);
      north = math.max(north, ring[i]);
      west = math.min(west, ring[i + 1]);
      east = math.max(east, ring[i + 1]);
    }
    final width = (east - west) * math.cos((south + north) / 2 * math.pi / 180);
    return (40 / math.max(north - south, width)).clamp(1.0, 1.6);
  }

  /// Kullanıcı küreyi tutunca süzülme bırakılır, renk yayılmaya devam eder.
  void _stopGlide() {
    _auto = false;
    if (!_flyMoves) return;
    _flyMoves = false;
    _zoom = _zoom.clamp(1.0, 6.0);
  }

  String _extractText(dynamic json) {
    if (json is String) return json;
    if (json is Map) {
      for (final k in ['answer', 'text', 'content', 'response', 'reply', 'message', 'result']) {
        if (json[k] is String) return json[k] as String;
      }
      for (final v in json.values) {
        if (v is String) return v;
      }
    }
    return jsonEncode(json);
  }

  Future<void> _loadMore(Country c) async {
    setState(() {
      _loadingMore = c.name;
      _moreError = null;
    });
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/ai'),
        headers: authHeaders(),
        body: jsonEncode({'task': 'CITIES', 'country': cn(c.name), 'lang': appLang.value}),
      );
      if (res.statusCode == 429) {
        if (!mounted) return;
        setState(() => _moreError = aiLimitText());
        return;
      }
      if (res.statusCode != 200) {
        throw Exception('${res.statusCode}');
      }
      final text = _extractText(jsonDecode(utf8.decode(res.bodyBytes)));
      final known = c.cities.map((e) => cityn(e).toLowerCase()).toSet();
      final list = text
          .split(RegExp(r'[,\n;]'))
          .map((e) => e.replaceAll(RegExp(r'^[\s\d\.\-\*•]+'), '').replaceAll(RegExp(r'[*_]'), '').trim())
          .where((e) => e.isNotEmpty && e.length < 40 && !known.contains(e.toLowerCase()))
          .toSet()
          .toList();
      if (list.isEmpty) throw Exception('empty');
      if (!mounted) return;
      setState(() => _extra[c.name] = list);
    } catch (_) {
      if (!mounted) return;
      setState(() => _moreError = t('Başka şehir bulunamadı. Biraz sonra tekrar dene.', 'Could not find more cities. Try again in a moment.'));
    } finally {
      if (mounted) setState(() => _loadingMore = null);
    }
  }

  Future<void> _loadCulture(Country c) async {
    setState(() {
      _loadingCulture = c.name;
      _cultureError = null;
    });
    try {
      final res = await http
          .post(Uri.parse('$baseUrl/api/ai'),
              headers: authHeaders(),
              body: jsonEncode({'task': 'CULTURE', 'country': cn(c.name), 'lang': appLang.value}))
          .timeout(const Duration(seconds: 60));
      if (res.statusCode == 429) {
        if (!mounted) return;
        setState(() => _cultureError = aiLimitText());
        return;
      }
      if (res.statusCode != 200) throw Exception('${res.statusCode}');
      final text = _extractText(jsonDecode(utf8.decode(res.bodyBytes)));
      final a = text.indexOf('{');
      final b = text.lastIndexOf('}');
      final j = jsonDecode(text.substring(a, b + 1));
      if (j is! Map || j['book'] is! Map || j['song'] is! Map) throw Exception('format');
      if (!mounted) return;
      setState(() => _culture[c.name] = Map<String, dynamic>.from(j));
    } catch (_) {
      if (!mounted) return;
      setState(() => _cultureError = t('Kitap ve şarkı bulunamadı. Tekrar dener misin?', 'Could not find a book and song. Would you try again?'));
    } finally {
      if (mounted) setState(() => _loadingCulture = null);
    }
  }

  Widget _cultureTile(IconData icon, String label, String title, String? why, Uri url) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: cs.primaryContainer,
        child: Icon(icon, size: 18, color: cs.onPrimaryContainer),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text([label, if (why != null && why.isNotEmpty) why].join(' · ')),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: () => launchUrl(url, mode: LaunchMode.externalApplication),
    );
  }

  void _openGuide(Country c, String city) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AiGuidePage(initialCity: cityn(city), initialCountry: cn(c.name)),
      ),
    );
  }

  void _onTap(Offset pos, Size size) {
    final proj = _GlobeProjector(size, _lon0, _lat0, _zoom);
    Country? best;
    var bestDist = 22.0;
    for (final c in kCountries) {
      final p = proj.project(c.lat, c.lon);
      if (p.z <= 0.05) continue;
      final d = (p.offset - pos).distance;
      if (d < bestDist) {
        bestDist = d;
        best = c;
      }
    }
    if (best != null) _select(best);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sel = _selected;
    final tone = sel == null ? null : kCountryTones[sel.name];
    final shown = kCountries
        .where((c) =>
            _query.isEmpty ||
            _fold(c.name).contains(_fold(_query)) ||
            _fold(countryAltName(c.name)).contains(_fold(_query)))
        .toList()
      ..sort((a, b) => _fold(cn(a.name)).compareTo(_fold(cn(b.name))));
    return Scaffold(
      appBar: AppBar(
        title: Text(t('Keşfet', 'Explore')),
        actions: [
          IconButton(
            tooltip: t('Seyahat rehberi', 'Travel guide'),
            icon: const Icon(Icons.auto_awesome),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AiGuidePage()),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(builder: (context, body) => Column(
        children: [
          Expanded(
            child: Stack(children: [
            Positioned.fill(
            child: LayoutBuilder(
              builder: (context, box) {
                final size = Size(box.maxWidth, box.maxHeight);
                return Listener(
                  onPointerSignal: (e) {
                    if (e is PointerScrollEvent) {
                      _stopGlide();
                      setState(() {
                        _handZoom = true;
                        _zoom = (_zoom - e.scrollDelta.dy * 0.002).clamp(1.0, 6.0);
                      });
                    }
                  },
                  child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onScaleStart: (_) {
                    _stopGlide();
                    _zoom0 = _zoom;
                  },
                  onScaleUpdate: (d) {
                    setState(() {
                      if (d.scale != 1) _handZoom = true;
                      _zoom = (_zoom0 * d.scale).clamp(1.0, 6.0);
                      final k = 0.45 / _zoom;
                      _lon0 = _wrap(_lon0 - d.focalPointDelta.dx * k);
                      _lat0 = (_lat0 + d.focalPointDelta.dy * k).clamp(-75.0, 75.0);
                    });
                  },
                  onTapUp: (d) => _onTap(d.localPosition, size),
                  child: ClipRect(
                  child: CustomPaint(
                    size: size,
                    painter: _GlobePainter(
                      lon0: _lon0,
                      lat0: _lat0,
                      zoom: _zoom,
                      selected: sel,
                      shape: _shapeFor(sel),
                      visited: _visited,
                      regions: _regions,
                      marker: cs.tertiary,
                      markerSel: tone?.color ?? cs.error,
                      tone: tone,
                      spread: _spread,
                      skyCenter: _skyCenter,
                      skyEdge: _skyEdge,
                    ),
                  ),
                  ),
                  ),
                );
              },
            ),
            ),
            // Günün yeri etiketi kürenin sol altında; küre çizimi değişmez.
            const Positioned(left: 12, bottom: 12, child: DailyPlaceChip()),
            ]),
          ),
          if (sel == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                t('Küreyi döndür, bir noktaya dokun ya da aşağıdan ülke seç.', 'Rotate the globe, tap a point or pick a country below.'),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            )
          else
            AnimatedSize(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: Card(
              key: ValueKey(sel.name),
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  // Klavye açıkken de arama alanına yer kalsın.
                  maxHeight: math.max(
                      120,
                      math.min(MediaQuery.of(context).size.height * (tone == null ? 0.32 : 0.40), body.maxHeight - 160)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                Flexible(
                child: SingleChildScrollView(
                  key: ValueKey(sel.name),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (tone != null)
                    ValueListenableBuilder<Map<String, String>>(
                      valueListenable: soulCountries,
                      builder: (_, soul, _) => CountryToneHeader(
                        tone: tone,
                        name: cn(sel.name),
                        tagline: soul[sel.name] == null ? null : countryTagline(soul[sel.name]!),
                      ),
                    ),
                  Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (tone == null) ...[
                        Text(cn(sel.name), style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                      ],
                      Text(t('Şehir seç, rehberin açılsın:', 'Pick a city to open your guide:'),
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final city in [...sel.cities, ...?_extra[sel.name]])
                            ActionChip(
                              avatar: const Icon(Icons.location_city, size: 18),
                              label: Text(cityn(city)),
                              onPressed: () => _openGuide(sel, city),
                            ),
                          if (_extra[sel.name] == null)
                            ActionChip(
                              avatar: _loadingMore == sel.name
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.add, size: 18),
                              label: Text(_loadingMore == sel.name
                                  ? t('Haritaya bakıyorum...', 'Checking the map...')
                                  : t('Daha fazla şehir', 'More cities')),
                              onPressed: _loadingMore != null ? null : () => _loadMore(sel),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: visitedCountryNames().contains(sel.name)
                            ? Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Chip(
                                    avatar: const Icon(Icons.check_circle, size: 18),
                                    label: Text(t('Sticker koleksiyonunda', 'In your sticker collection')),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => showAddStickerDialog(context, initial: sel),
                                    icon: const Icon(Icons.brush_outlined, size: 18),
                                    label: Text(t('Gittiğin şehri boya', 'Paint a city you visited')),
                                  ),
                                ],
                              )
                            : FilledButton.icon(
                                onPressed: () => showAddStickerDialog(context, initial: sel),
                                icon: const Icon(Icons.add_reaction_outlined),
                                label: Text(t('Buradaydım, sticker ekle', 'I was here, add sticker')),
                              ),
                      ),
                      const SizedBox(height: 8),
                      if (_culture[sel.name] != null) ...[
                        _cultureTile(
                          Icons.menu_book,
                          t('Kitap', 'Book'),
                          '${_culture[sel.name]!['book']['title']} — ${_culture[sel.name]!['book']['author']}',
                          '${_culture[sel.name]!['book']['why'] ?? ''}',
                          Uri.parse('https://www.google.com/search?q=${Uri.encodeQueryComponent('${_culture[sel.name]!['book']['title']} ${_culture[sel.name]!['book']['author']} kitap')}'),
                        ),
                        _cultureTile(
                          Icons.music_note,
                          t('Şarkı', 'Song'),
                          '${_culture[sel.name]!['song']['title']} — ${_culture[sel.name]!['song']['artist']}',
                          '${_culture[sel.name]!['song']['why'] ?? ''}',
                          Uri.parse('https://www.youtube.com/results?search_query=${Uri.encodeQueryComponent('${_culture[sel.name]!['song']['title']} ${_culture[sel.name]!['song']['artist']}')}'),
                        ),
                      ] else
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilledButton.tonalIcon(
                            onPressed: _loadingCulture != null ? null : () => _loadCulture(sel),
                            icon: _loadingCulture == sel.name
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.library_music_outlined),
                            label: Text(_loadingCulture == sel.name
                                ? t('Raflara bakıyorum...', 'Browsing the shelves...')
                                : t('Bir kitap, bir şarkı öner', 'Suggest a book and a song')),
                          ),
                        ),
                      if (_cultureError != null)
                        Text(_cultureError!,
                            style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
                      if (_moreError != null) ...[
                        const SizedBox(height: 6),
                        Text(_moreError!,
                            style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
                      ],
                      const SizedBox(height: 10),
                      TextField(
                        controller: _cityInput,
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: t('Aklında başka bir şehir mi var? Yaz', 'Another city in mind? Type it'),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.arrow_forward),
                            onPressed: () {
                              final t = _cityInput.text.trim();
                              if (t.isNotEmpty) _openGuide(sel, t);
                            },
                          ),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onSubmitted: (t) {
                          if (t.trim().isNotEmpty) _openGuide(sel, t.trim());
                        },
                      ),
                    ],
                  ),
                  ),
                  ]),
                ),
                ),
                // Ülkenin Ruhu: içeriği hazır ülkelerde kartın dibine sabit; şehirler üstünde kayar.
                ValueListenableBuilder<Map<String, String>>(
                  valueListenable: soulCountries,
                  builder: (context, soul, _) {
                    final code = soul[sel.name];
                    if (code == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                      child: SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          style: tone == null
                              ? null
                              : FilledButton.styleFrom(backgroundColor: tone.color, foregroundColor: Colors.white),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => CountrySoulPage(code: code, fallbackName: cn(sel.name), fallbackNameTr: sel.name)),
                          ),
                          child: Text(t('Ülkenin ruhunu keşfet', 'Discover the soul of the country')),
                        ),
                      ),
                    );
                  },
                ),
                  ],
                ),
              ),
            ),
            ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            child: TextField(
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search),
                hintText: t('Ülke ara (${kCountries.length} ülke)', 'Search country (${kCountries.length} countries)'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: shown.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = shown[i];
                return ChoiceChip(
                  label: Text(cn(c.name)),
                  selected: sel == c,
                  onSelected: (_) => _select(c),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
      )),
    );
  }
}

// ---------------- PROJEKSİYON ----------------
class _Projected {
  final Offset offset;
  final double z; // >0: küre önünde (görünür)
  const _Projected(this.offset, this.z);
}

class _GlobeProjector {
  final Size size;
  final double lon0;
  final double lat0;
  final double zoom;
  late final double radius;
  late final Offset center;

  _GlobeProjector(this.size, this.lon0, this.lat0, [this.zoom = 1]) {
    radius = math.min(size.width, size.height) * 0.46 * zoom;
    center = Offset(size.width / 2, size.height / 2);
  }

  static double _rad(double d) => d * math.pi / 180;

  _Projected project(double lat, double lon) {
    final phi = _rad(lat);
    final phi0 = _rad(lat0);
    final dl = _rad(lon - lon0);
    final x = math.cos(phi) * math.sin(dl);
    final y = math.cos(phi0) * math.sin(phi) - math.sin(phi0) * math.cos(phi) * math.cos(dl);
    final z = math.sin(phi0) * math.sin(phi) + math.cos(phi0) * math.cos(phi) * math.cos(dl);
    return _Projected(Offset(center.dx + radius * x, center.dy - radius * y), z);
  }

  /// Görünmeyen (arka) noktaları kürenin kenarına yapıştırır.
  Offset projectClamped(double lat, double lon) {
    final p = project(lat, lon);
    if (p.z >= 0) return p.offset;
    final v = p.offset - center;
    final len = v.distance;
    if (len == 0) return center + Offset(radius, 0);
    return center + v / len * radius;
  }
}

// ---------------- GERÇEK HARİTA VERİSİ ----------------
/// Ülkenin en büyük parçası (uzak adalar sayılmaz).
List<double>? _mainRing(List<List<double>>? rings) {
  List<double>? best;
  for (final r in rings ?? const <List<double>>[]) {
    if (best == null || r.length > best.length) best = r;
  }
  return best;
}

final Map<String, List<List<double>>?> _shapeCacheAll = {};

/// Ülkenin sınır şekli (küçük ada ülkelerinde yoktur). Sticker silüetleri de bunu kullanır.
List<List<double>>? countryShape(String name) {
  return _shapeCacheAll.putIfAbsent(name, () {
    final data = kCountryShapes[name];
    return data == null ? null : _parseLines(data, maxStep: 2.5);
  });
}

List<List<double>> _parseLines(String data, {double maxStep = 0}) {
  final out = <List<double>>[];
  for (final ring in data.split('|')) {
    if (ring.isEmpty) continue;
    final flat = <double>[];
    double? pLat, pLon;
    for (final pt in ring.split(';')) {
      final i = pt.indexOf(',');
      final lat = double.parse(pt.substring(0, i));
      final lon = double.parse(pt.substring(i + 1));
      if (maxStep > 0 && pLat != null) {
        // ±180° çizgisini geçen kenarı kısa yoldan birleştir
        var lon2 = lon;
        if (lon2 - pLon! > 180) lon2 -= 360;
        if (lon2 - pLon < -180) lon2 += 360;
        final d = math.max((lat - pLat).abs(), (lon2 - pLon).abs());
        final n = (d / maxStep).ceil();
        for (var k = 1; k < n; k++) {
          final t = k / n;
          flat.add(pLat + (lat - pLat) * t);
          flat.add(pLon + (lon2 - pLon) * t);
        }
      }
      flat.add(lat);
      flat.add(lon);
      pLat = lat;
      pLon = lon;
    }
    out.add(flat);
  }
  return out;
}

final List<List<double>> kLandRings = _parseLines(kLandData, maxStep: 2.5);
final List<List<double>> kBorderLines = _parseLines(kBorderData);

// ---------------- ÇİZİM ----------------
class _GlobePainter extends CustomPainter {
  final double lon0;
  final double lat0;
  final double zoom;
  final Country? selected;
  final List<List<double>>? shape;
  final List<List<List<double>>> visited;
  final List<VisitedRegion> regions;
  final Color marker;
  final Color markerSel;
  final bool background;
  final bool showMarkers;

  /// Seçili ülkenin kendi rengi; yoksa ülke sarıya boyanır.
  final CountryTone? tone;

  /// 0: ülke boyanmamış, 1: renk sınırlarına kadar yayılmış.
  final double spread;
  final Color skyCenter;
  final Color skyEdge;

  _GlobePainter({
    required this.lon0,
    required this.lat0,
    required this.zoom,
    required this.selected,
    required this.shape,
    this.visited = const [],
    this.regions = const [],
    required this.marker,
    required this.markerSel,
    this.background = true,
    this.showMarkers = true,
    this.tone,
    this.spread = 1,
    this.skyCenter = spaceCenter,
    this.skyEdge = spaceEdge,
  });

  static const spaceCenter = Color(0xFF14264D);
  static const spaceEdge = Color(0xFF070D20);

  static const _oceanLight = Color(0xFF3F8FD8);
  static const _oceanMid = Color(0xFF1F5FB0);
  static const _oceanDark = Color(0xFF0B2A5E);
  static const _landLight = Color(0xFF8CCB8A);
  static const _landDark = Color(0xFF4E9A63);

  @override
  void paint(Canvas canvas, Size size) {
    final proj = _GlobeProjector(size, lon0, lat0, zoom);
    final c = proj.center;
    final r = proj.radius;
    final full = Rect.fromLTWH(0, 0, size.width, size.height);
    final disc = Rect.fromCircle(center: c, radius: r);

    if (background) {
      // uzay arka planı
      canvas.drawRect(
        full,
        Paint()
          ..shader = RadialGradient(
            colors: [skyCenter, skyEdge],
          ).createShader(full),
      );
      // sabit yıldızlar
      final rnd = math.Random(7);
      final star = Paint();
      for (var i = 0; i < 70; i++) {
        final o = Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height);
        star.color = Colors.white.withValues(alpha: 0.15 + rnd.nextDouble() * 0.5);
        canvas.drawCircle(o, 0.4 + rnd.nextDouble() * 1.1, star);
      }

    }

    // atmosfer parıltısı
    final halo = Rect.fromCircle(center: c, radius: r * 1.16);
    canvas.drawCircle(
      c,
      r * 1.16,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x00000000), Color(0x00000000), Color(0x664FA8FF), Color(0x004FA8FF)],
          stops: [0.0, 0.84, 0.865, 1.0],
        ).createShader(halo),
    );

    // okyanus
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.45, -0.45),
          radius: 1.25,
          colors: [_oceanLight, _oceanMid, _oceanDark],
          stops: [0.0, 0.5, 1.0],
        ).createShader(disc),
    );

    canvas.save();
    canvas.clipPath(Path()..addOval(disc));

    // ızgara
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    for (var lat = -60; lat <= 60; lat += 30) {
      _strokeFlat(canvas, proj, grid,
          [for (var lon = -180; lon <= 180; lon += 4) ...[lat.toDouble(), lon.toDouble()]]);
    }
    for (var lon = -180; lon < 180; lon += 30) {
      _strokeFlat(canvas, proj, grid,
          [for (var lat = -88; lat <= 88; lat += 4) ...[lat.toDouble(), lon.toDouble()]]);
    }

    // karalar
    final landPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [_landLight, _landDark],
      ).createShader(disc);
    final coast = Paint()
      ..color = const Color(0xFF2F6F47).withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    for (final ring in kLandRings) {
      final path = _clipRing(proj, ring);
      if (path == null) continue;
      canvas.drawPath(path, landPaint);
      canvas.drawPath(path, coast);
    }

    // ülke sınırları
    final border = Paint()
      ..color = Colors.white.withValues(alpha: zoom > 1.6 ? 0.55 : 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    for (final line in kBorderLines) {
      _strokeFlat(canvas, proj, border, line);
    }

    // gidilen ülkeleri renklendir (sticker alınanlar)
    if (visited.isNotEmpty) {
      final vFill = Paint()..color = const Color(0xFF26A69A).withValues(alpha: 0.82);
      final vEdge = Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeJoin = StrokeJoin.round;
      for (final rings in visited) {
        for (final ring in rings) {
          final path = _clipRing(proj, ring);
          if (path == null) continue;
          canvas.drawPath(path, vFill);
          canvas.drawPath(path, vEdge);
        }
      }
    }

    // seçili ülkeyi renklendir
    if (shape != null) {
      final fill = Paint()..color = tone?.color ?? const Color(0xFFFFB300).withValues(alpha: 0.78);
      final edge = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round;
      final path = Path();
      for (final ring in shape!) {
        final part = _clipRing(proj, ring);
        if (part != null) path.addPath(part, Offset.zero);
      }
      // Renk ülkenin işaretinden sınırlarına doğru yayılır.
      canvas.save();
      if (spread < 1) {
        final from = proj.project(selected!.lat, selected!.lon).offset;
        final b = path.getBounds();
        final reach = [b.topLeft, b.topRight, b.bottomLeft, b.bottomRight].map((q) => (q - from).distance).reduce(math.max);
        canvas.clipPath(Path()..addOval(Rect.fromCircle(center: from, radius: reach * spread)));
      }
      canvas.drawPath(path, fill);
      canvas.drawPath(path, edge);
      canvas.restore();
    }

    // gidilen şehirlerin bölgeleri, seçili ülkenin renginin de üstünde
    final regionPaths = <VisitedRegion, Path>{};
    for (final region in regions) {
      final path = Path();
      for (final ring in region.rings) {
        final part = _clipRing(proj, ring);
        if (part != null) path.addPath(part, Offset.zero);
      }
      if (path.getBounds().isEmpty) continue;
      regionPaths[region] = path;
      canvas.drawPath(path, Paint()..color = regionColor);
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = (0.35 + 0.15 * zoom).clamp(0.5, 1.1)
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // ışık: sol üstte parlama, kenarlarda karartma
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.5, -0.5),
          radius: 0.9,
          colors: [Colors.white.withValues(alpha: 0.20), Colors.transparent],
        ).createShader(disc),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.42)],
          stops: const [0.68, 1.0],
        ).createShader(disc),
    );
    canvas.restore();

    // kenar çizgisi
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFF8CC4FF).withValues(alpha: 0.5),
    );

    // ülke işaretleri
    final showAllLabels = zoom >= 2.4;
    // Seçili ülke en son çizilir, adı komşu noktaların altında kalmaz.
    for (final country in [
      if (showMarkers) ...kCountries.where((c) => !identical(c, selected)),
      if (showMarkers && selected != null) selected!,
    ]) {
      final p = proj.project(country.lat, country.lon);
      if (p.z <= 0.05) continue;
      final isSel = identical(country, selected);
      final scale = (0.6 + 0.4 * p.z) * (0.85 + 0.15 * zoom) * (tone != null && !isSel ? 0.6 : 1);
      // Seçili ülkenin şekli görünüyorsa nokta onu örtmez, adı şeklin üstünde durur.
      final main = isSel && shape != null ? _clipRing(proj, _mainRing(shape)!)?.getBounds() : null;
      final showsShape = main != null && main.longestSide >= 9;
      if (isSel && !showsShape) {
        canvas.drawCircle(p.offset, 15 * scale, Paint()..color = markerSel.withValues(alpha: 0.25));
      }
      if (!showsShape) {
        canvas.drawCircle(p.offset, (isSel ? 8.5 : 5.2) * scale, Paint()..color = Colors.white);
        canvas.drawCircle(
          p.offset,
          (isSel ? 6.0 : 3.5) * scale,
          Paint()..color = isSel ? markerSel : marker,
        );
      }
      if (isSel || (showAllLabels && p.z > 0.25)) {
        final tp = TextPainter(
          text: TextSpan(
            text: country.name,
            style: TextStyle(
              fontFamily: kBodyFont,
              color: Colors.white,
              fontSize: isSel ? 13.5 : 10.5,
              fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
              shadows: const [Shadow(blurRadius: 3, color: Colors.black87)],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final pos = showsShape
            ? Offset(p.offset.dx - tp.width / 2, main.top - tp.height - 8)
            : p.offset + Offset(-tp.width / 2, isSel ? -28 : -18);
        if (isSel) {
          final pill = RRect.fromRectAndRadius(
            Rect.fromLTWH(pos.dx - 8, pos.dy - 3, tp.width + 16, tp.height + 6),
            const Radius.circular(12),
          );
          canvas.drawRRect(pill, Paint()..color = Colors.black.withValues(alpha: 0.55));
        }
        tp.paint(canvas, pos);
      }
    }

    // yakınlaşınca boyanan bölgenin üstünde gidilen şehrin adı
    if (!showAllLabels) return;
    regionPaths.forEach((region, path) {
      final b = path.getBounds();
      if ((b.center - c).distance > r * 0.95) return;
      final tp = TextPainter(
        text: TextSpan(
          text: region.label,
          style: const TextStyle(
            fontFamily: kBodyFont,
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            shadows: [Shadow(blurRadius: 4, color: Colors.black)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(b.center.dx - tp.width / 2, b.top - tp.height - 2));
    });
  }

  /// Kara halkasını kürenin görünen yarısına keser. Görünmeyen kısımlar,
  /// kürenin kenarı boyunca bir yayla birleştirilir.
  Path? _clipRing(_GlobeProjector proj, List<double> ring) {
    final n = ring.length ~/ 2;
    if (n < 3) return null;
    final c = proj.center;
    final r = proj.radius;
    final off = List<Offset>.filled(n, Offset.zero);
    final vis = List<bool>.filled(n, false);
    final zs = List<double>.filled(n, 0);
    var anyVis = false;
    var allVis = true;
    for (var i = 0; i < n; i++) {
      final p = proj.project(ring[2 * i], ring[2 * i + 1]);
      off[i] = p.offset;
      zs[i] = p.z;
      vis[i] = p.z >= 0;
      if (vis[i]) {
        anyVis = true;
      } else {
        allVis = false;
      }
    }
    if (!anyVis) return null;

    Offset toLimb(Offset o) {
      final v = o - c;
      final len = v.distance;
      if (len == 0) return c + Offset(r, 0);
      return c + v / len * r;
    }

    Offset cross(int i, int j) {
      final t = zs[i] / (zs[i] - zs[j]);
      return toLimb(Offset.lerp(off[i], off[j], t)!);
    }

    final path = Path();
    if (allVis) {
      path.moveTo(off[0].dx, off[0].dy);
      for (var i = 1; i < n; i++) {
        path.lineTo(off[i].dx, off[i].dy);
      }
      path.close();
      return path;
    }

    var start = -1;
    for (var i = 0; i < n; i++) {
      final prev = (i - 1 + n) % n;
      if (vis[i] && !vis[prev]) {
        start = i;
        break;
      }
    }
    if (start < 0) return null;

    final first = cross((start - 1 + n) % n, start);
    path.moveTo(first.dx, first.dy);
    Offset? exitP;
    for (var k = 0; k < n; k++) {
      final i = (start + k) % n;
      final j = (i + 1) % n;
      if (vis[i]) {
        path.lineTo(off[i].dx, off[i].dy);
        if (!vis[j]) {
          exitP = cross(i, j);
          path.lineTo(exitP.dx, exitP.dy);
        }
      } else if (vis[j] && exitP != null) {
        final ent = cross(i, j);
        final a0 = math.atan2(exitP.dy - c.dy, exitP.dx - c.dx);
        final a1 = math.atan2(ent.dy - c.dy, ent.dx - c.dx);
        var d = a1 - a0;
        while (d > math.pi) {
          d -= 2 * math.pi;
        }
        while (d < -math.pi) {
          d += 2 * math.pi;
        }
        path.arcTo(Rect.fromCircle(center: c, radius: r), a0, d, false);
        path.lineTo(ent.dx, ent.dy);
      }
    }
    path.close();
    return path;
  }

  /// [enlem, boylam, enlem, boylam, ...] düz listesini çizer; arka yüzü atlar.
  void _strokeFlat(Canvas canvas, _GlobeProjector proj, Paint paint, List<double> pts) {
    Path? path;
    for (var i = 0; i < pts.length; i += 2) {
      final q = proj.project(pts[i], pts[i + 1]);
      if (q.z <= 0) {
        if (path != null) canvas.drawPath(path, paint);
        path = null;
        continue;
      }
      if (path == null) {
        path = Path()..moveTo(q.offset.dx, q.offset.dy);
      } else {
        path.lineTo(q.offset.dx, q.offset.dy);
      }
    }
    if (path != null) canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GlobePainter old) =>
      old.lon0 != lon0 || old.lat0 != lat0 || old.zoom != zoom || old.selected != selected || old.skyCenter != skyCenter || old.skyEdge != skyEdge || old.spread != spread || !identical(old.shape, shape) || !identical(old.visited, visited) || !identical(old.regions, regions);
}

// ---------------- KÜÇÜK DÖNEN KÜRE (giriş ekranı için) ----------------
class MiniGlobe extends StatefulWidget {
  const MiniGlobe({super.key, this.size = 180, this.seconds = 50});
  final double size;
  final int seconds;
  @override
  State<MiniGlobe> createState() => _MiniGlobeState();
}

class _MiniGlobeState extends State<MiniGlobe> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: Duration(seconds: widget.seconds))..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          size: Size.square(widget.size),
          painter: _GlobePainter(
            lon0: 20 + _c.value * 360,
            lat0: 20,
            zoom: 1,
            selected: null,
            shape: null,
            marker: Colors.transparent,
            markerSel: Colors.transparent,
            background: false,
            showMarkers: false,
          ),
        ),
      ),
    );
  }
}
