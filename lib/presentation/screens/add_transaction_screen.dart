import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proyekakhir_app/core/theme/app_theme.dart';
import 'package:proyekakhir_app/core/utils/responsive.dart';
import 'package:proyekakhir_app/data/models/category_model.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_bloc.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_event.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_state.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class AddTransactionScreen extends StatefulWidget {
  final VoidCallback? onSuccess;

  const AddTransactionScreen({super.key, this.onSuccess});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _type = 'expense';
  String? _categoryId;

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _voicePreview = '';

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _speech.stop();
    super.dispose();
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    final available = await _speech.initialize(
      onError: (err) {
        if (!mounted) return;
        setState(() => _isListening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Suara tidak tersedia: ${err.errorMsg}')),
        );
      },
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) setState(() => _isListening = false);
        }
      },
    );

    if (!available) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Izin mikrofon atau layanan suara tidak tersedia'),
        ),
      );
      return;
    }

    setState(() {
      _isListening = true;
      _voicePreview = 'Mendengarkan... Contoh: "Makan siang 35000"';
    });

    await _speech.listen(
      listenOptions: stt.SpeechListenOptions(localeId: 'id_ID'),
      onResult: (result) {
        if (!mounted) return;
        final text = result.recognizedWords;
        setState(() => _voicePreview = text);
        if (result.finalResult && text.isNotEmpty) {
          _applyVoiceText(text);
        }
      },
    );
  }

  void _applyVoiceText(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('gaji') ||
        lower.contains('pemasukan') ||
        lower.contains('terima') ||
        lower.contains('masuk') ||
        lower.contains('bonus')) {
      _type = 'income';
    } else {
      _type = 'expense';
    }

    // Parse digits (supports e.g. "35000", "35.000", "35 ribu", "2 juta")
    final match = RegExp(r'(\d[\d\.,]*)\s*(ribu|rb|juta|jt)?').firstMatch(lower);
    if (match != null) {
      final rawNum = match.group(1)!.replaceAll('.', '').replaceAll(',', '');
      double value = double.tryParse(rawNum) ?? 0;
      final unit = match.group(2);
      if (unit == 'ribu' || unit == 'rb') value *= 1000;
      if (unit == 'juta' || unit == 'jt') value *= 1000000;
      if (value > 0) {
        _amountController.text = value.toStringAsFixed(0);
      }
    }

    _descriptionController.text = text;
    setState(() => _isListening = false);
  }

  void _submit(List<CategoryModel> categories) {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null && categories.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih kategori terlebih dahulu'),
          backgroundColor: AppTheme.expense,
        ),
      );
      return;
    }

    final amount = double.tryParse(
          _amountController.text.replaceAll('.', '').replaceAll(',', ''),
        ) ??
        0;

    context.read<TransactionBloc>().add(
          AddTransaction(
            amount: amount,
            description: _descriptionController.text.trim(),
            type: _type,
            categoryId: _categoryId ?? '',
          ),
        );

    _amountController.clear();
    _descriptionController.clear();
    setState(() {
      _categoryId = null;
      _voicePreview = '';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Transaksi berhasil disimpan'),
        backgroundColor: AppTheme.income,
      ),
    );
    widget.onSuccess?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Catat Transaksi'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 680,
            padding: Responsive.pagePadding(context),
            child: BlocBuilder<TransactionBloc, TransactionState>(
              builder: (context, state) {
                final categories = state is TransactionLoaded
                    ? state.categories
                    : <CategoryModel>[];
                final isSubmitting =
                    state is TransactionLoaded && state.isSubmitting;

                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Voice Input Banner
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: _isListening
                                ? AppTheme.primary.withValues(alpha: 0.1)
                                : AppTheme.surfaceVariant,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMd),
                            border: Border.all(
                              color: _isListening
                                  ? AppTheme.primary
                                  : AppTheme.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              IconButton.filled(
                                onPressed: _toggleVoiceInput,
                                style: IconButton.styleFrom(
                                  backgroundColor: _isListening
                                      ? AppTheme.expense
                                      : AppTheme.primary,
                                ),
                                icon: Icon(
                                  _isListening
                                      ? Icons.stop_rounded
                                      : Icons.mic_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isListening
                                          ? 'Sedang mendengarkan...'
                                          : 'Input Cepat via Suara',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _voicePreview.isNotEmpty
                                          ? _voicePreview
                                          : 'Ketuk mikrofon lalu ucapkan misal: "Kopi 25 ribu"',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Type Toggle
                        const Text(
                          'Jenis Transaksi',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'expense',
                              label: Text('Pengeluaran'),
                              icon: Icon(Icons.arrow_upward_rounded),
                            ),
                            ButtonSegment(
                              value: 'income',
                              label: Text('Pemasukan'),
                              icon: Icon(Icons.arrow_downward_rounded),
                            ),
                          ],
                          selected: {_type},
                          onSelectionChanged: (set) {
                            setState(() => _type = set.first);
                          },
                          style: ButtonStyle(
                            shape: WidgetStatePropertyAll(
                              RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusSm),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Amount Field
                        TextFormField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Nominal (Rp)',
                            hintText: '0',
                            prefixText: 'Rp ',
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Nominal tidak boleh kosong';
                            }
                            final parsed = double.tryParse(value);
                            if (parsed == null || parsed <= 0) {
                              return 'Masukkan nominal lebih dari 0';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [25000, 50000, 100000, 500000].map((val) {
                            return ActionChip(
                              label: Text(
                                val >= 1000
                                    ? 'Rp ${val ~/ 1000} rb'
                                    : 'Rp $val',
                              ),
                              onPressed: () {
                                _amountController.text = val.toString();
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),

                        // Description
                        TextFormField(
                          controller: _descriptionController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Catatan / Deskripsi',
                            hintText: 'Contoh: Makan siang, Gaji bulanan',
                            prefixIcon: Icon(Icons.notes_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Deskripsi tidak boleh kosong';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Categories
                        const Text(
                          'Kategori',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (categories.isEmpty)
                          const Text(
                            'Memuat kategori...',
                            style: TextStyle(color: AppTheme.textMuted),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: categories.map((cat) {
                              final selected = _categoryId == cat.id;
                              return ChoiceChip(
                                label: Text(cat.name),
                                selected: selected,
                                selectedColor:
                                    AppTheme.primary.withValues(alpha: 0.15),
                                labelStyle: TextStyle(
                                  color: selected
                                      ? AppTheme.primary
                                      : AppTheme.textPrimary,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                                onSelected: (_) {
                                  setState(() => _categoryId = cat.id);
                                },
                              );
                            }).toList(),
                          ),
                        const SizedBox(height: 28),

                        ElevatedButton.icon(
                          onPressed:
                              isSubmitting ? null : () => _submit(categories),
                          icon: isSubmitting
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check_rounded),
                          label: Text(
                            isSubmitting ? 'Menyimpan...' : 'Simpan Transaksi',
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
