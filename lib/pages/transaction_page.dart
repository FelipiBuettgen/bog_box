import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';
import '../models/classes.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  final List<TransactionItem> _cart = [];
  Item? _selectedItem;
  final _quantityController = TextEditingController(text: '1');
  String _type = 'Entrada'; // Default to Sale
  final _descriptionController = TextEditingController(text: 'Venda');
  final _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final dataService = Provider.of<DataService>(context);
    final items = dataService.items;

    double cartTotal = _cart.fold(
      0,
      (sum, item) => sum + (item.unitPrice * item.quantity),
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Nova Transação")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Transaction Type
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: "Tipo"),
              items: const [
                DropdownMenuItem(
                  value: 'Entrada',
                  child: Text("Venda (Entrada)"),
                ),
                DropdownMenuItem(
                  value: 'Saida',
                  child: Text("Despesa (Saída)"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _type = value!;
                  if (_type == 'Saida') {
                    _descriptionController.text = 'Despesa';
                  } else {
                    _descriptionController.text = 'Venda';
                  }
                });
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: "Descrição"),
            ),
            const SizedBox(height: 20),

            // Item Selection (Only for Sales)
            if (_type == 'Entrada') ...[
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<Item>(
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: "Item"),
                      initialValue: _selectedItem,
                      items: items.map((item) {
                        return DropdownMenuItem(
                          value: item,
                          child: Text("${item.name} (${item.quantityinstock})"),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedItem = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 1,
                    child: TextField(
                      controller: _quantityController,
                      decoration: const InputDecoration(labelText: "Qtd"),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.blue),
                    onPressed: () {
                      if (_selectedItem != null) {
                        final qty = int.tryParse(_quantityController.text) ?? 1;
                        if (qty > 0 && qty <= _selectedItem!.quantityinstock) {
                          setState(() {
                            _cart.add(
                              TransactionItem(
                                itemId: _selectedItem!.id,
                                itemName: _selectedItem!.name,
                                quantity: qty,
                                unitPrice: _selectedItem!.valuesell,
                              ),
                            );
                            _selectedItem = null;
                            _quantityController.text = '1';
                          });
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Quantidade inválida ou insuficiente!",
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Cart List
              Expanded(
                child: ListView.builder(
                  itemCount: _cart.length,
                  itemBuilder: (context, index) {
                    final item = _cart[index];
                    return Card(
                      child: ListTile(
                        title: Text(item.itemName),
                        subtitle: Text(
                          "${item.quantity} x R\$ ${item.unitPrice.toStringAsFixed(2)}",
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.remove_circle,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            setState(() {
                              _cart.removeAt(index);
                            });
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Divider(),
              Text(
                "Total: R\$ ${cartTotal.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ] else ...[
              // Expense Amount
              TextField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: "Valor da Despesa",
                ),
                keyboardType: TextInputType.number,
              ),
              const Spacer(),
            ],

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: () {
                  if (_type == 'Entrada') {
                    if (_cart.isNotEmpty) {
                      final transaction = Transaction(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        description: _descriptionController.text,
                        amount: cartTotal,
                        date: DateTime.now(),
                        userId: dataService.currentUser?.username ?? 'Unknown',
                        type: 'Entrada',
                        items: List.from(_cart),
                      );
                      dataService.addTransaction(transaction);
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Adicione itens à venda!"),
                        ),
                      );
                    }
                  } else {
                    final amount =
                        double.tryParse(
                          _amountController.text.replaceAll(',', '.'),
                        ) ??
                        0.0;
                    if (amount > 0) {
                      final transaction = Transaction(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        description: _descriptionController.text,
                        amount: -amount, // Expense is negative
                        date: DateTime.now(),
                        userId: dataService.currentUser?.username ?? 'Unknown',
                        type: 'Saida',
                      );
                      dataService.addTransaction(transaction);
                      Navigator.pop(context);
                    }
                  }
                },
                child: const Text(
                  "Finalizar Transação",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
