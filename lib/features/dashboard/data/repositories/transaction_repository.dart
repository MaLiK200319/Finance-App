import 'package:finance/features/dashboard/data/models/transaction_model.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transaction_repository.g.dart';

@riverpod
TransactionRepository transactionRepository(TransactionRepositoryRef ref) {
  return TransactionRepository();
}

class TransactionRepository {
  static const String boxName = 'transactions_box';

  Future<Box<TransactionModel>> _getBox() async {
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box<TransactionModel>(boxName);
    }
    return await Hive.openBox<TransactionModel>(boxName);
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final box = await _getBox();
    return box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    final box = await _getBox();
    await box.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }
}
