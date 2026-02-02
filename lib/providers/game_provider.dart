import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:rozana_cash/providers/PostApis.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import '../models/user_model.dart';
import '../models/transaction_model.dart';
import '../models/spin_model.dart';
import 'PostApis.dart' as PostApis show signIn, initRecharge;

class GameProvider with ChangeNotifier {
  // Singleton pattern for better memory management
  static final GameProvider _instance = GameProvider._internal();
  factory GameProvider() => _instance;
  GameProvider._internal() {
    _initializeApp();
  }
  String? _jwtToken;
  String? get jwtToken => _jwtToken;
  void setToken(String token) {
    _jwtToken = token;
    notifyListeners();
  }

  void clearToken() {
    _jwtToken = null;
    notifyListeners();
  }

  // Core data
  User? _currentUser;
  final List<RechargePackage> _rechargePackages = [];
  final List<WheelPrize> _wheelPrizes = [];
  final List<WithdrawalRequest> _withdrawalRequests = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _availableSpins = 0;

  // First-time user tracking variables
  bool _isFirstTimeUser = false;
  int _firstTimeSpinsUsed = 0;
  double _firstTimeAccumulatedWinnings = 0.0;
  static const int FIRST_TIME_FREE_SPINS = 0;
  static const double FIRST_TIME_MIN_TOTAL = 450.0;
  static const double FIRST_TIME_MAX_TOTAL = 550.0;

  // Constants
  static const double MIN_WITHDRAWAL_AMOUNT = 500.0;

  // Base packages for dynamic pricing (amounts will be randomized)
  static const List<Map<String, dynamic>> _basePackages = [
    {
      'id': '1',
      'name': 'Starter Pack',
      'baseAmount': 88.0,
      'spins': 5,
      'minAmount': 86.0,
      'maxAmount': 89.0,
    },
    {
      'id': '2',
      'name': 'Value Pack',
      'baseAmount': 132.0,
      'spins': 10,
      'minAmount': 130.0,
      'maxAmount': 134.0,
    },
    {
      'id': '3',
      'name': 'Power Pack',
      'baseAmount': 225.0,
      'spins': 20,
      'minAmount': 223.0,
      'maxAmount': 226.0,
    },
    {
      'id': '4',
      'name': 'Mega Pack',
      'baseAmount': 352.0,
      'spins': 40,
      'minAmount': 350.0,
      'maxAmount': 353.0,
    },
  ];

  // Cache for optimization
  final Random _random = Random();
  WheelPrize? _currentSelectedPrize;
  SharedPreferences? _prefsCache;

  // Getters
  User? get currentUser => _currentUser;
  List<RechargePackage> get rechargePackages =>
      List.unmodifiable(_rechargePackages);
  List<WheelPrize> get wheelPrizes => List.unmodifiable(_wheelPrizes);
  List<WithdrawalRequest> get withdrawalRequests =>
      List.unmodifiable(_withdrawalRequests);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get availableSpins => _availableSpins;
  double get userBalance => _currentUser?.balance ?? 0.0;
  bool get canWithdraw => userBalance >= MIN_WITHDRAWAL_AMOUNT;
  void initializeUser(Map<String, dynamic> userData) {
    try {
      _currentUser = User(
        id: userData['_id'],
        name: userData['name'],
        email: userData['email'],
        balance: (userData['wallet_balance'] as num).toDouble(),
        totalSpins: userData['available_spins'],
        totalWinnings: 0.0, // agar backend me hai to use karo
        createdAt: DateTime.parse(userData['created_at']),
      );

      _availableSpins = userData['available_spins'];

      notifyListeners();
      debugPrint(
        "✅ User initialized: ${_currentUser!.name}, Balance: ₹${_currentUser!.balance}, Spins: $_availableSpins",
      );
    } catch (e) {
      _setError("Failed to initialize user: $e");
    }
  }

  Future<void> _initializeApp() async {
    Future.wait({});

    Future.error({});

    Future.value({});

    if (_wheelPrizes.isNotEmpty) return; // Already initialized

    _setLoading(true);
    try {
      // Initialize SharedPreferences once
      _prefsCache ??= await SharedPreferences.getInstance();

      // Parallel initialization for better performance
      await Future.wait([
        // loadUserData()
        loadRechargePackages(),
        _loadWheelPrizes(),
      ]);
    } catch (e) {
      _setError('Initialization failed: $e');
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  void _setError(String? error) {
    _errorMessage = error;
    debugPrint('GameProvider Error: $error');
    notifyListeners();
  }

  Future<Map<String, dynamic>> rechargeInit(RechargePackage package) async {
    try {
      if (_jwtToken == null) throw Exception("JWT token not set");

      final data = await PostApis.initRecharge(package.id, _jwtToken!);

      // Agar backend spins return karta hai to update karo
      if (data.containsKey("available_spins")) {
        _availableSpins = data["available_spins"];
        _currentUser = _currentUser!.copyWith(
          balance: (data["balance"] ?? _currentUser!.balance).toDouble(),
          totalSpins: _availableSpins,
        );
      }

      notifyListeners();
      debugPrint("✅ Recharge successful: ${package.name}");
      return data;
    } catch (e) {
      _setError("Recharge failed: $e");
      rethrow;
    }
  }

  Future<void> loadUserData(String email, String password) async {
    try {
      // ✅ Signin API call (returns Map<String, dynamic>)
      final data = await PostApis.signIn(email: email, password: password);

      // ✅ Token save karo
      _jwtToken = data['access_token'];

      // ✅ User object set karo signin ke response se
      _currentUser = User(
        id: data['user']['_id'],
        name: data['user']['name'],
        email: data['user']['email'],
        balance: (data['user']['wallet_balance'] as num).toDouble(),
        totalSpins: data['user']['available_spins'],
        totalWinnings: 0.0, // agar backend me hai to use karo
        createdAt: DateTime.parse(data['user']['created_at']),
      );

      _availableSpins = data['user']['available_spins'];

      // ✅ First-time user tracking local prefs se hi rahega
      final prefs = _prefsCache ?? await SharedPreferences.getInstance();
      _isFirstTimeUser = prefs.getBool('is_first_time_user') ?? false;
      _firstTimeSpinsUsed = prefs.getInt('first_time_spins_used') ?? 0;
      _firstTimeAccumulatedWinnings =
          prefs.getDouble('first_time_accumulated_winnings') ?? 0.0;

      if (!prefs.containsKey('is_first_time_user')) {
        _availableSpins = FIRST_TIME_FREE_SPINS;
        _isFirstTimeUser = true;
        _firstTimeSpinsUsed = 0;
        _firstTimeAccumulatedWinnings = 0.0;

        await Future.wait([
          prefs.setInt('available_spins', _availableSpins),
          prefs.setBool('is_first_time_user', true),
          prefs.setInt('first_time_spins_used', 0),
          prefs.setDouble('first_time_accumulated_winnings', 0.0),
        ]);

        debugPrint(
          '🎁 NEW USER BONUS: $FIRST_TIME_FREE_SPINS free spins added for new user!',
        );
        debugPrint('📊 First-time user tracking initialized');
      }

      notifyListeners();
    } catch (e) {
      _setError('Failed to load user data: $e');
    }
  }

  Future<void> loadRechargePackages() async {
    try {
      final packs = await getRechargePacks();

      _rechargePackages.clear();
      _rechargePackages.addAll(
        packs.map((p) {
          debugPrint("📦 Pack Data: $p");
          return RechargePackage(
            id: (p['pack_id'] ?? p['_id'] ?? p['id']).toString(),
            name: p['name'],
            amount: (p['price'] as num).toDouble(),
            spins: p['spins'],
            description:
                "${p['name']} - ₹${p['price']} for ${p['spins']} spins",
            isActive: p['is_active'] ?? true,
          );
        }),
      );

      notifyListeners();
      debugPrint("✅ Loaded ${_rechargePackages.length} packs from backend");
    } catch (e) {
      _setError("Failed to load recharge packs: $e");
    }
  }

  Future<void> _loadWheelPrizes() async {
    if (_wheelPrizes.isNotEmpty) return;

    // CRITICAL: Fixed order - DO NOT CHANGE
    // Updated colors to match vibrant orange/red gaming theme
    _wheelPrizes.addAll([
      WheelPrize(
        id: '1',
        name: '₹250',
        amount: 250.0,
        color: '#FFD700',
        icon: '',
        probability: 0.05,
        isActive: true,
      ),
      WheelPrize(
        id: '2',
        name: '₹100',
        amount: 100.0,
        color: '#4ECDC4',
        icon: '',
        probability: 0.10,
        isActive: true,
      ),
      WheelPrize(
        id: '3',
        name: '₹50',
        amount: 50.0,
        color: '#FFA07A',
        icon: '',
        probability: 0.15,
        isActive: true,
      ),
      WheelPrize(
        id: '4',
        name: '₹25',
        amount: 25.0,
        color: '#45B7D1',
        icon: '',
        probability: 0.20,
        isActive: true,
      ),
      WheelPrize(
        id: '5',
        name: '₹80',
        amount: 80.0,
        color: '#98D8C8',
        icon: '',
        probability: 0.20,
        isActive: true,
      ),
      WheelPrize(
        id: '6',
        name: '₹60',
        amount: 60.0,
        color: '#FF6B6B',
        icon: '',
        probability: 0.15,
        isActive: true,
      ),
      WheelPrize(
        id: '7',
        name: '₹75',
        amount: 75.0,
        color: '#FFB6C1',
        icon: '',
        probability: 0.10,
        isActive: true,
      ),
      WheelPrize(
        id: '8',
        name: '-₹10',
        amount: -10.0,
        color: '#E74C3C',
        icon: '',
        probability: 0.02,
        isActive: true,
      ),
      WheelPrize(
        id: '9',
        name: '-₹50',
        amount: -50.0,
        color: '#C0392B',
        icon: '',
        probability: 0.015,
        isActive: true,
      ),
      WheelPrize(
        id: '10',
        name: '-₹80',
        amount: -80.0,
        color: '#8E44AD',
        icon: '',
        probability: 0.01,
        isActive: true,
      ),
    ]);
    notifyListeners();
  }

  Future<void> rechargeAccount(RechargePackage package) async {
    try {
      _setLoading(true);
      final data = await rechargeInit(package);
      await refreshWalletBalance();

      // Just add spins directly, no transaction record needed
      _availableSpins += package.spins;

      // Persist data
      final prefs = _prefsCache ?? await SharedPreferences.getInstance();
      await prefs.setInt('available_spins', _availableSpins);

      notifyListeners();
    } catch (e) {
      _setError('Failed to recharge: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Main spin method - ensures consistency
  Future<SpinResult?> spinWheel() async {
    if (_availableSpins <= 0) {
      _setError('No spins available. Please recharge!');
      return null;
    }

    try {
      if (_jwtToken == null) {
        throw Exception("JWT token not set");
      }
      final data = await playSpin(_jwtToken!);
      // Select prize ONCE per spin with fresh calculation
      _currentSelectedPrize = _selectOptimizedPrize(userBalance);

      final spinResult = SpinResult(
        id: (data['id'] ?? '').toString(),
        userId: _currentUser?.id ?? '',
        winningAmount: _currentSelectedPrize?.amount ?? 0,
        prizeType: _currentSelectedPrize?.name ?? 'Unknown',
        prizeId: _currentSelectedPrize?.id ?? '0',
        spunAt: DateTime.now(),
      );
      _currentSelectedPrize = WheelPrize(
        id: spinResult.prizeId,
        name: spinResult.prizeType,
        amount: spinResult.winningAmount,
        color: '#FFD700',
        icon: '',
        probability: 0.0,
        isActive: true,
      );

      // Update spin count only
      if (data['available_spins'] != null) {
        _availableSpins = data['available_spins'] as int;
      } else {
        _availableSpins = _availableSpins - 1; // fallback: local decrement
      }
      //  _availableSpins = (data['available_spins'] ?? _availableSpins);
      _currentUser = _currentUser!.copyWith(
        balance: (data['balance'] ?? _currentUser!.balance).toDouble(),
        totalSpins: _availableSpins,
      );

      notifyListeners();

      return spinResult;
    } catch (e) {
      _setError('Spin failed: $e');
      // Reset on error too
      // _currentSelectedPrize = null;
      return null;
    }
  }

  /// Get current selected prize for wheel synchronization
  WheelPrize? getCurrentSelectedPrize() => _currentSelectedPrize;

  /// Apply spin result after animation completes
  Future<void> applySpinResult(SpinResult spinResult) async {
    try {
      final newBalance = (userBalance + spinResult.winningAmount).clamp(
        0.0,
        double.infinity,
      );

      _currentUser = _currentUser!.copyWith(
        balance: newBalance,
        totalWinnings: spinResult.winningAmount > 0
            ? _currentUser!.totalWinnings + spinResult.winningAmount
            : _currentUser!.totalWinnings,
      );

      // Report win to backend
      if (spinResult.winningAmount > 0) {
        try {
          debugPrint(
            "📤 Reporting win to backend: ₹${spinResult.winningAmount}",
          );
          await createTransaction(
            'winning', // Transaction type
            spinResult.winningAmount,
            "win_${DateTime.now().millisecondsSinceEpoch}",
            token: _jwtToken,
          );
        } catch (e) {
          debugPrint("❌ Failed to report win: $e");
        }
      }

      await refreshWalletBalance();

      // Update first-time user tracking if applicable
      if (_isFirstTimeUser && _firstTimeSpinsUsed < FIRST_TIME_FREE_SPINS) {
        _firstTimeSpinsUsed++;
        _firstTimeAccumulatedWinnings += spinResult.winningAmount;

        debugPrint(
          '📊 First-time user update: Spin $_firstTimeSpinsUsed/$FIRST_TIME_FREE_SPINS completed',
        );
        debugPrint('📊 Accumulated winnings: ₹$_firstTimeAccumulatedWinnings');

        // If this was the last first-time spin, mark user as no longer first-time
        if (_firstTimeSpinsUsed >= FIRST_TIME_FREE_SPINS) {
          _isFirstTimeUser = false;
          debugPrint(
            '🎓 First-time user period completed! Total winnings: ₹$_firstTimeAccumulatedWinnings',
          );

          // Validate that we hit our target range
          if (_firstTimeAccumulatedWinnings >= FIRST_TIME_MIN_TOTAL &&
              _firstTimeAccumulatedWinnings <= FIRST_TIME_MAX_TOTAL) {
            debugPrint(
              '✅ First-time user target achieved: ₹$_firstTimeAccumulatedWinnings (₹$FIRST_TIME_MIN_TOTAL - ₹$FIRST_TIME_MAX_TOTAL)',
            );
          } else {
            debugPrint(
              '⚠️ First-time user target missed: ₹$_firstTimeAccumulatedWinnings (expected: ₹$FIRST_TIME_MIN_TOTAL - ₹$FIRST_TIME_MAX_TOTAL)',
            );
          }
        }
      }

      // Persist all data
      final prefs = _prefsCache ?? await SharedPreferences.getInstance();
      await Future.wait([
        prefs.setDouble('user_balance', newBalance),
        prefs.setDouble('total_winnings', _currentUser!.totalWinnings),
        prefs.setBool('is_first_time_user', _isFirstTimeUser),
        prefs.setInt('first_time_spins_used', _firstTimeSpinsUsed),
        prefs.setDouble(
          'first_time_accumulated_winnings',
          _firstTimeAccumulatedWinnings,
        ),
      ]);

      // COMPLETELY clear cached prize after applying result
      _currentSelectedPrize = null;

      debugPrint('✅ Applied spin result and cleared cache');
      notifyListeners();
    } catch (e) {
      _setError('Failed to apply result: $e');
    }
  }

  /// Optimized prize selection algorithm with ₹800 balance limit and first-time user control
  WheelPrize _selectOptimizedPrize(double balance) {
    // CRITICAL: Ensure balance never reaches ₹800
    const double maxBalanceLimit = 800.0;

    // If current balance is already at or above the limit, force a loss
    if (balance >= maxBalanceLimit) {
      debugPrint('⚠️ Balance at limit (₹$balance), forcing loss');
      return _forceLossPrize();
    }

    // FIRST-TIME USER SPECIAL LOGIC
    if (_isFirstTimeUser && _firstTimeSpinsUsed < FIRST_TIME_FREE_SPINS) {
      debugPrint(
        '🆕 First-time user spin ${_firstTimeSpinsUsed + 1}/$FIRST_TIME_FREE_SPINS - Accumulated: ₹$_firstTimeAccumulatedWinnings',
      );
      return _selectFirstTimeUserPrize(balance);
    }

    // Special logic for limited spins (10 or less)
    if (_availableSpins <= 6) {
      return _targetBalanceStrategyWithLimit(balance);
    }

    // Balance-based strategy - updated thresholds for ₹800 limit
    if (balance < 250) {
      return _buildUpStrategyWithLimit(balance);
    } else if (balance < 550) {
      return _moderateStrategyWithLimit(balance);
    } else if (balance < 775) {
      return _controlStrategyWithLimit(balance);
    } else {
      return _reductionStrategyWithLimit(balance);
    }
  }

  /// Special prize selection for first-time users to control total winnings
  WheelPrize _selectFirstTimeUserPrize(double balance) {
    const double maxBalanceLimit = 800.0;
    final int remainingSpins = FIRST_TIME_FREE_SPINS - _firstTimeSpinsUsed;
    final double currentTotal = _firstTimeAccumulatedWinnings;

    // Calculate target range for remaining spins
    double minNeeded = FIRST_TIME_MIN_TOTAL - currentTotal;
    double maxAllowed = FIRST_TIME_MAX_TOTAL - currentTotal;

    debugPrint(
      '📊 First-time analysis: Current total: ₹$currentTotal, Remaining spins: $remainingSpins',
    );
    debugPrint(
      '📊 Target range for remaining spins: ₹$minNeeded to ₹$maxAllowed',
    );

    // On the last spin, ensure we hit the target range
    if (remainingSpins == 1) {
      return _selectFinalFirstTimeSpinPrize(balance, minNeeded, maxAllowed);
    }

    // For earlier spins, distribute winnings strategically
    return _selectIntermediateFirstTimeSpinPrize(
      balance,
      minNeeded,
      maxAllowed,
      remainingSpins,
    );
  }

  /// Select prize for the final first-time spin to hit target range
  WheelPrize _selectFinalFirstTimeSpinPrize(
    double balance,
    double minNeeded,
    double maxAllowed,
  ) {
    const double maxBalanceLimit = 800.0;

    // Find prizes that would put us in the target range
    List<WheelPrize> validPrizes = [];

    for (final prize in _wheelPrizes) {
      final totalWithPrize = _firstTimeAccumulatedWinnings + prize.amount;
      final balanceWithPrize = balance + prize.amount;

      // Check if this prize hits our target and doesn't exceed balance limit
      if (totalWithPrize >= FIRST_TIME_MIN_TOTAL &&
          totalWithPrize <= FIRST_TIME_MAX_TOTAL &&
          balanceWithPrize < maxBalanceLimit) {
        validPrizes.add(prize);
      }
    }

    if (validPrizes.isNotEmpty) {
      // Prefer prizes closer to the middle of our target range
      final targetMid = (FIRST_TIME_MIN_TOTAL + FIRST_TIME_MAX_TOTAL) / 2;
      validPrizes.sort((a, b) {
        final aDiff = (_firstTimeAccumulatedWinnings + a.amount - targetMid)
            .abs();
        final bDiff = (_firstTimeAccumulatedWinnings + b.amount - targetMid)
            .abs();
        return aDiff.compareTo(bDiff);
      });

      final selectedPrize = validPrizes[0];
      debugPrint(
        '🎯 Final first-time spin: Selected ${selectedPrize.name} to reach total ₹${_firstTimeAccumulatedWinnings + selectedPrize.amount}',
      );
      return selectedPrize;
    }

    // Fallback: select the best available prize that doesn't exceed limits
    WheelPrize bestPrize = _wheelPrizes[6]; // Default small win
    for (final prize in _wheelPrizes) {
      if (balance + prize.amount < maxBalanceLimit) {
        bestPrize = prize;
        break;
      }
    }

    debugPrint('⚠️ Final first-time spin fallback: ${bestPrize.name}');
    return bestPrize;
  }

  /// Select prize for intermediate first-time spins
  WheelPrize _selectIntermediateFirstTimeSpinPrize(
    double balance,
    double minNeeded,
    double maxAllowed,
    int remainingSpins,
  ) {
    const double maxBalanceLimit = 800.0;

    // Calculate average needed per remaining spin
    final double avgNeededPerSpin = minNeeded / remainingSpins;
    final double avgMaxPerSpin = maxAllowed / remainingSpins;

    // Create a weighted list of prizes based on our target
    List<WheelPrize> safePrizes = [];
    List<int> weights = [];

    for (final prize in _wheelPrizes) {
      final balanceWithPrize = balance + prize.amount;

      // Skip prizes that would exceed balance limit
      if (balanceWithPrize >= maxBalanceLimit) continue;

      // Calculate how well this prize fits our strategy
      int weight = 1;

      if (prize.amount >= avgNeededPerSpin * 0.5 &&
          prize.amount <= avgMaxPerSpin * 1.5) {
        // Prize is in good range for our target
        weight = 30;
      } else if (prize.amount > 0 && prize.amount <= avgMaxPerSpin * 2) {
        // Positive prize that's not too large
        weight = 15;
      } else if (prize.amount > 0) {
        // Other positive prizes
        weight = 5;
      } else {
        // Negative prizes - use sparingly for first-time users
        weight = 1;
      }

      safePrizes.add(prize);
      weights.add(weight);
    }

    if (safePrizes.isNotEmpty) {
      final selectedIndex = _getWeightedRandom(weights);
      final selectedPrize = safePrizes[selectedIndex];
      debugPrint(
        '🎲 Intermediate first-time spin: Selected ${selectedPrize.name} (target avg: ₹${avgNeededPerSpin.toStringAsFixed(1)})',
      );
      return selectedPrize;
    }

    // Fallback
    debugPrint('⚠️ Intermediate first-time spin fallback');
    return _wheelPrizes[6]; // Small win
  }

  /// Target balance strategy with ₹800 limit
  WheelPrize _targetBalanceStrategyWithLimit(double balance) {
    const double maxBalanceLimit = 800.0;
    const double targetMin = 450.0;
    const double targetMax = 500.0;
    const double targetMid = 475.0;

    // If balance is too close to limit, force smaller wins or losses
    if (balance >= 780) {
      return _forceLossPrize();
    }

    // Already in target range
    if (balance >= targetMin && balance <= targetMax) {
      final rand = _random.nextInt(100);
      if (rand < 40) {
        // Check if small win would exceed limit
        if (balance + 25 >= maxBalanceLimit) return _wheelPrizes[7]; // ₹75
        return _wheelPrizes[3]; // ₹25
      }
      if (rand < 70) {
        if (balance + 60 >= maxBalanceLimit) return _wheelPrizes[3]; // ₹25
        return _wheelPrizes[5]; // ₹60
      }
      if (rand < 90) return _wheelPrizes[6]; // ₹75
      return _wheelPrizes[7]; // -₹10 (small loss)
    }

    // Find safe prize that won't exceed limit
    WheelPrize bestPrize = _wheelPrizes[6]; // Default ₹75
    double minDiff = double.infinity;

    for (final prize in _wheelPrizes) {
      final resultBalance = balance + prize.amount;

      // Skip if this prize would reach or exceed the limit
      if (resultBalance >= maxBalanceLimit) continue;

      final diff = (resultBalance - targetMid).abs();

      if (diff < minDiff && resultBalance > 0) {
        minDiff = diff;
        bestPrize = prize;
      }
    }

    debugPrint(
      'Target Balance Mode (Limited): Current=₹$balance, Target=₹$targetMid, Selected=${bestPrize.name}',
    );
    return bestPrize;
  }

  /// Build-up strategy with ₹800 limit
  WheelPrize _buildUpStrategyWithLimit(double balance) {
    const double maxBalanceLimit = 800.0;

    // Check which prizes are safe to give
    List<int> safeIndices = [];
    List<int> weights = [];

    // Original weights: [25, 30, 25, 15, 5] for ₹250, ₹100, ₹50, ₹25, ₹80
    final originalWeights = [25, 30, 25, 15, 20];

    for (int i = 0; i < 5; i++) {
      final prize = _wheelPrizes[i];
      if (balance + prize.amount < maxBalanceLimit) {
        safeIndices.add(i);
        weights.add(originalWeights[i]);
      }
    }

    // If no safe positive prizes, give small win or loss
    if (safeIndices.isEmpty) {
      if (balance + 60 < maxBalanceLimit) return _wheelPrizes[5]; // ₹60
      return _wheelPrizes[7]; // -₹10 (loss)
    }

    final weightedIndex = _getWeightedRandom(weights);
    return _wheelPrizes[safeIndices[weightedIndex]];
  }

  /// Moderate strategy with ₹800 limit
  WheelPrize _moderateStrategyWithLimit(double balance) {
    const double maxBalanceLimit = 800.0;

    List<int> safeIndices = [];
    List<int> weights = [];

    // Original weights: [5, 15, 25, 25, 15, 10, 5]
    final originalWeights = [5, 15, 25, 25, 20, 15, 10];

    for (int i = 0; i < 7; i++) {
      final prize = _wheelPrizes[i];
      if (balance + prize.amount < maxBalanceLimit) {
        safeIndices.add(i);
        weights.add(originalWeights[i]);
      }
    }

    if (safeIndices.isEmpty) {
      return _forceLossPrize();
    }

    final weightedIndex = _getWeightedRandom(weights);
    return _wheelPrizes[safeIndices[weightedIndex]];
  }

  /// Control strategy with ₹800 limit
  WheelPrize _controlStrategyWithLimit(double balance) {
    const double maxBalanceLimit = 800.0;

    List<int> safeIndices = [];
    List<int> weights = [];

    // Original weights: [0, 5, 10, 15, 20, 20, 15, 10, 5]
    final originalWeights = [0, 5, 10, 15, 20, 20, 15, 10, 5];

    for (
      int i = 0;
      i < originalWeights.length && i < _wheelPrizes.length;
      i++
    ) {
      final prize = _wheelPrizes[i];
      if (balance + prize.amount < maxBalanceLimit) {
        safeIndices.add(i);
        weights.add(originalWeights[i]);
      }
    }

    if (safeIndices.isEmpty) {
      return _forceLossPrize();
    }

    final weightedIndex = _getWeightedRandom(weights);
    return _wheelPrizes[safeIndices[weightedIndex]];
  }

  /// Reduction strategy with ₹800 limit
  WheelPrize _reductionStrategyWithLimit(double balance) {
    const double maxBalanceLimit = 800.0;

    // At this high balance, prioritize losses and very small wins
    List<int> safeIndices = [];
    List<int> weights = [];

    // Check losses first (indices 7-9)
    for (int i = 7; i < _wheelPrizes.length; i++) {
      safeIndices.add(i);
      weights.add(25); // High weight for losses
    }

    // Add very small wins if safe
    if (balance + 75 < maxBalanceLimit) {
      safeIndices.add(6); // ₹75
      weights.add(10);
    }
    if (balance + 60 < maxBalanceLimit) {
      safeIndices.add(5); // ₹60
      weights.add(5);
    }

    if (safeIndices.isEmpty) {
      return _forceLossPrize();
    }

    final weightedIndex = _getWeightedRandom(weights);
    return _wheelPrizes[safeIndices[weightedIndex]];
  }

  /// Force a loss prize when balance is at or near limit
  WheelPrize _forceLossPrize() {
    // Select from loss prizes (indices 7-9)
    final lossPrizes = _wheelPrizes.sublist(7, _wheelPrizes.length);
    final randomIndex = _random.nextInt(lossPrizes.length);
    debugPrint('🔴 Forcing loss prize: ${lossPrizes[randomIndex].name}');
    return lossPrizes[randomIndex];
  }

  /// Weighted random selection helper
  int _getWeightedRandom(List<int> weights) {
    final total = weights.reduce((a, b) => a + b);
    final rand = _random.nextInt(total);

    int sum = 0;
    for (int i = 0; i < weights.length; i++) {
      sum += weights[i];
      if (rand < sum) return i;
    }

    return weights.length - 1;
  }

  /// Get prize by ID
  WheelPrize? getPrizeById(String id) {
    try {
      return _wheelPrizes.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Generate dynamic recharge packages with randomized amounts
  /// Call this method each time the recharge screen is opened
  List<RechargePackage> generateDynamicRechargePackages() {
    final dynamicPackages = <RechargePackage>[];

    for (final basePackage in _basePackages) {
      final baseAmount = basePackage['baseAmount'] as double;
      final minAmount = basePackage['minAmount'] as double;
      final maxAmount = basePackage['maxAmount'] as double;
      final spins = basePackage['spins'] as int;
      final id = basePackage['id'] as String;
      final name = basePackage['name'] as String;

      // Generate random amount within the specified range (minAmount to maxAmount)
      final range = maxAmount - minAmount;
      final randomAmount = minAmount + (_random.nextDouble() * range);

      // Round to whole number for cleaner pricing
      final roundedAmount = randomAmount.roundToDouble();

      // Create dynamic description
      final description = _generateDynamicDescription(
        roundedAmount,
        spins,
        baseAmount,
      );

      dynamicPackages.add(
        RechargePackage(
          id: id,
          //packId: basePackage['id'],
          name: name,
          amount: roundedAmount,
          spins: spins,
          description: description,
          isActive: true,
        ),
      );

      debugPrint(
        '🎲 Dynamic Package: $name - ₹$roundedAmount for $spins spins (range: ₹$minAmount - ₹$maxAmount)',
      );
    }

    return dynamicPackages;
  }

  /// Generate dynamic description based on pricing
  String _generateDynamicDescription(
    double amount,
    int spins,
    double baseAmount,
  ) {
    final amountInt = amount.toInt();

    if (amount < baseAmount) {
      // Discounted price
      final discountPercent = ((baseAmount - amount) / baseAmount * 100)
          .round();
      return '₹$amountInt = $spins Spins 🔥 $discountPercent% OFF!';
    } else if (amount > baseAmount) {
      // Premium pricing with bonus messaging
      return '₹$amountInt = $spins Spins (Premium Quality)';
    } else {
      // Standard pricing
      return '₹$amountInt = $spins Spins';
    }
  }

  /// Refresh recharge packages with new random amounts
  void refreshDynamicPricing() {
    // This will be called from the recharge screen
    notifyListeners();
    debugPrint('🔄 Refreshed dynamic pricing for recharge packages');
  }

  Future<void> refreshWalletBalance() async {
    try {
      if (_jwtToken == null) throw Exception("JWT token not set");

      final data = await getWalletBalance(_jwtToken!);
      debugPrint("💰 Wallet API Response: $data");

      // Handle potentially null or missing keys
      double balance = 0.0;
      if (data['wallet_balance'] != null) {
        balance = (data['wallet_balance'] as num).toDouble();
      } else if (_currentUser != null) {
        balance = _currentUser!.balance;
      }

      int spins = 0;
      if (data['available_spins'] != null) {
        spins = (data['available_spins'] as num).toInt();
      } else {
        spins = _availableSpins;
      }

      _currentUser = _currentUser!.copyWith(
        balance: balance,
        totalSpins: spins,
      );
      _availableSpins = spins;

      notifyListeners();
      debugPrint("✅ Wallet balance refreshed: ₹$balance, Spins: $spins");
    } catch (e) {
      _setError("Error refreshing wallet balance: $e");
    }
  }

  /// Request withdrawal via UPI
  Future<bool> requestUPIWithdrawal({
    required double amount,
    required String upiId,
    required String name,
  }) async {
    // Validate minimum withdrawal amount
    if (amount < MIN_WITHDRAWAL_AMOUNT) {
      _setError(
        'Minimum withdrawal amount is ₹${MIN_WITHDRAWAL_AMOUNT.toInt()}',
      );
      return false;
    }

    // Validate sufficient balance
    if (amount > userBalance) {
      _setError('Insufficient balance for withdrawal');
      return false;
    }

    // Validate UPI ID format
    if (!_isValidUPIId(upiId)) {
      _setError('Invalid UPI ID format');
      return false;
    }

    try {
      _setLoading(true);

      // Create withdrawal request
      final request = WithdrawalRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: _currentUser!.id,
        amount: amount,
        method: WithdrawalMethod.upi,
        status: WithdrawalStatus.pending,
        requestedAt: DateTime.now(),
        upiId: upiId,
        upiName: name,
      );

      _withdrawalRequests.add(request);

      // Deduct amount from balance
      final newBalance = userBalance - amount;
      _currentUser = _currentUser!.copyWith(balance: newBalance);

      // Persist data
      final prefs = _prefsCache ?? await SharedPreferences.getInstance();
      await Future.wait([prefs.setDouble('user_balance', newBalance)]);

      notifyListeners();

      debugPrint('✅ UPI Withdrawal requested: ₹$amount to $upiId');
      return true;
    } catch (e) {
      _setError('Failed to request UPI withdrawal: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Request withdrawal via Bank Transfer
  Future<bool> requestBankWithdrawal({
    required double amount,
    required String accountNumber,
    required String accountHolderName,
    required String ifscCode,
    required String bankName,
  }) async {
    // Validate minimum withdrawal amount
    if (amount < MIN_WITHDRAWAL_AMOUNT) {
      _setError(
        'Minimum withdrawal amount is ₹${MIN_WITHDRAWAL_AMOUNT.toInt()}',
      );
      return false;
    }

    // Validate sufficient balance
    if (amount > userBalance) {
      _setError('Insufficient balance for withdrawal');
      return false;
    }

    try {
      _setLoading(true);

      // Create withdrawal request
      final request = WithdrawalRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: _currentUser!.id,
        amount: amount,
        method: WithdrawalMethod.bank,
        status: WithdrawalStatus.pending,
        requestedAt: DateTime.now(),
        accountNumber: accountNumber,
        accountHolderName: accountHolderName,
        ifscCode: ifscCode,
        bankName: bankName,
      );

      _withdrawalRequests.add(request);

      // Deduct amount from balance
      final newBalance = userBalance - amount;
      _currentUser = _currentUser!.copyWith(balance: newBalance);

      // Persist data
      final prefs = _prefsCache ?? await SharedPreferences.getInstance();
      await Future.wait([prefs.setDouble('user_balance', newBalance)]);

      notifyListeners();

      debugPrint('✅ Bank Withdrawal requested: ₹$amount to $accountNumber');
      return true;
    } catch (e) {
      _setError('Failed to request bank withdrawal: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Validate UPI ID format
  bool _isValidUPIId(String upiId) {
    return RegExp(r'^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z]{2,64}$').hasMatch(upiId);
  }

  /// Add getter methods for first-time user tracking (for debugging/testing)
  bool get isFirstTimeUser => _isFirstTimeUser;
  int get firstTimeSpinsUsed => _firstTimeSpinsUsed;
  double get firstTimeAccumulatedWinnings => _firstTimeAccumulatedWinnings;
}
