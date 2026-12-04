import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proyekakhir_app/data/models/category_model.dart';
import 'package:proyekakhir_app/data/models/transaction_model.dart';
import 'package:proyekakhir_app/data/repositories/local_auth_repository.dart';
import 'package:proyekakhir_app/data/repositories/transaction_repository.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_event.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final LocalAuthRepository _authRepository = LocalAuthRepository();
  final TransactionRepository _repository = TransactionRepository();

  TransactionBloc() : super(TransactionInitial()) {
    on<LoadTransactions>((event, emit) async {
      final user = await _authRepository.getCurrentUser();
      if (user == null) {
        emit(TransactionError('Sesi berakhir, silakan login kembali.'));
        return;
      }

      if (state is! TransactionLoaded) {
        emit(TransactionLoading());
      }

      try {
        emit(await _loadFreshState(user.id));
      } catch (error) {
        emit(TransactionError(error.toString()));
      }
    });

    on<LoadMonthlyStats>((event, emit) async {
      if (state is TransactionLoaded) {
        final current = state as TransactionLoaded;
        final stats = _repository.calculateMonthlyStats(current.transactions);
        emit(current.copyWith(monthlyStats: stats));
      } else {
        add(LoadTransactions());
      }
    });

    on<AddTransaction>((event, emit) async {
      final user = await _authRepository.getCurrentUser();
      if (user == null) return;

      if (state is TransactionLoaded) {
        emit((state as TransactionLoaded).copyWith(isSubmitting: true));
      }

      try {
        await _repository.addTransaction(
          userId: user.id,
          amount: event.amount,
          description: event.description,
          type: event.type,
          categoryId: event.categoryId,
        );
        emit(await _loadFreshState(
          user.id,
          actionMessage: 'Transaksi berhasil ditambahkan',
        ));
      } catch (error) {
        emit(TransactionError(error.toString()));
      }
    });

    on<UpdateTransaction>((event, emit) async {
      final user = await _authRepository.getCurrentUser();
      if (user == null) return;

      if (state is TransactionLoaded) {
        emit((state as TransactionLoaded).copyWith(isSubmitting: true));
      }

      try {
        await _repository.updateTransaction(
          id: event.id,
          amount: event.amount,
          description: event.description,
          type: event.type,
          categoryId: event.categoryId,
        );
        emit(await _loadFreshState(
          user.id,
          actionMessage: 'Transaksi berhasil diperbarui',
        ));
      } catch (error) {
        emit(TransactionError(error.toString()));
      }
    });

    on<DeleteTransaction>((event, emit) async {
      final user = await _authRepository.getCurrentUser();
      if (user == null) return;

      try {
        await _repository.deleteTransaction(event.id);
        emit(await _loadFreshState(
          user.id,
          actionMessage: 'Transaksi dihapus',
        ));
      } catch (error) {
        emit(TransactionError(error.toString()));
      }
    });
  }

  Future<TransactionLoaded> _loadFreshState(
    String userId, {
    String? actionMessage,
  }) async {
    final txFuture = _repository.fetchTransactions(userId);
    final catFuture = _repository.fetchCategories();

    final List<TransactionModel> transactions = await txFuture;
    final List<CategoryModel> categories = await catFuture;
    final List<MonthlyStat> monthlyStats =
        _repository.calculateMonthlyStats(transactions);

    return TransactionLoaded(
      transactions: transactions,
      categories: categories,
      monthlyStats: monthlyStats,
      actionMessage: actionMessage,
    );
  }
}
