import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../bloc/wallet_bloc.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  @override
  void initState() {
    super.initState();
    context.read<WalletBloc>().add(const LoadWalletEvent());
  }

  void _showRechargeSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const _RechargeSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const _TransactionHistoryPage()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          if (state is WalletLoading) {
            return const LoadingIndicator();
          }

          if (state is WalletError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<WalletBloc>().add(const LoadWalletEvent());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is WalletLoaded) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Balance card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(
                            'Available Balance',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${AppConstants.currencySymbol}${state.balance.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _StatItem(
                                label: 'Total Spent',
                                value: '${AppConstants.currencySymbol}${state.totalSpent.toStringAsFixed(0)}',
                              ),
                              _StatItem(
                                label: 'Total Calls',
                                value: '${state.totalCalls}',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Recharge button
                  ElevatedButton.icon(
                    onPressed: _showRechargeSheet,
                    icon: const Icon(Icons.add),
                    label: const Text('Recharge Wallet'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Cashback info
                  Card(
                    color: AppTheme.secondaryColor.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.celebration,
                            color: AppTheme.secondaryColor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cashback Offer!',
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: AppTheme.secondaryColor,
                                  ),
                                ),
                                Text(
                                  'Get ${(AppConstants.cashbackPercentage * 100).toInt()}% cashback on recharges of ${AppConstants.currencySymbol}${AppConstants.cashbackThreshold.toInt()} or more',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Recent transactions
                  Text(
                    'Recent Transactions',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  if (state.recentTransactions.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No transactions yet',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textHint,
                          ),
                        ),
                      ),
                    )
                  else
                    ...state.recentTransactions.map((tx) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: tx.type == 'credit'
                                ? AppTheme.successColor.withOpacity(0.2)
                                : AppTheme.errorColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            tx.type == 'credit' ? Icons.arrow_downward : Icons.arrow_upward,
                            color: tx.type == 'credit'
                                ? AppTheme.successColor
                                : AppTheme.errorColor,
                          ),
                        ),
                        title: Text(tx.description ?? 'Transaction'),
                        subtitle: Text(
                          '${tx.type == 'credit' ? '+' : '-'}${AppConstants.currencySymbol}${tx.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: tx.type == 'credit'
                                ? AppTheme.successColor
                                : AppTheme.errorColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: Text(
                          _formatDate(tx.createdAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    )),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) {
      return 'Today';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _RechargeSheet extends StatefulWidget {
  const _RechargeSheet();

  @override
  State<_RechargeSheet> createState() => _RechargeSheetState();
}

class _RechargeSheetState extends State<_RechargeSheet> {
  final _amountController = TextEditingController();
  String _selectedPaymentMethod = 'razorpay';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _presetAmounts = [
    {'amount': 100.0, 'bonus': 0},
    {'amount': 250.0, 'bonus': 0},
    {'amount': 500.0, 'bonus': 50},
    {'amount': 1000.0, 'bonus': 100},
  ];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _recharge() {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    setState(() => _isLoading = true);
    context.read<WalletBloc>().add(RechargeWalletEvent(
      amount: amount,
      paymentMethod: _selectedPaymentMethod,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WalletBloc, WalletState>(
      listener: (context, state) {
        if (state is RechargeSuccess) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Recharged ${AppConstants.currencySymbol}${state.amount.toStringAsFixed(0)}! '
                '${state.cashback > 0 ? 'You received ${AppConstants.currencySymbol}${state.cashback.toStringAsFixed(0)} cashback!' : ''}',
              ),
              backgroundColor: AppTheme.successColor,
            ),
          );
          context.read<WalletBloc>().add(const LoadWalletEvent());
        } else if (state is WalletError) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recharge Wallet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            // Preset amounts
            Text(
              'Quick select',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _presetAmounts.map((preset) {
                return GestureDetector(
                  onTap: () {
                    _amountController.text = preset['amount'].toString();
                    setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.dividerColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${AppConstants.currencySymbol}${preset['amount'].toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (preset['bonus'] > 0)
                          Text(
                            '+${AppConstants.currencySymbol}${preset['bonus']}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.successColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            // Custom amount
            Text(
              'Or enter custom amount',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixText: '${AppConstants.currencySymbol} ',
                hintText: '0.00',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),
            // Payment method
            Text(
              'Payment Method',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Razorpay'),
                  selected: _selectedPaymentMethod == 'razorpay',
                  onSelected: (_) => setState(() => _selectedPaymentMethod = 'razorpay'),
                ),
                ChoiceChip(
                  label: const Text('Stripe'),
                  selected: _selectedPaymentMethod == 'stripe',
                  onSelected: (_) => setState(() => _selectedPaymentMethod = 'stripe'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _recharge,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Proceed to Payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionHistoryPage extends StatelessWidget {
  const _TransactionHistoryPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
      ),
      body: BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          if (state is TransactionHistoryLoaded) {
            if (state.transactions.isEmpty) {
              return const Center(
                child: Text('No transactions found'),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.transactions.length,
              itemBuilder: (context, index) {
                final tx = state.transactions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: tx.type == 'credit'
                            ? AppTheme.successColor.withOpacity(0.2)
                            : AppTheme.errorColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        tx.type == 'credit' ? Icons.arrow_downward : Icons.arrow_upward,
                        color: tx.type == 'credit'
                            ? AppTheme.successColor
                            : AppTheme.errorColor,
                      ),
                    ),
                    title: Text(tx.description ?? 'Transaction'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${tx.type == 'credit' ? '+' : '-'}${AppConstants.currencySymbol}${tx.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: tx.type == 'credit'
                                ? AppTheme.successColor
                                : AppTheme.errorColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Balance: ${AppConstants.currencySymbol}${tx.runningBalance.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    trailing: Text(
                      _formatDate(tx.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            );
          }

          return const LoadingIndicator();
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}