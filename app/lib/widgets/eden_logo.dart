import 'package:eden/theme/eden_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const edenSproutAsset = 'assets/images/eden_sprout.svg';

class EdenSprout extends StatelessWidget {
  const EdenSprout({super.key, this.size = 72, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      edenSproutAsset,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(
        color ?? context.palette.accent,
        BlendMode.srcIn,
      ),
      excludeFromSemantics: true,
    );
  }
}

class EdenWordmark extends StatelessWidget {
  const EdenWordmark({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: 'seven. eden',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: size * 0.04),
            child: Text(
              'seven.',
              style: TextStyle(
                fontFamily: EdenFonts.body,
                fontSize: size * 0.24,
                color: p.accent,
                fontVariations: const [FontVariation('wght', 700)],
                letterSpacing: 0.5,
              ),
            ),
          ),
          Text(
            'eden',
            style: EdenTheme.display(size).copyWith(color: p.foreground),
          ),
        ],
      ),
    );
  }
}
