import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/add-new-plant.dart';

class MyPlants extends StatelessWidget {
  const MyPlants({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'My Plants',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: size.width * 0.06),
            child: FloatingActionButton(
              heroTag: 'add-plant',
              mini: true,
              backgroundColor: Color(0xFFED6653),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(size.width * 0.1),
              ),
              onPressed: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (context) => AddNewPlant()));
              },
              child: Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/plant.png',
                width: size.width * 0.65,
                height: size.height * 0.2,
                fit: BoxFit.contain,
              ),
              Text(
                'You don\'t have any plants \n yet!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'Unbounded-Bold',
                  color: AppColors.mediumGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
