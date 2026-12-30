import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/core/theme/theme.dart';
import 'package:nova_store/core/utils/price_formatter.dart';
import 'package:nova_store/features/auth/presentation/widgets/auth_button_widget.dart';
import 'package:nova_store/features/auth/presentation/widgets/custom_text_field.dart';
import 'package:nova_store/features/cart/domain/entity/cart_item_entity.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_cubit.dart';
import 'package:nova_store/features/cart/presentation/manager/cart_state.dart';
import 'package:nova_store/features/orders/presentation/manager/checkout_cubit.dart';
import 'package:nova_store/features/orders/presentation/manager/checkout_state.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cartState = context.read<CartCubit>().state;
    if (cartState is CartInitialState) {
      context.read<CartCubit>().getCart();
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _confirmOrder() {
    if (!_formKey.currentState!.validate()) return;
    final cartState = context.read<CartCubit>().state;
    final expectedTotal = cartState is CartSuccessState
        ? cartState.cart.totalPrice
        : null;
    if (expectedTotal == null) return;
    FocusScope.of(context).unfocus();
    context.read<CheckoutCubit>().placeOrder(
      deliveryAddress: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      expectedTotal: expectedTotal,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout'), centerTitle: true),
      body: BlocConsumer<CheckoutCubit, CheckoutState>(
        listener: (context, checkoutState) {
          if (checkoutState is CheckoutSuccessState) {
            // Refresh cart so UI immediately reflects the server-cleared bag.
            context.read<CartCubit>().getCart();
            Navigator.pushReplacementNamed(
              context,
              RouteName.orderSuccess,
              arguments: checkoutState.result,
            );
          } else if (checkoutState is CheckoutErrorState) {
            context.read<CartCubit>().getCart();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  checkoutState.isNetworkError
                      ? 'We could not confirm your order. Check My Orders before trying again.'
                      : checkoutState.message,
                ),
                backgroundColor: scheme.error,
                action: checkoutState.isNetworkError
                    ? SnackBarAction(
                        label: 'My Orders',
                        textColor: scheme.onError,
                        onPressed: () =>
                            Navigator.pushNamed(context, RouteName.orders),
                      )
                    : null,
              ),
            );
          } else if (checkoutState is CheckoutUnauthorizedState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Please sign in to place your order'),
                backgroundColor: scheme.error,
              ),
            );
            Navigator.pushNamed(context, RouteName.login);
          }
        },
        builder: (context, checkoutState) {
          final isSubmitting = checkoutState is CheckoutLoadingState;

          return BlocBuilder<CartCubit, CartState>(
            builder: (context, cartState) {
              if (cartState is CartUnauthorizedState) {
                return _CheckoutMessage(
                  text: 'Please sign in first to continue checkout',
                  buttonLabel: 'Sign In',
                  onPressed: () async {
                    await Navigator.pushNamed(context, RouteName.login);
                    if (context.mounted) context.read<CartCubit>().getCart();
                  },
                );
              }

              if (cartState is CartErrorState) {
                return _CheckoutMessage(
                  text: cartState.message,
                  buttonLabel: 'Retry',
                  onPressed: () => context.read<CartCubit>().getCart(),
                );
              }

              if (cartState is! CartSuccessState) {
                return const Center(child: CircularProgressIndicator());
              }

              final cart = cartState.cart;
              if (cart.isEmpty) {
                return _CheckoutMessage(
                  text: 'Your bag is empty',
                  buttonLabel: 'Back to Store',
                  onPressed: () => Navigator.pop(context),
                );
              }

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _SectionHeader(title: 'DELIVERY DETAILS'),
                            const SizedBox(height: AppSpacing.sm),
                            _SectionCard(
                              child: Column(
                                children: [
                                  TextFormField(
                                    controller: _addressController,
                                    enabled: !isSubmitting,
                                    maxLines: 3,
                                    minLines: 2,
                                    textInputAction: TextInputAction.next,
                                    style: theme.textTheme.bodyLarge,
                                    decoration: const InputDecoration(
                                      labelText: 'Delivery Address',
                                      hintText:
                                          'Street, building, floor, apartment, city',
                                      alignLabelWithHint: true,
                                      prefixIcon: Icon(
                                        Icons.location_on_outlined,
                                      ),
                                    ),
                                    validator: (value) {
                                      final text = value?.trim() ?? '';
                                      if (text.isEmpty) {
                                        return 'Please enter your delivery address';
                                      }
                                      if (text.length < 5) {
                                        return 'Please enter a complete address';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  CustomTextField(
                                    label: 'Phone Number',
                                    hint: '01012345678',
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    prefixIcon: const Icon(
                                      Icons.phone_outlined,
                                    ),
                                    validator: (value) {
                                      final text = value?.trim() ?? '';
                                      if (text.isEmpty) {
                                        return 'Please enter your phone number';
                                      }
                                      final digitsOnly = text.replaceAll(
                                        RegExp(r'\D'),
                                        '',
                                      );
                                      if (digitsOnly.length < 8 ||
                                          digitsOnly.length > 15) {
                                        return 'Please enter a valid phone number';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                            const _SectionHeader(title: 'PAYMENT METHOD'),
                            const SizedBox(height: AppSpacing.sm),
                            _SectionCard(
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.radio_button_checked,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Cash on Delivery',
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: AppSpacing.xxs),
                                        Text(
                                          'Pay in cash when your order arrives',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.payments_outlined,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                            _SectionHeader(
                              title:
                                  'ORDER REVIEW (${cart.itemsCount} ${cart.itemsCount == 1 ? 'ITEM' : 'ITEMS'})',
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _SectionCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  for (
                                    var i = 0;
                                    i < cart.items.length;
                                    i++
                                  ) ...[
                                    if (i > 0) const Divider(height: 1),
                                    _ReviewItemTile(item: cart.items[i]),
                                  ],
                                  const Divider(height: 1),
                                  Padding(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.lg,
                                    ),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Estimated Total',
                                              style:
                                                  theme.textTheme.titleMedium,
                                            ),
                                            NovaPrice(
                                              price: PriceFormatter.egp(
                                                cart.totalPrice,
                                              ),
                                              large: true,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'Final price and stock are verified on the server when confirming.',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        border: Border(
                          top: BorderSide(color: scheme.outlineVariant),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (checkoutState is CheckoutErrorState) ...[
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              margin: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.error.withValues(alpha: 0.1),
                                borderRadius: AppRadius.control,
                                border: Border.all(
                                  color: scheme.error.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    checkoutState.isNetworkError
                                        ? 'We could not confirm your order. Check My Orders before trying again.'
                                        : checkoutState.message,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.error,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        foregroundColor: scheme.error,
                                      ),
                                      onPressed: () =>
                                          Navigator.pop(context),
                                      child: const Text('Back to cart'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('TOTAL', style: theme.textTheme.labelLarge),
                              NovaPrice(
                                price: PriceFormatter.egp(cart.totalPrice),
                                large: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AuthButtonWidget(
                            text: 'Confirm Order',
                            isLoading: isSubmitting,
                            onPressed: _confirmOrder,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.labelSmall);
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _SectionCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadius.card,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: child,
    );
  }
}

class _ReviewItemTile extends StatelessWidget {
  final CartItemEntity item;
  const _ReviewItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = NovaColors.of(context);

    final variantLabel = [
      if (item.size.isNotEmpty) item.size,
      if (item.color.isNotEmpty) item.color,
    ].join(' • ');

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadius.control,
            child: Container(
              width: 56,
              height: 64,
              color: colors.imagePlaceholder,
              child: Image.network(
                item.imageCover,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(
                  Icons.image_not_supported_outlined,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                if (variantLabel.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(variantLabel, style: theme.textTheme.bodySmall),
                ],
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${item.quantity} × ${PriceFormatter.egp(item.unitPrice)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          NovaPrice(price: PriceFormatter.egp(item.lineTotal)),
        ],
      ),
    );
  }
}

class _CheckoutMessage extends StatelessWidget {
  final String text;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _CheckoutMessage({
    required this.text,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: AppSpacing.page,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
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
