import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/data_service.dart';
import 'itens_page.dart';
import 'account_page.dart';
import 'transaction_page.dart';
import 'stock_entry_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final dataService = Provider.of<DataService>(context);
    final user = dataService.currentUser;
    final dailySales = dataService.getDailySales(
      DateTime.now().month,
      DateTime.now().year,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Bog Box Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              dataService.logout();
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(user?.username ?? "User"),
              accountEmail: Text(user?.isAdmin == true ? "Admin" : "User"),
            ),
            ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text("Itens / Estoque"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ItensPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_business),
              title: const Text("Entrada de Mercadorias"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StockEntryPage(),
                  ),
                );
              },
            ),
            if (user?.isAdmin == true)
              ListTile(
                leading: const Icon(Icons.people),
                title: const Text("Usuários"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AccountPage(),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Side: Chart
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Text(
                    "Vendas do Mês",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(
                          show: true,
                          drawVerticalLine: false,
                        ),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 5,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.2),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: dailySales.entries
                                .map((e) => FlSpot(e.key.toDouble(), e.value))
                                .toList(),
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.blue.withOpacity(0.2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            // Right Side: Transactions
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Fluxo de Caixa Recente:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      itemCount: dataService.transactions.length,
                      itemBuilder: (context, index) {
                        final transaction = dataService.transactions.reversed
                            .toList()[index];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: transaction.type == 'Entrada'
                              ? Colors.green[50]
                              : Colors.red[50],
                          child: ListTile(
                            leading: Icon(
                              transaction.type == 'Entrada'
                                  ? Icons.arrow_upward
                                  : Icons.arrow_downward,
                              color: transaction.type == 'Entrada'
                                  ? Colors.green
                                  : Colors.red,
                            ),
                            title: Text(
                              transaction.description,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              transaction.date.toString().substring(0, 16),
                            ),
                            trailing: Text(
                              "${transaction.type == 'Entrada' ? '+' : ''}R\$ ${transaction.amount.abs().toStringAsFixed(2)}",
                              style: TextStyle(
                                color: transaction.type == 'Entrada'
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TransactionPage()),
          );
        },
        label: const Text("Nova Transação"),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
