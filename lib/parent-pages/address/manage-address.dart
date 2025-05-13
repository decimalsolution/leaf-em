import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/address/add-address.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class ManageAddress extends StatefulWidget {
  @override
  State<ManageAddress> createState() => _ManageAddressState();
}

class _ManageAddressState extends State<ManageAddress> {
  bool hasAddress = false;
  String addressName = '';
  String addressDetails = '';

  void deleteAddress() {
    setState(() {
      hasAddress = false;
    });
  }

  Future<void> _goToAddAddress() async {
    final result = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => AddAddressScreen()));

    if (result != null && result is Map) {
      setState(() {
        hasAddress = true;
        addressName = result['name'];
        addressDetails = result['address'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        titleSpacing: screenWidth * -0.03,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppColors.darkGreen,
        title: const Text(
          'Manage Address',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child:
                hasAddress
                    ? Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.03,
                        vertical: screenHeight * 0.02,
                      ),
                      child: ListView(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    addressName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                  Text(
                                    addressDetails,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit',
                                    ),
                                  ),
                                ],
                              ),
                              PopupMenuButton<String>(
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Colors.black,
                                ),
                                color: Colors.white,
                                itemBuilder: (BuildContext context) {
                                  return [
                                    PopupMenuItem<String>(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.mode_edit_outline_outlined,
                                            color: AppColors.coral,
                                          ),
                                          SizedBox(width: screenWidth * 0.03),
                                          Text('Edit'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem<String>(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete_outline,
                                            color: AppColors.coral,
                                          ),
                                          SizedBox(width: screenWidth * 0.03),
                                          Text('Delete'),
                                        ],
                                      ),
                                    ),
                                  ];
                                },
                                onSelected: (String value) {
                                  if (value == 'edit') {
                                    _goToAddAddress();
                                  } else if (value == 'delete') {
                                    deleteAddress();
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                    : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/plants.png',
                          width: screenWidth * 0.9,
                          height: screenHeight * 0.3,
                        ),
                        Text(
                          "You haven't added an \n address yet",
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
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: CustomButton(
              text: '+ Add New Address',
              onPressed: _goToAddAddress,
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
        ],
      ),
    );
  }
}
