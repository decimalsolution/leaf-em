class ContentFilter {
  // Basic list of profanities to censor. This should be expanded or replaced
  // with a more comprehensive dataset in production.
  static final List<String> _curseWords = [
    "fuck",
    "shit",
    "cunt",
    "bitch",
    "asshole",
    "dick",
    "pussy",
    "bastard",
    "motherfucker",
    "cock",
    "damn",
    "hell",
    "nigger",
    "faggot",
    "spic",
    "chink",
    "slut",
    "whore",
    "cum",
    "jizz",
    "rape",
    "pedophile",
    "nazis",
    "hitler",
    "ass",
    "arse",
    "bollocks",
    "bugger",
    "bullshit",
    "choad",
    "chode",
    "clit",
    "cocksucker",
    "coon",
    "crap",
    "cuntface",
    "dildo",
    "dink",
    "douchebag",
    "dyke",
    "fag",
    "fanny",
    "fart",
    "fellate",
    "felching",
    "foreskin",
    "fucker",
    "fuckwit",
    "gook",
    "gypsy",
    "hells",
    "hickey",
    "homo",
    "hump",
    "incest",
    "jap",
    "jerk",
    "jizzed",
    "kike",
    "muff",
    "mullato",
    "negro",
    "niglet",
    "nigglet",
    "nignog",
    "paki",
    "penis",
    "prick",
    "pussyface",
    "queef",
    "raghead",
    "retard",
    "rumpleforeskin",
    "sambo",
    "scrotum",
    "shag",
    "shemale",
    "shitass",
    "shiteater",
    "shitface",
    "shithole",
    "shitter",
    "shitty",
    "skank",
    "sleeve",
    "slutbag",
    "smegma",
    "snatch",
    "sodomite",
    "spearchucker",
    "spunk",
    "squirter",
    "strapon",
    "suckdick",
    "sucker",
    "suckme",
    "tarbaby",
    "testicle",
    "tits",
    "titwank",
    "turd",
    "twat",
    "twatwaffle",
    "ugly bastard",
    "vajina",
    "vibrator",
    "wang",
    "wank",
    "wanker",
    "wetback",
    "whacko",
    "wham",
    "whammy",
    "whish",
    "whorebag",
    "whoreface",
    "whorehouse",
    "wigger",
    "willy",
    "wog",
    "wop",
    "wuss",
    "xerox",
    "yid",
    "yippie",
    "zipperhead",
  ];

  // Regular expression that matches most e-mail address formats.
  static final RegExp _emailRegex = RegExp(
    r'\b[\w.%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}\b',
    caseSensitive: false,
  );

  // Regular expression that attempts to capture common international and US
  // phone number patterns (with optional country code, separators, etc.).
  static final RegExp _phoneRegex = RegExp(
    r'\b(?:\+?\d{1,3}[-.\s]?)?(?:\(?\d{3}\)?[-.\s]?)?\d{3}[-.\s]?\d{4}\b',
  );

  // Simple in-memory cache to avoid recomputing filters for the same string.
  static final Map<String, String> _cache = {};

  /// Returns [input] with profanity, e-mails and phone numbers censored.
  static String filter(String input) {
    // Fast path – if we have already filtered this message, return the cached
    // version. This drastically reduces CPU work during list rebuilds.
    final cached = _cache[input];
    if (cached != null) return cached;

    String output = input;

    // Censor curse words. Preserve the first character so the reader can infer
    // which word it was without displaying the full profanity.
    for (final word in _curseWords) {
      final pattern = RegExp(
        '\\b' + RegExp.escape(word) + '\\b',
        caseSensitive: false,
      );
      output = output.replaceAllMapped(pattern, (match) {
        final matchedWord = match.group(0)!;
        return matchedWord[0] + '*' * (matchedWord.length - 1);
      });
    }

    // Censor e-mail addresses.
    output = output.replaceAllMapped(_emailRegex, (_) => '[hidden email]');

    // Censor phone numbers.
    output = output.replaceAllMapped(_phoneRegex, (_) => '[hidden phone]');

    // Store in cache.
    _cache[input] = output;

    return output;
  }
}
