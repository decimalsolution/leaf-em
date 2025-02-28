import 'package:flutter/material.dart';
import 'package:leaf_em/parent-pages/add-new-plant.dart';

class MyPlants extends StatelessWidget {
  const MyPlants({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.green[900],
        // bottom: PreferredSize(
        //   preferredSize: Size.fromHeight(size.height * 0.05),
        //   child: Container(),
        // ),
        title: Text(
          'My Plants',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: size.width * 0.06),
            child: FloatingActionButton(
              heroTag: 'add-plant',
              mini: true,
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'My Plants Test',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),

            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: size.height * 0.01,
                children: [
                  Image.asset(
                    'assets/images/green_plant__56554.jpg',
                    width: size.width * 0.5,
                    height: size.height * 0.2,
                    fit: BoxFit.cover,
                  ),
                  Text(
                    'You don\'t have any plants \n yet!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.green[900],
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
