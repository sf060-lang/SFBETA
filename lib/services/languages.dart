/// Dil kodları ve Türkçe adları. Yayınlar dili iki harfle (tr), üç harfle
/// (tur) ya da İngilizce adıyla (Turkish) bildirebilir.
const languageNames = <String, String>{
  'tr': 'Türkçe',
  'en': 'İngilizce',
  'de': 'Almanca',
  'fr': 'Fransızca',
  'es': 'İspanyolca',
  'it': 'İtalyanca',
  'nl': 'Felemenkçe',
  'ar': 'Arapça',
  'ru': 'Rusça',
  'az': 'Azerbaycanca',
  'ku': 'Kürtçe',
  'fa': 'Farsça',
  'el': 'Yunanca',
  'bg': 'Bulgarca',
  'ro': 'Rumence',
  'sq': 'Arnavutça',
  'bs': 'Boşnakça',
  'sr': 'Sırpça',
  'hr': 'Hırvatça',
  'mk': 'Makedonca',
  'uk': 'Ukraynaca',
  'pl': 'Lehçe',
  'cs': 'Çekçe',
  'hu': 'Macarca',
  'pt': 'Portekizce',
  'sv': 'İsveççe',
  'da': 'Danca',
  'no': 'Norveççe',
  'fi': 'Fince',
  'he': 'İbranice',
  'hi': 'Hintçe',
  'ja': 'Japonca',
  'ko': 'Korece',
  'zh': 'Çince',
};

const _aliases = <String, String>{
  'tur': 'tr', 'turkish': 'tr', 'türkçe': 'tr', 'turkce': 'tr',
  'eng': 'en', 'english': 'en',
  'ger': 'de', 'deu': 'de', 'german': 'de',
  'fre': 'fr', 'fra': 'fr', 'french': 'fr',
  'spa': 'es', 'spanish': 'es',
  'ita': 'it', 'italian': 'it',
  'dut': 'nl', 'nld': 'nl', 'dutch': 'nl',
  'ara': 'ar', 'arabic': 'ar',
  'rus': 'ru', 'russian': 'ru',
  'aze': 'az', 'azerbaijani': 'az',
  'kur': 'ku', 'kurdish': 'ku',
  'per': 'fa', 'fas': 'fa', 'persian': 'fa',
  'gre': 'el', 'ell': 'el', 'greek': 'el',
  'bul': 'bg', 'bulgarian': 'bg',
  'rum': 'ro', 'ron': 'ro', 'romanian': 'ro',
  'alb': 'sq', 'sqi': 'sq', 'albanian': 'sq',
  'bos': 'bs', 'bosnian': 'bs',
  'srp': 'sr', 'scc': 'sr', 'serbian': 'sr',
  'hrv': 'hr', 'scr': 'hr', 'croatian': 'hr',
  'mac': 'mk', 'mkd': 'mk', 'macedonian': 'mk',
  'ukr': 'uk', 'ukrainian': 'uk',
  'pol': 'pl', 'polish': 'pl',
  'cze': 'cs', 'ces': 'cs', 'czech': 'cs',
  'hun': 'hu', 'hungarian': 'hu',
  'por': 'pt', 'portuguese': 'pt',
  'swe': 'sv', 'swedish': 'sv',
  'dan': 'da', 'danish': 'da',
  'nor': 'no', 'nob': 'no', 'nb': 'no', 'norwegian': 'no',
  'fin': 'fi', 'finnish': 'fi',
  'heb': 'he', 'hebrew': 'he',
  'hin': 'hi', 'hindi': 'hi',
  'jpn': 'ja', 'japanese': 'ja',
  'kor': 'ko', 'korean': 'ko',
  'chi': 'zh', 'zho': 'zh', 'chinese': 'zh',
};

/// Dili iki harfli koda çevirir; tanınmıyorsa null.
String? normalizeLanguage(String? raw) {
  final s = raw?.trim().toLowerCase() ?? '';
  if (s.isEmpty) return null;
  final base = s.split(RegExp('[-_]')).first;
  if (languageNames.containsKey(base)) return base;
  return _aliases[base] ?? _aliases[s];
}

/// Ses ya da altyazı parçasının ekranda görünen adı.
String trackLabel(int number,
    {String? language, String? title, int? channels}) {
  final code = normalizeLanguage(language);
  final lang = code == null ? null : languageNames[code];
  final t = title?.trim() ?? '';
  final parts = [
    if (lang != null) lang,
    if (t.isNotEmpty && t.toLowerCase() != lang?.toLowerCase()) t,
    if (channels != null && channels > 2) '$channels kanal',
  ];
  return lang == null && t.isEmpty
      ? ['$number. parça', ...parts].join(' · ')
      : parts.join(' · ');
}
