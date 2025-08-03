import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'dart:math';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:payvault/controller/visa_controller.dart';
import 'package:shimmer/shimmer.dart';

class VisaCardScreen extends StatefulWidget {
  const VisaCardScreen({super.key});

  @override
  State<VisaCardScreen> createState() => _VisaCardScreenState();
}

class _VisaCardScreenState extends State<VisaCardScreen>
    with TickerProviderStateMixin {
  final controller = Get.put(VisaCardController());
  late AnimationController rotateController;
  late Animation<Offset> slideAnimation;
  late AnimationController slideController;
  bool showShimmer = false;
  final controller2 = Get.put(VisaCardController()); // ✅ Inject controller
  final SubmitButtonController buttonController = Get.put(
    SubmitButtonController(),
  );

  @override
  void initState() {
    super.initState();

    rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.0), // Less aggressive slide
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: slideController, curve: Curves.easeOutBack),
    );

    // ✅ This is crucial — wait until layout is done, then wait 100ms more
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 100));
      await slideController.forward(); // Trigger slideAnimation
      controller2.hasAnimatedOnce.value = true;

      Future.delayed(const Duration(milliseconds: 300), () {
        setState(() {
          showShimmer = true;
        });
      });
    });
  }

  @override
  void dispose() {
    rotateController.dispose();
    slideController.dispose();
    super.dispose();
  }

  void onSubmit(BuildContext context) async {
    if (!controller.isValid()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields correctly."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    rotateController.repeat();
    await Future.delayed(const Duration(seconds: 3));
    rotateController.stop();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Payment Successful!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget buildCardTypeSelector(String type, String imagePath) {
    return GestureDetector(
      onTap: () => controller.selectedCardType.value = type,
      child: Obx(() {
        final isSelected = controller.selectedCardType.value == type;

        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.grey[300],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.transparent : Colors.transparent,
              width: 2,
            ),
          ),
          child: SvgPicture.asset(imagePath, width: 20, height: 20),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(0),
          child: Column(
            children: [
              Stack(
                children: [
                  // 🔵 Dynamic Background
                  Obx(() {
                    Gradient gradient;

                    switch (controller.selectedCardType.value) {
                      case 'Visa':
                        gradient = const LinearGradient(
                          colors: [
                            Color.fromARGB(255, 98, 110, 248), // Deep indigo
                            Color.fromARGB(255, 166, 180, 245), // Soft indigo
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        );
                        break;
                      case 'MasterCard':
                        gradient = const LinearGradient(
                          colors: [
                            Color.fromARGB(255, 247, 114, 74), // Deep orange
                            Color.fromARGB(255, 255, 168, 141), // Soft orange
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        );
                        break;
                      default:
                        gradient = const LinearGradient(
                          colors: [
                            Color.fromARGB(255, 61, 61, 61), // Dark gray
                            Color.fromARGB(255, 151, 150, 150), // Light gray
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        );
                    }

                    return Container(
                      width: double.infinity,
                      height: 430,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                        gradient: gradient,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                    );
                  }),

                  // 🟢 Foreground Content
                  Column(
                    children: [
                      const SizedBox(height: 40),

                      Padding(
                        padding: const EdgeInsets.only(left: 20.0),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: CircleAvatar(
                            radius: 25,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.arrow_back_ios_new_outlined,
                              size: 25,

                              // color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

                      // 🟣 Card UI + Animation
                      SlideTransition(
                        position: slideAnimation,
                        child: Obx(
                          () => AnimatedSwitcher(
                            duration: const Duration(milliseconds: 600),
                            switchInCurve: Curves.easeInOut,
                            switchOutCurve: Curves.easeInOut,
                            transitionBuilder: (child, animation) {
                              final offsetAnimation = Tween<Offset>(
                                begin: const Offset(1.0, 0.0),
                                end: Offset.zero,
                              ).animate(animation);

                              return SlideTransition(
                                position: offsetAnimation,
                                child: child,
                              );
                            },
                            child: Container(
                              key: ValueKey(controller.selectedCardType.value),
                              child: AnimatedBuilder(
                                animation: rotateController,
                                builder:
                                    (context, child) => Transform.rotate(
                                      angle: rotateController.value * 2 * pi,
                                      child: child,
                                    ),
                                child: Stack(
                                  children: [
                                    // 💳 Card Widget
                                    Transform(
                                      transform:
                                          Matrix4.identity()
                                            ..setEntry(3, 2, 0.001)
                                            ..rotateX(-0.05)
                                            ..rotateY(0.05),
                                      alignment: FractionalOffset.center,
                                      child: Container(
                                        height: 220,
                                        width: double.infinity,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        padding: const EdgeInsets.all(20),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          gradient: LinearGradient(
                                            colors:
                                                controller
                                                            .selectedCardType
                                                            .value ==
                                                        'Visa'
                                                    ? [
                                                      Color(0xff93278F),
                                                      Color(0xff29ABE2),
                                                    ]
                                                    : controller
                                                            .selectedCardType
                                                            .value ==
                                                        'MasterCard'
                                                    ? [
                                                      Colors.orange,
                                                      Colors.redAccent,
                                                    ]
                                                    : [
                                                      Color(0xff2F2C2C),
                                                      Color(0xff3F3F3F),
                                                    ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Colors.black26,
                                              blurRadius: 20,
                                              offset: Offset(0, 10),
                                            ),
                                            BoxShadow(
                                              color: Colors.black12,
                                              blurRadius: 10,
                                              offset: Offset(0, 5),
                                            ),
                                          ],
                                        ),
                                        child: Stack(
                                          children: [
                                            Align(
                                              alignment: Alignment.topRight,
                                              child: Text(
                                                controller
                                                    .selectedCardType
                                                    .value
                                                    .toUpperCase(),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontFamily: 'Poppins',

                                                  fontSize: 28,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: 30,
                                              left: 10,
                                              child: SvgPicture.asset(
                                                'assets/images/sim.svg',
                                                height: 40,
                                                width: 40,
                                              ),
                                            ),
                                            Positioned(
                                              bottom: 60,
                                              left: 10,
                                              child: Text(
                                                controller.formatCardNumber(
                                                  controller
                                                      .rawCardNumber
                                                      .value,
                                                ),
                                                style: const TextStyle(
                                                  fontFamily: 'Poppins',

                                                  color: Colors.white,
                                                  fontSize: 22,
                                                  letterSpacing: 1.2,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              bottom: 30,
                                              left: 10,
                                              child: Text(
                                                controller
                                                        .cardholderName
                                                        .value
                                                        .isEmpty
                                                    ? "CARDHOLDER NAME"
                                                    : controller
                                                        .cardholderName
                                                        .value
                                                        .toUpperCase(),
                                                style: const TextStyle(
                                                  fontFamily: 'Poppins',

                                                  color: Colors.white70,
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              bottom: 30,
                                              right: 10,
                                              child: Text(
                                                controller
                                                        .expiryDate
                                                        .value
                                                        .isEmpty
                                                    ? "MM/YY"
                                                    : controller
                                                        .expiryDate
                                                        .value,
                                                style: const TextStyle(
                                                  fontFamily: 'Poppins',

                                                  color: Colors.white70,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    // ✨ Shimmer
                                    if (showShimmer)
                                      Positioned.fill(
                                        child: Transform.rotate(
                                          angle: 0,
                                          child: Shimmer.fromColors(
                                            baseColor: Colors.transparent,
                                            highlightColor: Colors.white
                                                .withOpacity(0.1),
                                            direction: ShimmerDirection.ltr,
                                            period: const Duration(seconds: 3),
                                            child: Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                  ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          buildCardTypeSelector(
                            'Visa',
                            'assets/images/visa.svg',
                          ),
                          buildCardTypeSelector(
                            'MasterCard',
                            'assets/images/master.svg',
                          ),
                          buildCardTypeSelector(
                            'PayPal',
                            'assets/images/paypal.svg',
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: TextField(
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  maxLength: 16,
                  decoration: InputDecoration(
                    hintText: 'Card Number',
                    hintStyle: const TextStyle(fontFamily: 'Poppins'),

                    suffixIcon: Obx(() {
                      String cardType = controller.selectedCardType.value;

                      String imagePath;
                      if (cardType == 'Visa') {
                        imagePath = 'assets/images/number.svg';
                      } else if (cardType == 'MasterCard') {
                        imagePath = 'assets/images/m1.svg';
                      } else {
                        imagePath = 'assets/images/number2.svg';
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: SvgPicture.asset(
                          imagePath,
                          width: 24,
                          height: 24,
                        ),
                      );
                    }),

                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),

                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onChanged: (value) => controller.rawCardNumber.value = value,
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: TextField(
                  keyboardType: TextInputType.name,
                  decoration: InputDecoration(
                    hintText: 'Cardholder Name',
                    hintStyle: const TextStyle(fontFamily: 'Poppins'),

                    suffixIcon: const Icon(
                      Icons.person_4,
                      color: Color.fromARGB(255, 223, 99, 5),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                  onChanged: (value) => controller.cardholderName.value = value,
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15.0),
                        child: TextField(
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9/]'),
                            ),
                            LengthLimitingTextInputFormatter(5),
                          ],
                          decoration: InputDecoration(
                            hintText: 'Expiry',
                            hintStyle: const TextStyle(fontFamily: 'Poppins'),

                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(top: 10.0),
                              child: FaIcon(
                                FontAwesomeIcons
                                    .calendarDays, // or another calendar icon
                                color: Color.fromARGB(255, 223, 99, 5),
                              ),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(color: Colors.white),
                            ),
                          ),
                          onChanged: controller.formatExpiryDate,
                          controller: TextEditingController(
                              text: controller.expiryDate.value,
                            )
                            ..selection = TextSelection.collapsed(
                              offset: controller.expiryDate.value.length,
                            ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15.0),
                      child: TextField(
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        decoration: InputDecoration(
                          hintText: 'CVV',
                          hintStyle: const TextStyle(fontFamily: 'Poppins'),
                          // suffixIcon: FaIcon(
                          //       FontAwesomeIcons
                          //           .ccVisa, // or another calendar icon
                          //       color: Color.fromARGB(255, 223, 99, 5),
                          //     ),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: SvgPicture.asset(
                              'assets/images/cvv1.svg',
                              width: 24,
                              height: 24,
                              // optional: tint it
                              // color: Colors.grey,
                            ),
                          ),

                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(color: Colors.white),
                          ),
                        ),
                        onChanged: (value) => controller.cvv.value = value,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              AnimatedSubmitButton(
                controller: buttonController,
                onSubmit: () {
                  // Determine snackbar background color based on selectedCardType
                  Color snackBarColor;
                  if (controller.selectedCardType.value == 'Visa') {
                    snackBarColor = const Color.fromARGB(
                      255,
                      96,
                      7,
                      93,
                    ).withOpacity(0.85);
                  } else if (controller.selectedCardType.value ==
                      'MasterCard') {
                    snackBarColor = Colors.deepOrange.withOpacity(0.85);
                  } else {
                    snackBarColor = Colors.black.withOpacity(0.78);
                  }

                  Get.rawSnackbar(
                    snackPosition: SnackPosition.TOP,
                    borderRadius: 10,
                    margin: const EdgeInsets.all(12),
                    backgroundColor: snackBarColor,
                    duration: const Duration(seconds: 3),
                    animationDuration: const Duration(milliseconds: 500),
                    forwardAnimationCurve: Curves.easeOutBack,
                    reverseAnimationCurve: Curves.easeInBack,
                    messageText: Row(
                      children: [
                        // Lottie Animation
                        SizedBox(
                          width: 50,
                          height: 50,
                          child: Lottie.asset(
                            'assets/images/done.json', // replace with your lottie path
                            repeat: false,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Texts
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Success",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                "Payment Submitted!",
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Transform.scale(
                          scale:
                              2.5, // Adjust scale to make it bigger without changing container size
                          child: SizedBox(
                            width: 30,
                            height: 30,
                            child: Lottie.asset(
                              'assets/images/tick.json', // replace with your lottie path
                              repeat: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

          
            ],
          ),
        ),
      ),
    );
  }
}

class SubmitButtonController extends GetxController {
  var fillPercent = 0.0.obs;
  var isDone = false.obs;
  var isSubmitting = false.obs;

  Future<void> startAnimation(Function onComplete) async {
    if (isSubmitting.value) return;

    isSubmitting.value = true;
    fillPercent.value = 0;
    isDone.value = false;

    for (int i = 0; i <= 100; i++) {
      await Future.delayed(const Duration(milliseconds: 10));
      fillPercent.value = i / 100;
    }

    isDone.value = true;

    await Future.delayed(const Duration(milliseconds: 1000));

    onComplete();

    // Reset so button can be used again
    await Future.delayed(const Duration(milliseconds: 500));
    fillPercent.value = 0;
    isDone.value = false;
    isSubmitting.value = false;
  }
}


class AnimatedSubmitButton extends StatelessWidget {
  final void Function() onSubmit;
  final SubmitButtonController controller;
  final double width;
  final double height;
  final controller2 = Get.put(VisaCardController());

  AnimatedSubmitButton({
    super.key,
    required this.onSubmit,
    required this.controller,
    this.width = 260,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return GestureDetector(
        onTap:
            controller.isSubmitting.value
                ? null
                : () => controller.startAnimation(onSubmit),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              // Background Container
              Container(width: width, height: height, color: Colors.grey[350]),

              // Animated Filling
              Obx(() {
                List<Color> gradientColors;

                if (controller2.selectedCardType.value == 'Visa') {
                  gradientColors = [
                    const Color(0xff93278F),
                    const Color(0xff29ABE2),
                  ];
                } else if (controller2.selectedCardType.value == 'MasterCard') {
                  gradientColors = [Colors.orange, Colors.redAccent];
                } else {
                  gradientColors = [
                    const Color(0xff2F2C2C),
                    const Color(0xff3F3F3F),
                  ];
                }

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: width * controller.fillPercent.value,
                  height: height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.horizontal(
                      left: const Radius.circular(30),
                      right: Radius.circular(
                        controller.fillPercent.value == 1 ? 30 : 0,
                      ),
                    ),
                  ),
                );
              }),

              // Text or Check Icon
              Positioned.fill(
                child: Center(
                  child:
                      controller.isDone.value
                          ? Transform.scale(
                            scale:
                                2.5, 
                            child: Lottie.asset(
                              'assets/images/tick.json',
                              width: 120,
                              height: 120,
                              repeat: false,
                            ),
                          )
                          : const Text(
                            "Submit Payment",
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
