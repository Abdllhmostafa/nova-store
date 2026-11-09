import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: TextField(
          controller: _controller,
          autofocus: true,
          cursorColor: Colors.white,
          style: TextStyle(color: Colors.white, fontSize: 16.sp),
          decoration: InputDecoration(
            hintText: 'what do you search for?',
            hintStyle: TextStyle(color: Colors.white54, fontSize: 14.sp),
            border: InputBorder.none,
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
                'لا توجد نتائج عن "${state.query}"',
                style: TextStyle(fontSize: 15.sp),
              ),
            );
          }
          return Center(
            child: Text(
              'search by name , category or brand',
              style: TextStyle(fontSize: 15.sp),
            ),
          );
        },
      ),
    );
  }
}
