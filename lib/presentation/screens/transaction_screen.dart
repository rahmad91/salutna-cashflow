import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:proyekakhir_app/core/theme/app_theme.dart';
import 'package:proyekakhir_app/core/utils/responsive.dart';
import 'package:proyekakhir_app/data/models/transaction_model.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_bloc.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_event.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_state.dart';
import 'package:proyekakhir_app/presentation/widgets/transaction_tile.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _typeFilter = 'all'; // 'all', 'income', 'expense'

  @override
  void initState() {
    super.initState();
    final state = context.read<TransactionBloc>().state;
    if (state is! TransactionLoaded) {
      context.read<TransactionBloc>().add(LoadTransactions());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Semua Transaksi'),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 920,
          padding: Responsive.pagePadding(context),
          child: Column(
            children: [
              // Search & Filter Controls
              TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _searchQuery = value.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Cari catatan transaksi...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _FilterChip(
                    label: 'Semua',
                    selected: _typeFilter == 'all',
                    onTap: () => setState(() => _typeFilter = 'all'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Pemasukan',
                    selected: _typeFilter == 'income',
                    onTap: () => setState(() => _typeFilter = 'income'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Pengeluaran',
                    selected: _typeFilter == 'expense',
                    onTap: () => setState(() => _typeFilter = 'expense'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Transaction List
              Expanded(
                child: BlocBuilder<TransactionBloc, TransactionState>(
                  builder: (context, state) {
                    if (state is TransactionLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state is TransactionError) {
                      return Center(child: Text(state.message));
                    }
                    if (state is! TransactionLoaded) {
                      return const Center(child: Text('Belum ada data'));
                    }

                    final filtered = state.transactions.where((tx) {
                      final matchesType =
                          _typeFilter == 'all' || tx.type == _typeFilter;
                      final matchesQuery = _searchQuery.isEmpty ||
                          tx.description.toLowerCase().contains(_searchQuery) ||
                          state
                              .categoryName(tx.categoryId)
                              .toLowerCase()
                              .contains(_searchQuery);
                      return matchesType && matchesQuery;
                    }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 48,
                              color: AppTheme.textMuted,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Tidak ada transaksi yang cocok',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Group by Month Year
                    final Map<String, List<TransactionModel>> grouped = {};
                    for (final tx in filtered) {
                      final key = DateFormat('MMMM yyyy').format(tx.createdAt);
                      grouped.putIfAbsent(key, () => []).add(tx);
                    }

                    final entries = grouped.entries.toList();

                    return RefreshIndicator(
                      onRefresh: () async {
                        context.read<TransactionBloc>().add(LoadTransactions());
                      },
                      child: ListView.builder(
                        itemCount: entries.length,
                        itemBuilder: (context, index) {
                          final group = entries[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Text(
                                  group.key,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ),
                              ...group.value.map(
                                (tx) => TransactionTile(
                                  transaction: tx,
                                  categoryName:
                                      state.categoryName(tx.categoryId),
                                  onEdit: () => _showEditDialog(
                                    context,
                                    tx,
                                    state,
                                  ),
                                  onDelete: () =>
                                      _confirmDelete(context, tx.id),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: const Text(
            'Tindakan ini tidak dapat dibatalkan. Data transaksi akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.expense),
            onPressed: () {
              context
                  .read<TransactionBloc>()
                  .add(DeleteTransaction(id: id));
              Navigator.pop(dialogCtx);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    TransactionModel tx,
    TransactionLoaded loadedState,
  ) {
    final amountCtrl = TextEditingController(
      text: tx.amount.toStringAsFixed(0),
    );
    final descCtrl = TextEditingController(text: tx.description);
    String type = tx.type;
    String categoryId = tx.categoryId;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Transaksi'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Jenis'),
                  items: const [
                    DropdownMenuItem(value: 'income', child: Text('Pemasukan')),
                    DropdownMenuItem(
                        value: 'expense', child: Text('Pengeluaran')),
                  ],
                  onChanged: (val) {
                    if (val != null) setDialogState(() => type = val);
                  },
                ),
                if (loadedState.categories.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: loadedState.categories
                            .any((c) => c.id == categoryId)
                        ? categoryId
                        : loadedState.categories.first.id,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: loadedState.categories
                        .map((c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => categoryId = val);
                    },
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final amount = double.tryParse(amountCtrl.text) ?? tx.amount;
                context.read<TransactionBloc>().add(
                      UpdateTransaction(
                        id: tx.id,
                        amount: amount,
                        description: descCtrl.text.trim(),
                        type: type,
                        categoryId: categoryId,
                      ),
                    );
                Navigator.pop(dialogCtx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppTheme.primary.withValues(alpha: 0.14),
      labelStyle: TextStyle(
        color: selected ? AppTheme.primary : AppTheme.textSecondary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      onSelected: (_) => onTap(),
    );
  }
}
