import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nova_store/core/routes/route_name.dart';

class HomeSearchBar extends StatelessWidget {
  final VoidCallback? onCartTap;
  final VoidCallback? onMenuTap;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onTap;

  const HomeSearchBar({
    super.key,
    this.onCartTap,
    this.onMenuTap,
    this.onSearchChanged,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 50.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25.r),
                border: Border.all(color: Colors.black, width: 1.2),
              ),
              child: TextField(
                onTap: onTap,
                onChanged: onSearchChanged,
                style: TextStyle(color: Colors.black, fontSize: 15.sp),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.black,
                    size: 26.r,
                  ),
                  hintText: "what do you search for?",
                  hintStyle: TextStyle(
                    color: Colors.black54,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          IconButton(
            onPressed: () => Navigator.pushNamed(context, RouteName.cart),
            icon: Icon(
              Icons.shopping_cart_outlined,
              color: Colors.black,
              size: 28.r,
            ),
          ),
        ],
      ),
    );
  }
}
