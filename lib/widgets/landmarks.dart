import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';

/// The five places on the map. All art is original, drawn as little SVGs.
enum LandmarkKind { letra, silaba, dula, pulong, sentence }

class LandmarkArt extends StatelessWidget {
  const LandmarkArt({super.key, required this.kind, this.size = 104});
  final LandmarkKind kind;
  final double size;

  static const _f = '#1C274D'; // navy outline
  static const _grass = '#7FC27A';
  static const _cream = '#FFF1CF';
  static const _orange = '#FF873A';
  static const _teal = '#07AB98';
  static const _yellow = '#FFD436';
  static const _wood = '#B9763A';

  static String _wrap(String inner) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120">'
      '<ellipse cx="60" cy="108" rx="40" ry="9" fill="$_grass" stroke="$_f" stroke-width="3.5"/>'
      '<g stroke="$_f" stroke-width="4" stroke-linejoin="round" stroke-linecap="round">'
      '$inner</g></svg>';

  /// Letra: a wooden signpost.
  static final _letra = _wrap(
    '<path fill="$_wood" d="M53 40h14v68H53Z"/>'
    '<rect x="12" y="14" width="96" height="48" rx="14" fill="$_orange"/>'
    '<path fill="none" stroke="#FFFFFF" stroke-opacity=".45" stroke-width="4" d="M26 24h68"/>'
    '<circle cx="22" cy="52" r="2.5" fill="$_f" stroke="none"/>'
    '<circle cx="98" cy="52" r="2.5" fill="$_f" stroke="none"/>',
  );

  /// Silaba: a mushroom house.
  static final _silaba = _wrap(
    '<path fill="$_cream" d="M38 62h44v42a6 6 0 0 1-6 6H44a6 6 0 0 1-6-6Z"/>'
    '<path fill="$_teal" d="M52 110V88a8 8 0 0 1 16 0v22Z"/>'
    '<path fill="$_yellow" d="M10 68C10 30 34 10 60 10s50 20 50 58Z"/>'
    '<circle cx="28" cy="48" r="6" fill="#FFFFFF" stroke-width="3"/>'
    '<circle cx="92" cy="46" r="6" fill="#FFFFFF" stroke-width="3"/>'
    '<circle cx="60" cy="22" r="5" fill="#FFFFFF" stroke-width="3"/>',
  );

  /// Dula: a striped circus tent with a flag.
  static final _dula = _wrap(
    '<path fill="$_teal" d="M14 106V62L60 26l46 36v44Z"/>'
    '<path fill="$_yellow" d="M60 26 40 106h20Zm0 0 20 80H60Z"/>'
    '<path fill="$_f" d="M50 106V86a10 10 0 0 1 20 0v20Z"/>'
    '<path fill="none" d="M60 26V6"/>'
    '<path fill="$_orange" d="M60 6l24 8-24 8Z"/>',
  );

  /// Pulong: a cozy hut.
  static final _pulong = _wrap(
    '<path fill="$_cream" d="M22 58h76v48H22Z"/>'
    '<path fill="$_orange" d="M8 62 60 16l52 46Z"/>'
    '<path fill="$_wood" d="M48 106V80a12 12 0 0 1 24 0v26Z"/>'
    '<rect x="26" y="70" width="16" height="16" rx="3" fill="$_yellow"/>'
    '<rect x="78" y="70" width="16" height="16" rx="3" fill="$_teal"/>',
  );

  /// Sentence: a treehouse with a closed door.
  static final _sentence = _wrap(
    '<path fill="$_wood" d="M50 110V74h20v36Z"/>'
    '<circle cx="60" cy="40" r="30" fill="#2F8F6B"/>'
    '<circle cx="32" cy="54" r="20" fill="#2F8F6B"/>'
    '<circle cx="88" cy="54" r="20" fill="#2F8F6B"/>'
    '<rect x="38" y="50" width="44" height="34" rx="4" fill="$_cream"/>'
    '<path fill="$_orange" d="M32 52 60 30l28 22Z"/>'
    '<rect x="53" y="62" width="14" height="22" rx="2" fill="$_wood"/>',
  );

  @override
  Widget build(BuildContext context) {
    final svg = switch (kind) {
      LandmarkKind.letra => _letra,
      LandmarkKind.silaba => _silaba,
      LandmarkKind.dula => _dula,
      LandmarkKind.pulong => _pulong,
      LandmarkKind.sentence => _sentence,
    };
    // Text drawn over the art (letters, syllable) - SVG text is unreliable.
    final overlay = switch (kind) {
      LandmarkKind.letra => Align(
        alignment: const Alignment(0, -0.5),
        child: Text('Aa', style: display(size * 0.3, height: 1)),
      ),
      LandmarkKind.silaba => Align(
        alignment: const Alignment(0, -0.45),
        child: Text('BA', style: display(size * 0.26, height: 1)),
      ),
      LandmarkKind.pulong => Align(
        alignment: const Alignment(0, -0.95),
        child: Icon(
          Icons.menu_book_rounded,
          size: size * 0.24,
          color: AppColors.foreground,
        ),
      ),
      _ => const SizedBox.shrink(),
    };
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          SvgPicture.string(svg, width: size, height: size),
          Positioned.fill(child: overlay),
        ],
      ),
    );
  }
}
