import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class BackToTopButton extends StatelessWidget {
  final bool visible;
  final VoidCallback onTap;
  final double top;
  // When set, the pill docks bottom-right above whatever sits at the screen
  // bottom (e.g. the store cart bar) instead of hanging under the pinned
  // header over the first visible product titles.
  final double? bottom;

  static const double _tapInset = Dimensions.paddingSizeExtraSmall;

  const BackToTopButton({super.key, required this.visible, required this.onTap, this.top = 155, this.bottom});

  @override
  Widget build(BuildContext context) {
    final Widget pill = Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeSmall, 0, Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall),
        child: CustomInkWell(
          radius: 99,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeExtraSmall),
            child: Container(
              padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeSmall, Dimensions.paddingSizeExtraSmall, Dimensions.paddingSizeExtraSmall, Dimensions.paddingSizeExtraSmall),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Theme.of(context).cardColor, width: 0.2),
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4))],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('back_to_top'.tr,
                  style: robotoBold.copyWith(color: Theme.of(context).cardColor, fontSize: Dimensions.fontSizeSmall),
                ),
                const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                Icon(Icons.arrow_upward_outlined, size: 16, color: Theme.of(context).cardColor),
              ]),
            ),
          ),
        ),
      ),
    );

    final Widget animated = IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : Offset(0, bottom != null ? 0.6 : -0.6),
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 250),
          child: bottom != null ? pill : Center(child: pill),
        ),
      ),
    );

    if (bottom != null) {
      return Positioned(
        right: Dimensions.paddingSizeDefault,
        bottom: bottom,
        child: animated,
      );
    }
    return Positioned(
      left: 0,
      right: 0,
      top: top - _tapInset,
      child: animated,
    );
  }
}
