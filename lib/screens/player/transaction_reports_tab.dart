import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/rental_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';

class TransactionReportsTab extends StatefulWidget {
  const TransactionReportsTab({super.key});

  @override
  State<TransactionReportsTab> createState() => _TransactionReportsTabState();
}

class _TransactionReportsTabState extends State<TransactionReportsTab> {
  final _service = RentalService();
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  bool _updating = false;

  bool _sameDay(Object? value) {
    final date = value is Timestamp ? value.toDate() : null;
    return date != null && DateUtils.isSameDay(date.toLocal(), _date);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() => _date = DateUtils.dateOnly(picked));
    }
  }

  Future<void> _returnRental(String id) async {
    setState(() => _updating = true);
    try {
      await _service.markReturned(id);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Return recorded')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not record return: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _service.watchRentals(),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Unable to load transactions. Check your connection and Firestore permissions.\n${snapshot.error}',
              textAlign: TextAlign.center,
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }

      final rentals = snapshot.data!;
      final events =
          <
            ({
              DateTime at,
              String type,
              QueryDocumentSnapshot<Map<String, dynamic>> doc,
            })
          >[];
      for (final doc in rentals) {
        final data = doc.data();
        final rentedAt = data['rentedAt'];
        final returnedAt = data['returnedAt'];
        if (_sameDay(rentedAt)) {
          events.add((
            at: (rentedAt as Timestamp).toDate(),
            type: 'Rental',
            doc: doc,
          ));
        }
        if (_sameDay(returnedAt)) {
          events.add((
            at: (returnedAt as Timestamp).toDate(),
            type: 'Return',
            doc: doc,
          ));
        }
      }
      events.sort((a, b) => b.at.compareTo(a.at));
      final rentalCount = events.where((e) => e.type == 'Rental').length;
      final returnCount = events.length - rentalCount;

      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 40,
                  color: AppTheme.court,
                ),
                SizedBox(height: 12),
                Text(
                  'Daily Transaction Report',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Review rentals and returns recorded on the selected date.',
                  style: TextStyle(color: AppTheme.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(DateFormat('EEEE, d MMMM yyyy').format(_date)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'Rentals',
                  value: '$rentalCount',
                  icon: Icons.arrow_outward,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                  label: 'Returns',
                  value: '$returnCount',
                  icon: Icons.assignment_return_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (events.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 36),
              child: Column(
                children: [
                  Icon(
                    Icons.event_busy_outlined,
                    size: 42,
                    color: AppTheme.muted,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No transactions on this date',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navy,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Choose another date or check back later.',
                    style: TextStyle(color: AppTheme.muted),
                  ),
                ],
              ),
            )
          else
            ...events.map((event) {
              final data = event.doc.data();
              final items = (data['items'] as List<dynamic>? ?? const [])
                  .whereType<Map>()
                  .toList();
              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              event.type,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.navy,
                              ),
                            ),
                          ),
                          Text(
                            DateFormat('h:mm a').format(event.at.toLocal()),
                            style: const TextStyle(color: AppTheme.muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${data['playerName'] ?? 'Player'} · ${data['playerId'] ?? ''}',
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                      const Divider(height: 18),
                      for (final item in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item['quantity'] ?? 0} × ${item['equipmentName'] ?? 'Equipment'}',
                                ),
                              ),
                              Text(money((item['subtotal'] as num?) ?? 0)),
                            ],
                          ),
                        ),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Total rental',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            money((data['total'] as num?) ?? 0),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.court,
                            ),
                          ),
                        ],
                      ),
                      if (event.type == 'Rental' &&
                          data['status'] != 'returned') ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _updating
                                ? null
                                : () => _returnRental(event.doc.id),
                            icon: const Icon(Icons.assignment_return_outlined),
                            label: const Text('Record return'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      );
    },
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppTheme.court),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppTheme.muted)),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.navy,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
