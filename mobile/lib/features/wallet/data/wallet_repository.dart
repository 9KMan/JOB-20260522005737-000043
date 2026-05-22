import '../../../../core/network/api_client.dart';
import '../../../../core/constants/app_constants.dart';
import 'models/wallet_models.dart';

class WalletRepository {
  final ApiClient _apiClient;

  WalletRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<WalletResult> getWallet() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>('/api/v1/wallet');

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        return WalletResult(
          isSuccess: true,
          wallet: WalletModel.fromJson(data['wallet'] ?? data),
          recentTransactions: (data['recentTransactions'] ?? data['recent_transactions'] ?? [])
              .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }

      return WalletResult(
        isSuccess: false,
        message: response.data?['message'] ?? 'Failed to load wallet',
      );
    } catch (e) {
      return WalletResult(isSuccess: false, message: e.toString());
    }
  }

  Future<WalletResult> recharge({
    required double amount,
    required String paymentMethod,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/v1/wallet/recharge',
        data: {
          'amount': amount,
          'paymentMethod': paymentMethod,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        
        // Calculate cashback if amount meets threshold
        double cashback = 0;
        if (amount >= AppConstants.cashbackThreshold) {
          cashback = amount * AppConstants.cashbackPercentage;
        }

        return WalletResult(
          isSuccess: true,
          cashback: cashback,
        );
      }

      return WalletResult(
        isSuccess: false,
        message: response.data?['message'] ?? 'Recharge failed',
      );
    } catch (e) {
      return WalletResult(isSuccess: false, message: e.toString());
    }
  }

  Future<WalletResult> getTransactionHistory({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/v1/wallet/transactions',
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        final transactionsList = (data['transactions'] ?? [])
            .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return WalletResult(
          isSuccess: true,
          transactions: transactionsList,
          totalCount: data['totalCount'] ?? data['total_count'] ?? transactionsList.length,
        );
      }

      return WalletResult(
        isSuccess: false,
        message: response.data?['message'] ?? 'Failed to load transactions',
      );
    } catch (e) {
      return WalletResult(isSuccess: false, message: e.toString());
    }
  }
}