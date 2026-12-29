package xxxrng.vizuals;

import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Finds a price in a visible tooltip line, e.g. "Цена: $1,000,000". Returns -1 if there is none. */
final class PriceParser {
    private static final Pattern PRICE = Pattern.compile(
            "(?:ціна|цена|вартість|стоимость|price)[^\\d]*(\\d[\\d\\s\\u00a0\\u202f.,']*)",
            Pattern.CASE_INSENSITIVE | Pattern.UNICODE_CASE);

    private PriceParser() {}

    static double parse(String line) {
        Matcher m = PRICE.matcher(line);
        if (!m.find()) return -1;
        String n = m.group(1).replaceAll("[\\s\\u00a0\\u202f']", "").replaceAll("[.,]+$", "");
        // One or two digits after the last separator are decimals; otherwise it groups thousands.
        String decimals = "";
        int sep = Math.max(n.lastIndexOf('.'), n.lastIndexOf(','));
        if (sep >= 0 && n.length() - sep - 1 <= 2) {
            decimals = "." + n.substring(sep + 1);
            n = n.substring(0, sep);
        }
        double value = Double.parseDouble(n.replaceAll("[.,]", "") + decimals);
        String tail = line.substring(m.end()).toLowerCase(Locale.ROOT);
        if (tail.matches("^[kк](?!\\p{L}).*")) value *= 1_000;
        else if (tail.matches("^[mм](?!\\p{L}).*")) value *= 1_000_000;
        return value;
    }
}
