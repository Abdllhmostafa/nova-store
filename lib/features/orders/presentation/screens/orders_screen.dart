import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/core/utils/price_formatter.dart';
import 'package:nova_store/features/orders/domain/entity/order_entity.dart';
import 'package:nova_store/features/orders/presentation/manager/orders_cubit.dart';
import 'package:nova_store/features/orders/presentation/manager/orders_state.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders'), centerTitle: true),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state is OrdersUnauthorizedState) {
            return _OrdersMessage(
              text: 'Please sign in to view your orders',
              buttonLabel: 'Sign In',
              onPressed: () async {
                await Navigator.pushNamed(context, RouteName.login);
                if (context.mounted) context.read<OrdersCubit>().getOrders();
              },
            );
          }

          if (state is OrdersErrorState) {
            return _OrdersMessage(
              text: state.message,
              buttonLabel: 'Retry',
              onPressed: () => context.read<OrdersCubit>().getOrders(),
            );
          }

          if (state is OrdersSuccessState) {
            if (state.orders.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => context.read<OrdersCubit>().getOrders(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: AppSpacing.page,
                  children: [
                    const SizedBox(height: 160),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 56,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'No orders yet',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => context.read<OrdersCubit>().getOrders(),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: state.orders.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, index) =>
                    _OrderCard(order: state.orders[index]),
              ),
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderEntity order;
  const _OrderCard({required this.order});

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final local = date.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$d • $h:$min';
  }

  String _paymentLabel(String method) =>
      method == 'cod' ? 'Cash on Delivery' : method.toUpperCase();

  String _variantLabel(OrderItemEntity item) => [
    if (item.size.isNotEmpty) item.size,
    if (item.color.isNotEmpty) item.color,
  ].join(' • ');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = NovaColors.of(context);

    final statusColor = switch (order.status) {
      'pending' => colors.lowStock,
      'confirmed' => colors.inStock,
      'shipped' => colors.inStock,
      'delivered' => colors.inStock,
      'cancelled' => scheme.error,
      'refunded' => scheme.error,
      _ => scheme.onSurfaceVariant,
    };
    final displayId = order.id.length > 6
        ? order.id.substring(order.id.length - 6).toUpperCase()
        : order.id.toUpperCase();
    final formattedDate = _formatDate(order.createdAt);
    final metaLine = [
      if (formattedDate.isNotEmpty) formattedDate,
      _paymentLabel(order.paymentMethod),
    ].join('  •  ');

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadius.card,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order #$displayId',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs + 1,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: AppRadius.xsAll,
                ),
                child: Text(
                  order.status.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(metaLine, style: theme.textTheme.bodySmall),
          if (order.deliveryAddress.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(order.deliveryAddress, style: theme.textTheme.bodySmall),
            if (order.phone.isNotEmpty)
              Text(order.phone, style: theme.textTheme.bodySmall),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(),
          ),
          for (var i = 0; i < order.items.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.items[i].title.isNotEmpty
                            ? order.items[i].title
                            : order.items[i].sku,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (_variantLabel(order.items[i]).isNotEmpty)
                        Text(
                          _variantLabel(order.items[i]),
                          style: theme.textTheme.bodySmall,
                        ),
                      Text(
                        '${order.items[i].quantity} x ${PriceFormatter.egp(order.items[i].unitPrice)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  PriceFormatter.egp(order.items[i].lineTotal),
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${order.itemsCount} ${order.itemsCount == 1 ? 'item' : 'items'}',
                style: theme.textTheme.bodySmall,
              ),
              NovaPrice(price: PriceFormatter.egp(order.total)),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrdersMessage extends StatelessWidget {
  final String text;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _OrdersMessage({
    required this.text,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.page,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: 180,
              child: ElevatedButton(
                onPressed: onPressed,
                child: Text(buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
