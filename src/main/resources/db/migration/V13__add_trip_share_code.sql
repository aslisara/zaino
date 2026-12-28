-- Gezinin linkle paylaşılması. Boşsa gezi paylaşılmıyor; sahibi linki kapatınca yeniden boşalır.
ALTER TABLE trips ADD COLUMN share_code VARCHAR(32) UNIQUE;
