import 'package:flutter/material.dart';

import '../theme.dart';

/// Bottom dock: focus toggle · big yellow Call button · Google account.
class Dock extends StatelessWidget {
  final bool focus;
  final VoidCallback onFocus;
  final VoidCallback onCall;
  final VoidCallback onAccount;

  const Dock({
    super.key,
    required this.focus,
    required this.onFocus,
    required this.onCall,
    required this.onAccount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(42),
        border: Border.all(color: const Color(0xFF2E2C27)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            iconSize: 28,
            tooltip: 'Focus mode',
            onPressed: onFocus,
            icon: Icon(
              Icons.self_improvement_rounded,
              color: focus ? AppColors.yellow : AppColors.text,
            ),
          ),
          Material(
            color: AppColors.yellow,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onCall,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 34, vertical: 16),
                child: Row(
                  children: [
                    Icon(Icons.call_rounded, color: AppColors.ink, size: 26),
                    SizedBox(width: 10),
                    Text('Call',
                        style: TextStyle(
                            color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            iconSize: 28,
            tooltip: 'Google account',
            onPressed: onAccount,
            icon: const Icon(Icons.account_circle_outlined, color: AppColors.text),
          ),
        ],
      ),
    );
  }
}
