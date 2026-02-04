import 'dart:async';
import 'package:flutter/material.dart';
void main() {
  runApp(MyApp());
}
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: CounterScreen(),
    );
  }
}
class CounterScreen extends StatefulWidget {
  @override
  _CounterScreenState createState() => _CounterScreenState();
}
class _CounterScreenState extends State<CounterScreen> {
  int count = 0;
  Timer? timer;


  @override
  void initState() {
    super.initState();
    data();

  }


  data(){
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        count++;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Counter')),
      body: Center(child: Column(
        children: [
          Text('Counter: $count'),
          ElevatedButton(onPressed: (){

            timer?.cancel();
          }, child: Text("stop")),

          ElevatedButton(onPressed: (){

            data();
          }, child: Text("start")),
        ],
      )),
    );
  }
}