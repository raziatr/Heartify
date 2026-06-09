import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const HeartifyApp());
}

// Model to store health data collected from the smartwatch or simulation
class HealthData {
  final int heartRate;
  final int hrv;
  final double sleepHours;
  final int stressLevel;
  final bool ecgAbnormal;

  HealthData({
    required this.heartRate,
    required this.hrv,
    required this.sleepHours,
    required this.stressLevel,
    required this.ecgAbnormal,
  });
}

// Model for the final risk analysis result shown to the user
class RiskResult {
  final String riskLevel;
  final String message;
  final int confidenceScore;
  final List<String> abnormalIndicators;
  final String detailedRecommendation;

  RiskResult({
    required this.riskLevel,
    required this.message,
    required this.confidenceScore,
    required this.abnormalIndicators,
    required this.detailedRecommendation,
  });
}

// Core logic that analyzes health data and determines heart risk level
class RiskAnalyzer {
  RiskResult analyze(HealthData data) {
    int abnormalCount = 0;
    List<String> abnormalIndicators = [];
    
    // Check each health indicator and classify how severe it is
    bool highHeartRate = data.heartRate > 100;
    bool veryHighHeartRate = data.heartRate > 120;
    bool lowHrv = data.hrv < 50;
    bool veryLowHrv = data.hrv < 30;
    bool poorSleep = data.sleepHours < 6;
    bool veryPoorSleep = data.sleepHours < 4;
    bool highStress = data.stressLevel > 70;
    bool veryHighStress = data.stressLevel > 85;

    if (highHeartRate) {
      abnormalCount++;
      abnormalIndicators.add(veryHighHeartRate 
        ? 'Critically elevated heart rate (${data.heartRate} bpm)' 
        : 'Elevated heart rate (${data.heartRate} bpm)');
    }
    
    if (lowHrv) {
      abnormalCount++;
      abnormalIndicators.add(veryLowHrv 
        ? 'Critically low HRV (${data.hrv} ms)' 
        : 'Low HRV (${data.hrv} ms)');
    }
    
    if (poorSleep) {
      abnormalCount++;
      abnormalIndicators.add(veryPoorSleep 
        ? 'Severely insufficient sleep (${data.sleepHours.toStringAsFixed(1)} hrs)' 
        : 'Insufficient sleep (${data.sleepHours.toStringAsFixed(1)} hrs)');
    }
    
    if (highStress) {
      abnormalCount++;
      abnormalIndicators.add(veryHighStress 
        ? 'Critically high stress level (${data.stressLevel})' 
        : 'Elevated stress level (${data.stressLevel})');
    }
    
    if (data.ecgAbnormal) {
      abnormalCount++;
      abnormalIndicators.add('ECG abnormality detected');
    }

    // Calculate how confident the system is based on how consistent the data looks
    int confidence = _calculateConfidence(data, abnormalCount, 
      veryHighHeartRate, veryLowHrv, veryPoorSleep, veryHighStress);

    // Generate personalized recommendations based on detected risk factors
    String detailedRecommendation = _generateDetailedRecommendation(
      data, abnormalIndicators, abnormalCount);

    if (abnormalCount >= 3) {
      return RiskResult(
        riskLevel: "High Risk",
        message: "Multiple abnormal heart indicators detected. Immediate medical attention recommended.",
        confidenceScore: confidence,
        abnormalIndicators: abnormalIndicators,
        detailedRecommendation: detailedRecommendation,
      );
    } else if (abnormalCount == 2) {
      return RiskResult(
        riskLevel: "Moderate Risk",
        message: "Some heart indicators are elevated. Monitor closely and consider medical consultation.",
        confidenceScore: confidence,
        abnormalIndicators: abnormalIndicators,
        detailedRecommendation: detailedRecommendation,
      );
    } else {
      return RiskResult(
        riskLevel: "Low Risk",
        message: "Your heart indicators are within normal range. Continue maintaining healthy habits.",
        confidenceScore: confidence,
        abnormalIndicators: abnormalIndicators,
        detailedRecommendation: detailedRecommendation,
      );
    }
  }

  int _calculateConfidence(HealthData data, int abnormalCount,
      bool veryHighHR, bool veryLowHRV, bool veryPoorSleep, bool veryHighStress) {
    
    int baseConfidence = 70;
    
    // Increase confidence score with more data points
    if (abnormalCount >= 3) {
      baseConfidence += 20;
    } else if (abnormalCount == 2) {
      baseConfidence += 10;
    }
    
    // ECG abnormality is a strong indicator
    if (data.ecgAbnormal) {
      baseConfidence += 15;
    }
    
    // Multiple severe abnormalities increase confidence score
    int severeCount = 0;
    if (veryHighHR) severeCount++;
    if (veryLowHRV) severeCount++;
    if (veryPoorSleep) severeCount++;
    if (veryHighStress) severeCount++;
    
    if (severeCount >= 2) {
      baseConfidence += 10;
    }
    
    // Check if multiple metrics make sense physiologically
    // Example: high heart rate + low HRV + high stress usually occur together
    if (data.heartRate > 90 && data.hrv < 50 && data.stressLevel > 60) {
      baseConfidence += 5; // Data is physiologically consistent
    }
    
    // Poor sleep correlates with other metrics
    if (data.sleepHours < 6 && (data.stressLevel > 60 || data.hrv < 50)) {
      baseConfidence += 5;
    }
    
    return min(baseConfidence, 99); // Cap at 99%
  }

  String _generateDetailedRecommendation(
      HealthData data, List<String> abnormalIndicators, int abnormalCount) {
    
    if (abnormalCount == 0) {
      return "Your heart health appears good. Continue with:\n• Regular exercise (150 min/week)\n• Maintain 7-9 hours of sleep\n• Stress management techniques\n• Balanced diet and hydration";
    }
    
    List<String> recommendations = [];
    
    // Generate specific recommendations based on what's abnormal
    if (abnormalIndicators.any((ind) => ind.contains('heart rate'))) {
      recommendations.add("• Monitor heart rate regularly and avoid excessive caffeine");
      if (data.heartRate > 120) {
        recommendations.add("• Seek immediate medical evaluation for tachycardia");
      }
    }
    
    if (abnormalIndicators.any((ind) => ind.contains('HRV'))) {
      recommendations.add("• Improve HRV through: deep breathing, meditation, and better sleep");
      if (data.hrv < 30) {
        recommendations.add("• Consult cardiologist - critically low HRV may indicate cardiac stress");
      }
    }
    
    if (abnormalIndicators.any((ind) => ind.contains('sleep'))) {
      recommendations.add("• Prioritize 7-9 hours of quality sleep per night");
      recommendations.add("• Establish consistent sleep schedule and bedtime routine");
    }
    
    if (abnormalIndicators.any((ind) => ind.contains('stress'))) {
      recommendations.add("• Practice stress reduction: yoga, meditation, or counseling");
      if (data.stressLevel > 85) {
        recommendations.add("• Consider professional mental health support");
      }
    }
    
    if (data.ecgAbnormal) {
      recommendations.insert(0, "• ECG abnormality requires immediate cardiac evaluation");
      recommendations.insert(1, "• Schedule appointment with cardiologist within 24-48 hours");
    }
    
    // Add combined risk factors warning
    if (abnormalCount >= 3) {
      String primaryFactors = abnormalIndicators.take(3).join(', ').toLowerCase();
      recommendations.insert(0, 
        "⚠️ High risk detected due to: $primaryFactors");
    } else if (abnormalCount == 2) {
      String factors = abnormalIndicators.join(' combined with ').toLowerCase();
      recommendations.insert(0, 
        "⚠️ Moderate risk from: $factors");
    }
    
    return recommendations.join('\n');
  }
}

class HeartifyApp extends StatelessWidget {
  const HeartifyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Heartify',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
      ),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}

// Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _heartController;
  late AnimationController _progressController;
  late Animation<double> _heartScale;
  late Animation<double> _progress;

  @override
  void initState() {
    super.initState();

    _heartController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);

    _heartScale = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _heartController, curve: Curves.easeInOut),
    );

    _progressController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _progress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    _progressController.forward().then((_) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  void dispose() {
    _heartController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1e3a8a),
              Color(0xFF1e40af),
              Color(0xFF1e3a8a),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _heartScale,
                child: const Icon(
                  Icons.favorite,
                  size: 80,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Heartify',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Technology that listens to your heart',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.blue.shade200,
                ),
              ),
              const SizedBox(height: 48),
              // Circular Progress Indicator
              SizedBox(
                width: 100,
                height: 100,
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (context, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: CircularProgressIndicator(
                            value: _progress.value,
                            strokeWidth: 6,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.redAccent,
                            ),
                          ),
                        ),
                        Text(
                          '${(_progress.value * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Loading...',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Home Screen
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double heartRate = 72;
  double hrv = 65;
  double sleepHours = 7.5;
  double stressLevel = 45;
  bool ecgAbnormal = false;
  bool isAnalyzing = false;

  void analyzeHealth() {
    setState(() {
      isAnalyzing = true;
    });

    // Simulate real-time monitoring with progress
    Timer(const Duration(seconds: 3), () {
      setState(() {
        isAnalyzing = false;
      });

      final data = HealthData(
        heartRate: heartRate.round(),
        hrv: hrv.round(),
        sleepHours: sleepHours,
        stressLevel: stressLevel.round(),
        ecgAbnormal: ecgAbnormal,
      );

      final analyzer = RiskAnalyzer();
      final result = analyzer.analyze(data);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResultsScreen(
            result: result,
            healthData: data,
          ),
        ),
      );
    });
  }

  void showSOSDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const SOSCountdownDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0f172a), Color(0xFF1e293b)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.favorite, color: Colors.redAccent, size: 32),
                    const SizedBox(width: 8),
                    const Text(
                      'Heartify',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Monitoring with care',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 24),

                // Heart Rate Monitor Card
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF2563eb), Color(0xFF1d4ed8)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Current Heart Rate',
                            style: TextStyle(
                              color: Colors.blue.shade100,
                              fontSize: 14,
                            ),
                          ),
                          const Icon(Icons.show_chart, color: Colors.white70),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            heartRate.round().toString(),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'bpm',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.blue.shade200,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 40,
                        child: Row(
                          children: List.generate(
                            20,
                            (index) => Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade400.withOpacity(0.7),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                height: Random().nextInt(30) + 10.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Health Metrics Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.3,
                  children: [
                    _buildMetricCard(
                      'HRV',
                      hrv.round().toString(),
                      'ms',
                      Icons.bolt,
                      Colors.yellow,
                    ),
                    _buildMetricCard(
                      'Sleep',
                      sleepHours.toStringAsFixed(1),
                      'hours',
                      Icons.nightlight_round,
                      Colors.purple,
                    ),
                    _buildMetricCard(
                      'Stress',
                      stressLevel.round().toString(),
                      'level',
                      Icons.psychology,
                      Colors.orange,
                    ),
                    _buildMetricCard(
                      'ECG',
                      ecgAbnormal ? 'Abnormal' : 'Normal',
                      'status',
                      Icons.favorite_border,
                      Colors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Sliders
                _buildSlider(
                  'Heart Rate',
                  heartRate,
                  50,
                  150,
                  '${heartRate.round()} bpm',
                  (value) => setState(() => heartRate = value),
                ),
                const SizedBox(height: 16),
                _buildSlider(
                  'HRV',
                  hrv,
                  20,
                  100,
                  '${hrv.round()} ms',
                  (value) => setState(() => hrv = value),
                ),
                const SizedBox(height: 16),
                _buildSlider(
                  'Sleep',
                  sleepHours,
                  3,
                  12,
                  '${sleepHours.toStringAsFixed(1)} hrs',
                  (value) => setState(() => sleepHours = value),
                ),
                const SizedBox(height: 16),
                _buildSlider(
                  'Stress',
                  stressLevel,
                  0,
                  100,
                  stressLevel.round().toString(),
                  (value) => setState(() => stressLevel = value),
                ),
                const SizedBox(height: 16),

                // ECG Checkbox
                Row(
                  children: [
                    Checkbox(
                      value: ecgAbnormal,
                      onChanged: (value) => setState(() => ecgAbnormal = value!),
                      activeColor: Colors.blue,
                    ),
                    const Text(
                      'ECG Abnormal',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Action Buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isAnalyzing ? null : analyzeHealth,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3b82f6),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isAnalyzing
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Analyzing...',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            'Analyze Risk',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: showSOSDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFef4444),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.warning_amber_rounded, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'Emergency SOS',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    String unit,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF334155),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                unit,
                style: const TextStyle(color: Colors.white60, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    String displayValue,
    Function(double) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: $displayValue',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          activeColor: Colors.blue,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// SOS Countdown Dialog
class SOSCountdownDialog extends StatefulWidget {
  const SOSCountdownDialog({Key? key}) : super(key: key);

  @override
  State<SOSCountdownDialog> createState() => _SOSCountdownDialogState();
}

class _SOSCountdownDialogState extends State<SOSCountdownDialog>
    with SingleTickerProviderStateMixin {
  int countdown = 5;
  late Timer _timer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown > 1) {
        setState(() {
          countdown--;
        });
      } else {
        timer.cancel();
        _callEmergency();
      }
    });
  }

  void _callEmergency() {
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🚨 Emergency services contacted!'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _cancelSOS() {
    _timer.cancel();
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _timer.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFdc2626), Color(0xFF991b1b)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.5),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _pulseAnimation,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  size: 60,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Emergency SOS',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Calling emergency services in',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ScaleTransition(
              scale: _pulseAnimation,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.2),
                  border: Border.all(
                    color: Colors.white,
                    width: 4,
                  ),
                ),
                child: Center(
                  child: Text(
                    '$countdown',
                    style: const TextStyle(
                      fontSize: 60,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _cancelSOS,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.red.shade900,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Results Screen
class ResultsScreen extends StatelessWidget {
  final RiskResult result;
  final HealthData healthData;

  const ResultsScreen({
    Key? key,
    required this.result,
    required this.healthData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isHighRisk = result.riskLevel == "High Risk";
    final bool isModerateRisk = result.riskLevel == "Moderate Risk";

    Color startColor;
    Color endColor;
    IconData iconData;

    if (isHighRisk) {
      startColor = const Color(0xFF7f1d1d);
      endColor = const Color(0xFF991b1b);
      iconData = Icons.warning_amber_rounded;
    } else if (isModerateRisk) {
      startColor = const Color(0xFF7c2d12);
      endColor = const Color(0xFF9a3412);
      iconData = Icons.error_outline;
    } else {
      startColor = const Color(0xFF14532d);
      endColor = const Color(0xFF166534);
      iconData = Icons.check_circle_outline;
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [startColor, endColor],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 24),
                Icon(iconData, size: 100, color: Colors.white),
                const SizedBox(height: 24),

                Text(
                  result.riskLevel,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 12),
                Text(
                  result.message,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                // Confidence Score
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Confidence Score',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${result.confidenceScore}%',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Abnormal Indicators
                if (result.abnormalIndicators.isNotEmpty) ...[
                  _sectionTitle('Detected Risk Factors'),
                  const SizedBox(height: 12),
                  ...result.abnormalIndicators.map(
                    (indicator) => _bulletItem(indicator),
                  ),
                  const SizedBox(height: 24),
                ],

                // Health Summary
                _sectionTitle('Health Data Summary'),
                const SizedBox(height: 12),
                _healthRow('Heart Rate', '${healthData.heartRate} bpm'),
                _healthRow('HRV', '${healthData.hrv} ms'),
                _healthRow(
                    'Sleep', '${healthData.sleepHours.toStringAsFixed(1)} hrs'),
                _healthRow('Stress Level', '${healthData.stressLevel}'),
                _healthRow(
                  'ECG',
                  healthData.ecgAbnormal ? 'Abnormal' : 'Normal',
                ),

                const SizedBox(height: 24),

                // Recommendations
                _sectionTitle('Recommendations'),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    result.detailedRecommendation,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Emergency Button for High Risk
                if (isHighRisk) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => const SOSCountdownDialog(),
                        );
                      },
                      icon: const Icon(Icons.phone),
                      label: const Text(
                        'Contact Emergency',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.red.shade900,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Back Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.home),
                    label: const Text(
                      'Back to Home',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: Colors.white.withOpacity(0.5),
                          width: 2,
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
    );
  }

  Widget _sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _bulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: Colors.white, fontSize: 16)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _healthRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}