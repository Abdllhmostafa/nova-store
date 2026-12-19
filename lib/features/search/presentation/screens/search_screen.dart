import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_store/core/routes/route_name.dart';
import 'package:nova_store/features/layout/presentation/widgets/product_grid.dart';
import 'package:nova_store/features/search/presentation/manager/search_cubit.dart';
import 'package:nova_store/features/search/presentation/manager/search_state.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: theme.textTheme.bodyLarge,
          decoration: const InputDecoration(
            hintText: 'Search by name, category or color',
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: context.read<SearchCubit>().search,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              _controller.clear();
              context.read<SearchCubit>().search('');
            },
          ),
        ],
      ),
      body: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          if (state is SearchSuccessState) {
            return ProductsGrid(
              products: state.products,
              onProductTap: (p) => Navigator.pushNamed(
                context,
                RouteName.productDetails,
                arguments: p,
              ),
            );
          }
          if (state is SearchEmptyState) {
            return Center(
              child: Text(
                'No results for "${state.query}"',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            );
          }
          return Center(
            child: Text(
              'Search by name, category or color',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          );
        },
      ),
    );
  }
}
