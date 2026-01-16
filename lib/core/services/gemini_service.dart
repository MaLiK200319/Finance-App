import 'dart:convert';
import 'dart:math';

import 'package:finance/core/services/secure_storage_service.dart';
import 'package:finance/features/dashboard/data/models/transaction_model.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'gemini_service.g.dart';

@riverpod
GeminiService geminiService(GeminiServiceRef ref) {
  return GeminiService(ref);
}

class GeminiService {
  final GeminiServiceRef _ref;

  // DEMO MODE - Set to true because API quota is exceeded
  static const bool _demoMode = true;
  
  // Your valid API key (keep for when quota resets)
  static const String _apiKey = 'AIzaSyDUDiV_MLdyrtjHit5ebChRprnVVBsA2BY';
  
  static const String _model = 'gemini-2.0-flash-exp';
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent';

  GeminiService(this._ref);

  /// Smart offline responses that analyze transactions intelligently
  String _getSmartResponse(String userMessage, List<TransactionModel> transactions) {
    final message = userMessage.toLowerCase().trim();
    
    // Analyze transactions
    final hasTransactions = transactions.isNotEmpty;
    final expenseTransactions = transactions.where((t) => 
        t.type.name.toLowerCase().contains('expense') || 
        t.amount < 0).toList();
    final incomeTransactions = transactions.where((t) => 
        t.type.name.toLowerCase().contains('income') || 
        t.amount > 0).toList();
    
    final totalExpenses = expenseTransactions.fold(0.0, (sum, t) => sum + t.amount.abs());
    final totalIncome = incomeTransactions.fold(0.0, (sum, t) => sum + t.amount.abs());
    final commonCategories = _getCommonCategories(transactions);
    
    // ==== GREETINGS ====
    if (message.contains('hello') || message.contains('hi') || message.contains('hey')) {
      if (hasTransactions) {
        final transactionCount = transactions.length;
        if (transactionCount >= 10) {
          return 'Hello! Excellent work tracking ${transactionCount} transactions! I can see you\'re serious about your finances. How can I help you today?';
        } else if (transactionCount >= 5) {
          return 'Hello! I can see you have ${transactionCount} transactions tracked. Keep going! How can I assist with your financial goals?';
        } else {
          return 'Hello! I see you have ${transactionCount} transaction${transactionCount == 1 ? '' : 's'}. Add more for better insights!';
        }
      }
      return 'Hello! 👋 I\'m your AI financial assistant. I can help you analyze spending, create budgets, set savings goals, and provide personalized financial advice. Start by adding some transactions!';
    }
    
    // ==== ANALYSIS REQUESTS ====
    if (message.contains('analyze') || message.contains('analysis') || 
        message.contains('review') || message.contains('summary') ||
        message.contains('how am i doing') || message.contains('spending')) {
      
      if (!hasTransactions) {
        return '📊 I don\'t see any transactions yet. To analyze your finances:\n\n1. Add income transactions (salary, freelance, etc.)\n2. Add expense transactions (bills, groceries, etc.)\n3. Categorize each transaction\n\nThen ask me to analyze again!';
      }
      
      String analysis = '📈 **Financial Analysis** 📈\n\n';
      analysis += 'Based on your ${transactions.length} transactions:\n\n';
      
      if (expenseTransactions.isNotEmpty) {
        analysis += '💰 **Expenses**: \$${totalExpenses.toStringAsFixed(2)}\n';
        analysis += '   • ${expenseTransactions.length} expense transaction${expenseTransactions.length == 1 ? '' : 's'}\n';
        
        if (commonCategories.isNotEmpty) {
          analysis += '   • Top categories: ${commonCategories.take(3).join(', ')}\n';
        }
        
        // Average expense
        if (expenseTransactions.length > 1) {
          final avgExpense = totalExpenses / expenseTransactions.length;
          analysis += '   • Average expense: \$${avgExpense.toStringAsFixed(2)}\n';
        }
      }
      
      if (incomeTransactions.isNotEmpty) {
        analysis += '\n💵 **Income**: \$${totalIncome.toStringAsFixed(2)}\n';
        analysis += '   • ${incomeTransactions.length} income transaction${incomeTransactions.length == 1 ? '' : 's'}\n';
      }
      
      if (expenseTransactions.isNotEmpty && incomeTransactions.isNotEmpty) {
        final savings = totalIncome - totalExpenses;
        final savingsRate = totalIncome > 0 ? (savings / totalIncome * 100) : 0;
        
        analysis += '\n🎯 **Savings Analysis**:\n';
        analysis += '   • Net: \$${savings.toStringAsFixed(2)} ${savings >= 0 ? '✅' : '⚠️'}\n';
        analysis += '   • Savings rate: ${savingsRate.toStringAsFixed(1)}%\n';
        
        // Personalized tips based on savings rate
        if (savingsRate >= 20) {
          analysis += '\n🌟 **Excellent!** You\'re saving more than 20% - keep it up!';
        } else if (savingsRate >= 10) {
          analysis += '\n👍 **Good job!** Try to increase savings to 20% for better financial security.';
        } else if (savingsRate > 0) {
          analysis += '\n💡 **Tip:** Aim for at least 10-20% savings rate. Review discretionary spending.';
        } else {
          analysis += '\n⚠️ **Alert:** You\'re spending more than you earn. Review expenses immediately.';
        }
      }
      
      if (commonCategories.contains('eating out') || commonCategories.contains('restaurant')) {
        analysis += '\n🍽️ **Food spending tip:** Consider meal prepping to reduce dining out costs.';
      }
      
      if (commonCategories.contains('subscription') || commonCategories.contains('netflix') || 
          commonCategories.contains('spotify')) {
        analysis += '\n📺 **Subscription tip:** Review monthly subscriptions - cancel unused ones.';
      }
      
      return analysis;
    }
    
    // ==== BUDGET & SAVINGS ====
    if (message.contains('budget') || message.contains('save') || 
        message.contains('spend') || message.contains('money going') ||
        message.contains('where my money')) {
      
      if (expenseTransactions.isEmpty) {
        return 'To understand where your money goes:\n\n1. **Track everything** for 30 days\n2. **Categorize** each expense\n3. **Review patterns** weekly\n4. **Set limits** for each category\n\nStart by adding today\'s expenses!';
      }
      
      String response = '💡 **Money Management Strategy** 💡\n\n';
      
      if (commonCategories.isNotEmpty) {
        response += 'Your frequent spending categories:\n';
        for (var category in commonCategories.take(3)) {
          final categoryTotal = transactions
              .where((t) => t.category.toLowerCase() == category)
              .fold(0.0, (sum, t) => sum + t.amount.abs());
          response += '• **$category**: \$${categoryTotal.toStringAsFixed(2)}\n';
        }
        response += '\n';
      }
      
      response += '**Budget Creation Steps**:\n';
      response += '1. **50/30/20 Rule**: 50% needs, 30% wants, 20% savings\n';
      response += '2. **Needs First**: Rent, groceries, utilities, debt\n';
      response += '3. **Track Daily**: Use this app for every transaction\n';
      response += '4. **Weekly Review**: Adjust as needed\n';
      response += '5. **Monthly Goal**: Save at least 20% of income\n';
      
      if (totalExpenses > 0 && totalIncome > 0) {
        final needsRatio = 0.5 * totalIncome;
        final wantsRatio = 0.3 * totalIncome;
        
        response += '\n**Your Current vs Recommended**:\n';
        response += '• Needs (50%): \$${needsRatio.toStringAsFixed(2)} recommended\n';
        response += '• Wants (30%): \$${wantsRatio.toStringAsFixed(2)} recommended\n';
        response += '• Savings (20%): \$${(totalIncome * 0.2).toStringAsFixed(2)} goal\n';
      }
      
      return response;
    }
    
    // ==== INVESTMENT QUESTIONS ====
    if (message.contains('invest') || message.contains('stock') || 
        message.contains('grow money') || message.contains('return') ||
        message.contains('crypto') || message.contains('mutual fund')) {
      
      return '📊 **Investment Roadmap** 📊\n\n'
             '**Step 1: Foundation**\n'
             '• Emergency fund: 3-6 months of expenses\n'
             '• High-yield savings account\n'
             '• Pay off debt >7% interest first\n\n'
             
             '**Step 2: Retirement**\n'
             '• 401(k) up to employer match\n'
             '• Roth IRA if eligible\n'
             '• Target date funds for simplicity\n\n'
             
             '**Step 3: Taxable Investments**\n'
             '• Low-cost index funds (S&P 500)\n'
             '• ETF portfolio (VTI, VXUS)\n'
             '• Dollar-cost averaging\n\n'
             
             '**Step 4: Advanced**\n'
             '• Real estate (REITs)\n'
             '• Individual stocks (max 10% portfolio)\n'
             '• Consider professional advisor\n\n'
             
             '💡 **Tip**: Start with just \$100 in a total market index fund.';
    }
    
    // ==== DEBT QUESTIONS ====
    if (message.contains('debt') || message.contains('loan') || 
        message.contains('credit card') || message.contains('pay off') ||
        message.contains('interest')) {
      
      return '🔗 **Debt Elimination Strategy** 🔗\n\n'
             '**Method 1: Avalanche (Mathematically Best)**\n'
             '1. List all debts with interest rates\n'
             '2. Pay minimum on all debts\n'
             '3. Put extra money toward highest interest debt\n'
             '4. Repeat until debt-free\n\n'
             
             '**Method 2: Snowball (Psychologically Powerful)**\n'
             '1. List all debts by balance (smallest to largest)\n'
             '2. Pay minimum on all debts\n'
             '3. Put extra money toward smallest balance\n'
             '4. Feel momentum as debts disappear\n\n'
             
             '**Immediate Actions**:\n'
             '• Call creditors for lower rates\n'
             '• Consider balance transfer cards (0% APR)\n'
             '• Look into debt consolidation loans\n'
             '• Cut expenses to increase payments\n\n'
             
             '⏱️ **Time to debt freedom**: Add your debts to calculate!';
    }
    
    // ==== TRANSACTION VIEWING ====
    if (message.contains('transaction') || message.contains('see my') || 
        message.contains('show') || message.contains('list') ||
        message.contains('what have i spent')) {
      
      if (!hasTransactions) {
        return 'No transactions found yet. 📝\n\nTo get started:\n1. Tap the + button\n2. Add your first transaction\n3. Categorize it properly\n4. Watch your financial picture develop!';
      }
      
      // Sort by date (newest first)
      final sortedTransactions = List<TransactionModel>.from(transactions)
        ..sort((a, b) => b.date.compareTo(a.date));
      
      final recent = sortedTransactions.take(5).toList();
      
      String list = '📋 **Recent Transactions** 📋\n\n';
      double total = 0;
      
      for (var t in recent) {
        final isExpense = t.amount < 0 || t.type.name.toLowerCase().contains('expense');
        final emoji = isExpense ? '↘️' : '↗️';
        final sign = isExpense ? '-' : '+';
        total += t.amount;
        
        list += '$emoji **${t.category}**: $sign\$${t.amount.abs().toStringAsFixed(2)}\n';
        list += '   _${_formatDate(t.date)} • ${t.type.name}_\n\n';
      }
      
      list += '📊 **Total**: \$${total.toStringAsFixed(2)}';
      
      if (transactions.length > 5) {
        list += '\n\n...and ${transactions.length - 5} more transactions';
      }
      
      return list;
    }
    
    // ==== HELP REQUEST ====
    if (message.contains('help') || message.contains('what can') || 
        message.contains('how to') || message.contains('guide') ||
        message.contains('feature') || message.contains('capability')) {
      
      return '🤖 **Financial Assistant Capabilities** 🤖\n\n'
             '**Analysis & Insights**:\n'
             '• "Analyze my spending patterns"\n'
             '• "Where is my money going?"\n'
             '• "How am I doing financially?"\n\n'
             
             '**Budgeting & Planning**:\n'
             '• "Create a budget for me"\n'
             '• "How much should I save?"\n'
             '• "50/30/20 rule explanation"\n\n'
             
             '**Investments & Growth**:\n'
             '• "How to invest \$1000"\n'
             '• "Best retirement accounts"\n'
             '• "Stock market basics"\n\n'
             
             '**Debt Management**:\n'
             '• "Pay off credit card debt"\n'
             '• "Debt snowball vs avalanche"\n'
             '• "Consolidate student loans"\n\n'
             
             '**Transaction Management**:\n'
             '• "Show my recent transactions"\n'
             '• "Categorize my spending"\n'
             '• "Monthly expense report"\n\n'
             
             'Try asking anything specific about your finances!';
    }
    
    // ==== SPECIFIC FINANCIAL QUESTIONS ====
    if (message.contains('emergency fund') || message.contains('rainy day')) {
      return '⚠️ **Emergency Fund Guidelines** ⚠️\n\n'
             '• **Minimum**: 3 months of essential expenses\n'
             '• **Recommended**: 6 months of living expenses\n'
             '• **Ideal**: 12 months for self-employed\n\n'
             '**Where to keep it**:\n'
             '• High-yield savings account\n'
             '• Money market account\n'
             '• Liquid, accessible, safe\n\n'
             '**Build it**: Save \$500/month until goal reached';
    }
    
    if (message.contains('retirement') || message.contains('401k') || 
        message.contains('ira') || message.contains('pension')) {
      return '👴 **Retirement Planning** 👵\n\n'
             '**Priority Order**:\n'
             '1. 401(k) up to employer match (FREE MONEY!)\n'
             '2. Roth IRA (tax-free growth)\n'
             '3. Max out 401(k)\n'
             '4. Taxable brokerage account\n\n'
             '**Rule of Thumb**:\n'
             '• Save 15% of income for retirement\n'
             '• More if starting late\n'
             '• Use target date funds for simplicity\n\n'
             '**Goal**: 25x annual expenses by retirement';
    }
    
    if (message.contains('tax') || message.contains('deduction') || 
        message.contains('write off') || message.contains('irs')) {
      return '💼 **Tax Tips** 💼\n\n'
             '**Common Deductions**:\n'
             '• Student loan interest\n'
             '• Retirement contributions\n'
             '• Mortgage interest\n'
             '• Charitable donations\n'
             '• Medical expenses >7.5% AGI\n\n'
             '**Tax-Advantaged Accounts**:\n'
             '• HSA (triple tax advantage)\n'
             '• 401(k)/IRA (reduce taxable income)\n'
             '• 529 plans (education)\n\n'
             '**Always**: Consult a tax professional!';
    }
    
    // ==== DEFAULT SMART RESPONSES ====
    if (hasTransactions) {
      // Analyze and give personalized advice
      if (expenseTransactions.length > 8 && totalExpenses > totalIncome * 0.7) {
        return 'I notice high spending relative to income. Consider:\n\n'
               '1. **30-day spending freeze** on non-essentials\n'
               '2. **Negotiate bills** (internet, insurance, etc.)\n'
               '3. **Meal plan** to reduce food costs\n'
               '4. **Review subscriptions** - cancel 2 this month';
      }
      
      if (commonCategories.contains('coffee') || commonCategories.contains('starbucks')) {
        return '☕ **Coffee spending alert**:\n\n'
               '• \$5/day = \$150/month\n'
               '• \$150/month = \$1,800/year\n'
               '• That\'s a vacation or investment!\n\n'
               'Consider brewing at home 3 days/week.';
      }
      
      if (transactions.length >= 15) {
        final responses = [
          'With ${transactions.length} transactions tracked, you have great data! Ask for specific analysis.',
          'Your detailed tracking will pay off in financial insights. What specific area concerns you?',
          'I can see you\'re committed to financial awareness. That\'s the first step to wealth!',
        ];
        return responses[DateTime.now().millisecond % responses.length];
      }
      
      final personalizedTips = [
        'Track your net worth monthly to see progress over time.',
        'Automate savings transfers on payday - out of sight, out of mind.',
        'Review one expense category each week for reduction opportunities.',
        'Set specific financial goals with deadlines for motivation.',
        'Celebrate small financial wins to maintain positive momentum.',
      ];
      
      return '💡 ' + personalizedTips[transactions.length % personalizedTips.length];
    }
    
    // ==== DEFAULT RESPONSES ====
    final defaultResponses = [
      'I\'m your AI financial assistant! Add transactions to unlock personalized advice. 🚀',
      'Financial success begins with awareness. Start tracking income and expenses today! 💰',
      'Ask me about budgeting, saving 20%, debt payoff strategies, or investment basics. 📈',
      'The most powerful wealth-building tool is your income. Manage it wisely with tracking. 💪',
      'Small, consistent financial habits lead to massive results over time. Start today! 🌟',
    ];
    
    return defaultResponses[DateTime.now().millisecondsSinceEpoch % defaultResponses.length];
  }

  /// Helper to format dates nicely
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) return 'Today';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays} days ago';
    if (difference.inDays < 30) return '${(difference.inDays / 7).floor()} weeks ago';
    
    return '${date.month}/${date.day}/${date.year % 100}';
  }

  /// Helper to find common categories
  List<String> _getCommonCategories(List<TransactionModel> transactions) {
    final categoryCount = <String, int>{};
    
    for (var transaction in transactions) {
      final category = transaction.category.toLowerCase();
      categoryCount[category] = (categoryCount[category] ?? 0) + 1;
    }
    
    // Fixed: Separate the cascade from the map operation
    final entries = categoryCount.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    
    return entries.map((e) => e.key).toList();
  }

  Future<String> getFinancialTip(List<TransactionModel> transactions) async {
    print('💡 Getting financial tip...');
    
    // Always use demo mode for now (API quota exceeded)
    if (_demoMode || transactions.isEmpty) {
      if (transactions.isEmpty) {
        return '🌟 **Tip**: Start tracking today! The first step to financial control is awareness of every dollar.';
      }
      
      final expenseCount = transactions.where((t) => 
          t.type.name.toLowerCase().contains('expense')).length;
      final incomeCount = transactions.length - expenseCount;
      
      // Generate smart tips based on transaction patterns
      if (expenseCount > 5 && incomeCount == 0) {
        return '📊 **Tip**: Track income too! Complete financial picture = better decisions.';
      }
      
      if (transactions.length >= 10) {
        final tips = [
          '🎯 **Weekly Review**: Check spending every Sunday to stay on track.',
          '⏰ **Automate**: Set up automatic savings transfers on payday.',
          '📈 **Compare**: Review monthly totals vs. previous month for trends.',
          '💰 **Emergency Fund**: Aim for 3-6 months of expenses in savings.',
          '🧹 **Declutter**: Cancel one unused subscription this month.',
        ];
        return tips[transactions.length % tips.length];
      }
      
      final quickTips = [
        '💡 Save 10% of every paycheck automatically.',
        '💡 Review bank statements monthly for unknown charges.',
        '💡 Set specific financial goals with deadlines.',
        '💡 Use cash for discretionary spending to feel the cost.',
        '💡 Invest in knowledge - read one finance book this month.',
      ];
      
      return quickTips[DateTime.now().millisecond % quickTips.length];
    }
    
    // Real API call (when quota resets)
    try {
      final url = Uri.parse('$_baseUrl?key=$_apiKey');
      
      final recent = transactions.take(3).toList();
      final summary = recent.map((t) =>
          "${t.type.name}: ${t.category} \$${t.amount.toStringAsFixed(2)}").join(', ');
      
      final prompt = 'Based on these transactions: $summary. Give one practical financial tip in markdown format.';
      
      final requestBody = {
        "contents": [
          {
            "parts": [
              {"text": prompt}
            ]
          }
        ],
        "generationConfig": {
          "temperature": 0.7,
          "maxOutputTokens": 100,
        }
      };
      
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          return data['candidates'][0]['content']['parts'][0]['text'] ?? 
                 '📊 Track spending for better financial control.';
        }
      }
      
      return '💪 Regular financial reviews lead to better decisions.';
      
    } catch (e) {
      return '🌟 Smart money habits create financial freedom.';
    }
  }

  Future<String> chat(
    String message,
    List<TransactionModel> contextData,
  ) async {
    print('💬 Chat: "$message" with ${contextData.length} transactions');
    
    // Always use demo mode for now (API quota exceeded)
    if (_demoMode) {
      return _getSmartResponse(message, contextData);
    }
    
    // Real API call (when quota resets)
    try {
      final url = Uri.parse('$_baseUrl?key=$_apiKey');
      
      String transactionContext = '';
      if (contextData.isNotEmpty) {
        final recent = contextData.take(3).toList();
        transactionContext = 'Recent transactions:\n' +
            recent.map((t) => '• ${t.category}: \$${t.amount}').join('\n') + '\n\n';
      }
      
      final prompt = '''You are a financial assistant. Be helpful and concise.

$transactionContext
User: $message

Response (2-3 sentences):''';
      
      final requestBody = {
        "contents": [
          {
            "parts": [
              {"text": prompt}
            ]
          }
        ],
        "generationConfig": {
          "temperature": 0.7,
          "maxOutputTokens": 200,
        }
      };
      
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          return data['candidates'][0]['content']['parts'][0]['text'] ?? 
                 'I can help with financial questions.';
        }
      }
      
      return _getSmartResponse(message, contextData);
      
    } catch (e) {
      return _getSmartResponse(message, contextData);
    }
  }

  /// Check if we should use demo mode
  bool get isDemoMode => _demoMode;
  
  /// When quota resets, you can switch back to real API
  void switchToRealApi() {
    print('⚠️ To use real API, set _demoMode = false in the code');
    print('⚠️ Your API key is valid: $_apiKey');
    print('⚠️ Quota resets periodically - check Google Cloud Console');
  }
}