import 'package:flutter/material.dart';
import 'buildActionInput.dart';
import 'package:geolocator/geolocator.dart';

class CaptureScreen extends StatelessWidget {
  //final Position? location;
  const CaptureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(resizeToAvoidBottomInset: false, body: ActionInputScreen());
  }
}
