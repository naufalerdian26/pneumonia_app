import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pneumonia_project/views/home/home.dart';
import 'package:pneumonia_project/views/patients/patient.dart';
import 'package:pneumonia_project/views/profile/profile.dart';

class BottomNavigation extends StatefulWidget {
  const BottomNavigation({super.key});

  @override
  State<BottomNavigation> createState() => _BottomNavigationPatientState();
}

class _BottomNavigationPatientState extends State<BottomNavigation> {
  int currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(50.r),
          topRight: Radius.circular(50.r),
        ),
        child: NavigationBar(
          onDestinationSelected: (int index) {
            setState(() {
              currentPageIndex = index;
            });
          },
          labelPadding: EdgeInsets.all(2.w),
          labelTextStyle: WidgetStateProperty.all(TextStyle(fontSize: 32.sp)),
          height: 180.h,
          backgroundColor: Theme.of(
            context,
          ).bottomNavigationBarTheme.selectedItemColor,
          indicatorColor: Theme.of(context).colorScheme.primary,
          selectedIndex: currentPageIndex,
          destinations: <Widget>[
            NavigationDestination(
              selectedIcon: Icon(
                Icons.home,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              icon: Icon(Icons.home_outlined),
              label: 'Beranda',
            ),
            NavigationDestination(
              selectedIcon: Icon(
                Icons.personal_injury,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              icon: Badge(
                isLabelVisible: false,
                child: Icon(Icons.personal_injury_outlined),
              ),
              label: 'Pasien',
            ),
            NavigationDestination(
              selectedIcon: Icon(
                Icons.person,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              icon: Badge(
                isLabelVisible: false,
                child: Icon(Icons.person_outline),
              ),
              label: 'Profil',
            ),
          ],
        ),
      ),
      body: <Widget>[Home(), Patient(), Profile()][currentPageIndex],
    );
  }
}
