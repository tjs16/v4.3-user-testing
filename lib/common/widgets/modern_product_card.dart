import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/cart_count_view.dart';
import 'package:sixam_mart/common/widgets/custom_favourite_widget.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/not_available_widget.dart';
import 'package:sixam_mart/features/favourite/controllers/favourite_controller.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

/// Grid card (default) or list row. Wishlist sits above add-to-cart in both.
/// The parent must give the grid card a fixed height.
class ModernProductCard extends StatelessWidget {
  final Item item;
  final int index;
  final bool inStore;
  final bool isCampaign;
  final bool isList;
  const ModernProductCard({super.key, required this.item, required this.index,
    this.inStore = false, this.isCampaign = false, this.isList = false});

  void _open(BuildContext context) {
    if (!inStore) {
      final splash = Get.find<SplashController>();
      for (final module in splash.moduleList ?? []) {
        if (module.id == item.moduleId) {
          splash.setModule(module);
          break;
        }
      }
    }
    Get.find<ItemController>().navigateToItemPage(item, context, inStore: inStore, isCampaign: isCampaign);
  }

  @override
  Widget build(BuildContext context) {
    final bool available = DateConverter.isAvailable(item.availableTimeStarts, item.availableTimeEnds);
    final double discount = item.discount ?? 0;

    final Widget heart = Container(
      width: 34, height: 34, alignment: Alignment.center,
      decoration: _floating(context, BoxShape.circle),
      child: GetBuilder<FavouriteController>(builder: (favourite) => CustomFavouriteWidget(
        item: item, isWished: favourite.wishItemIdList.contains(item.id), size: 20,
      )),
    );

    final Widget cart = !available ? const SizedBox(height: 36) : CartCountView(
      item: item, index: index, inStore: inStore,
      addBuilder: (context, isAdding) => Container(
        width: 36, height: 36, alignment: Alignment.center,
        decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: BorderRadius.circular(12)),
        child: isAdding
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Icon(Icons.add, color: Colors.white, size: 22),
      ),
    );

    Widget image(double width) => Stack(fit: StackFit.expand, children: [
      ColoredBox(
        color: Colors.white,
        child: CustomImage(
          image: item.imageFullUrl ?? '', fit: BoxFit.contain,
          cacheWidth: ImageCacheHelper.pixels(context, width),
        ),
      ),
      if (discount > 0) Positioned(top: 8, left: 8, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(20)),
        child: Text(
          item.discountType == 'percent'
              ? '-${discount.toStringAsFixed(discount % 1 == 0 ? 0 : 1)}%'
              : '-${PriceConverter.convertPrice(discount)}',
          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: Colors.white),
        ),
      )),
      if (!available) const NotAvailableWidget(isStore: false),
    ]);

    final Widget details = Column(
      mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(item.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
        if ((item.avgRating ?? 0) > 0) Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.star, size: 14, color: Color(0xFFFFB300)),
          Text(' ${item.avgRating!.toStringAsFixed(1)} (${item.ratingCount ?? 0})',
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall)),
        ]),
        const SizedBox(height: 4),
        Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(PriceConverter.convertPrice(item.price, discount: item.discount, discountType: item.discountType),
            textDirection: TextDirection.ltr,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
          if (discount > 0) Text(PriceConverter.convertPrice(item.price),
            textDirection: TextDirection.ltr,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall,
              color: Theme.of(context).disabledColor, decoration: TextDecoration.lineThrough)),
        ]),
      ],
    );

    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.18)),
          ),
          padding: const EdgeInsets.all(8),
          child: isList
              ? SizedBox(height: 112, child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SizedBox(width: 104, child: ClipRRect(borderRadius: BorderRadius.circular(12), child: image(104))),
                  const SizedBox(width: 12),
                  Expanded(child: details),
                  Column(crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [heart, cart]),
                ]))
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(child: Stack(children: [
                    Positioned.fill(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: image(200))),
                    Positioned(top: 4, right: 4, child: heart),
                    Positioned(bottom: 4, right: 4, child: cart),
                  ])),
                  const SizedBox(height: 8),
                  details,
                ]),
        ),
      ),
    );
  }

  BoxDecoration _floating(BuildContext context, BoxShape shape) => BoxDecoration(
    color: Theme.of(context).cardColor, shape: shape,
    boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 6, offset: Offset(0, 2))],
  );
}
