import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class KeuanganScreen extends StatelessWidget {
  const KeuanganScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keuangan Madrasah')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _FinanceCard(
                          label: 'Pemasukan',
                          value: 'Rp 45.500.000',
                          color: AppColors.success,
                          icon: Icons.trending_up,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _FinanceCard(
                          label: 'Pengeluaran',
                          value: 'Rp 28.200.000',
                          color: AppColors.error,
                          icon: Icons.trending_down,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  _BalanceRow(label: 'Saldo', value: 'Rp 17.300.000'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Riwayat Transaksi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _TransactionCard(title: 'SPP Bulan Mei', amount: '+ Rp 2.500.000', type: 'income', date: '10 Mei 2026'),
          _TransactionCard(title: 'Pembelian Alat Lab', amount: '- Rp 5.000.000', type: 'expense', date: '8 Mei 2026'),
          _TransactionCard(title: 'SPP Bulan April', amount: '+ Rp 2.500.000', type: 'income', date: '10 Apr 2026'),
          _TransactionCard(title: 'Gaji Guru', amount: '- Rp 15.000.000', type: 'expense', date: '1 Apr 2026'),
        ],
      ),
    );
  }
}

class _FinanceCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _FinanceCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _BalanceRow extends StatelessWidget {
  final String label;
  final String value;

  const _BalanceRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
      ],
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final String title;
  final String amount;
  final String type;
  final String date;

  const _TransactionCard({required this.title, required this.amount, required this.type, required this.date});

  @override
  Widget build(BuildContext context) {
    final isIncome = type == 'income';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward, color: isIncome ? AppColors.success : AppColors.error),
        title: Text(title),
        subtitle: Text(date),
        trailing: Text(
          amount,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isIncome ? AppColors.success : AppColors.error,
          ),
        ),
      ),
    );
  }
}
