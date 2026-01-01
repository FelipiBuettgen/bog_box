class Item {
  String id;
  String name;
  String description;
  double valuebuy;
  double valuesell;
  int quantityinstock;

  Item({
    required this.id,
    required this.name,
    required this.description,
    required this.valuebuy,
    required this.valuesell,
    required this.quantityinstock,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'valuebuy': valuebuy,
      'valuesell': valuesell,
      'quantityinstock': quantityinstock,
    };
  }

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      valuebuy: json['valuebuy'],
      valuesell: json['valuesell'],
      quantityinstock: json['quantityinstock'],
    );
  }
}

class User {
  String username;
  String password;
  bool isAdmin;

  User({required this.username, required this.password, this.isAdmin = false});

  Map<String, dynamic> toJson() => {
    'username': username,
    'password': password,
    'isAdmin': isAdmin,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    username: json['username'],
    password: json['password'],
    isAdmin: json['isAdmin'],
  );
}

class TransactionItem {
  String itemId;
  String itemName;
  int quantity;
  double unitPrice;

  TransactionItem({
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
  });

  Map<String, dynamic> toJson() => {
    'itemId': itemId,
    'itemName': itemName,
    'quantity': quantity,
    'unitPrice': unitPrice,
  };

  factory TransactionItem.fromJson(Map<String, dynamic> json) =>
      TransactionItem(
        itemId: json['itemId'],
        itemName: json['itemName'],
        quantity: json['quantity'],
        unitPrice: json['unitPrice'],
      );
}

class Transaction {
  String id;
  String description;
  double amount; // Positive for income, negative for expense
  DateTime date;
  String userId;
  String type; // "Entrada" or "Saida"
  List<TransactionItem> items;

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.userId,
    required this.type,
    this.items = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'amount': amount,
    'date': date.toIso8601String(),
    'userId': userId,
    'type': type,
    'items': items.map((e) => e.toJson()).toList(),
  };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json['id'],
    description: json['description'],
    amount: json['amount'],
    date: DateTime.parse(json['date']),
    userId: json['userId'],
    type: json['type'],
    items:
        (json['items'] as List?)
            ?.map((e) => TransactionItem.fromJson(e))
            .toList() ??
        [],
  );
}
