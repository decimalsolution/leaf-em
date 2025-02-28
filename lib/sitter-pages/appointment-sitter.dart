import 'package:flutter/material.dart';

class AppointmentSitter extends StatefulWidget {
  const AppointmentSitter({super.key});

  @override
  _AppointmentSitterState createState() => _AppointmentSitterState();
}

class _AppointmentSitterState extends State<AppointmentSitter>
    with TickerProviderStateMixin {
  late TabController _mainTabController;
  late TabController _pastTabController;

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: 4, vsync: this);
    _pastTabController = TabController(length: 5, vsync: this);

    _mainTabController.addListener(() {
      if (!_mainTabController.indexIsChanging &&
          _mainTabController.index == 3) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _pastTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    // final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.green[900],
        title: const Text(
          'My Appointments',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: screenWidth * 0.01),
            child: FloatingActionButton(
              mini: true,
              heroTag: 'add-appointment',
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onPressed: () {},
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
        bottom: TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          controller: _mainTabController,
          indicatorColor: Colors.yellow,
          unselectedLabelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          labelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.yellow,
          ),
          tabs: const [
            Tab(text: 'In Progress'),
            Tab(text: 'Requested'),
            Tab(text: 'Confirmed'),
            Tab(text: 'Past'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _mainTabController,
        children: [
          _buildAppointmentList('In Progress'),
          _buildAppointmentList('Requested'),
          _buildAppointmentList('Confirmed'),
          _buildPastAppointmentsTab(),
        ],
      ),
    );
  }

  Widget _buildPastAppointmentsTab() {
    return Column(
      children: [
        Container(
          color: Colors.transparent,
          child: TabBar(
            controller: _pastTabController,
            labelColor: Colors.red,
            unselectedLabelColor: Colors.grey[700],
            indicatorColor: Colors.red,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: TextStyle(fontSize: 15),
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: const [
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
              Tab(text: 'Missed'),
              Tab(text: 'Refunded'),
              Tab(text: 'Rejected'),
            ],
          ),
        ),

        Expanded(
          child: TabBarView(
            controller: _pastTabController,
            children: [
              _buildPastAppointmentsList('Completed'),
              _buildPastAppointmentsList('Cancelled'),
              _buildPastAppointmentsList('Missed'),
              _buildPastAppointmentsList('Refunded'),
              _buildPastAppointmentsList('Rejected'),
            ],
          ),
        ),
      ],
    );
  }
}

Widget _buildAppointmentList(String status) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/images/plant.png', width: 150, height: 150),
        Text(
          "You don't have any $status \n appointments yet!",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            color: Colors.green[700],
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

Widget _buildPastAppointmentsList(String status) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/images/plant.png', width: 150, height: 150),
        Text(
          "You don't have any $status \n appointments yet!",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            color: Colors.green[700],
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}
