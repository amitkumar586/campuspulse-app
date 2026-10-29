import 'package:flutter/material.dart';

class RoundButton extends StatelessWidget {
  final String? title;
  final VoidCallback? onPrress;
  const RoundButton({super.key , this.onPrress , this.title});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap:onPrress ,
      child: Container(child:Center(child: Text(title!),) ,)) ;
  }
}