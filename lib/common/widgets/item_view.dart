import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/common/widgets/not_available_widget.dart';
import 'package:sixam_mart/common/widgets/avg_review_widget.dart';
import 'package:sixam_mart/common/widgets/cart_count_view.dart';
import 'package:sixam_mart/common/widgets/custom_favourite_widget.dart';
import 'package:sixam_mart/features/favourite/controllers/favourite_controller.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/module_model.dart';
import 'package:sixam_mart/common/widgets/card_design/store_card_with_distance.dart';
import 'package:sixam_mart/common/widgets/featured_store_card.dart';
import 'package:sixam_mart/common/widgets/item_shimmer.dart';
import 'package:sixam_mart/common/widgets/item_widget.dart';
import 'package:sixam_mart/common/widgets/no_data_screen.dart';
import 'package:sixam_mart/common/widgets/web_item_widget.dart';
import 'package:sixam_mart/features/home/widgets/web/widgets/store_card_widget.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/store/screens/store_screen.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/common/widgets/modern_product_card.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/helper/module_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/store/domain/models/store_model.dart';

// Shop defaults to grid; Food and Passport & Visa default to list.
// Toggle still works. Safe default is grid if the module is not ready
// (ModuleHelper.getModule() throws when SplashController is not registered).
String _storeGridViewPrefKey() {
  String moduleType = 'default';
  try {
    moduleType = ModuleHelper.getModule()?.moduleType ?? 'default';
  } catch (_) {}
  return '${AppConstants.storeGridView}_$moduleType';
}

// Saved choice (per module) wins; otherwise Shop grid, Food/Passport list by
// module (safe default: grid).
bool _defaultIsGridView() {
  try {
    final bool? saved = Get.find<SharedPreferences>().getBool(_storeGridViewPrefKey());
    if (saved != null) return saved;
  } catch (_) {}
  try {
    return [AppConstants.grocery, AppConstants.ecommerce].contains(ModuleHelper.getModule()?.moduleType);
  } catch (_) {
    return true;
  }
}

class ItemsView extends StatefulWidget {
  final List<Item?>? items;
  final List<Store?>? stores;
  final bool isStore;
  final EdgeInsetsGeometry padding;
  final bool isScrollable;
  final int shimmerLength;
  final String? noDataText;
  final bool isCampaign;
  final bool inStorePage;
  final bool isFeatured;
  final bool? isFoodOrGrocery;
  final double? height;
  const ItemsView({super.key, required this.stores, required this.items, required this.isStore, this.isScrollable = false,
    this.shimmerLength = 20, this.padding = const EdgeInsets.all(16), this.noDataText,
    this.isCampaign = false, this.inStorePage = false, this.isFeatured = false,
    this.isFoodOrGrocery = true, this.height});

  @override
  State<ItemsView> createState() => _ItemsViewState();
}

class _ItemsViewState extends State<ItemsView> {
  late bool _isGridView = _defaultIsGridView(); // Shop grid, Food/Passport list by module (safe default: grid)

  @override
  Widget build(BuildContext context) {
    bool isNull = true;
    int length = 0;
    if(widget.isStore) {
      isNull = widget.stores == null;
      if(!isNull) {
        length = widget.stores!.length;
      }
    }else {
      isNull = widget.items == null;
      if(!isNull) {
        length = widget.items!.length;
      }
    }

    return Column(children: [

      if(!isNull && length > 0 && !ResponsiveHelper.isDesktop(context)) Padding(
        padding: const EdgeInsets.only(right: 16, top: 8, bottom: 4),
        child: Align(
          alignment: Alignment.centerRight,
          child: InkWell(
            onTap: () {
              setState(() => _isGridView = !_isGridView);
              try {
                Get.find<SharedPreferences>().setBool(_storeGridViewPrefKey(), _isGridView);
              } catch (_) {}
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.3)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(_isGridView ? Icons.list : Icons.grid_view, size: 18, color: Theme.of(context).primaryColor),
                const SizedBox(width: 6),
                Text(_isGridView ? 'list_view'.tr : 'grid_view'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
              ]),
            ),
          ),
        ),
      ),

      !isNull ? length > 0 ? GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisSpacing: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeExtremeLarge : _isGridView ? 12 : Dimensions.paddingSizeLarge,
          mainAxisSpacing: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeExtremeLarge : _isGridView ? 12 : widget.stores != null && widget.isStore ? Dimensions.paddingSizeLarge : Dimensions.paddingSizeSmall,
          mainAxisExtent: ResponsiveHelper.isDesktop(context) && widget.isStore ? 220
          : ResponsiveHelper.isMobile(context) ? _isGridView ? 210 : widget.stores != null && widget.isStore ? 215 : 122
          : ResponsiveHelper.isDesktop(context) ? 220 : widget.isStore ? 200 : 122,
          crossAxisCount: ResponsiveHelper.isMobile(context) ? (_isGridView ? 2 : 1) : ResponsiveHelper.isDesktop(context) && widget.stores != null  ? 3 : ResponsiveHelper.isDesktop(context) ? 4 : 3,
        ),
        physics: widget.isScrollable ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics(),
        shrinkWrap: widget.isScrollable ? false : true,
        itemCount: length,
        padding: widget.padding,
        itemBuilder: (context, index) {
          if (!widget.isStore && ResponsiveHelper.isMobile(context) && _isGridView) {
            final Item? _modernItem = widget.items != null && index < widget.items!.length ? widget.items![index] : null;
            if (_modernItem != null) {
              return ModernProductCard(item: _modernItem, index: index, inStore: widget.inStorePage, isCampaign: widget.isCampaign);
            }
            // Null item: fall through to _GridItemCard which handles store/null cases.
          }
          if (!ResponsiveHelper.isDesktop(context) && _isGridView) {
            return _GridItemCard(
              isStore: widget.isStore,
              item: widget.isStore ? null : widget.items![index],
              store: widget.isStore ? widget.stores![index] : null,
              index: index, isCampaign: widget.isCampaign, inStore: widget.inStorePage,
            );
          }
          return widget.stores != null && widget.isStore ?  widget.isFoodOrGrocery! && widget.isStore 
          ?  FeaturedStoreCard(
              data: widget.stores![index]!,
              width: double.infinity,
              imageHeight: 130,
              isQuick: false,
              onTap: () {
                final Store? tappedStore = widget.stores![index];
                if(tappedStore != null) {
                  if(Get.find<SplashController>().moduleList != null) {
                    for(ModuleModel module in Get.find<SplashController>().moduleList!) {
                      if(module.id == tappedStore.moduleId) {
                        Get.find<SplashController>().setModule(module);
                        break;
                      }
                    }
                  }
                  Get.toNamed(
                    RouteHelper.getStoreRoute(id: tappedStore.id, page: 'item', slug: tappedStore.slug ?? ''),
                    arguments: StoreScreen(store: tappedStore, fromModule: false),
                  );
                }
              },
            )
            : StoreCardWithDistance(store: widget.stores![index]!, fromAllStore: true)
            : !ResponsiveHelper.isDesktop(context) ? ItemWidget(
            isStore: widget.isStore, item: widget.isStore ? null : widget.items![index], isFeatured: widget.isFeatured,
            store: widget.isStore ? widget.stores![index] : null, index: index, length: length, isCampaign: widget.isCampaign,
            inStore: widget.inStorePage,
          ) : WebItemWidget(
            isStore: widget.isStore, item: widget.isStore ? null : widget.items![index], isFeatured: widget.isFeatured,
            store: widget.isStore ? widget.stores![index] : null, index: index, length: length, isCampaign: widget.isCampaign,
            inStore: widget.inStorePage,
          );
        },
      ) : NoDataScreen(
        text: widget.noDataText ?? (widget.isStore ? Get.find<SplashController>().configModel!.moduleConfig!.module!.showRestaurantText!
            ? 'no_restaurant_available'.tr : 'no_store_available'.tr : 'no_item_available'.tr),
      ) : GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisSpacing: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeExtremeLarge : widget.stores != null ? Dimensions.paddingSizeLarge : Dimensions.paddingSizeLarge,
          mainAxisSpacing: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeLarge : widget.stores != null ? Dimensions.paddingSizeLarge : Dimensions.paddingSizeSmall,
          mainAxisExtent: ResponsiveHelper.isDesktop(context) && widget.isStore ? 220 : ResponsiveHelper.isMobile(context) ? widget.isStore ? 200 : 110 : widget.isStore ? 200 : 110,
          crossAxisCount: ResponsiveHelper.isMobile(context) ? 1 : ResponsiveHelper.isDesktop(context) ? 3 : 3,
        ),
        physics: widget.isScrollable ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics(),
        shrinkWrap: widget.isScrollable ? false : true,
        itemCount: widget.shimmerLength,
        padding: widget.padding,
        itemBuilder: (context, index) {
          return widget.isStore ? widget.isFoodOrGrocery! ? const StoreCardShimmer()
          : const NewOnShimmerView()
          : ItemShimmer(isEnabled: isNull, isStore: widget.isStore, hasDivider: index != widget.shimmerLength-1);
        },
      ),

      if(!isNull && length > 0) Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 24),
        child: Row(children: [
          const Expanded(child: Divider(height: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('no_more_items'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
          ),
          const Expanded(child: Divider(height: 1)),
        ]),
      ),

    ]);
  }
}

class NewOnShimmerView extends StatelessWidget {
  const NewOnShimmerView({super.key, });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.zero,
      child: Stack(children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          ),
          child: Column(children: [
            Expanded(
              flex: 1,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(Dimensions.radiusDefault), topRight: Radius.circular(Dimensions.radiusDefault)),
                child: Stack(clipBehavior: Clip.none, children: [
                  Container(
                    height: double.infinity, width: double.infinity,
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  ),

                  Positioned(
                    top: Dimensions.paddingSizeDefault, right: Dimensions.paddingSizeDefault,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).cardColor.withValues(alpha: 0.8),
                      ),
                      child: Icon(Icons.favorite_border, color: Theme.of(context).primaryColor, size: 20),
                    ),
                  ),
                ]),
              ),
            ),

            Expanded(
              flex: 1,
              child: Column(children: [
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 95),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        child: Container(
                          height: 5, width: 100,
                          color: Theme.of(context).cardColor,
                        ),
                      ),
                      const SizedBox(height: 2),

                      Row(children: [
                        const Icon(Icons.location_on_outlined, color: Colors.blue, size: 15),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                        Expanded(
                          child: Container(
                            height: 10, width: 100,
                            color: Theme.of(context).cardColor,
                          ),
                        ),
                      ]),
                    ]),
                  ),
                ),

                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Container(
                        height: 10, width: 70,
                        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: Dimensions.paddingSizeSmall),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                        ),
                      ),

                      Container(
                        height: 20, width: 65,
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                        ),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
          ]),
        ),

        Positioned(
          top: 60, left: Dimensions.paddingSizeDefault,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 65, width: 65,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}



/// Vertical grid card for the one-button grid/list toggle.
/// Tight grid: image height 112, outer padding handled by the parent grid (16).
class _GridItemCard extends StatelessWidget {
  final Item? item;
  final Store? store;
  final bool isStore;
  final int index;
  final bool inStore;
  final bool isCampaign;
  const _GridItemCard({required this.item, required this.store, required this.isStore, required this.index,
    this.inStore = false, this.isCampaign = false});

  @override
  Widget build(BuildContext context) {
    final String imageUrl = isStore ? (store?.logoFullUrl ?? '') : (item?.imageFullUrl ?? '');
    final String title = isStore ? (store?.name ?? '') : (item?.name ?? '');
    final double? rating = isStore ? store?.avgRating : item?.avgRating;
    final int? ratingCount = isStore ? store?.ratingCount : item?.ratingCount;
    final bool isAvailable = isStore ? (store?.open == 1 && (store?.active ?? false)) : DateConverter.isAvailable(item?.availableTimeStarts, item?.availableTimeEnds);
    final Item? currentItem = item;
    final double discount = currentItem?.discount ?? 0;
    final bool hasDiscount = !isStore && currentItem != null && discount > 0;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        color: Theme.of(context).cardColor,
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        onTap: () {
          if (isStore) {
            if (store != null) {
              if (Get.find<SplashController>().moduleList != null) {
                for (ModuleModel module in Get.find<SplashController>().moduleList!) {
                  if (module.id == store!.moduleId) { Get.find<SplashController>().setModule(module); break; }
                }
              }
              Get.toNamed(RouteHelper.getStoreRoute(id: store!.id, page: 'item', slug: store?.slug ?? ''),
                arguments: StoreScreen(store: store, fromModule: false));
            }
          } else if (item != null) {
            if (Get.find<SplashController>().moduleList != null) {
              for (ModuleModel module in Get.find<SplashController>().moduleList!) {
                if (module.id == item!.moduleId) { Get.find<SplashController>().setModule(module); break; }
              }
            }
            Get.find<ItemController>().navigateToItemPage(item, context, inStore: inStore, isCampaign: isCampaign);
          }
        },
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(Dimensions.radiusDefault), topRight: Radius.circular(Dimensions.radiusDefault)),
              child: Stack(children: [
                SizedBox(height: 112, width: double.infinity,
                  child: CustomImage(image: imageUrl, fit: BoxFit.cover, placeholder: Images.placeholder)),
                if (hasDiscount) Positioned(top: 6, left: 6,
                  child: _GridDealBadge(text: _gridDiscountBadgeText(currentItem!))),
                if (!isStore && currentItem != null) Positioned(top: 6, right: 6,
                  child: GetBuilder<FavouriteController>(
                    builder: (favouriteController) => Container(
                      width: 24, height: 24, alignment: Alignment.center,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 2))]),
                      child: CustomFavouriteWidget(item: currentItem, isWished: favouriteController.wishItemIdList.contains(currentItem.id), size: 17),
                    ),
                  ),
                ),
                if (!isAvailable) const NotAvailableWidget(isStore: false),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
              const SizedBox(height: 4),
              if (AvgReviewWidget.showRating(rating ?? 0)) ...[
                AvgReviewWidget(avgRating: rating ?? 0, ratingCount: ratingCount ?? 0),
                const SizedBox(height: 6),
              ],
              Row(children: [
                if (!isStore && item?.price != null) Flexible(child: Text(
                  PriceConverter.convertPrice(item!.price, discount: item!.discount, discountType: item!.discountType),
                  textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall))),
                if (hasDiscount && currentItem?.price != null) ...[
                  const SizedBox(width: 4),
                  Flexible(child: Text(
                    PriceConverter.convertPrice(currentItem!.price),
                    textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: Theme.of(context).disabledColor, decoration: TextDecoration.lineThrough))),
                ],
                const Spacer(),
                if (!isStore && isAvailable) CartCountView(item: item!, index: index, inStore: inStore,
                  child: Container(width: 32, height: 32, decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8)),
                    child: Icon(Icons.add, size: 20, color: Theme.of(context).primaryColor))),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

String _gridDiscountBadgeText(Item item) {
  final double discount = item.discount ?? 0;
  if (item.discountType == 'percent') { return '-${discount.toStringAsFixed(discount % 1 == 0 ? 0 : 1)}%'; }
  return '-${PriceConverter.convertPrice(discount)}';
}

class _GridDealBadge extends StatelessWidget {
  final String text;
  const _GridDealBadge({required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: const Color(0xFFFF2020), borderRadius: BorderRadius.circular(99)),
      child: Text(text, textDirection: TextDirection.ltr,
        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: Colors.white)),
    );
  }
}
