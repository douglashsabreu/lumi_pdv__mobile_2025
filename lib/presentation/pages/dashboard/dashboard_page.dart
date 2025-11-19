import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/product_provider.dart';
import '../../providers/sale_provider.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthlySalesAsync = ref.watch(monthlySalesProvider);
    final salesLast7DaysAsync = ref.watch(salesLast7DaysProvider);
    final lowStockProductsAsync = ref.watch(lowStockProductsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dashboard',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Vendas do Mês',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  monthlySalesAsync.when(
                    data: (total) => Text(
                      'R\$ ${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    loading: () => const CircularProgressIndicator(),
                    error: (error, stack) => Text('Erro: $error'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Vendas dos Últimos 7 Dias',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: salesLast7DaysAsync.when(
                      data: (sales) {
                        if (sales.isEmpty) {
                          return const Center(
                            child: Text('Nenhuma venda nos últimos 7 dias'),
                          );
                        }

                        final dailySales = <DateTime, double>{};
                        for (var i = 6; i >= 0; i--) {
                          final date = DateTime.now().subtract(Duration(days: i));
                          dailySales[date] = 0.0;
                        }

                        for (var sale in sales) {
                          final date = DateTime(
                            sale.createdAt.year,
                            sale.createdAt.month,
                            sale.createdAt.day,
                          );
                          dailySales[date] = (dailySales[date] ?? 0.0) + sale.total;
                        }

                        final maxValue = dailySales.values.reduce(
                          (a, b) => a > b ? a : b,
                        );

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: dailySales.entries.map((entry) {
                            final height = maxValue > 0
                                ? (entry.value / maxValue) * 180
                                : 0.0;
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  width: 30,
                                  height: height,
                                  decoration: BoxDecoration(
                                    color: Colors.deepPurple,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('dd/MM').format(entry.key),
                                  style: const TextStyle(fontSize: 10),
                                ),
                                Text(
                                  'R\$ ${entry.value.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 8),
                                ),
                              ],
                            );
                          }).toList(),
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, stack) => Center(
                        child: Text('Erro: $error'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alertas de Estoque',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  lowStockProductsAsync.when(
                    data: (products) {
                      if (products.isEmpty) {
                        return const Text('Nenhum produto com estoque baixo');
                      }
                      return Column(
                        children: products.map((product) {
                          return ListTile(
                            leading: const Icon(Icons.warning, color: Colors.orange),
                            title: Text(product.name),
                            subtitle: Text(
                              'Estoque: ${product.stock} | Mínimo: ${product.minimumStock}',
                            ),
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (error, stack) => Text('Erro: $error'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

