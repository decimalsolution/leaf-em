import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/forgot-password-flow/create-new-pass.dart';
import 'package:leaf_em/widgets/custom-button.dart';

class ConfirmCodeScreen extends StatefulWidget {
  @override
  _ConfirmCodeScreenState createState() => _ConfirmCodeScreenState();
}

class _ConfirmCodeScreenState extends State<ConfirmCodeScreen> {
  // Create 4 text editing controllers for the input fields
  List<TextEditingController> controllers = List.generate(
    4,
    (index) => TextEditingController(),
  );

  // Create 4 focus nodes to manage focus between fields
  List<FocusNode> focusNodes = List.generate(4, (index) => FocusNode());

  // Track which field is currently focused
  int focusedIndex = -1;

  // For the timer
  int minutes = 1;
  int seconds = 59;
  bool isTimerRunning = true;

  @override
  void initState() {
    super.initState();
    _startTimer();

    // Add listeners to all focus nodes to update focusedIndex
    for (int i = 0; i < focusNodes.length; i++) {
      focusNodes[i].addListener(() {
        if (focusNodes[i].hasFocus) {
          setState(() {
            focusedIndex = i;
          });
        }
      });
    }

    // Set some initial values for demo (matching screenshot)
    // You can remove this in production
    controllers[0].text = "2";
    controllers[1].text = "3";
    controllers[2].text = "3";
    controllers[3].text = "2";

    // Focus the last field by default (matching screenshot)
    Future.delayed(Duration(milliseconds: 100), () {
      FocusScope.of(context).requestFocus(focusNodes[3]);
    });
  }

  @override
  void dispose() {
    // Clean up controllers and focus nodes
    for (int i = 0; i < 4; i++) {
      controllers[i].dispose();
      focusNodes[i].dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(Duration(seconds: 1));
      if (mounted && isTimerRunning) {
        setState(() {
          if (seconds > 0) {
            seconds--;
          } else if (minutes > 0) {
            minutes--;
            seconds = 59;
          } else {
            isTimerRunning = false;
          }
        });
        return isTimerRunning;
      }
      return false;
    });
  }

  void _resetTimer() {
    setState(() {
      minutes = 1;
      seconds = 59;
      isTimerRunning = true;
    });
  }

  // Check if all fields are filled
  bool _isCodeComplete() {
    return controllers.every((controller) => controller.text.isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(size.width * 0.05),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: Colors.green[900],
                    size: size.width * 0.06,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
              SizedBox(height: size.height * 0.05),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Leaf',
                      style: TextStyle(
                        fontFamily: 'Unbounded',
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: Colors.green[900],
                      ),
                    ),
                    WidgetSpan(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.005,
                          vertical: size.height * 0.015,
                        ),
                        child: Text('🍀', style: TextStyle(fontSize: 20)),
                      ),
                    ),
                    TextSpan(
                      text: 'Em',
                      style: TextStyle(
                        fontSize: 40,
                        fontFamily: 'Unbounded',
                        fontWeight: FontWeight.w900,
                        color: AppColors.lightGreen,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: size.height * 0.03),
              Text(
                'Confirm 4 Digit Code',
                style: TextStyle(
                  fontSize: 24,
                  color: AppColors.mediumGreen,
                  fontFamily: 'Unbounded-Medium',
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: size.height * 0.05),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: size.width * 0.02),
                    width: size.width * 0.10,
                    height: size.height * 0.05,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:
                            focusedIndex == index
                                ? Color(0xFFC45632)
                                : Colors.green.shade300,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFFC45632).withOpacity(0.05),
                          blurRadius: 2,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: controllers[index],
                      focusNode: focusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      showCursor: false,
                      decoration: InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 3) {
                          FocusScope.of(
                            context,
                          ).requestFocus(focusNodes[index + 1]);
                        }
                        setState(() {});
                      },
                      onTap: () {
                        if (controllers[index].text.isNotEmpty) {
                          controllers[index]
                              .selection = TextSelection.fromPosition(
                            TextPosition(
                              offset: controllers[index].text.length,
                            ),
                          );
                        }
                      },
                    ),
                  );
                }),
              ),
              SizedBox(height: size.height * 0.03),
              Text(
                'Time Remaining: ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}s',
                style: TextStyle(
                  color:
                      (minutes == 0 && seconds < 10)
                          ? Color(0xFFC45632)
                          : Colors.green,
                ),
              ),
              SizedBox(height: size.height * 0.03),
              CustomButton(
                text: 'VERIFY',
                onPressed: () {
                  if (_isCodeComplete()) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => CreatePasswordScreen(),
                      ),
                    );
                  }
                },
              ),
              SizedBox(height: size.height * 0.03),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Didn\'t receive the code?',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Outfit-Thin',
                    ),
                  ),
                  SizedBox(width: size.width * 0.01),
                  InkWell(
                    onTap: () {
                      _resetTimer();
                      for (var controller in controllers) {
                        controller.clear();
                      }
                      FocusScope.of(context).requestFocus(focusNodes[0]);
                      setState(() {});
                    },
                    child: Text(
                      'Resend a new code',
                      style: TextStyle(
                        color: AppColors.coral,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
