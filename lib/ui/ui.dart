import 'dart:async';

import 'package:flutter/material.dart';
import 'package:notes/business/business.dart';
import 'package:notes/models/store.dart';

abstract class UI extends StatefulWidget {
  const UI({super.key});

  void init() {}

  Widget build(BuildContext context);

  void dispose() {}

  @override
  State<UI> createState() => _UIState();
}

class _UIState extends State<UI> {
  StreamSubscription<Business>? storeSubscription;

  @override
  void initState() {
    super.initState();
    storeSubscription = store.onChange.listen((freshState) {
      if (mounted) setState(() {});
    });
    widget.init();
  }

  @override
  Widget build(BuildContext context) {
    return widget.build(context);
  }

  @override
  void dispose() {
    storeSubscription?.cancel();
    widget.dispose();
    super.dispose();
  }
}
