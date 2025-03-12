import 'package:flutter/material.dart';
import 'package:leaf_em/screens/complete-profile-combine/address-in-cp.dart';
import 'package:leaf_em/screens/complete-profile-combine/birthday-gender.dart';
import 'package:leaf_em/screens/complete-profile-combine/entry-biography.dart';

class ProfileStepper extends StatefulWidget {
  final String userType;

  const ProfileStepper({super.key, required this.userType});

  @override
  _ProfileStepperState createState() => _ProfileStepperState();
}

class _ProfileStepperState extends State<ProfileStepper> {
  int _currentStep = 0;

  List<Widget> getScreens() {
    if (widget.userType == 'Plant Parent') {
      return [
        BirthdayScreen(userType: widget.userType),
        AddresstoCompleteProfile(userType: widget.userType),
      ];
    } else {
      return [
        BirthdayScreen(userType: widget.userType),
        AddresstoCompleteProfile(userType: widget.userType),
        EnteryInst(userType: widget.userType),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> screens = getScreens();

    return Scaffold(
      appBar: AppBar(title: Text("Profile Completion")),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep < screens.length - 1) {
            setState(() {
              _currentStep++;
            });
          } else {
            // Navigate to the next screen after the last step
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => screens[_currentStep]),
            );
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() {
              _currentStep--;
            });
          }
        },
        steps: List.generate(
          screens.length,
          (index) => Step(
            title: Text("Step ${index + 1}"),
            content: screens[index],
            isActive: _currentStep >= index,
          ),
        ),
      ),
    );
  }
}
