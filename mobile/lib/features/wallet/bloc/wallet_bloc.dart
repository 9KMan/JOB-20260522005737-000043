import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/wallet_repository.dart';

// Events
abstract class WalletEvent extends Equatable {
  const WalletEvent();
  @override
  List<Object?> get props => [];
}

class LoadWalletEvent extends WalletEvent {
  const LoadWalletEvent();
}

class RechargeWalletEvent extends WalletEvent {
  final double amount;
  final String paymentMethod;

  const RechargeWalletEvent({
    required this.amount,
    required this.paymentMethod,
  });

  @override
  List<Object?> get props => [amount, paymentMethod];
}

class LoadTransactionHistoryEvent extends WalletEvent {
  final int page;
  final int pageSize;

  const LoadTransactionHistoryEvent({
    this.page = 1,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [page, pageSize];
}

// States
abstract class WalletState extends Equatable {
  const WalletState();
  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {
  const WalletInitial();
}

class WalletLoading extends WalletState {
  const WalletLoading();
}

class WalletLoaded extends WalletState {
  final double balance;
  final double totalSpent;
  final int totalCalls;
  final List<TransactionModel> recentTransactions;

  const WalletLoaded({
    required this.balance,
    required this.totalSpent,
    required this.totalCalls,
    required this.recentTransactions,
  });

  @override
  List<Object?> get props => [balance, totalSpent, totalCalls, recentTransactions];
}

class RechargeSuccess extends WalletState {
  final double amount;
  final double cashback;

  const RechargeSuccess({
    required this.amount,
    required this.cashback,
  });

  @override
  List<Object?> get props => [amount, cashback];
}

class WalletError extends WalletState {
  final String message;

  const WalletError(this.message);

  @override
  List<Object?> get props => [message];
}

class TransactionHistoryLoaded extends WalletState {
  final List<TransactionModel> transactions;
  final int totalCount;
  final int currentPage;
  final bool hasMore;

  const TransactionHistoryLoaded({
    required this.transactions,
    required this.totalCount,
    required this.currentPage,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [transactions, totalCount, currentPage, hasMore];
}

// Transaction Model
class TransactionModel {
  final String id;
  final String type; // 'credit' or 'debit'
  final double amount;
  final double runningBalance;
  final String? description;
  final String? referenceId;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.runningBalance,
    this.description,
    this.referenceId,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      runningBalance: (json['runningBalance'] ?? json['running_balance'] ?? 0).toDouble(),
      description: json['description'],
      referenceId: json['referenceId'] ?? json['reference_id'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

// BLoC
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final WalletRepository _walletRepository;

  WalletBloc({required WalletRepository walletRepository})
      : _walletRepository = walletRepository,
        super(const WalletInitial()) {
    on<LoadWalletEvent>(_onLoadWallet);
    on<RechargeWalletEvent>(_onRechargeWallet);
    on<LoadTransactionHistoryEvent>(_onLoadTransactionHistory);
  }

  Future<void> _onLoadWallet(LoadWalletEvent event, Emitter<WalletState> emit) async {
    emit(const WalletLoading());

    try {
      final result = await _walletRepository.getWallet();

      if (result.isSuccess && result.wallet != null) {
        emit(WalletLoaded(
          balance: result.wallet!.balance,
          totalSpent: result.wallet!.totalSpent,
          totalCalls: result.wallet!.totalCalls,
          recentTransactions: result.recentTransactions ?? [],
        ));
      } else {
        emit(WalletError(result.message ?? 'Failed to load wallet'));
      }
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  Future<void> _onRechargeWallet(RechargeWalletEvent event, Emitter<WalletState> emit) async {
    emit(const WalletLoading());

    try {
      final result = await _walletRepository.recharge(
        amount: event.amount,
        paymentMethod: event.paymentMethod,
      );

      if (result.isSuccess) {
        emit(RechargeSuccess(
          amount: event.amount,
          cashback: result.cashback ?? 0,
        ));
      } else {
        emit(WalletError(result.message ?? 'Recharge failed'));
      }
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }

  Future<void> _onLoadTransactionHistory(
    LoadTransactionHistoryEvent event,
    Emitter<WalletState> emit,
  ) async {
    try {
      final result = await _walletRepository.getTransactionHistory(
        page: event.page,
        pageSize: event.pageSize,
      );

      if (result.isSuccess && result.transactions != null) {
        emit(TransactionHistoryLoaded(
          transactions: result.transactions!,
          totalCount: result.totalCount ?? 0,
          currentPage: event.page,
          hasMore: result.transactions!.length >= event.pageSize,
        ));
      } else {
        emit(WalletError(result.message ?? 'Failed to load transactions'));
      }
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }
}