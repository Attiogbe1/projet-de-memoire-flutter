import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:eventflow/models/models.dart';
import 'package:eventflow/services/storage_service.dart';
import 'package:eventflow/widgets/module_widgets.dart';
import 'package:eventflow/widgets/chat_widget.dart';

class EventDetailScreen extends StatefulWidget {
  final Event event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  List<Module> _modules = [];
  List<Participant> _participants = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final modules = await StorageService.getModulesByEventId(widget.event.id);
      final participants = await StorageService.getParticipantsByEventId(widget.event.id);
      
      setState(() {
        _modules = modules;
        _participants = participants;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.event.titre),
        backgroundColor: theme.colorScheme.surface,
        actions: [
          IconButton(
            onPressed: () => _showEventInfo(context),
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddModuleDialog(),
        backgroundColor: theme.colorScheme.primary,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Informations de l'événement
          _buildEventHeader(),
          const SizedBox(height: 24),
          
          // Statistiques
          _buildEventStats(),
          const SizedBox(height: 24),
          
          // Modules
          _buildModulesSection(),
          const SizedBox(height: 24),
          
          // Participants
          _buildParticipantsSection(),
        ],
      ),
    );
  }

  Widget _buildEventHeader() {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd MMM yyyy à HH:mm', 'fr_FR');
    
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
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Code d\'accès: ${widget.event.codeAcces}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.event.description,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 16,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                const SizedBox(width: 4),
                Text(
                  'Du ${dateFormat.format(widget.event.dateDebut)} au ${dateFormat.format(widget.event.dateFin)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventStats() {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Modules',
            _modules.length.toString(),
            Icons.extension,
            theme.colorScheme.secondary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Participants',
            _participants.length.toString(),
            Icons.people,
            theme.colorScheme.tertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color.withValues(alpha: 0.8),
              ),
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
        Row(
          children: [
            Text(
              'Modules (${_modules.length})',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: _showAddModuleDialog,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_modules.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Icon(
                    Icons.extension,
                    size: 48,
                    color: theme.colorScheme.primary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun module ajouté',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ajoutez des sondages, quiz ou chat pour rendre votre événement interactif',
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
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
          child: Icon(
            typeIcons[module.type],
            color: theme.colorScheme.primary,
          ),
        ),
        title: Text(
          module.titre,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${typeLabels[module.type]} • ${module.questions.length} question(s)',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: module.estActif 
                  ? Colors.green.withValues(alpha: 0.2)
                  : Colors.grey.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                module.estActif ? 'Actif' : 'Inactif',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: module.estActif 
                    ? Colors.green[700]
                    : Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') {
                  _deleteModule(module);
                } else if (value == 'toggle') {
                  _toggleModuleStatus(module);
                } else if (value == 'open') {
                  _openModule(module);
                }
              },
              itemBuilder: (context) => [
                if (module.type == TypeModule.chat)
                  const PopupMenuItem(
                    value: 'open',
                    child: Row(
                      children: [
                        Icon(Icons.open_in_new, size: 18),
                        SizedBox(width: 8),
                        Text('Ouvrir le chat'),
                      ],
                    ),
                  ),
                PopupMenuItem(
                  value: 'toggle',
                  child: Row(
                    children: [
                      Icon(
                        module.estActif ? Icons.pause : Icons.play_arrow,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(module.estActif ? 'Désactiver' : 'Activer'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 18),
                      SizedBox(width: 8),
                      Text('Supprimer'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParticipantsSection() {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Participants (${_participants.length})',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (_participants.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Icon(
                    Icons.people,
                    size: 48,
                    color: theme.colorScheme.tertiary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun participant',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Partagez le code ${widget.event.codeAcces} pour que les participants rejoignent l\'événement',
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
          Card(
            child: Column(
              children: _participants.map((participant) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.tertiary.withValues(alpha: 0.2),
                  child: Text(
                    participant.pseudo[0].toUpperCase(),
                    style: TextStyle(
                      color: theme.colorScheme.tertiary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(participant.pseudo),
                subtitle: Text(
                  'Rejoint le ${DateFormat('dd/MM/yyyy à HH:mm').format(participant.dateJoin)}',
                ),
                trailing: Text(
                  '${participant.reponses.length} réponses',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              )).toList(),
            ),
          ),
      ],
    );
  }

  void _showEventInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.event.titre),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Description: ${widget.event.description}'),
              const SizedBox(height: 8),
              Text('Code d\'accès: ${widget.event.codeAcces}'),
              const SizedBox(height: 8),
              Text('Créé le: ${DateFormat('dd/MM/yyyy').format(widget.event.dateCreation)}'),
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

  Future<void> _showAddModuleDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ModuleCreatorDialog(eventId: widget.event.id),
    );
    
    if (result == true) {
      await _loadData(); // Recharger les données pour afficher le nouveau module
    }
  }

  void _openModule(Module module) {
    if (module.type == TypeModule.chat) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ChatWidget(
            eventId: widget.event.id,
            isAdmin: true,
          ),
        ),
      );
    } else {
      // Autres types de modules à implémenter plus tard
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(module.titre),
          content: const Text('L\'ouverture des modules sondage/quiz sera disponible dans la prochaine version.'),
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

  Future<void> _deleteModule(Module module) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le module'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${module.titre}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await StorageService.deleteModule(module.id);
      await _loadData();
    }
  }

  Future<void> _toggleModuleStatus(Module module) async {
    final updatedModule = Module(
      id: module.id,
      titre: module.titre,
      type: module.type,
      questions: module.questions,
      eventId: module.eventId,
      dateCreation: module.dateCreation,
      estActif: !module.estActif,
    );
    
    await StorageService.saveModule(updatedModule);
    await _loadData();
  }
}