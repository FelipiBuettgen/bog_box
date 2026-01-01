import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';
import '../models/classes.dart';

class ItensPage extends StatefulWidget {
  const ItensPage({super.key});

  @override
  State<ItensPage> createState() => _ItensPageState();
}

class _ItensPageState extends State<ItensPage> {
  @override
  Widget build(BuildContext context) {
    final dataService = Provider.of<DataService>(context);
    final items = dataService.items;

    return Scaffold(
      appBar: AppBar(title: const Text("Itens / Estoque")),
      body: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          childAspectRatio: 0.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Column(
                    children: [
                      const Text(
                        "Estoque",
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        "${item.quantityinstock}",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: item.quantityinstock > 0
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        "Compra: R\$ ${item.valuebuy.toStringAsFixed(2)}",
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        "Venda: R\$ ${item.valuesell.toStringAsFixed(2)}",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          _showItemDialog(context, item: item);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _confirmDelete(context, item);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showItemDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Item item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Excluir Item"),
        content: Text("Tem certeza que deseja excluir '${item.name}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () {
              Provider.of<DataService>(context, listen: false).deleteItem(item);
              Navigator.pop(context);
            },
            child: const Text("Excluir", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showItemDialog(BuildContext context, {Item? item}) {
    final nameController = TextEditingController(text: item?.name ?? '');
    final descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    final valueBuyController = TextEditingController(
      text: item?.valuebuy.toString() ?? '',
    );
    final valueSellController = TextEditingController(
      text: item?.valuesell.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(item == null ? "Novo Item" : "Editar Item"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Nome"),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: "Descrição"),
                ),
                TextField(
                  controller: valueBuyController,
                  decoration: const InputDecoration(labelText: "Valor Compra"),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: valueSellController,
                  decoration: const InputDecoration(labelText: "Valor Venda"),
                  keyboardType: TextInputType.number,
                ),
                if (item != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Text(
                      "Quantidade em Estoque: ${item.quantityinstock}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () {
                final name = nameController.text;
                final description = descriptionController.text;
                final valueBuy =
                    double.tryParse(
                      valueBuyController.text.replaceAll(',', '.'),
                    ) ??
                    0.0;
                final valueSell =
                    double.tryParse(
                      valueSellController.text.replaceAll(',', '.'),
                    ) ??
                    0.0;

                // Quantity is managed via stock entry/transactions only

                if (name.isNotEmpty) {
                  if (item == null) {
                    final newItem = Item(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: name,
                      description: description,
                      valuebuy: valueBuy,
                      valuesell: valueSell,
                      quantityinstock: 0, // New items start at 0
                    );
                    Provider.of<DataService>(
                      context,
                      listen: false,
                    ).addItem(newItem);
                  } else {
                    final updatedItem = Item(
                      id: item.id,
                      name: name,
                      description: description,
                      valuebuy: valueBuy,
                      valuesell: valueSell,
                      quantityinstock: item.quantityinstock,
                    );
                    Provider.of<DataService>(
                      context,
                      listen: false,
                    ).updateItem(updatedItem);
                  }
                  Navigator.pop(context);
                }
              },
              child: const Text("Salvar"),
            ),
          ],
        );
      },
    );
  }
}
