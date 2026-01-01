import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';
import '../models/classes.dart';

class StockEntryPage extends StatefulWidget {
  const StockEntryPage({super.key});

  @override
  State<StockEntryPage> createState() => _StockEntryPageState();
}

class _StockEntryPageState extends State<StockEntryPage> {
  Item? _selectedItem;
  final _quantityController = TextEditingController();
  final _costController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final dataService = Provider.of<DataService>(context);
    final items = dataService.items;

    return Scaffold(
      appBar: AppBar(title: const Text("Entrada de Mercadorias")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<Item>(
              decoration: const InputDecoration(labelText: "Selecione o Item"),
              initialValue: _selectedItem,
              items: items.map((item) {
                return DropdownMenuItem(value: item, child: Text(item.name));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedItem = value;
                  if (value != null) {
                    _costController.text = value.valuebuy.toString();
                  }
                });
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _quantityController,
              decoration: const InputDecoration(
                labelText: "Quantidade a Adicionar",
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _costController,
              decoration: const InputDecoration(
                labelText: "Custo Unitário (R\$)",
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (_selectedItem != null) {
                  final quantity = int.tryParse(_quantityController.text) ?? 0;
                  final cost =
                      double.tryParse(
                        _costController.text.replaceAll(',', '.'),
                      ) ??
                      0.0;

                  if (quantity > 0 && cost >= 0) {
                    final transaction = Transaction(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      description: "Compra de Estoque: ${_selectedItem!.name}",
                      amount: -(cost * quantity), // Expense
                      date: DateTime.now(),
                      userId: dataService.currentUser?.username ?? 'Unknown',
                      type: 'Saida',
                      items: [
                        TransactionItem(
                          itemId: _selectedItem!.id,
                          itemName: _selectedItem!.name,
                          quantity: quantity,
                          unitPrice: cost,
                        ),
                      ],
                    );
                    dataService.addTransaction(transaction);

                    // Also update the item's buy price if changed?
                    // Maybe optional, but let's keep it simple.

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Estoque atualizado!")),
                    );
                    Navigator.pop(context);
                  }
                }
              },
              child: const Text("Confirmar Entrada"),
            ),
          ],
        ),
      ),
    );
  }
}
