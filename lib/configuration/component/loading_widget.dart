import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class LoadingWideget extends StatefulWidget {
  final double size;
  const LoadingWideget({super.key , this.size = 60});

  @override
  State<LoadingWideget> createState() => _LoadingWidegetState();
}

class _LoadingWidegetState extends State<LoadingWideget> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.size,
      width: widget.size,
      child: Platform.isAndroid? CircularProgressIndicator(color: Colors.blue,): CupertinoActivityIndicator(color: Colors.blue ,),
    );
  }
}