# Cebuano (Bisaya) review: Bailingu

For a native Cebuano speaker to check. I did **not** invent new wording. Anything uncertain is kept as it is and marked `// REVIEW:` in the code.
Confidence: **high** = I am confident it is standard Cebuano. **medium** = probably fine, but it is a loan word, mixes English, or sounds unnatural. **low** = may not be Cebuano (or is English), please check.

## Changed (instructor's corrections)

| Old | New | Where |
|---|---|---|
| Bata mag-inusara | **Ang bata ra usa** | `lib/screens/home_screen.dart` (mode switch), comment in `lib/widgets/pills.dart` |
| Atong panaw | **Atong ka-agi** | `lib/screens/home_screen.dart` (title and header comment) |
| Panaw | **Agi** | `lib/widgets/nav.dart` (Home tab), `lib/strings.dart` (`home`) |
| Balik sa panaw | **Balik sa agi** | `lib/strings.dart` (`goHome`) |
| Pangitaa ang Tingog | **Pangitaa ang Tingog** | `lib/screens/games_screen.dart` |
| Unsa ang tunog sa iro? | **Unsa ang tingog sa iro?** | `lib/screens/results_screen.dart` |
| Hagit sa Ginikanan | **Uban sa Ginikanan** | `lib/screens/games_screen.dart`, `lib/strings.dart` (`familyGamesBody`) |
| Ang ginikanan ang mohagit | **Ang ginikanan ang mouban** | `lib/screens/games_screen.dart` |
| Panag-unay nga Dula | **Pag-uban nga Dula** | `lib/screens/games_screen.dart`, `lib/strings.dart` (`familyGamesBody`) |
| Panag-unay karong semana | **Pag-uban karong semana** | `lib/screens/progress_screen.dart` |

## Please check first (low confidence)

| # | Text | File | English meaning | Question |
|---|---|---|---|---|
| 1 | Magpulipuli ta og turno | `lib/screens/game_screen.dart` (2 places) | Let's take turns | Is "magpulipuli" Cebuano? |
| 2 | Sentence | `lib/screens/home_screen.dart` (map stop) | Sentence (locked map stop) | Left in English. Is there a Cebuano word the team prefers? |
| 3 | (optional) | `lib/screens/add_word_screen.dart` | optional | Left in English. |
| 4 | Uban sa Ginikanan (card title) | `lib/screens/games_screen.dart` | Parent's Challenge card | After the instructor's change this title is the same as the "Uban sa Ginikanan" ribbon above it and the mode switch. Is that what the instructor wants? |

## Questions about the word list (not changed, audio already recorded)

`kWords` (`lib/models/word.dart`) plus the audio clips are **not** renamed or respelled. I believe all of these are standard Cebuano. The only question for the speaker: are the syllable splits what a Cebuano teacher would teach? (`i-sda`, `man-gga`, `ad-law`, `sa-ging`, `ma-nok`.)

| Word | Meaning | Confidence |
|---|---|---|
| iro | dog | high |
| iring | cat | high |
| kabayo | horse | high |
| balay | house | high |
| lola / lolo | grandmother / grandfather | high |
| manok | chicken | high |
| baka | cow | high |
| isda | fish | high |
| saging | banana | high |
| bulak | flower | high |
| tubig | water | high |
| gatas | milk | high |
| mangga | mango | high |
| adlaw | sun / day | high |
| buwan (demo word only) | moon / month | high |

## All user-facing Cebuano text

Medium and low rows have a `// REVIEW:` marker in the code.

### Navigation, home, games

| File | Current text | English | Confidence |
|---|---|---|---|
| nav.dart | Agi | Home | per instructor |
| nav.dart | Dula | Play | high |
| nav.dart | Pulong | Words | high |
| nav.dart | Progreso | Progress | medium (Spanish loan) |
| home_screen.dart | Maayong adlaw! | Good day! | high |
| home_screen.dart | Atong ka-agi | Our path/way (instructor's wording) | per instructor |
| home_screen.dart | Ang bata ra usa | Child alone (instructor's wording) | per instructor |
| home_screen.dart / pills.dart | Uban sa Ginikanan | With a parent | high |
| home_screen.dart | Letra / Silaba / Dula / Pulong | Letter / Syllable / Play / Words (map stops) | high |
| home_screen.dart | Sentence | Sentence | low (English) |
| layout.dart | Basahon nato, hiusa nato! | Let's read, let's join together | medium (already REVIEW) |
| layout.dart | Tanan datos naa ra sa device. | All data stays on the device. | medium (English "device") |
| layout.dart | Balik | Back | high |
| layout.dart | Naghulat... | Waiting... | high |
| mascot.dart | Tarsier, ang higala sa Bailingu | Tarsier, the friend of Bailingu | high |
| games_screen.dart | Pili og dula | Choose a game | high |
| games_screen.dart | Unsa atong dulaon? | What shall we play? | high |
| games_screen.dart | Buhat og Pulong | Make a Word | high |
| games_screen.dart | Ihiusa ang mga silaba | Join the syllables | medium |
| games_screen.dart | Pangitaa ang Tingog | Find the Sound | per instructor |
| games_screen.dart | Paminaw ug pilia | Listen and choose | high |
| games_screen.dart | Pag-uban nga Dula | Together game | per instructor |
| games_screen.dart | Ikaw ug ako, mag-uban ta! | You and me, together! | high |
| games_screen.dart | Uban sa Ginikanan | Parent's Challenge | per instructor |
| games_screen.dart | Ang ginikanan ang mouban | The parent joins in | per instructor |

### Game and results

| File | Current text | English | Confidence |
|---|---|---|---|
| game_screen.dart | Padayon! | Keep going! | high |
| game_screen.dart | Pulong 1 sa 5 | Word 1 of 5 | high |
| game_screen.dart | Duha / Litrato / Tingog | Both / Picture / Sound | high |
| game_screen.dart | Tabang sa Ginikanan | Parent help | high |
| game_screen.dart | Tabang | Help | high |
| game_screen.dart | Imong tingog | Your voice | high |
| game_screen.dart | Basaha kini | Read this | high |
| game_screen.dart | Magpulipuli ta og turno | Let's take turns | low |
| strings.dart | Maayo kaayo! / Nindot gyud! | Very good! / Really nice! | high |
| strings.dart | Hapit na! Sulayi pag-usab. | Almost! Try again. | high |
| strings.dart | Ihiusa nato! | Let's join them! | medium |
| strings.dart | Turno sa Ginikanan / Turno sa Bata | Parent's turn / Child's turn | medium (loan "turno") |
| strings.dart | Bag-ong pulong nakolekta! | New words collected! | medium |
| strings.dart | bitoon nadawat | stars received | medium |
| strings.dart | Bag-ong pamilya badge! | New family badge! | medium (English "badge") |
| strings.dart | Padayon! / Dula pag-usab | Keep going! / Play again | high |
| results_screen.dart | Pamilya Stars: N | Family Stars | medium (English "Stars") |
| results_screen.dart | Atong estoryahan | Let's talk about it | high |
| results_screen.dart | Asa nimo nakita ang X? | Where did you see X? | high |
| results_screen.dart | Unsa ang tingog sa iro? | What sound does a dog make? | per instructor |
| results_screen.dart | Unsa imong nahibaloan bahin sa X? | What did you learn about X? | high |

### Words, add word

| File | Current text | English | Confidence |
|---|---|---|---|
| strings.dart | Among Pulong | Our Words | high |
| strings.dart | nakolekta | collected | medium (loan) |
| strings.dart | Buhata kini nga pulong sa dula aron makolekta! | Make this word in the game to collect it! | medium |
| strings.dart | pa ka pulong ang naghulat | more words are waiting | medium |
| strings.dart | Akong mga pulong | My words | high |
| strings.dart | Idugang ang imong unang pulong | Add your first word | high |
| strings.dart | Isulat ang pulong, i-record ang imong tingog, ug pagdugang og litrato. | Write the word, record your voice, and add a photo. | medium (English "record") |
| strings.dart | Dugang pulong | Add word | medium |
| words_screen.dart | Hangtod 5 ra ka bag-ong pulong. Papasa una ang usa. | Up to 5 new words only. Delete one first. | medium ("papasa") |
| words_screen.dart | Natangtang ang "X" | "X" was removed | high |
| words_screen.dart | I-undo | Undo | medium (English) |
| words_screen.dart | Wala pa'y tingog kini nga pulong | This word has no voice yet | medium |
| add_word_screen.dart | Bag-ong Pulong | New Word | high |
| add_word_screen.dart | Puno na: 5 sa 5 / Nahabilin: N sa 5 | Full / Remaining | high |
| add_word_screen.dart | Atong pulong / Mga silaba / Imong tingog / Litrato | Our word / Syllables / Your voice / Photo | high |
| add_word_screen.dart | Pananglitan: iring | For example: iring | high |
| add_word_screen.dart | Makita dinhi ang mga silaba | The syllables appear here | high |
| add_word_screen.dart | Usba ang mga silaba | Edit the syllables | high |
| add_word_screen.dart | Usba kung dili husto. Gamita ang space o dash (-) sa taliwala sa silaba. 2 hangtod 4 ra. | Edit if wrong. Use a space or dash between syllables. 2 to 4 only. | high |
| add_word_screen.dart | I-save | Save | medium (English) |
| add_word_screen.dart | Wala ma-save ang recording. | The recording was not saved. | medium |
| add_word_screen.dart | Dili ma-access ang mikropono. I-allow ang mic sa browser. | Cannot access the microphone. Allow the mic in the browser. | medium |
| add_word_screen.dart | Pilia ang litrato nga ubos sa 3 MB. | Choose a photo under 3 MB. | high |
| add_word_screen.dart | Dili ma-abli ang litrato. | The photo cannot be opened. | medium |
| add_word_screen.dart | Puno na ang 5 ka bag-ong pulong. Papasa una ang usa. | The 5 new words are full. Delete one first. | medium ("papasa") |
| add_word_screen.dart | Hunonga una ang recording. | Stop the recording first. | high |
| add_word_screen.dart | Isulat una ang pulong ug ang mga silaba. | Write the word and syllables first. | high |
| add_word_screen.dart | Ihiusa ang mga silaba aron mahimong imong pulong. | Join the syllables to make your word. | medium |
| add_word_screen.dart | Kinahanglan 2 hangtod 4 ka silaba. | Needs 2 to 4 syllables. | high |
| add_word_screen.dart | Naa na ni nga pulong. | This word already exists. | high |
| add_word_screen.dart | Nag-record... i-tap pag-usab aron mohunong | Recording... tap again to stop | medium |
| add_word_screen.dart | Na-record na! I-tap ang mic aron usbon. | Recorded! Tap the mic to change. | medium |
| add_word_screen.dart | I-tap ang mic aron i-record ang imong tingog | Tap the mic to record your voice | medium |
| add_word_screen.dart | Hunonga ang recording / I-record | Stop the recording / Record | high / medium |
| add_word_screen.dart | Paminawa | Listen | high |
| add_word_screen.dart | Pagdugang og litrato / Usba ang litrato | Add a photo / Change the photo | high |
| add_word_screen.dart | (optional) | (optional) | low (English) |

### Progress, stickers, messages, labels

| File | Current text | English | Confidence |
|---|---|---|---|
| progress_screen.dart | Lun Mar Miy Huw Biy Sab Dom | Mon-Sun | high |
| progress_screen.dart | Dashboard sa Ginikanan | Parent Dashboard | medium (English "Dashboard") |
| progress_screen.dart | Mga Bitoon / Pulong nakolekta / Pulong nabuhat | Stars / Words collected / Words made | high |
| progress_screen.dart | Pag-uban karong semana | Together this week | per instructor |
| progress_screen.dart | Pamilya Stars · N | Family Stars | medium (English "Stars") |
| progress_screen.dart | Dula matag adlaw: ... | Games each day | high |
| strings.dart | Progreso | Progress | medium |
| strings.dart | ka adlaw nga sunod-sunod | days in a row | medium |
| strings.dart | Dula karon aron magsugod og streak! | Play now to start a streak! | medium (English "streak") |
| strings.dart | Dula karong semana / Wala pay dula karong semana. Sugdi na! | Games this week / No games yet this week. Start now! | medium / high |
| strings.dart | Kusgan nga silaba / Lisod nga silaba | Strong syllables / Hard syllables | high |
| strings.dart | Magdula pa aron makita ang kusgan nga silaba. | Play more to see strong syllables. | high |
| strings.dart | Wala pay lisod nga silaba. Maayo kaayo! | No hard syllables yet. Very good! | high |
| strings.dart | Unang Bitoon / Magdudula / Kampyon | First Star / Player / Champion | high / medium / medium |
| strings.dart | Dili pa ni andam. Hulat lang ta! | Not ready yet. Let's wait! | medium |
| strings.dart | Hapit na! Mabuksan kini sa ulahi. | Almost! This opens later. | medium |
| strings.dart | Dili pa ni mabuksan. Padayon sa pagdula! | Not open yet. Keep playing! | medium |
| strings.dart | Dula uban sa ginikanan | Play with a parent | high |
| strings.dart | Ang Pag-uban nga Dula ug Uban sa Ginikanan kay para sa ginikanan ug bata. | The Together Game and Parent's Challenge are for parent and child. | per instructor |
| strings.dart | I-on ang Uban sa Ginikanan | Turn on With a Parent | medium |
| strings.dart | Naay gamay nga problema. Sulayi pag-usab. | There is a small problem. Try again. | high |
| strings.dart | Wala makit-i ang panid nga imong gipangita. | The page you are looking for was not found. | medium |
| strings.dart | Balik sa agi | Back home | per instructor |
| strings.dart | Sulayi pag-usab | Try again | high |
| strings.dart | Balik / Isira / Tabang | Back / Close / Help | high |
| strings.dart | Paminawa ang tingog | Listen to the sound | high |
| strings.dart | Tangtanga ang pulong / Tangtanga ang litrato | Remove the word / photo | medium |
| strings.dart | Agi | Home | per instructor |
