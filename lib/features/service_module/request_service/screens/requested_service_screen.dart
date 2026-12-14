import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class RequestedServiceScreen extends StatefulWidget {
  const RequestedServiceScreen({super.key});

  @override
  State<RequestedServiceScreen> createState() => _RequestedServiceScreenState();
}

class _RequestedServiceScreenState extends State<RequestedServiceScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('my_requested_services'.tr), centerTitle: true),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.handyman_outlined, size: 56),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text('no_data_found'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge), textAlign: TextAlign.center),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Text('suggest_new_service'.tr, style: robotoRegular.copyWith(color: Theme.of(context).disabledColor), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
