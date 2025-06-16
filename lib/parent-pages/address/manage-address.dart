import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/address/add-address.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/address_service.dart';
import 'package:leaf_em/models/address.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';

class ManageAddress extends StatefulWidget {
  const ManageAddress({super.key});

  @override
  State<ManageAddress> createState() => _ManageAddressState();
}

class _ManageAddressState extends State<ManageAddress> {
  List<Address> addresses = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _fetchAddresses();
  }

  Future<void> _fetchAddresses() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final userState = context.read<UserBloc>().state;
      if (userState is! UserLoaded) {
        setState(() {
          error = 'User not loaded';
          isLoading = false;
        });
        return;
      }
      final fetched = await AddressService().fetchAddresses();
      setState(() {
        addresses =
            fetched.where((a) => a.userId == userState.user.id).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _goToAddAddress({int? editIndex}) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => AddAddressScreen(
              initialAddress:
                  editIndex != null
                      ? {
                        'name': addresses[editIndex].addressName,
                        'address': addresses[editIndex].address ?? '',
                      }
                      : null,
              editIndex: editIndex,
            ),
      ),
    );

    if (result != null && result is Map) {
      setState(() {
        if (editIndex != null) {
          addresses[editIndex] = addresses[editIndex].copyWith(
            addressName: result['name'] as String,
            address: result['address'] as String,
          );
        } else {
          addresses.add(
            Address(
              id: '',
              userId: '',
              addressName: result['name'] as String,
              address: result['address'] as String,
              isPrimary: false,
              label: '',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
        }
      });
    }
  }

  void _deleteAddress(int index) async {
    final screenHeight = MediaQuery.of(context).size.height;
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/plants.png',
                height: screenHeight * 0.18,
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'Delete Address',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.lightGreen,
                  fontFamily: 'Unbounded-Bold',
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'Are you sure you want to delete this address?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.darkGray,
                  fontFamily: 'Outfit',
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(
                      'No',
                      style: TextStyle(
                        color: AppColors.darkGray,
                        fontSize: 16,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.coral,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(
                      'Yes',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (confirm == true) {
      setState(() {
        addresses.removeAt(index);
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
      body:
          isLoading
              ? Center(child: CircularProgressIndicator())
              : error != null
              ? Center(child: Text(error!))
              : Column(
                children: [
                  Expanded(
                    child:
                        addresses.isNotEmpty
                            ? Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.03,
                                vertical: screenHeight * 0.02,
                              ),
                              child: ListView.builder(
                                itemCount: addresses.length,
                                itemBuilder: (context, index) {
                                  final address = addresses[index];
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: screenHeight * 0.02,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              address.addressName,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 18,
                                                fontFamily: 'Outfit-Medium',
                                              ),
                                            ),
                                            Text(
                                              address.address ?? '',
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
                                                      Icons
                                                          .mode_edit_outline_outlined,
                                                      color: AppColors.coral,
                                                    ),
                                                    SizedBox(
                                                      width: screenWidth * 0.03,
                                                    ),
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
                                                    SizedBox(
                                                      width: screenWidth * 0.03,
                                                    ),
                                                    Text('Delete'),
                                                  ],
                                                ),
                                              ),
                                            ];
                                          },
                                          onSelected: (String value) {
                                            if (value == 'edit') {
                                              _goToAddAddress(editIndex: index);
                                            } else if (value == 'delete') {
                                              _deleteAddress(index);
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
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
                      onPressed: () => _goToAddAddress(),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                ],
              ),
    );
  }
}
