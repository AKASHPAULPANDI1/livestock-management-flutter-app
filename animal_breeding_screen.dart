import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AnimalBreedingScreen extends StatefulWidget {
  const AnimalBreedingScreen({Key? key}) : super(key: key);

  @override
  State<AnimalBreedingScreen> createState() => _AnimalBreedingScreenState();
}

class _AnimalBreedingScreenState extends State<AnimalBreedingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _sireTagController = TextEditingController();
  final _damTagController = TextEditingController();
  final _bullIDController = TextEditingController();
  DateTime? _breedingDate;
  DateTime? _expectedCalvingDate;
  String? _selectedBreedingMethod;
  String? _selectedBreedType;
  String? _breedingStatus;

  final List<String> _breedingMethods = ['Natural', 'Artificial Insemination'];
  final List<String> _breedTypes = ['Same Breed', 'Cross Breed'];
  final List<String> _statuses = ['Planned', 'In Progress', 'Successful', 'Failed'];

  @override
  void dispose() {
    _sireTagController.dispose();
    _damTagController.dispose();
    _bullIDController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isBreeding) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isBreeding) {
          _breedingDate = picked;
          _expectedCalvingDate = picked.add(const Duration(days: 280));
        }
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Breeding record saved successfully!'),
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
        title: const Text('Animal Breeding'),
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
                'Animal Breeding Management',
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
                    'Breeding Records',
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
                        _buildFieldLabel('Dam (Mother) Ear Tag Number'),
                        TextFormField(
                          controller: _damTagController,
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
                              return 'Please enter dam tag';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildFieldLabel('Sire (Father) Ear Tag Number'),
                        TextFormField(
                          controller: _sireTagController,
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
                              return 'Please enter sire tag';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildFieldLabel('Breeding Method'),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _selectedBreedingMethod,
                            hint: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('Select Method'),
                            ),
                            items: _breedingMethods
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
                                _selectedBreedingMethod = newValue;
                              });
                            },
                            underline: Container(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_selectedBreedingMethod == 'Artificial Insemination')
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Bull ID'),
                              TextFormField(
                                controller: _bullIDController,
                                decoration: InputDecoration(
                                  hintText: 'Enter Bull ID',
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
                            ],
                          ),
                        _buildFieldLabel('Breeding Date'),
                        GestureDetector(
                          onTap: () => _selectDate(context, true),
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
                                  _breedingDate != null
                                      ? DateFormat('dd/MM/yyyy')
                                          .format(_breedingDate!)
                                      : 'Select date',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFieldLabel('Expected Calving Date'),
                        Container(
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
                                _expectedCalvingDate != null
                                    ? DateFormat('dd/MM/yyyy')
                                        .format(_expectedCalvingDate!)
                                    : 'Auto calculated',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFieldLabel('Breed Type'),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _selectedBreedType,
                            hint: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('Select Breed Type'),
                            ),
                            items: _breedTypes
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
                                _selectedBreedType = newValue;
                              });
                            },
                            underline: Container(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFieldLabel('Breeding Status'),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _breedingStatus,
                            hint: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('Select Status'),
                            ),
                            items: _statuses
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
                                _breedingStatus = newValue;
                              });
                            },
                            underline: Container(),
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
                              'Save Breeding Record',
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
