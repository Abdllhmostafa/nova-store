import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_cubit.dart';
import 'package:nova_store/features/wish_list/presentation/manager/wish_list_state.dart';

class WishlistButton extends StatelessWidget {
  final String productId;
  final double size;
  final Color? inactiveColor;

  const WishlistButton({
    super.key,
    required this.productId,
    this.size = 22,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final defaultColor = inactiveColor ?? scheme.onSurface;

    return BlocBuilder<WishlistCubit, WishlistState>(
      builder: (context, state) {
        final isFav =
            state is WishlistSuccessState && state.ids.contains(productId);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () async {
            final cubit = context.read<WishlistCubit>();
            final navigator = Navigator.of(context);
            await cubit.toggle(productId);
            if (cubit.state is WishlistUnauthorizedState) {
              await navigator.pushNamed(RouteName.login);
              cubit.getWishlist();
            }
          },
          child: Icon(
            isFav ? Icons.favorite : Icons.favorite_border_rounded,
            size: size,
            color: isFav ? scheme.tertiary : defaultColor,
          ),
        );
      },
    );
  }
}
