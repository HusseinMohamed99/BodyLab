part of './../core/helpers/export_manager/export_manager.dart';

class BMIResultScreen extends StatelessWidget {
  const BMIResultScreen({
    super.key,
    required this.bmiValue,
    required this.isMale,
    required this.age,
    required this.bmiCategory,
    required this.bmiCategoryColor,
    required this.bmiInterpretation,
  });
  final double bmiValue;
  final bool isMale;
  final int age;
  final String bmiCategory;
  final String bmiInterpretation;
  final Color bmiCategoryColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'BMI Result',
          style: buildTextStyle(fontSize: 20, context: context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Column(
                  children: [
                    const Spacer(),
                    // Radial Gauge for BMI Value
                    SfRadialGauge(
                      axes: <RadialAxis>[
                        RadialAxis(
                          minimum: 10,
                          maximum: 40,
                          axisLabelStyle: const GaugeTextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          axisLineStyle: const AxisLineStyle(
                            thickness: 0.2,
                            cornerStyle: CornerStyle.bothCurve,
                            color: Color(0x1E00A9B5),
                            thicknessUnit: GaugeSizeUnit.factor,
                          ),
                          ranges: gaugeRange,
                          pointers: gaugePointer,
                          annotations: <GaugeAnnotation>[
                            GaugeAnnotation(
                              widget: Text(
                                bmiValue.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              angle: 90,
                              positionFactor: 0.7,
                            )
                          ],
                        ),
                      ],
                    ),

                    CustomText(
                      title: bmiCategory,
                      color: bmiCategoryColor,
                      fontSize: 25,
                    ),
                    CustomText(
                      title: bmiInterpretation,
                      color: ColorManager.whiteColor,
                      fontSize: 14,
                    ),
                    const Spacer(),
                    CustomText(
                      title: 'Version: $appVersion',
                      color: ColorManager.whiteColor,
                      fontSize: 14,
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<GaugePointer> get gaugePointer {
    return <GaugePointer>[
      NeedlePointer(
        value: bmiValue,
        needleColor: Colors.blueAccent,
        needleLength: 0.8,
        needleEndWidth: 4,
      )
    ];
  }

  List<GaugeRange> get gaugeRange {
    return <GaugeRange>[
      GaugeRange(
        startValue: 10,
        endValue: 18.5,
        color: ColorManager.blueColor,
        startWidth: 20,
        endWidth: 20,
      ),
      GaugeRange(
        startValue: 18.6,
        endValue: 24.9,
        color: ColorManager.greenColor,
        startWidth: 20,
        endWidth: 20,
      ),
      GaugeRange(
        startValue: 25,
        endValue: 29.9,
        color: ColorManager.orangeColor,
        startWidth: 20,
        endWidth: 20,
      ),
      GaugeRange(
        startValue: 30,
        endValue: 40,
        color: ColorManager.redColor,
        startWidth: 20,
        endWidth: 20,
      ),
    ];
  }
}
