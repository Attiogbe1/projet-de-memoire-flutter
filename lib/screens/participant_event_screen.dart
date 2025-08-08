import 'package:flutter/material.dart';
import 'package:eventflow/models/models.dart';
import 'package:eventflow/services/storage_service.dart';
import 'package:eventflow/services/auth_service.dart';
import 'package:eventflow/screens/welcome_screen.dart';
import 'package:eventflow/widgets/chat_widget.dart';

class ParticipantEventScreen extends StatefulWidget {
  const ParticipantEventScreen({super.key});

  @override
  State<ParticipantEventScreen> createState() => _ParticipantEventScreenState();
}

class _ParticipantEventScreenState extends State<ParticipantEventScreen> {
  Event? _event;
  Participant? _participant;
  List<Module> _modules = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final participant = await AuthService.getCurrentParticipant();
      if (participant != null) {
        final event = await StorageService.getEventByCode('');
        final allEvents = await StorageService.getEvents();
        final currentEvent = allEvents.where((e) => e.id == participant.eventId).isNotEmpty
          ? allEvents.where((e) => e.id == participant.eventId).first
          : null;
        
        if (currentEvent != null) {
          final modules = await StorageService.getModulesByEventId(currentEvent.id);
          
          setState(() {
            _participant = participant;
            _event = currentEvent;
            _modules = modules.where((m) => m.estActif).toList();
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_event?.titre ?? 'Événement'),
        backgroundColor: theme.colorScheme.surface,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'leave') {
                _leaveEvent();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'leave',
                child: Row(
                  children: [
                    Icon(Icons.exit_to_app, size: 18),
                    SizedBox(width: 8),
                    Text('Quitter l\'événement'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_event == null || _participant == null) {
      return _buildErrorState();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header de bienvenue
          _buildWelcomeHeader(),
          const SizedBox(height: 24),
          
          // Informations de l'événement
          _buildEventInfo(),
          const SizedBox(height: 24),
          
          // Modules disponibles
          _buildModulesSection(),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
              child: Text(
                _participant!.pseudo[0].toUpperCase(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bienvenue, ${_participant!.pseudo} !',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Vous participez à "${_event!.titre}"',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventInfo() {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.event,
                  color: theme.colorScheme.secondary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Informations',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _event!.description,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModulesSection() {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Modules disponibles',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (_modules.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Icon(
                    Icons.hourglass_empty,
                    size: 48,
                    color: theme.colorScheme.primary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun module actif',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'L\'organisateur n\'a pas encore activé de modules pour cet événement',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...(_modules.map((module) => _buildModuleCard(module))),
      ],
    );
  }

  Widget _buildModuleCard(Module module) {
    final theme = Theme.of(context);
    final typeLabels = {
      TypeModule.poll: 'Sondage',
      TypeModule.quiz: 'Quiz',
      TypeModule.chat: 'Chat',
    };
    
    final typeIcons = {
      TypeModule.poll: Icons.poll,
      TypeModule.quiz: Icons.quiz,
      TypeModule.chat: Icons.chat,
    };

    final typeColors = {
      TypeModule.poll: theme.colorScheme.secondary,
      TypeModule.quiz: theme.colorScheme.tertiary,
      TypeModule.chat: theme.colorScheme.primary,
    };
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _openModule(module),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: typeColors[module.type]?.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  typeIcons[module.type],
                  color: typeColors[module.type],
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      module.titre,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${typeLabels[module.type]} • ${module.questions.length} question(s)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    final theme = Theme.of(context);
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: theme.colorScheme.error.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Erreur de connexion',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Impossible de charger les informations de l\'événement',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _leaveEvent,
              child: const Text('Retourner à l\'accueil'),
            ),
          ],
        ),
      ),
    );
  }

  void _openModule(Module module) {
    if (module.type == TypeModule.chat) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ChatWidget(
            eventId: _event!.id,
            isAdmin: false,
          ),
        ),
      );
    } else {
      // Autres types de modules à implémenter plus tard
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(module.titre),
          content: const Text('L\'interaction avec les sondages et quiz sera disponible dans la prochaine version.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _leaveEvent() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quitter l\'événement'),
        content: const Text('Êtes-vous sûr de vouloir quitter cet événement ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logoutParticipant();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
          (route) => false,
        );
      }
    }
  }
}