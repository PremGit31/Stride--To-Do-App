import 'package:flutter/material.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onProfileTap;
  final VoidCallback onLogout;

  const HomeAppBar({
    Key? key,
    required this.onProfileTap,
    required this.onLogout,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color.fromARGB(255, 251, 219, 177),
      leading: IconButton(
        onPressed: onProfileTap,
        icon: const Icon(Icons.person, color: Colors.black),
      ),
      centerTitle: true,
      title: const Text(
        'My To-dos',
        style: TextStyle(
          color: Colors.black,
          fontSize: 20.0,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Logout', style: TextStyle(fontSize: 18.0)),
                content: const Text('Do you want to logout?\nYour tasks will be saved.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('No', style: TextStyle(color: Colors.red)),
                  ),
                  ElevatedButton(
                    onPressed: onLogout,
                    child: const Text('Yes'),
                  ),
                ],
              ),
            );
          },
          icon: const Icon(Icons.logout, color: Colors.black),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}