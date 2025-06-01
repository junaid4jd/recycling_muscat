import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycle_muscat_app_flutter/constants/app_colors.dart';
import 'package:recycle_muscat_app_flutter/provider/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SettingsProvider>(context);

    return Container(
      color: Colors.white12,
      child: Column(
        children: [
          const SizedBox(height: 30),
          // Profile section
          ListTile(
            leading: const CircleAvatar(
              radius: 30,
              backgroundImage: AssetImage('assets/images/profile.png'),
            ),
            title: Text(provider.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Text(provider.email),
          ),
          const SizedBox(height: 10),

          // Settings options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20)
              ),
              child: Column(
                children: [
                  ListTile(
                    leading:  Icon(Icons.language, color: AppColors.greenColor),
                    title: const Text("Language"),
                    trailing: const Text("English"),
                    onTap: () {},
                  ),
                   Divider(height: 1, color: Colors.grey.shade200,),
                  ListTile(
                    dense: true, // Makes the tile a bit more compact
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    leading: Icon(Icons.notifications, color: AppColors.greenColor),
                    title: const Text("Notifications"),
                    trailing: Transform.scale(
                      scale: 0.75, // Adjust the scale to make it smaller
                      child: Switch(
                        value: true,
                        onChanged: (value) {},
                        activeColor: Colors.white,
                        activeTrackColor: AppColors.greenColor,
                      ),
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200,),
                  ListTile(
                    leading:  Icon(Icons.email, color: AppColors.greenColor),
                    title: const Text("Contact Us"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {},
                  ),
                  Divider(height: 1, color: Colors.grey.shade200,),
                  ListTile(
                    leading:  Icon(Icons.info, color: AppColors.greenColor),
                    title: const Text("About App"),
                    trailing: const Text("v2.0.1"),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ElevatedButton.icon(
                onPressed: provider.isLoading
                    ? null
                    : () => provider.logout(context),
                icon: provider.isLoading
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.logout, color: Colors.red),
                label: Text(
                  provider.isLoading ? 'Logging Out...' : 'Log Out',
                  style: const TextStyle(color: Colors.red),
                ),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
