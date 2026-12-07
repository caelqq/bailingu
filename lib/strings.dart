// ============================================================
// CHILD-FACING TEXT that was written for the upgrade.
// Keep new Cebuano sentences here so a native speaker can review them
// in one place. Lines marked "REVIEW" are the ones to check first.
// (Older texts still live inside their screens; they move here over time.)
// ============================================================
class S {
  // REVIEW: simple, warm "not ready yet" message for stops we have not built.
  static const notReadyYet = 'Dili pa ni andam. Hulat lang ta!';

  // Map stops
  // REVIEW: tapped a stop that is coming later (Letra, Silaba)
  static const stopSoon = 'Hapit na! Mabuksan kini sa ulahi.';
  // REVIEW: tapped the locked Sentence stop
  static const stopLocked = 'Dili pa ni mabuksan. Padayon sa pagdula!';

  // Games screen, solo mode
  // REVIEW
  static const familyGamesTitle = 'Dula uban sa ginikanan';
  // REVIEW
  static const familyGamesBody =
      'Ang Pag-uban nga Dula ug Uban sa Ginikanan kay para sa ginikanan ug bata.';
  // REVIEW: medium
  static const turnOnFamily = 'I-on ang Uban sa Ginikanan';

  // Game
  // REVIEW: two ways the tarsier praises a finished word
  static const praise1 = 'Maayo kaayo!';
  static const praise2 = 'Nindot gyud!';
  // REVIEW: gentle, never "wrong"
  static const tryAgainGently = 'Hapit na! Sulayi pag-usab.';
  // REVIEW: medium
  static const letsJoin = 'Ihiusa nato!';
  // REVIEW: medium: 'turno' loan
  static const parentTurn = 'Turno sa Ginikanan';
  // REVIEW: was "Turno ni Ana" (a hard-coded name); the real name comes with profiles
  static const childTurn = 'Turno sa Bata';

  // Results
  static const greatJob = 'Maayo kaayo!';
  // REVIEW
  static const newWordsTitle = 'Bag-ong pulong nakolekta!';
  // REVIEW
  static const starsEarned = 'bitoon nadawat';
  // REVIEW: medium: English 'badge'
  static const newBadge = 'Bag-ong pamilya badge!';
  static const keepGoing = 'Padayon!';
  static const playAgain = 'Dula pag-usab';

  // Words (sticker book)
  static const wordsTitle = 'Among Pulong';
  // REVIEW
  static const collected = 'nakolekta';
  // REVIEW: tapped a word that is not collected yet
  static const wordLocked = 'Buhata kini nga pulong sa dula aron makolekta!';
  // REVIEW: "N more words are waiting"
  static const moreWordsWaiting = 'pa ka pulong ang naghulat';
  static const myWords = 'Akong mga pulong';
  // REVIEW
  static const addFirstWord = 'Idugang ang imong unang pulong';
  // REVIEW: medium: mixes English i-record
  static const addWordBody = 'Isulat ang pulong, i-record ang imong tingog, ug pagdugang og litrato.';
  // REVIEW: medium
  static const addWord = 'Dugang pulong';

  // Progress
  // REVIEW: medium: Spanish loan
  static const progressTitle = 'Progreso';
  // REVIEW
  static const streakDays = 'ka adlaw nga sunod-sunod';
  // REVIEW
  static const streakStart = 'Dula karon aron magsugod og streak!';
  // REVIEW
  static const weekGames = 'Dula karong semana';
  // REVIEW
  static const weekEmpty = 'Wala pay dula karong semana. Sugdi na!';
  // REVIEW
  static const strongSyllables = 'Kusgan nga silaba';
  // REVIEW
  static const strongEmpty = 'Magdula pa aron makita ang kusgan nga silaba.';
  static const hardSyllables = 'Lisod nga silaba';
  static const hardEmpty = 'Wala pay lisod nga silaba. Maayo kaayo!';
  // REVIEW: sticker names
  static const sticker1 = 'Unang Bitoon';
  static const sticker2 = 'Magdudula';
  static const sticker3 = 'Kampyon';

  // REVIEW: shown if something unexpected goes wrong. Never show raw errors.
  static const oops = 'Naay gamay nga problema. Sulayi pag-usab.';
  // REVIEW
  static const pageMissing = 'Wala makit-i ang panid nga imong gipangita.';
  static const goHome = 'Balik sa agi';
  static const tryAgain = 'Sulayi pag-usab';

  // Accessibility labels (read aloud by screen readers).
  static const back = 'Balik';
  static const close = 'Isira';
  static const hint = 'Tabang';
  static const playSound = 'Paminawa ang tingog';
  // REVIEW: medium: 'tangtang'
  static const removeWord = 'Tangtanga ang pulong';
  static const removePhoto = 'Tangtanga ang litrato';
  static const home = 'Agi';
}
