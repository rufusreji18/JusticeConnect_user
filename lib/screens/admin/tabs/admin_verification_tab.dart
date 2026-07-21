import 'package:flutter/material.dart';

class AdminVerificationTab extends StatelessWidget {
  const AdminVerificationTab({super.key});

  Widget _buildLawyerCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xffD4AF37), width: 2),
                  ),
                  child: const CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    backgroundImage: AssetImage('assets/images/placeholder_lawyer.png'), // Placeholder or just use Icon
                    child: Icon(Icons.person, size: 24, color: Color(0xff021B5B)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Adv. Ramesh Kumar", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xff021B5B))),
                      Text("Specialization: Criminal Law", style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text("Exp: 5 Years", style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Divider(height: 1, color: Color(0xffF0F0F0)),
            ),
            Row(
              children: const [
                Expanded(child: Text("Enrollment No:", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87))),
                Expanded(child: Text("KAR/1234/2018", style: TextStyle(fontSize: 13, color: Colors.black87))),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: const [
                Expanded(child: Text("Bar Council No:", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87))),
                Expanded(child: Text("BCI/4567", style: TextStyle(fontSize: 13, color: Colors.black87))),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.file_present, color: Colors.blue, size: 16),
                  const SizedBox(width: 8),
                  const Text("3 Certificates Uploaded", style: TextStyle(color: Colors.blue, fontSize: 13, fontWeight: FontWeight.w500)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {},
                    child: const Text("View Docs", style: TextStyle(color: Color(0xff021B5B), fontWeight: FontWeight.bold, fontSize: 13)),
                  )
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text("Reject", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                    child: const Text("Approve", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildClerkCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xffD4AF37), width: 2),
                  ),
                  child: const CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 24, color: Color(0xff021B5B)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Suresh Menon", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xff021B5B))),
                      Text("Designation: Senior Clerk", style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text("Court: High Court of Karnataka", style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Divider(height: 1, color: Color(0xffF0F0F0)),
            ),
            Row(
              children: const [
                Expanded(child: Text("Employee ID:", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87))),
                Expanded(child: Text("EMP98765", style: TextStyle(fontSize: 13, color: Colors.black87))),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: const [
                Expanded(child: Text("Govt ID:", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87))),
                Expanded(child: Text("AADHAAR/PAN", style: TextStyle(fontSize: 13, color: Colors.black87))),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.file_present, color: Colors.blue, size: 16),
                  const SizedBox(width: 8),
                  const Text("Appointment Letter", style: TextStyle(color: Colors.blue, fontSize: 13, fontWeight: FontWeight.w500)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {},
                    child: const Text("View Docs", style: TextStyle(color: Color(0xff021B5B), fontWeight: FontWeight.bold, fontSize: 13)),
                  )
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text("Reject", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                    child: const Text("Approve", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            labelColor: Color(0xff021B5B),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xffD4AF37),
            tabs: [
              Tab(text: "Lawyers"),
              Tab(text: "Bench Clerks"),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                /// Lawyers Tab
                const Center(
                  child: Text(
                    "No pending lawyer verifications",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
                
                /// Bench Clerks Tab
                const Center(
                  child: Text(
                    "No pending clerk verifications",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
