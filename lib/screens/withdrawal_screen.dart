import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rozana_cash/providers/PostApis.dart';
import '../providers/game_provider.dart';
import '../widgets/casino_widgets.dart';

class WithdrawalScreen extends StatefulWidget {
  const WithdrawalScreen({super.key});

  @override
  State<WithdrawalScreen> createState() => _WithdrawalScreenState();
}

class _WithdrawalScreenState extends State<WithdrawalScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isProcessing = false;
  int _selectedTabIndex = 0;

  // UPI Form Controllers
  final _upiIdController = TextEditingController();
  final _upiNameController = TextEditingController();
  final _upiAmountController = TextEditingController();

  // Bank Form Controllers
  final _bankAmountController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _confirmAccountController = TextEditingController();
  final _ifscController = TextEditingController();
  final _accountHolderController = TextEditingController();
  final _bankNameController = TextEditingController();

  // Form Keys
  final _upiFormKey = GlobalKey<FormState>();
  final _bankFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _selectedTabIndex = _tabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _upiIdController.dispose();
    _upiNameController.dispose();
    _upiAmountController.dispose();
    _bankAmountController.dispose();
    _accountNumberController.dispose();
    _confirmAccountController.dispose();
    _ifscController.dispose();
    _accountHolderController.dispose();
    _bankNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        return Scaffold(
          body: CasinoBackground(
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  _buildHeader(context, gameProvider),

                  // Content - Make it flexible to avoid overflow
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Current balance
                          BalanceCard(
                            balance: gameProvider.userBalance,
                            spins: gameProvider.availableSpins,
                          ),

                          const SizedBox(height: 16),

                          // Minimum withdrawal notice
                          _buildMinimumNotice(gameProvider),

                          const SizedBox(height: 20),

                          // Withdrawal tabs - Updated design
                          _buildWithdrawalTabs(gameProvider),

                          // Add bottom padding to ensure content doesn't get cut off
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, GameProvider gameProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Expanded(
            child: NeonText(
              text: '💰 WITHDRAW MONEY',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              glowing: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMinimumNotice(GameProvider gameProvider) {
    final canWithdraw = gameProvider.canWithdraw;
    final minAmount = GameProvider.MIN_WITHDRAWAL_AMOUNT;
    final currentBalance = gameProvider.userBalance;

    return CasinoCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                canWithdraw ? Icons.check_circle : Icons.info,
                color: canWithdraw
                    ? CasinoTheme.neonGreen
                    : CasinoTheme.accentOrange,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: NeonText(
                  text: canWithdraw
                      ? 'Ready to Withdraw!'
                      : 'Withdrawal Requirements',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: canWithdraw
                      ? CasinoTheme.neonGreen
                      : CasinoTheme.primaryGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: canWithdraw
                  ? CasinoTheme.neonGreen.withValues(alpha: 0.1)
                  : CasinoTheme.accentOrange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: canWithdraw
                    ? CasinoTheme.neonGreen
                    : CasinoTheme.accentOrange,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NeonText(
                  text: 'Minimum Withdrawal: ₹500',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: CasinoTheme.primaryGold,
                ),
                const SizedBox(height: 8),
                NeonText(
                  text:
                      'Current Balance: ₹${currentBalance.toStringAsFixed(0)}',
                  fontSize: 14,
                  color: Colors.black,
                ),
                if (!canWithdraw) ...[
                  const SizedBox(height: 8),
                  NeonText(
                    text:
                        'You need ₹${(minAmount - currentBalance).toStringAsFixed(0)} more to withdraw.',
                    fontSize: 14,
                    color: CasinoTheme.accentOrange,
                    fontWeight: FontWeight.bold,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawalTabs(GameProvider gameProvider) {
    return Column(
      children: [
        // Custom Toggle Buttons - Improved UI
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: CasinoTheme.primaryGold.withValues(alpha: 0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: CasinoTheme.primaryGold.withValues(alpha: 0.1),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    CasinoTheme.darkPurple.withValues(alpha: 0.8),
                    CasinoTheme.darkPurple.withValues(alpha: 0.6),
                  ],
                ),
              ),
              child: Row(
                children: [
                  // UPI Tab
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _tabController.animateTo(0);
                        setState(() {
                          _selectedTabIndex = 0;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          gradient: _selectedTabIndex == 0
                              ? CasinoTheme.goldGradient
                              : null,
                          borderRadius: BorderRadius.circular(28),
                          border: _selectedTabIndex == 0
                              ? Border.all(
                                  color: CasinoTheme.primaryGold,
                                  width: 2,
                                )
                              : null,
                          boxShadow: _selectedTabIndex == 0
                              ? [
                                  BoxShadow(
                                    color: CasinoTheme.primaryGold.withValues(
                                      alpha: 0.4,
                                    ),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.account_balance_wallet_outlined,
                              color: _selectedTabIndex == 0
                                  ? CasinoTheme.darkPurple
                                  : CasinoTheme.primaryGold,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            NeonText(
                              text: 'UPI',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _selectedTabIndex == 0
                                  ? CasinoTheme.darkPurple
                                  : CasinoTheme.primaryGold,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Bank Tab
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _tabController.animateTo(1);
                        setState(() {
                          _selectedTabIndex = 1;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          gradient: _selectedTabIndex == 1
                              ? CasinoTheme.goldGradient
                              : null,
                          borderRadius: BorderRadius.circular(28),
                          border: _selectedTabIndex == 1
                              ? Border.all(
                                  color: CasinoTheme.primaryGold,
                                  width: 2,
                                )
                              : null,
                          boxShadow: _selectedTabIndex == 1
                              ? [
                                  BoxShadow(
                                    color: CasinoTheme.primaryGold.withValues(
                                      alpha: 0.4,
                                    ),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.account_balance_outlined,
                              color: _selectedTabIndex == 1
                                  ? CasinoTheme.darkPurple
                                  : CasinoTheme.primaryGold,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            NeonText(
                              text: 'Bank',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _selectedTabIndex == 1
                                  ? CasinoTheme.darkPurple
                                  : CasinoTheme.primaryGold,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Tab Views - Remove fixed height to make it flexible
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _selectedTabIndex == 0
              ? _buildUPIWithdrawalForm(gameProvider)
              : _buildBankWithdrawalForm(gameProvider),
        ),
        SizedBox(height: 80),
      ],
    );
  }

  Widget _buildUPIWithdrawalForm(GameProvider gameProvider) {
    return Form(
      key: _upiFormKey,
      child: CasinoCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Important: Use min size
          children: [
            const NeonText(
              text: '💳 UPI Withdrawal Details',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: CasinoTheme.primaryGold,
            ),
            const SizedBox(height: 20),

            // Amount Field
            _buildAmountField(_upiAmountController, gameProvider),
            const SizedBox(height: 16),

            // UPI ID Field
            CasinoTextField(
              controller: _upiIdController,
              label: 'UPI ID',
              hint: 'example@paytm',
              prefixIcon: Icons.account_balance_wallet,
              validator: _validateUPIId,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),

            // Account Holder Name
            CasinoTextField(
              controller: _upiNameController,
              label: 'Account Holder Name',
              hint: 'Enter your full name',
              prefixIcon: Icons.person,
              validator: _validateName,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: CasinoButton(
                text: 'REQUEST UPI WITHDRAWAL',
                onPressed: () {
                  final token = gameProvider.jwtToken ?? '';
                  _processUPIWithdrawal(gameProvider, token);
                },
                isLoading: _isProcessing,
                icon: Icons.send,
                gradient: const LinearGradient(
                  colors: [CasinoTheme.primaryGold, CasinoTheme.accentOrange],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankWithdrawalForm(GameProvider gameProvider) {
    return Form(
      key: _bankFormKey,
      child: CasinoCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Important: Use min size
          children: [
            const NeonText(
              text: '🏦 Bank Transfer Details',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: CasinoTheme.primaryGold,
            ),
            const SizedBox(height: 20),

            // Amount Field
            _buildAmountField(_bankAmountController, gameProvider),
            const SizedBox(height: 16),

            // Account Number
            CasinoTextField(
              controller: _accountNumberController,
              label: 'Account Number',
              hint: 'Enter account number',
              prefixIcon: Icons.account_balance,
              validator: _validateAccountNumber,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Confirm Account Number
            CasinoTextField(
              controller: _confirmAccountController,
              label: 'Confirm Account Number',
              hint: 'Re-enter account number',
              prefixIcon: Icons.verified,
              validator: _validateConfirmAccount,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Account Holder Name
            CasinoTextField(
              controller: _accountHolderController,
              label: 'Account Holder Name',
              hint: 'Enter full name as per bank',
              prefixIcon: Icons.person,
              validator: _validateName,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // IFSC Code
            CasinoTextField(
              controller: _ifscController,
              label: 'IFSC Code',
              hint: 'Enter IFSC code',
              prefixIcon: Icons.business,
              validator: _validateIFSC,
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 16),

            // Bank Name
            CasinoTextField(
              controller: _bankNameController,
              label: 'Bank Name',
              hint: 'Enter bank name',
              prefixIcon: Icons.account_balance,
              validator: _validateBankName,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: CasinoButton(
                text: 'REQUEST BANK WITHDRAWAL',
                onPressed: () => _processBankWithdrawal(gameProvider),
                isLoading: _isProcessing,
                icon: Icons.send,
                gradient: const LinearGradient(
                  colors: [CasinoTheme.primaryGold, CasinoTheme.accentOrange],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountField(
    TextEditingController controller,
    GameProvider gameProvider,
  ) {
    return CasinoTextField(
      controller: controller,
      label: 'Withdrawal Amount',
      hint:
          'Enter amount (Min: ₹${GameProvider.MIN_WITHDRAWAL_AMOUNT.toInt()})',
      prefixIcon: Icons.currency_rupee,
      validator: (value) => _validateAmount(value, gameProvider),
      keyboardType: TextInputType.number,
      suffixWidget: TextButton(
        onPressed: () {
          controller.text = gameProvider.userBalance.toStringAsFixed(0);
        },
        child: const NeonText(
          text: 'MAX',
          fontSize: 12,
          color: CasinoTheme.primaryGold,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Validation Methods
  String? _validateAmount(String? value, GameProvider gameProvider) {
    if (value == null || value.isEmpty) {
      return 'Please enter withdrawal amount';
    }

    final amount = double.tryParse(value);
    if (amount == null) {
      return 'Please enter a valid amount';
    }

    if (amount < GameProvider.MIN_WITHDRAWAL_AMOUNT) {
      return 'Minimum withdrawal is ₹${GameProvider.MIN_WITHDRAWAL_AMOUNT.toInt()}';
    }

    if (amount > gameProvider.userBalance) {
      return 'Insufficient balance';
    }

    return null;
  }

  String? _validateUPIId(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter UPI ID';
    }

    if (!RegExp(r'^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z]{2,64}$').hasMatch(value)) {
      return 'Please enter a valid UPI ID';
    }

    return null;
  }

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter name';
    }

    if (value.length < 3) {
      return 'Name must be at least 3 characters';
    }

    return null;
  }

  String? _validateAccountNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter account number';
    }

    if (value.length < 9 || value.length > 18) {
      return 'Account number must be 9-18 digits';
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Account number should contain only numbers';
    }

    return null;
  }

  String? _validateConfirmAccount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm account number';
    }

    if (value != _accountNumberController.text) {
      return 'Account numbers do not match';
    }

    return null;
  }

  String? _validateIFSC(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter IFSC code';
    }

    if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(value)) {
      return 'Please enter a valid IFSC code';
    }

    return null;
  }

  String? _validateBankName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter bank name';
    }

    return null;
  }

  // Processing Methods
  Future<void> _processUPIWithdrawal(
    GameProvider gameProvider,
    String token,
  ) async {
    if (!_validateUPIFields()) return;
    if (!_validateMinimumBalance(gameProvider)) return;
    if (!_upiFormKey.currentState!.validate()) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final amount = double.parse(_upiAmountController.text); // ✅ double

      final response = await withdrawRequest(
        amount: amount.toInt(), // ✅ API expects int
        paymentMethod: "upi",
        upiId: _upiIdController.text.trim(),
        token: token,
      );

      if (response['status'] == 'success' || response['message'] != null) {
        await createTransaction(
          "withdrawal",
          amount, // ✅ double for transaction
          "txn_${DateTime.now().millisecondsSinceEpoch}",
          token: token,
        );
        _clearUPIForm();
        _showSuccessDialog('UPI Withdrawal Request Submitted');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "❌ Withdraw failed: ${response['error'] ?? 'Unknown error'}",
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Error: $e")));
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _processBankWithdrawal(GameProvider gameProvider) async {
    // First validate all mandatory fields
    if (!_validateBankFields()) {
      return;
    }

    // Then check minimum balance
    if (!_validateMinimumBalance(gameProvider)) {
      return;
    }

    // Proceed with form validation
    if (!_bankFormKey.currentState!.validate()) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final amount = double.parse(_bankAmountController.text);

      final success = await gameProvider.requestBankWithdrawal(
        amount: amount,
        accountNumber: _accountNumberController.text.trim(),
        accountHolderName: _accountHolderController.text.trim(),
        ifscCode: _ifscController.text.trim().toUpperCase(),
        bankName: _bankNameController.text.trim(),
      );
      // final success = await requestWithdrawal(
      //   amount: double.parse(_bankAmountController.text),
      //   paymentMethod: "bank",
      //   accountNumber: _accountNumberController.text.trim(),
      //   accountHolderName: _accountHolderController.text.trim(),
      //   ifscCode: _ifscController.text.trim().toUpperCase(),
      //   bankName: _bankNameController.text.trim(),
      // );

      if (success) {
        _clearBankForm();
        _showSuccessDialog('Bank Withdrawal Request Submitted');
      }
    } catch (e) {
      // Error is handled by GameProvider
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  // New validation methods for mandatory fields
  bool _validateUPIFields() {
    List<String> missingFields = [];

    if (_upiAmountController.text.trim().isEmpty) {
      missingFields.add('Withdrawal Amount');
    }
    if (_upiIdController.text.trim().isEmpty) {
      missingFields.add('UPI ID');
    }
    if (_upiNameController.text.trim().isEmpty) {
      missingFields.add('Account Holder Name');
    }

    if (missingFields.isNotEmpty) {
      _showValidationErrorDialog('UPI Details Incomplete', missingFields);
      return false;
    }
    return true;
  }

  bool _validateBankFields() {
    List<String> missingFields = [];

    if (_bankAmountController.text.trim().isEmpty) {
      missingFields.add('Withdrawal Amount');
    }
    if (_accountNumberController.text.trim().isEmpty) {
      missingFields.add('Account Number');
    }
    if (_confirmAccountController.text.trim().isEmpty) {
      missingFields.add('Confirm Account Number');
    }
    if (_accountHolderController.text.trim().isEmpty) {
      missingFields.add('Account Holder Name');
    }
    if (_ifscController.text.trim().isEmpty) {
      missingFields.add('IFSC Code');
    }
    if (_bankNameController.text.trim().isEmpty) {
      missingFields.add('Bank Name');
    }

    if (missingFields.isNotEmpty) {
      _showValidationErrorDialog('Bank Details Incomplete', missingFields);
      return false;
    }
    return true;
  }

  // Validate minimum balance requirement
  bool _validateMinimumBalance(GameProvider gameProvider) {
    const double minimumWithdrawal = 500.0;

    if (gameProvider.userBalance < minimumWithdrawal) {
      _showMinimumBalanceDialog(gameProvider.userBalance, minimumWithdrawal);
      return false;
    }
    return true;
  }

  // Show validation error dialog for missing fields
  void _showValidationErrorDialog(String title, List<String> missingFields) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.accentOrange, width: 2),
        ),
        title: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: CasinoTheme.accentOrange,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NeonText(
                text: title,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: CasinoTheme.accentOrange,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const NeonText(
              text: 'Please fill in the following mandatory fields:',
              fontSize: 14,
              color: Colors.white70,
            ),
            const SizedBox(height: 12),
            ...missingFields.map(
              (field) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(
                      Icons.circle,
                      color: CasinoTheme.accentOrange,
                      size: 6,
                    ),
                    const SizedBox(width: 8),
                    NeonText(
                      text: field,
                      fontSize: 14,
                      color: CasinoTheme.primaryGold,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          CasinoButton(
            text: 'OK',
            onPressed: () => Navigator.of(context).pop(),
            gradient: const LinearGradient(
              colors: [CasinoTheme.accentOrange, Colors.deepOrange],
            ),
          ),
        ],
      ),
    );
  }

  // Show minimum balance error dialog
  void _showMinimumBalanceDialog(
    double currentBalance,
    double minimumRequired,
  ) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.accentOrange, width: 2),
        ),
        title: Row(
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              color: CasinoTheme.accentOrange,
              size: 28,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: NeonText(
                text: 'Insufficient Balance',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: CasinoTheme.accentOrange,
              ),
            ),
          ],
        ),
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CasinoTheme.accentOrange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: CasinoTheme.accentOrange.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const NeonText(
                    text: 'Current Balance:',
                    fontSize: 14,
                    color: Colors.black,
                  ),
                  NeonText(
                    text: '₹${currentBalance.toStringAsFixed(0)}',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: CasinoTheme.primaryGold,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const NeonText(
                    text: 'Minimum Required:',
                    fontSize: 14,
                    color: Colors.black,
                  ),
                  NeonText(
                    text: '₹${minimumRequired.toStringAsFixed(0)}',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: CasinoTheme.neonGreen,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: CasinoTheme.accentOrange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'You need ₹${(minimumRequired - currentBalance).toStringAsFixed(0)} more to make a withdrawal. Minimum withdrawal amount is ₹500.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: CasinoButton(
                  text: 'Play More',
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                  },
                  gradient: const LinearGradient(
                    colors: [CasinoTheme.primaryGold, CasinoTheme.accentOrange],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CasinoButton(
                  text: 'OK',
                  onPressed: () => Navigator.of(context).pop(),
                  gradient: const LinearGradient(
                    colors: [CasinoTheme.accentOrange, Colors.deepOrange],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _clearUPIForm() {
    _upiAmountController.clear();
    _upiIdController.clear();
    _upiNameController.clear();
  }

  void _clearBankForm() {
    _bankAmountController.clear();
    _accountNumberController.clear();
    _confirmAccountController.clear();
    _ifscController.clear();
    _accountHolderController.clear();
    _bankNameController.clear();
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.primaryGold, width: 2),
        ),
        title: const NeonText(
          text: '✅ Request Submitted',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: CasinoTheme.neonGreen,
        ),
        content: NeonText(
          text:
              '$message\n\nYour withdrawal request has been submitted and will be processed within 24-48 hours.',
          color: Colors.white70,
        ),
        actions: [
          CasinoButton(
            text: 'OK',
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Return to main screen
            },
          ),
        ],
      ),
    );
  }
}
