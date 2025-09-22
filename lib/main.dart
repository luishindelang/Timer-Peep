import 'package:flutter/material.dart';
import 'package:peeep/Pages/index.dart';

void main() {
  runApp(
    MaterialApp(
      title: "Appletic",
      theme: ThemeData(
        primarySwatch: Colors.orange,
      ),
      home: const Index(),
    ),
  );
}
