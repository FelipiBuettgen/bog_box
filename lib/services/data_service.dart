import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import '../models/classes.dart';

class DataService extends ChangeNotifier {
  List<User> _users = [];
  List<Item> _items = [];
  List<Transaction> _transactions = [];
  User? _currentUser;

  List<User> get users => _users;
  List<Item> get items => _items;
  List<Transaction> get transactions => _transactions;
  User? get currentUser => _currentUser;

  DataService() {
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final directory = await getApplicationSupportDirectory();
      final file = File('${directory.path}/data.json');
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content);

        _users = (data['users'] as List).map((e) => User.fromJson(e)).toList();
        _items = (data['items'] as List).map((e) => Item.fromJson(e)).toList();
        _transactions = (data['transactions'] as List)
            .map((e) => Transaction.fromJson(e))
            .toList();
      } else {
        // Default admin user
        _users.add(User(username: 'adm', password: '123', isAdmin: true));
        _saveData();
      }
      notifyListeners();
    } catch (e) {
      print("Error loading data: $e");
    }
  }

  Future<void> _saveData() async {
    try {
      final directory = await getApplicationSupportDirectory();
      final file = File('${directory.path}/data.json');
      final data = {
        'users': _users.map((e) => e.toJson()).toList(),
        'items': _items.map((e) => e.toJson()).toList(),
        'transactions': _transactions.map((e) => e.toJson()).toList(),
      };
      await file.writeAsString(jsonEncode(data));
    } catch (e) {
      print("Error saving data: $e");
    }
  }

  Future<void> _logToExcel(String action, String details) async {
    try {
      final directory = await getApplicationSupportDirectory();
      final filePath = '${directory.path}/history.xlsx';
      final file = File(filePath);

      Excel excel;
      if (await file.exists()) {
        var bytes = await file.readAsBytes();
        excel = Excel.decodeBytes(bytes);
      } else {
        excel = Excel.createExcel();
      }

      Sheet sheetObject = excel['Sheet1'];

      // Add header if new
      if (sheetObject.maxRows == 0) {
        sheetObject.appendRow([
          TextCellValue('Date'),
          TextCellValue('User'),
          TextCellValue('Action'),
          TextCellValue('Details'),
        ]);
      }

      sheetObject.appendRow([
        TextCellValue(DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())),
        TextCellValue(_currentUser?.username ?? 'Unknown'),
        TextCellValue(action),
        TextCellValue(details),
      ]);

      var fileBytes = excel.save();
      if (fileBytes != null) {
        await file.writeAsBytes(fileBytes);
      }
    } catch (e) {
      print("Error logging to Excel: $e");
    }
  }

  bool login(String username, String password) {
    try {
      final user = _users.firstWhere(
        (u) => u.username == username && u.password == password,
      );
      _currentUser = user;
      notifyListeners();
      _logToExcel('Login', 'User logged in');
      return true;
    } catch (e) {
      return false;
    }
  }

  void logout() {
    _logToExcel('Logout', 'User logged out');
    _currentUser = null;
    notifyListeners();
  }

  void addUser(User user) {
    _users.add(user);
    _saveData();
    _logToExcel('Add User', 'Added user: ${user.username}');
    notifyListeners();
  }

  void addItem(Item item) {
    _items.add(item);
    _saveData();
    _logToExcel(
      'Add Item',
      'Added item: ${item.name}, Qty: ${item.quantityinstock}',
    );
    notifyListeners();
  }

  void updateItem(Item item) {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
      _saveData();
      _logToExcel('Update Item', 'Updated item: ${item.name}');
      notifyListeners();
    }
  }

  void deleteItem(Item item) {
    _items.removeWhere((i) => i.id == item.id);
    _saveData();
    _logToExcel('Delete Item', 'Deleted item: ${item.name}');
    notifyListeners();
  }

  void deleteUser(User user) {
    _users.removeWhere((u) => u.username == user.username);
    _saveData();
    _logToExcel('Delete User', 'Deleted user: ${user.username}');
    notifyListeners();
  }

  void addTransaction(Transaction transaction) {
    _transactions.add(transaction);

    // Update stock based on transaction items
    for (var tItem in transaction.items) {
      final itemIndex = _items.indexWhere((i) => i.id == tItem.itemId);
      if (itemIndex != -1) {
        var item = _items[itemIndex];
        if (transaction.type == 'Entrada') {
          // Sale: Money In, Stock Out
          item.quantityinstock -= tItem.quantity;
        } else if (transaction.type == 'Saida') {
          // Purchase: Money Out, Stock In
          item.quantityinstock += tItem.quantity;
        }
        _items[itemIndex] = item;
      }
    }

    _saveData();
    _logToExcel(
      'Transaction',
      '${transaction.type}: ${transaction.description}, Amount: ${transaction.amount}',
    );
    notifyListeners();
  }

  Map<int, double> getDailySales(int month, int year) {
    Map<int, double> sales = {};
    final daysInMonth = DateUtils.getDaysInMonth(year, month);
    for (int i = 1; i <= daysInMonth; i++) {
      sales[i] = 0.0;
    }

    for (var t in _transactions) {
      if (t.date.month == month && t.date.year == year && t.type == 'Entrada') {
        sales[t.date.day] = (sales[t.date.day] ?? 0) + t.amount;
      }
    }
    return sales;
  }
}
