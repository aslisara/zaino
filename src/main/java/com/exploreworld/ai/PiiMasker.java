package com.exploreworld.ai;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.math.BigInteger;
import java.util.EnumMap;
import java.util.Locale;
import java.util.Map;
import java.util.function.Predicate;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Kullanıcı metnindeki kişisel verileri yapay zekâya gönderilmeden önce maskeler.
 * Yanlış alarmı azaltmak için TC kimlik no, IBAN ve kart numarası kontrol haneleriyle doğrulanır;
 * doğrulanmayan sayılar olduğu gibi kalır. Loglara yalnızca türler ve sayılar yazılır, değerler asla yazılmaz.
 */
public final class PiiMasker {

    private static final Logger log = LoggerFactory.getLogger(PiiMasker.class);

    public enum Type { EMAIL, IBAN, CARD, TCKN, PHONE }

    private static final Pattern EMAIL =
            Pattern.compile("[\\p{L}\\p{N}._%+-]+@[\\p{L}\\p{N}-]+(?:\\.[\\p{L}\\p{N}-]+)*\\.\\p{L}{2,}");
    private static final Pattern IBAN =
            Pattern.compile("(?i)(?<![\\p{L}\\p{N}])[A-Z]{2}\\d{2}(?:[ ]?[A-Z0-9]{4}){2,7}(?:[ ]?[A-Z0-9]{1,4})?(?![\\p{L}\\p{N}])");
    /** 13-19 hane, aralarında boşluk ya da tire olabilir. */
    private static final Pattern CARD =
            Pattern.compile("(?<![\\p{L}\\p{N}])\\d(?:[ -]?\\d){12,18}(?![\\p{L}\\p{N}])");
    private static final Pattern TCKN = Pattern.compile("(?<![\\p{N}])[1-9]\\d{10}(?![\\p{N}])");
    /** + ile ya da rakamla başlar, boşluk, tire, nokta ve parantez içerebilir; hane sayısı ayrıca kontrol edilir. */
    private static final Pattern PHONE =
            Pattern.compile("(?<![\\p{L}\\p{N}])(?:\\+|\\(?\\d)[\\d ().-]{7,}\\d(?![\\p{L}\\p{N}])");

    private PiiMasker() {
    }

    /** Metindeki kişisel verileri [EMAIL], [IBAN], [CARD], [TCKN], [PHONE] ile değiştirir. */
    public static String mask(String text) {
        if (text == null || text.isBlank()) {
            return text;
        }
        Map<Type, Integer> counts = new EnumMap<>(Type.class);
        String s = text;
        // Sıra önemli: e-posta ve IBAN içindeki rakamlar telefon ya da kart sanılmasın.
        s = replace(s, EMAIL, Type.EMAIL, m -> true, counts);
        s = replace(s, IBAN, Type.IBAN, PiiMasker::validIban, counts);
        s = replace(s, CARD, Type.CARD, PiiMasker::validCard, counts);
        s = replace(s, TCKN, Type.TCKN, PiiMasker::validTckn, counts);
        s = replace(s, PHONE, Type.PHONE, PiiMasker::looksLikePhone, counts);
        if (!counts.isEmpty()) {
            log.info("Yapay zekâya gitmeden önce kişisel veri maskelendi: {}", counts);
        }
        return s;
    }

    private static String replace(String s, Pattern p, Type type, Predicate<String> valid, Map<Type, Integer> counts) {
        Matcher m = p.matcher(s);
        StringBuilder out = new StringBuilder();
        while (m.find()) {
            if (valid.test(m.group())) {
                m.appendReplacement(out, "[" + type + "]");
                counts.merge(type, 1, Integer::sum);
            } else {
                m.appendReplacement(out, Matcher.quoteReplacement(m.group()));
            }
        }
        m.appendTail(out);
        return out.toString();
    }

    private static String digits(String s) {
        return s.replaceAll("\\D", "");
    }

    /** IBAN mod-97 kontrolü (ISO 13616). */
    static boolean validIban(String raw) {
        String iban = raw.replace(" ", "").toUpperCase(Locale.ROOT);
        if (iban.length() < 15 || iban.length() > 34) {
            return false;
        }
        String rearranged = iban.substring(4) + iban.substring(0, 4);
        StringBuilder numeric = new StringBuilder();
        for (char c : rearranged.toCharArray()) {
            if (Character.isDigit(c)) {
                numeric.append(c);
            } else if (c >= 'A' && c <= 'Z') {
                numeric.append(c - 'A' + 10);
            } else {
                return false;
            }
        }
        return new BigInteger(numeric.toString()).mod(BigInteger.valueOf(97)).intValue() == 1;
    }

    /** Kart numarası Luhn kontrolü. */
    static boolean validCard(String raw) {
        String d = digits(raw);
        // "0000 0000 0000 0000" gibi tek haneden oluşan sayılar Luhn'dan geçse de kart değildir.
        if (d.length() < 13 || d.length() > 19 || d.chars().distinct().count() == 1) {
            return false;
        }
        int sum = 0;
        boolean dbl = false;
        for (int i = d.length() - 1; i >= 0; i--) {
            int n = d.charAt(i) - '0';
            if (dbl) {
                n *= 2;
                if (n > 9) {
                    n -= 9;
                }
            }
            sum += n;
            dbl = !dbl;
        }
        return sum % 10 == 0;
    }

    /** TC kimlik numarasının 10. ve 11. kontrol haneleri. */
    static boolean validTckn(String raw) {
        String d = digits(raw);
        if (d.length() != 11 || d.charAt(0) == '0') {
            return false;
        }
        int[] n = d.chars().map(c -> c - '0').toArray();
        int odd = n[0] + n[2] + n[4] + n[6] + n[8];
        int even = n[1] + n[3] + n[5] + n[7];
        int d10 = Math.floorMod(odd * 7 - even, 10);
        int sum10 = 0;
        for (int i = 0; i < 10; i++) {
            sum10 += n[i];
        }
        return n[9] == d10 && n[10] == sum10 % 10;
    }

    /** 10-15 hane telefon sayılır; "2-3 days" ya da "2026" gibi kısa sayılar dokunulmadan kalır. */
    static boolean looksLikePhone(String raw) {
        int len = digits(raw).length();
        return len >= 10 && len <= 15;
    }
}
