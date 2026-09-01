import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/case_provider.dart';
import '../../widgets/case_card.dart';
import '../../utils/constants.dart';

class CasesScreen extends StatefulWidget {
  const CasesScreen({super.key});

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final caseProvider = Provider.of<CaseProvider>(context);
    final allCases = caseProvider.cases;
    
    final filteredCases = _selectedFilter == 'All'
        ? allCases
        : allCases.where((c) => c.status == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cases'),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: ['All', 'Pending', 'In Progress', 'Resolved', 'Closed'].map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    checkmarkColor: AppColors.primary,
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: filteredCases.isEmpty
                ? const Center(child: Text('No cases found.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredCases.length,
                    itemBuilder: (context, index) {
                      return CaseCard(
                        caseData: filteredCases[index],
                        onTap: () {
                          Navigator.pushNamed(context, '/case_details', arguments: filteredCases[index].id);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/register_case');
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Register Case', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}
