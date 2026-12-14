import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:faulkner_county_museum_tour/app_state.dart';
import 'package:faulkner_county_museum_tour/pages/loginScreen.dart';
import 'package:faulkner_county_museum_tour/storage.dart';
import 'package:faulkner_county_museum_tour/theme.dart';

/// Shows an asset image, or a linen-colored placeholder if there's
/// no image yet (or the file can't be found).
class MuseumImage extends StatelessWidget {
  const MuseumImage({
    super.key,
    this.path,
    this.height,
    this.width,
    this.iconSize = 40,
    this.borderRadius = BorderRadius.zero,
    this.reference,
  });

  final String? path;
  final double? height;
  final double? width;
  final double iconSize;
  final BorderRadius borderRadius;
  final String? reference;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      height: height,
      width: width,
      color: MuseumColors.placeholder,
      alignment: Alignment.center,
      // looks for <reference>.png, then <reference>.jpg, else just the placeholder color
      child: Image.asset(
        "assets/images/${reference}.png",
        height: height,
        width: width ?? double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Image.asset(
          "assets/images/${reference}.jpg",
          height: height,
          width: width ?? double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: path == null
          ? placeholder
          : Image.asset(
              path!,
              height: height,
              width: width,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => placeholder,
            ),
    );
  }
}

/// Shield icon in the top right of each tab's main screen that opens
/// Moderator Sign In. It's filled in when an admin is signed in.
class ModeratorButton extends StatelessWidget {
  const ModeratorButton({super.key, this.color});

  /// Icon color. Leave empty to use the app bar's color (white).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // rebuild when someone signs in or out
    context.watch<ApplicationState>();
    final isAdmin = Storage.data.isAdmin;

    return IconButton(
      key: const Key('moderator_button'),
      tooltip: isAdmin ? 'Moderator (signed in)' : 'Moderator Sign In',
      icon: Icon(
        isAdmin
            ? Icons.admin_panel_settings
            : Icons.admin_panel_settings_outlined,
        size: 28,
        color: color,
      ),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      ),
    );
  }
}