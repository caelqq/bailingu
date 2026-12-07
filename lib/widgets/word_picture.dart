import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';

// ============================================================
// WORD PICTURES  (the dog / cat / horse / house drawings from art.tsx)
// ============================================================
class WordPicture extends StatelessWidget {
  const WordPicture({
    super.key,
    required this.kind,
    required this.label,
    this.width = 175,
    this.height = 148,
    this.photo,
  });
  final String kind;
  final String label;
  final double width;
  final double height;
  final Uint8List? photo; // if set, show this photo instead of the drawing

  static const _f = '#1C274D';
  static const _p = '#FF873A';
  static const _w = '#FFFFFF';
  static const _t = '#07AB98';
  static const _y = '#FFD436';
  static const _s = '#F2EADA';
  static const _k = '#FF998A';

  static String _wrap(String inner) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 180 150">$inner</svg>';

  static const _star =
      '<path fill="$_y" d="m90 12 5 11 12 2-9 8 2 12-10-6-10 6 2-12-9-8 12-2Z"/>';

  static String _house() => _wrap(
    '<g stroke="$_f" stroke-width="5" stroke-linejoin="round">'
    '<path fill="$_p" d="M25 62 90 13 155 62Z"/>'
    '<path fill="$_w" d="M34 62h112v74H34Z"/>'
    '<path fill="$_t" d="M74 92h31v44H74Z"/>'
    '<path fill="$_y" d="M46 79h18v21H46Zm70 0h18v21h-18Z"/>'
    '</g>',
  );

  static String _horse() => _wrap(
    '<g stroke="$_f" stroke-width="4" stroke-linejoin="round">'
    '<path fill="$_p" d="M39 73c-12-31-21-15-26-30 0 27 6 43 24 47"/>'
    '<path fill="$_y" d="M37 71q35-10 71 0l14-32 23 4 15 24q1 19-21 18l-13-9-13 28-8 32H93l-1-32H61l-5 32H43l2-39q-16-4-8-26Z"/>'
    '<path fill="$_f" d="m119 42 3-22 12 19 14-21-1 24-15 8-14 20-8-4Z"/>'
    '<circle fill="$_f" stroke="none" cx="144" cy="57" r="4"/>'
    '<path d="m141 77 10-2"/>'
    '</g>',
  );

  /// An original cat: round head, small triangle ears, simple face, curled tail.
  static String _cat() => _wrap(
    '<g stroke="$_f" stroke-width="4" stroke-linejoin="round" stroke-linecap="round">'
    // curled tail (an outlined tube: navy under, yellow on top)
    '<path fill="none" stroke-width="14" d="M120 118C150 124 162 100 150 86C143 78 131 84 137 93"/>'
    '<path fill="none" stroke="$_y" stroke-width="6" d="M120 118C150 124 162 100 150 86C143 78 131 84 137 93"/>'
    // body, belly, front paws
    '<ellipse fill="$_y" cx="88" cy="106" rx="34" ry="30"/>'
    '<ellipse fill="#FFF1CF" stroke="none" cx="88" cy="113" rx="17" ry="19"/>'
    '<ellipse fill="$_y" cx="75" cy="134" rx="12" ry="7"/>'
    '<ellipse fill="$_y" cx="101" cy="134" rx="12" ry="7"/>'
    // small triangle ears with orange insides
    '<path fill="$_y" d="M52 46 56 14 84 33Z"/>'
    '<path fill="$_y" d="M124 46 120 14 92 33Z"/>'
    '<path fill="$_p" stroke="none" d="M59 38 61 24 72 33Z"/>'
    '<path fill="$_p" stroke="none" d="M117 38 115 24 104 33Z"/>'
    // round head
    '<circle fill="$_y" cx="88" cy="58" r="38"/>'
    // simple face
    '<circle fill="$_f" stroke="none" cx="74" cy="56" r="4.5"/>'
    '<circle fill="$_f" stroke="none" cx="102" cy="56" r="4.5"/>'
    '<circle fill="$_w" stroke="none" cx="75.5" cy="54.5" r="1.6"/>'
    '<circle fill="$_w" stroke="none" cx="103.5" cy="54.5" r="1.6"/>'
    '<ellipse fill="$_k" stroke="none" opacity=".6" cx="65" cy="67" rx="6" ry="4"/>'
    '<ellipse fill="$_k" stroke="none" opacity=".6" cx="111" cy="67" rx="6" ry="4"/>'
    '<path fill="$_k" stroke-width="2.5" d="M84 65h8l-4 5Z"/>'
    '<path fill="none" stroke-width="3" d="M88 70q-5 7-11 3M88 70q5 7 11 3"/>'
    '<path fill="none" stroke-width="2.5" d="M62 62 48 59M62 67 48 70M114 62 128 59M114 67 128 70"/>'
    '</g>',
  );

  static String _pet(bool cat) {
    final tail = cat
        ? 'M118 99q38 10 34-17t-15 1'
        : 'M116 99q37-24 28-39q-9-12-13 6';
    final fur = cat ? _y : _p;
    final ears = cat
        ? '<path fill="$_y" d="m48 59 2-43 29 23m24 0 28-23 3 43"/>'
        : '<path fill="$_p" d="M58 38q-30-8-29 20t23 29l17-43M113 38q29-7 30 20t-22 26l-20-40"/>'
              '<path fill="$_k" stroke="none" d="M45 45q-12 10-7 26l9-2 12-24m72 0q9 10 4 24l-7-2-10-22"/>';
    final whiskers = cat
        ? '<path d="m59 77-18-5m18 12-18 3m81-10 18-5m-18 12 18 3"/>'
        : '';
    return _wrap(
      '<g stroke="$_f" stroke-width="4" stroke-linejoin="round" stroke-linecap="round">'
      '<path fill="$_p" d="$tail"/>'
      '<ellipse fill="$fur" cx="91" cy="99" rx="38" ry="35"/>'
      '<path fill="$_s" d="M77 93q15-7 27 0v38H77Z"/>'
      '<path fill="$fur" d="M49 125q-5 17 20 14l6-10m30-3q-1 17 22 12l-4-12"/>'
      '$ears'
      '<ellipse fill="$fur" cx="90" cy="65" rx="43" ry="34"/>'
      '<ellipse fill="$_w" stroke="none" cx="73" cy="61" rx="12" ry="14"/>'
      '<ellipse fill="$_w" stroke="none" cx="108" cy="61" rx="12" ry="14"/>'
      '<ellipse fill="$_f" stroke="none" cx="76" cy="63" rx="6" ry="9"/>'
      '<ellipse fill="$_f" stroke="none" cx="105" cy="63" rx="6" ry="9"/>'
      '<circle fill="$_w" stroke="none" cx="77" cy="59" r="2.5"/>'
      '<circle fill="$_w" stroke="none" cx="106" cy="59" r="2.5"/>'
      '<ellipse fill="$_s" stroke="none" cx="90" cy="82" rx="23" ry="15"/>'
      '<path fill="$_f" d="m83 77 7 7 7-7Z"/>'
      '<path fill="$_k" d="M79 87q11 18 23 0Z"/>'
      '$whiskers'
      '</g>',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (photo != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Image.memory(
          photo!,
          width: width,
          height: height,
          fit: BoxFit.cover,
        ),
      );
    }
    if (kind == 'house' || kind == 'horse' || kind == 'dog' || kind == 'cat') {
      final svg = kind == 'house'
          ? _house()
          : kind == 'horse'
          ? _horse()
          : kind == 'cat'
          ? _cat()
          : _pet(false);
      return SvgPicture.string(
        svg,
        width: width,
        height: height,
        fit: BoxFit.contain,
      );
    }
    // Any other word: show the word itself with a little star.
    return SizedBox(
      width: width,
      height: height,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 180,
          height: 150,
          child: Stack(
            children: [
              SvgPicture.string(_wrap(_star), width: 180, height: 150),
              Align(
                alignment: const Alignment(0, 0.3),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: display(40),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
