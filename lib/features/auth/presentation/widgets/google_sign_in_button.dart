import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    super.key,
  });

  final VoidCallback onPressed;
  final bool isLoading;
  final bool enabled;

  static const _logoAsset = 'assets/images/auth/google_g.svg';

  @override
  Widget build(BuildContext context) {
    final canPress = enabled && !isLoading;
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: Material(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(23),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: canPress ? onPressed : null,
          splashColor: const Color(0x14000000),
          highlightColor: const Color(0x0A000000),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 160),
            opacity: canPress || isLoading ? 1 : .55,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 15,
                  child: SvgPicture.asset(
                    _logoAsset,
                    width: 20,
                    height: 20,
                    semanticsLabel: 'Google',
                  ),
                ),
                if (isLoading)
                  const SizedBox.square(
                    dimension: 19,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF4285F4),
                    ),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 52),
                    child: Text(
                      'Tiếp tục với Google',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF1F1F1F),
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
