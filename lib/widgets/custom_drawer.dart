import 'package:flutter/material.dart';
import 'package:eventflow/models/models.dart';
import 'package:eventflow/services/auth_service.dart';
import 'package:eventflow/screens/welcome_screen.dart';
import 'package:eventflow/screens/analytics_screen.dart';
import 'package:eventflow/screens/settings_screen.dart';
import 'package:eventflow/screens/create_event_screen.dart';
import 'package:eventflow/screens/modules_screen.dart';
import 'package:eventflow/screens/participants_screen.dart';

class CustomDrawer extends StatelessWidget {
  final User user;

  const CustomDrawer({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Drawer(
      child: Column(
        children: [
          // Header du drawer avec profil
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withValues(alpha: 0.8),
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: theme.colorScheme.onPrimary,
                      child: Text(
                        user.nom.isNotEmpty ? user.nom[0].toUpperCase() : 'U',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.nom,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      user.email,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onPrimary.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onPrimary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Organisateur',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Menu items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildMenuTile(
                  context,
                  icon: Icons.dashboard,
                  title: 'Tableau de bord',
                  subtitle: 'Vue d\'ensemble de vos événements',
                  onTap: () => Navigator.of(context).pop(),
                ),
                
                _buildMenuTile(
                  context,
                  icon: Icons.add_circle,
                  title: 'Créer un événement',
                  subtitle: 'Nouvel événement interactif',
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const CreateEventScreen(),
                      ),
                    );
                  },
                ),
                
                _buildMenuTile(
                  context,
                  icon: Icons.analytics,
                  title: 'Analyses & Statistiques',
                  subtitle: 'Performances et insights',
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AnalyticsScreen(),
                      ),
                    );
                  },
                ),
                
                _buildMenuTile(
                  context,
                  icon: Icons.people,
                  title: 'Participants',
                  subtitle: 'Gestion des participants',
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ParticipantsScreen(),
                      ),
                    );
                  },
                ),
                
                _buildMenuTile(
                  context,
                  icon: Icons.extension,
                  title: 'Modules',
                  subtitle: 'Sondages, Quiz, Q&R',
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ModulesScreen(),
                      ),
                    );
                  },
                ),
                
                _buildMenuTile(
                  context,
                  icon: Icons.settings,
                  title: 'Paramètres',
                  subtitle: 'Configuration du compte',
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
                
                _buildMenuTile(
                  context,
                  icon: Icons.help_outline,
                  title: 'Aide',
                  subtitle: 'Documentation et support',
                  onTap: () {
                    Navigator.of(context).pop();
                    _showHelpDialog(context);
                  },
                ),
                
                const Divider(),
                
                _buildMenuTile(
                  context,
                  icon: Icons.info_outline,
                  title: 'À propos',
                  subtitle: 'EventFlow v1.0.0',
                  onTap: () {
                    Navigator.of(context).pop();
                    _showAboutDialog(context);
                  },
                ),
              ],
            ),
          ),
          
          // Bouton de déconnexion
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            child: OutlinedButton.icon(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Déconnexion'),
                    content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Annuler'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Se déconnecter'),
                      ),
                    ],
                  ),
                );
                
                if (confirm == true) {
                  await AuthService.logout();
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                      (route) => false,
                    );
                  }
                }
              },
              icon: Icon(
                Icons.logout,
                color: theme.colorScheme.error,
              ),
              label: Text(
                'Se déconnecter',
                style: TextStyle(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: theme.colorScheme.error),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: theme.colorScheme.primary,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  void _showComingSoonDialog(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$feature - Bientôt disponible'),
        content: Text(
          'La fonctionnalité "$feature" sera disponible dans une prochaine version d\'EventFlow.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aide - EventFlow'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Comment utiliser EventFlow :',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('1. Créez un événement avec un titre et une description'),
              Text('2. Ajoutez des modules (sondages, quiz, chat)'),
              Text('3. Partagez le code d\'accès avec vos participants'),
              Text('4. Suivez les interactions en temps réel'),
              SizedBox(height: 16),
              Text(
                'Besoin d\'aide ?',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Contactez-nous à support@eventflow.com'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'EventFlow',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2024 EventFlow Team',
      children: const [
        SizedBox(height: 16),
        Text(
          'EventFlow est une application mobile Flutter pour organiser et animer des événements interactifs avec sondages, quiz et chat en temps réel.',
        ),
        SizedBox(height: 8),
        Text(
          'Développé avec ❤️ en Flutter',
        ),
      ],
    );
  }
}