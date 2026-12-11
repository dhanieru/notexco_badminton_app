import 'package:flutter/material.dart';

import 'membership_screen.dart';
import 'membership_list_screen.dart';

class MembershipHomeScreen extends StatelessWidget {
  const MembershipHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Membership')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Paket Membership',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Nikmati jadwal bermain rutin setiap minggu.'),
          const SizedBox(height: 16),

          Card(
            child: ListTile(
              leading: const Icon(Icons.card_membership),
              title: const Text('My Membership'),
              subtitle: const Text('Kartu member dan riwayat membership'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MembershipListScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          _buildPackage(context, false),

          _buildPackage(context, true),

          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.card_membership),
            label: const Text('Daftar Membership'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MembershipScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPackage(BuildContext context, bool isPro) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isPro ? 'Pro Membership' : 'Standard Membership',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              isPro ? 'Rp850.000' : 'Rp550.000',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              isPro ? 'Hemat Rp110.000' : 'Hemat Rp90.000',
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text('Masa berlaku 28 hari'),
            const Divider(),
            Text(isPro ? 'Lapangan 4' : 'Lapangan 1, 2, atau 3'),
            const Text('4 pertemuan'),
            const Text('4 jam setiap pertemuan'),
            const Text('Total 16 jam bermain'),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MembershipScreen(initialIsPro: isPro),
                    ),
                  );
                },
                child: const Text('Pilih Paket'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
