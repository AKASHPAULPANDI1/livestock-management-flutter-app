import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AnimalHealthScreen extends StatefulWidget {
  const AnimalHealthScreen({Key? key}) : super(key: key);

  @override
  State<AnimalHealthScreen> createState() => _AnimalHealthScreenState();
}

class _AnimalHealthScreenState extends State<AnimalHealthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _earTagController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _treatmentController = TextEditingController();
  DateTime? _visitDate;
  String? _selectedHealthStatus;
  String? _selectedVaccine;

  final List<String> _healthStatuses = [
    'Healthy',
    'Sick',
    'Under Treatment',
    'Recovered'
  ];
  final List<String> _vaccines = [
    'FMD',
    'Anthrax',
    'Brucellosis',
    'HS',
    'BQ',
    'PPR'
  ];

  @override
  void dispose() {
    _earTagController.dispose();
    _diagnosisController.dispose();
    _treatmentController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _visitDate = picked;
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Health record saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E6F),
        title: const Text('Animal Health'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: const Color(0xFF1B5E6F),
              padding: const EdgeInsets.all(16),
              child: const Text(
                'Animal Health Management',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Health Records',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E6F),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('Ear Tag Number'),
                        TextFormField(
                          controller: _earTagController,
                          decoration: InputDecoration(
                            hintText: 'eg. 12345678901',
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          validator: (value) {
                            if (value?.isEmpty ?? true) {
                              return 'Please enter ear tag';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildFieldLabel('Visit Date'),
                        GestureDetector(
                          onTap: () => _selectDate(context),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today,
                                    color: Color(0xFF1B5E6F)),
                                const SizedBox(width: 12),
                                Text(
                                  _visitDate != null
                                      ? DateFormat('dd/MM/yyyy')
                                          .format(_visitDate!)
                                      : 'Select date',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFieldLabel('Health Status'),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _selectedHealthStatus,
                            hint: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('Select Status'),
                            ),
                            items: _healthStatuses
                                .map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(value),
                                    ),
                                  );
                                })
                                .toList(),
                            onChanged: (newValue) {
                              setState(() {
                                _selectedHealthStatus = newValue;
                              });
                            },
                            underline: Container(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFieldLabel('Diagnosis'),
                        TextFormField(
                          controller: _diagnosisController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Enter diagnosis details',
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFieldLabel('Treatment/Vaccination'),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _selectedVaccine,
                            hint: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('Select Vaccine/Treatment'),
                            ),
                            items: _vaccines
                                .map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(value),
                                    ),
                                  );
                                })
                                .toList(),
                            onChanged: (newValue) {
                              setState(() {
                                _selectedVaccine = newValue;
                              });
                            },
                            underline: Container(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFieldLabel('Treatment Notes'),
                        TextFormField(
                          controller: _treatmentController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Enter treatment details',
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _submitForm,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B5E6F),
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Save Health Record',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: label,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const TextSpan(
              text: ' *',
              style: TextStyle(
                color: Colors.pink,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
