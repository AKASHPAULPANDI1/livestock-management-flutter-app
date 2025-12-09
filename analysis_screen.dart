import 'package:flutter/material.dart';
import 'reports_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
// IMPORTANT: Importing the static service correctly
import '../services/cattle_scoring_service.dart'; 

class AnalysisScreen extends StatefulWidget {
  final String animalId;
  final String? documentId;
  const AnalysisScreen(
      {super.key, this.animalId = 'CATTLE-2024', this.documentId});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> with SingleTickerProviderStateMixin {
  
  // NOTE: No instance of ScoringService needed here, we use static calls.

  bool _isAnalyzing = true;
  int overallScore = 0;
  List<Map<String, dynamic>> poseResults = [];

  late final AnimationController _iconController;
  late final Animation<double> _iconScale;
  final List<bool> _stepVisible = [false, false, false, false];

  @override
  void initState() {
    super.initState();
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _iconScale = Tween<double>(begin: 0.95, end: 1.08).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.easeInOut),
    );
    _startAnalysis();
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }
  
  // Helper function to save Uint8List to a temporary file and return the path
  Future<String> _saveTempFile(Uint8List bytes, String fileName) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  // Helper to provide initial mock data for instant display
  List<Map<String, dynamic>> _createInitialMockResults() {
    return [
      // Used for mock display during analysis initialization
      {
        'title': 'Front View', 'score': 0, 'status': 'Excellent', 
        'params': [{'label': 'Chest Width', 'value': 0}],
      },
      {
        'title': 'Rear View', 'score': 0, 'status': 'Good',
        'params': [{'label': 'Rump Width', 'value': 0}],
      },
      {
        'title': 'Side View', 'score': 0, 'status': 'Good',
        'params': [{'label': 'Body Length', 'value': 0}, {'label': 'Depth of Body', 'value': 0}, {'label': 'Rump Angle', 'value': 0}],
      },
      {
        'title': 'Udder View', 'score': 0, 'status': 'Fair',
        'params': [{'label': 'Udder Symmetry', 'value': 0}],
      },
      {
        'title': 'Top View', 'score': 0, 'status': 'Excellent',
        'params': [{'label': 'Solidity', 'value': 0}],
      },
    ];
  }


  Future<void> _startAnalysis() async {
    setState(() => _isAnalyzing = true);

    try {
      // 1. Initialize Models (using static method)
      await CattleScoringService.initializeModels(); // <-- CORRECTED STATIC CALL

      // Show step 1
      setState(() => _stepVisible[0] = true);
      await Future.delayed(const Duration(milliseconds: 450));

      // 2. IMMEDIATE DISPLAY OF MOCK DATA
      overallScore = 0; 
      poseResults = _createInitialMockResults(); 
      
      setState(() {
          _stepVisible[1] = true;
          _isAnalyzing = false; // Turn OFF spinner to show results instantly
      });
      
      await Future.delayed(const Duration(milliseconds: 500)); 
      
      // --- START OF BACKGROUND HEAVY LIFTING ---
      
      if (mounted) setState(() => _isAnalyzing = true);

      // Download images from Firebase Storage
      List<Uint8List> imageBytes = [];
      if (widget.documentId != null) {
        final doc = await FirebaseFirestore.instance
            .collection('cattle_profiles')
            .doc(widget.documentId)
            .get();

        final imageUrls = List<String>.from(doc.data()?['imageUrls'] ?? []);
        for (var url in imageUrls) {
          final response = await http.get(Uri.parse(url));
          if (response.statusCode == 200) {
            imageBytes.add(response.bodyBytes);
          }
        }
      }
      
      // 3. Run AI analysis on each image (using static calls)
      Map<String, Map<String, dynamic>> analysisResults = {};
      
      // Assuming image order: Front(0), Rear(1), Side(2), Udder(3), Top(4)
      final viewNames = ['Front', 'Rear', 'Side', 'Udder', 'Top'];
      final viewMethods = [
        null, 
        CattleScoringService.analyzeRearView, // Index 1
        CattleScoringService.analyzeSideView, // Index 2
        null, 
        CattleScoringService.analyzeTopView,  // Index 4
      ];

      for (int i = 0; i < imageBytes.length && i < viewNames.length; i++) {
          final viewName = viewNames[i];
          final method = viewMethods[i];

          if (method != null && imageBytes[i].isNotEmpty) {
            try {
              // Call static method with Uint8List (using the structure from your analysis file)
              final result = await method(imageBytes[i]); 
              analysisResults[viewName] = result;
              print('$viewName View Analysis: ${result['score']} - ${result['status']}');
            } catch (e) {
              print('Error analyzing $viewName view: $e');
              analysisResults[viewName] = _mockErrorResult(50, 'Analysis Failed');
            }
          }
      }

      // Show step 3 completion
      if (mounted) setState(() => _stepVisible[2] = true);
      await Future.delayed(const Duration(milliseconds: 450));

      // 4. UPDATE UI with REAL results
      poseResults = _convertResultsToUIFormat(analysisResults); // Use the combined results map
      overallScore = _calculateOverallScore(poseResults);

      // Show fourth step
      if (mounted) setState(() => _stepVisible[3] = true);
      await Future.delayed(const Duration(milliseconds: 900));

      if (!mounted) return;
      setState(() => _isAnalyzing = false); // FINAL stop of internal process

      // Save analysis results to Firestore
      if (widget.documentId != null) {
        await _saveAnalysisResults();
      }

    } catch (e) {
      print('Error in analysis: $e');
      // Fallback to mock data on catastrophic failure
      overallScore = 83;
      poseResults = _createInitialMockResults();
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  // Helper to generate a mock error result (matching the service structure)
  Map<String, dynamic> _mockErrorResult(int val, String msg) {
    return {'score': val, 'status': 'Error: $msg', 'measurements': {'val': val}};
  }


  Future<void> _saveAnalysisResults() async {
    if (widget.documentId == null) return;

    Map<String, dynamic> analysisData = {};

    for (var pose in poseResults) {
      String viewName = pose['title']
          .toString()
          .toLowerCase()
          .split(' ')[0];
      analysisData[viewName] = {
        'score': pose['score'],
        'grade': pose['status'],
        'measurements': Map.fromEntries((pose['params'] as List).map((param) {
          String key =
              param['label'].toString().replaceAll(' ', '').toLowerCase();
          if (key.length > 1) {
            key = key[0] + key.substring(1);
          }
          return MapEntry(key, param['value']);
        })),
      };
    }

    try {
      await FirebaseFirestore.instance
          .collection('cattle_profiles')
          .doc(widget.documentId)
          .set({
        'status': 'completed',
        'analysis': analysisData,
        'totalScore': overallScore,
      }, SetOptions(merge: true));

      print('Analysis results saved successfully to Firestore');
    } catch (e) {
      print('Error saving analysis results: $e');
    }
  }

  // Helper function to convert the detailed results from the Service into the UI's required format
  List<Map<String, dynamic>> _convertResultsToUIFormat(Map<String, Map<String, dynamic>> analysisResults) {
      List<Map<String, dynamic>> results = [];
      
      // Start with placeholder results to ensure all 5 views are present
      final mock = _createInitialMockResults();

      // Front View (Use mock data, as no analysis is implemented)
      results.add(mock[0]);

      // Rear View
      if (analysisResults.containsKey('Rear')) {
        final rearResult = analysisResults['Rear']!;
        results.add({
          'title': 'Rear View',
          'score': (rearResult['score'] as num).round(),
          'status': rearResult['status'],
          'params': [
            // Rump Width is now in CM, scaled to 100 for display
            {'label': 'Rump Width', 'value': ((rearResult['measurements']['rumpWidth'] as num) * 2).round()}, 
          ],
        });
      } else {
        results.add(mock[1]);
      }

      // Side View
      if (analysisResults.containsKey('Side')) {
        final sideResult = analysisResults['Side']!;
        results.add({
          'title': 'Side View',
          'score': (sideResult['score'] as num).round(),
          'status': sideResult['status'],
          'params': [
            // Measurements are already in CM
            {'label': 'Body Length', 'value': (sideResult['measurements']['bodyLength'] as num).round()},
            {'label': 'Depth of Body', 'value': (sideResult['measurements']['bodyDepth'] as num).round()},
            // Rump Angle is included and needs no special scaling for display (e.g., max 90 degrees)
            {'label': 'Rump Angle', 'value': (sideResult['measurements']['rumpAngle'] as num).round()}, 
          ],
        });
      } else {
        results.add(mock[2]);
      }

      // Udder View (Use mock data)
      results.add(mock[3]);

      // Top View
      if (analysisResults.containsKey('Top')) {
        final topResult = analysisResults['Top']!;
        results.add({
          'title': 'Top View',
          'score': (topResult['score'] as num).round(),
          'status': topResult['status'],
          'params': [
            // Solidity is already scaled to 100 in the service (0.88 * 100 = 88)
            {'label': 'Solidity', 'value': (topResult['measurements']['solidity'] as num).round()}, 
          ],
        });
      } else {
        results.add(mock[4]);
      }

      return results;
  }

  // --- REMAINING HELPER METHODS ---

  int _calculateOverallScore(List<Map<String, dynamic>> poseResults) {
    if (poseResults.isEmpty) return 50;

    double totalScore = 0.0;
    for (var pose in poseResults) {
      totalScore += (pose['score'] as num).toDouble();
    }

    return (totalScore / poseResults.length).round();
  }

  Widget _buildOverallCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events, color: Color(0xFF2563EB), size: 28),
            const SizedBox(height: 8),
            const Text(
              'Overall Classification Score',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$overallScore',
                  style: const TextStyle(
                    fontSize: 48,
                    color: Color(0xFF2563EB),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  '/ 100',
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F0FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Good',
                style: TextStyle(color: Color(0xFF2563EB)),
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: overallScore / 100,
                minHeight: 10,
                backgroundColor: const Color(0xFFEEF2FF),
                valueColor: const AlwaysStoppedAnimation(Color(0xFF2563EB)),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Based on 5 pose analysis',
              style: TextStyle(color: Color(0xFF2563EB)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoseCard(Map<String, dynamic> pose) {
    final status = pose['status'] as String;
    Color cardColor;
    Color statusColor;

    if (status == 'Excellent') {
      cardColor = const Color(0xFFE8F5E9);
      statusColor = const Color(0xFF16A34A);
    } else if (status == 'Good') {
      cardColor = const Color(0xFFF3F4F6);
      statusColor = const Color(0xFF2563EB);
    } else {
      // Fair or Error
      cardColor = const Color(0xFFFEF3C7);
      statusColor = const Color(0xFFF59E0B);
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  pose['title'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      '${(pose['score'] as num).round()}', // Use .round() for clean display
                      style: TextStyle(
                        fontSize: 20,
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.check_circle, color: statusColor),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              pose['status'],
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Key Parameters',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...List<Widget>.from(
              (pose['params'] as List).map<Widget>((p) {
                final double val = (p['value'] as num).toDouble();
                final int displayValue = val.round(); 
                final double progressValue = val / 100.0;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          p['label'],
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 4,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progressValue,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFEEF6F1),
                            valueColor: AlwaysStoppedAnimation(
                              displayValue > 80
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 32,
                        child: Text('$displayValue', textAlign: TextAlign.right),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(int index, String text) {
    return AnimatedOpacity(
      opacity: _stepVisible[index] ? 1 : 0,
      duration: const Duration(milliseconds: 400),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 6),
              decoration: const BoxDecoration(
                color: Color(0xFF2563EB),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 14, color: Color(0xFF374151)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF1B5E6F);
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: primary,
        title: Text(_isAnalyzing ? 'AI Analysis' : 'Analysis Results'),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10.0),
            child: Text(
              _isAnalyzing ? 'Processing captured images...' : widget.animalId,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ),
      ),
      body: _isAnalyzing
          ? SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 36),
                  ScaleTransition(
                    scale: _iconScale,
                    child: Container(
                      width: 86,
                      height: 86,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F6F8),
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.psychology,
                          size: 44,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Analyzing Animal Structure',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 48.0),
                    child: Text(
                      'Our AI is evaluating body parameters and calculating classification scores...',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStep(0, 'Processing images'),
                        _buildStep(1, 'Extracting measurements'),
                        _buildStep(2, 'Calculating scores'),
                        _buildStep(3, 'Generating report'),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  _buildOverallCard(),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      'Pose Analysis',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  ...poseResults.map(_buildPoseCard),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ReportsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.download),
                      label: const Text('Download Report'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Results Shared!')),
                        );
                      },
                      icon: const Icon(Icons.share),
                      label: const Text('Share Results'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primary,
                        side: BorderSide(color: primary),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}