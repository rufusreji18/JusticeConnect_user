import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/lawyer_provider.dart';
import '../../widgets/lawyer_card.dart';
import '../../widgets/custom_text_field.dart';

class LawyerDirectoryScreen extends StatefulWidget {
  const LawyerDirectoryScreen({super.key});

  @override
  State<LawyerDirectoryScreen> createState() => _LawyerDirectoryScreenState();
}

class _LawyerDirectoryScreenState extends State<LawyerDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final lawyerProvider = Provider.of<LawyerProvider>(context);
    final lawyers = lawyerProvider.lawyers.where((l) {
      final query = _searchQuery.toLowerCase();
      final nameMatches = l.userProfile?.name?.toLowerCase().contains(query) ?? false;
      final specializationMatches = l.specialization?.toLowerCase().contains(query) ?? false;
      return nameMatches || specializationMatches;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find a Lawyer'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: '',
                    hint: 'Search lawyers by name, specialization...',
                    controller: _searchController,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    // Filter options dialog
                  },
                  icon: const Icon(Icons.filter_list),
                )
              ],
            ),
          ),
          Expanded(
            child: lawyers.isEmpty
                ? const Center(child: Text('No lawyers found.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: lawyers.length,
                    itemBuilder: (context, index) {
                      return LawyerCard(
                        lawyer: lawyers[index],
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/lawyer_profile',
                            arguments: lawyers[index].id,
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
