import 'package:flutter/material.dart';

class AdminReportsTab extends StatelessWidget {
  const AdminReportsTab({super.key});

  Widget _buildReportItem(String title, String count, IconData icon, Color color) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.2),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: Text(
        count,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildMockChart() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Case Statistics", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildChartBar("Total", 0, Colors.indigo),
              _buildChartBar("Active", 0, Colors.green),
              _buildChartBar("Closed", 0, Colors.grey),
              _buildChartBar("Pending", 0, Colors.orange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartBar(String label, double height, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 40,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "System Reports",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xff021B5B),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildReportItem("Registered Users", "0", Icons.people, Colors.blue),
                const Divider(height: 1, color: Color(0xffF0F0F0)),
                _buildReportItem("Verified Lawyers", "0", Icons.gavel, Colors.green),
                const Divider(height: 1, color: Color(0xffF0F0F0)),
                _buildReportItem("Pending Verifications", "0", Icons.pending_actions, Colors.orange),
                const Divider(height: 1, color: Color(0xffF0F0F0)),
                _buildReportItem("Total Cases", "0", Icons.folder, Colors.indigo),
                const Divider(height: 1, color: Color(0xffF0F0F0)),
                _buildReportItem("Active Cases", "0", Icons.play_circle_fill, Colors.green),
                const Divider(height: 1, color: Color(0xffF0F0F0)),
                _buildReportItem("Closed Cases", "0", Icons.check_circle, Colors.grey),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildMockChart(),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
