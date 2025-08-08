import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:eventflow/models/models.dart';
import 'package:eventflow/services/storage_service.dart';

class ModulesScreen extends StatefulWidget {
  final Event? event;
  
  const ModulesScreen({super.key, this.event});

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  List<SimpleModule> _modules = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadModules();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadModules() async {
    setState(() => _isLoading = true);
    
    try {
      // Charger les modules (simulation)
      await Future.delayed(const Duration(seconds: 1));
      setState(() {
        _modules = _generateSampleModules();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  List<SimpleModule> _generateSampleModules() {
    return [
      SimpleModule(
        id: '1',
        titre: 'Sondage d\'ouverture',
        type: ModuleType.sondage,
        dateCreation: DateTime.now().subtract(const Duration(hours: 2)),
        isActive: true,
        question: 'Comment vous sentez-vous aujourd\'hui ?',
        options: ['Très bien', 'Bien', 'Moyen', 'Pas terrible'],
        reponsesIds: ['r1', 'r2', 'r3'],
      ),
      SimpleModule(
        id: '2',
        titre: 'Quiz de connaissance',
        type: ModuleType.quiz,
        dateCreation: DateTime.now().subtract(const Duration(hours: 1)),
        isActive: false,
        question: 'Quelle est la capitale de la France ?',
        options: ['Paris', 'Lyon', 'Marseille', 'Toulouse'],
        reponsesIds: ['r4', 'r5'],
      ),
      SimpleModule(
        id: '3',
        titre: 'Questions & Réponses',
        type: ModuleType.qa,
        dateCreation: DateTime.now().subtract(const Duration(minutes: 30)),
        isActive: true,
        question: 'Session Q&R générale',
        reponsesIds: ['r6', 'r7', 'r8', 'r9'],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.event != null 
            ? 'Modules - ${widget.event!.titre}'
            : 'Gestion des Modules',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.poll), text: 'Sondages'),
            Tab(icon: Icon(Icons.quiz), text: 'Quiz'),
            Tab(icon: Icon(Icons.help_outline), text: 'Q&R'),
            Tab(icon: Icon(Icons.chat), text: 'Chat'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _showCreateModuleSheet,
            icon: const Icon(Icons.add),
            tooltip: 'Créer un module',
          ),
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : TabBarView(
            controller: _tabController,
            children: [
              _buildModuleTypeList(ModuleType.sondage),
              _buildModuleTypeList(ModuleType.quiz),
              _buildModuleTypeList(ModuleType.qa),
              _buildChatTab(),
            ],
          ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateModuleSheet,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildModuleTypeList(ModuleType type) {
    final modulesOfType = _modules.where((m) => m.type == type).toList();
    
    if (modulesOfType.isEmpty) {
      return _buildEmptyState(type);
    }

    return RefreshIndicator(
      onRefresh: _loadModules,
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: modulesOfType.length,
        itemBuilder: (context, index) => _buildModuleCard(modulesOfType[index]),
      ),
    );
  }

  Widget _buildModuleCard(SimpleModule module) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd MMM yyyy • HH:mm', 'fr_FR');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: InkWell(
        onTap: () => _showModuleDetails(module),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getModuleColor(module.type).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getModuleIcon(module.type),
                      color: _getModuleColor(module.type),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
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
                        Text(
                          _getModuleTypeName(module.type),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _getModuleColor(module.type),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: module.isActive 
                        ? Colors.green.withValues(alpha: 0.2)
                        : Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      module.isActive ? 'Actif' : 'Inactif',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: module.isActive ? Colors.green[700] : Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) => _handleModuleAction(module, value),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18, color: theme.colorScheme.primary),
                            const SizedBox(width: 8),
                            const Text('Modifier'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Row(
                          children: [
                            Icon(
                              module.isActive ? Icons.pause : Icons.play_arrow,
                              size: 18,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 8),
                            Text(module.isActive ? 'Désactiver' : 'Activer'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'results',
                        child: Row(
                          children: [
                            Icon(Icons.bar_chart, size: 18, color: Colors.blue),
                            const SizedBox(width: 8),
                            const Text('Résultats'),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: theme.colorScheme.error),
                            const SizedBox(width: 8),
                            const Text('Supprimer'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              Text(
                module.question,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    dateFormat.format(module.dateCreation),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.people,
                    size: 14,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${module.reponsesIds.length} réponses',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ModuleType type) {
    final theme = Theme.of(context);
    final typeName = _getModuleTypeName(type);
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getModuleIcon(type),
              size: 80,
              color: _getModuleColor(type).withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun $typeName',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Créez votre premier $typeName\npour engager votre audience',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _showCreateModuleSheet(initialType: type),
              icon: const Icon(Icons.add),
              label: Text('Créer un $typeName'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _getModuleColor(type),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatTab() {
    final theme = Theme.of(context);
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat,
              size: 80,
              color: theme.colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Chat en temps réel',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Le chat sera disponible durant l\'événement\npour permettre l\'interaction entre participants',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Le chat sera activé automatiquement durant l\'événement'),
                  ),
                );
              },
              icon: const Icon(Icons.settings),
              label: const Text('Configurer le chat'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getModuleIcon(ModuleType type) {
    switch (type) {
      case ModuleType.sondage:
        return Icons.poll;
      case ModuleType.quiz:
        return Icons.quiz;
      case ModuleType.qa:
        return Icons.help_outline;
      case ModuleType.chat:
        return Icons.chat;
    }
  }

  Color _getModuleColor(ModuleType type) {
    switch (type) {
      case ModuleType.sondage:
        return Colors.blue;
      case ModuleType.quiz:
        return Colors.orange;
      case ModuleType.qa:
        return Colors.green;
      case ModuleType.chat:
        return Colors.purple;
    }
  }

  String _getModuleTypeName(ModuleType type) {
    switch (type) {
      case ModuleType.sondage:
        return 'sondage';
      case ModuleType.quiz:
        return 'quiz';
      case ModuleType.qa:
        return 'Q&R';
      case ModuleType.chat:
        return 'chat';
    }
  }

  void _showCreateModuleSheet({ModuleType? initialType}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _CreateModuleSheet(
        initialType: initialType ?? ModuleType.sondage,
        onModuleCreated: (module) {
          setState(() {
            _modules.add(module);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${module.titre} créé avec succès !'),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
        },
      ),
    );
  }

  void _showModuleDetails(SimpleModule module) {
    showDialog(
      context: context,
      builder: (context) => _ModuleDetailsDialog(module: module),
    );
  }

  void _handleModuleAction(SimpleModule module, String action) {
    switch (action) {
      case 'edit':
        _editModule(module);
        break;
      case 'toggle':
        _toggleModule(module);
        break;
      case 'results':
        _showModuleResults(module);
        break;
      case 'delete':
        _deleteModule(module);
        break;
    }
  }

  void _editModule(SimpleModule module) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _CreateModuleSheet(
        module: module,
        initialType: module.type,
        onModuleCreated: (updatedModule) {
          setState(() {
            final index = _modules.indexWhere((m) => m.id == module.id);
            if (index != -1) {
              _modules[index] = updatedModule;
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${updatedModule.titre} modifié avec succès !'),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
        },
      ),
    );
  }

  void _toggleModule(SimpleModule module) {
    setState(() {
      final index = _modules.indexWhere((m) => m.id == module.id);
      if (index != -1) {
        _modules[index] = module.copyWith(isActive: !module.isActive);
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          module.isActive 
            ? '${module.titre} désactivé'
            : '${module.titre} activé',
        ),
        backgroundColor: module.isActive ? Colors.orange : Colors.green,
      ),
    );
  }

  void _showModuleResults(SimpleModule module) {
    showDialog(
      context: context,
      builder: (context) => _ModuleResultsDialog(module: module),
    );
  }

  void _deleteModule(SimpleModule module) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le module'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${module.titre}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _modules.removeWhere((m) => m.id == module.id);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${module.titre} supprimé'),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}

class _CreateModuleSheet extends StatefulWidget {
  final ModuleType initialType;
  final SimpleModule? module;
  final Function(SimpleModule) onModuleCreated;

  const _CreateModuleSheet({
    required this.initialType,
    this.module,
    required this.onModuleCreated,
  });

  @override
  State<_CreateModuleSheet> createState() => _CreateModuleSheetState();
}

class _CreateModuleSheetState extends State<_CreateModuleSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titreController = TextEditingController();
  final _questionController = TextEditingController();
  final _optionControllers = <TextEditingController>[];
  
  late ModuleType _selectedType;
  bool _isActive = true;
  bool _multipleChoice = false;
  int _correctAnswerIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
    
    if (widget.module != null) {
      _titreController.text = widget.module!.titre;
      _questionController.text = widget.module!.question;
      _isActive = widget.module!.isActive;
      
      if (widget.module!.options.isNotEmpty) {
        for (var option in widget.module!.options) {
          _optionControllers.add(TextEditingController(text: option));
        }
      }
    }
    
    if (_optionControllers.isEmpty) {
      _addOption();
      _addOption();
    }
  }

  @override
  void dispose() {
    _titreController.dispose();
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            // En-tête
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.module != null ? 'Modifier le module' : 'Créer un module',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            
            // Contenu
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Type de module
                      if (widget.module == null) ...[
                        Text(
                          'Type de module',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildTypeSelector(),
                        const SizedBox(height: 24),
                      ],
                      
                      // Titre
                      TextFormField(
                        controller: _titreController,
                        decoration: InputDecoration(
                          labelText: 'Titre du module *',
                          prefixIcon: const Icon(Icons.title),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Le titre est obligatoire';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Question
                      TextFormField(
                        controller: _questionController,
                        decoration: InputDecoration(
                          labelText: _selectedType == ModuleType.qa 
                            ? 'Description du module Q&R'
                            : 'Question *',
                          prefixIcon: const Icon(Icons.help_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'La question est obligatoire';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Options (pour sondages et quiz)
                      if (_selectedType == ModuleType.sondage || _selectedType == ModuleType.quiz) ...[
                        Row(
                          children: [
                            Text(
                              'Options de réponse',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: _addOption,
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Ajouter'),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ..._buildOptionFields(),
                        const SizedBox(height: 16),
                        
                        // Options supplémentaires pour quiz
                        if (_selectedType == ModuleType.quiz) ...[
                          SwitchListTile(
                            title: const Text('Choix multiple'),
                            subtitle: const Text('Permettre plusieurs réponses correctes'),
                            value: _multipleChoice,
                            onChanged: (value) => setState(() => _multipleChoice = value),
                          ),
                          if (!_multipleChoice) ...[
                            const SizedBox(height: 16),
                            Text(
                              'Réponse correcte',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ..._buildCorrectAnswerSelector(),
                          ],
                        ],
                        
                        const SizedBox(height: 24),
                      ],
                      
                      // État actif
                      SwitchListTile(
                        title: const Text('Module actif'),
                        subtitle: Text(
                          _isActive 
                            ? 'Le module sera visible pour les participants'
                            : 'Le module sera masqué des participants',
                        ),
                        value: _isActive,
                        onChanged: (value) => setState(() => _isActive = value),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: theme.colorScheme.outline.withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Boutons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Annuler'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _saveModule,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(widget.module != null ? 'Modifier' : 'Créer'),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Row(
      children: ModuleType.values.map((type) {
        final isSelected = _selectedType == type;
        final color = _getModuleColor(type);
        
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: InkWell(
              onTap: () => setState(() => _selectedType = type),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected 
                    ? color.withValues(alpha: 0.1)
                    : Colors.transparent,
                  border: Border.all(
                    color: isSelected 
                      ? color
                      : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      _getModuleIcon(type),
                      color: isSelected ? color : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getModuleTypeName(type),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isSelected ? color : null,
                        fontWeight: isSelected ? FontWeight.w600 : null,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  List<Widget> _buildOptionFields() {
    return _optionControllers.asMap().entries.map((entry) {
      final index = entry.key;
      final controller = entry.value;
      
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: 'Option ${index + 1}',
                  prefixIcon: Icon(
                    _selectedType == ModuleType.quiz && index == _correctAnswerIndex && !_multipleChoice
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                    color: _selectedType == ModuleType.quiz && index == _correctAnswerIndex && !_multipleChoice
                      ? Colors.green
                      : null,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Option requise';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 8),
            if (_optionControllers.length > 2)
              IconButton(
                onPressed: () => _removeOption(index),
                icon: const Icon(Icons.remove_circle_outline),
                color: Theme.of(context).colorScheme.error,
              ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildCorrectAnswerSelector() {
    return _optionControllers.asMap().entries.map((entry) {
      final index = entry.key;
      final controller = entry.value;
      
      return RadioListTile<int>(
        title: Text(controller.text.isNotEmpty ? controller.text : 'Option ${index + 1}'),
        value: index,
        groupValue: _correctAnswerIndex,
        onChanged: (value) => setState(() => _correctAnswerIndex = value ?? 0),
        dense: true,
      );
    }).toList();
  }

  void _addOption() {
    setState(() {
      _optionControllers.add(TextEditingController());
    });
  }

  void _removeOption(int index) {
    if (_optionControllers.length > 2) {
      setState(() {
        _optionControllers[index].dispose();
        _optionControllers.removeAt(index);
        if (_correctAnswerIndex >= _optionControllers.length) {
          _correctAnswerIndex = _optionControllers.length - 1;
        }
      });
    }
  }

  void _saveModule() {
    if (!_formKey.currentState!.validate()) return;
    
    final options = _optionControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();
    
    final module = SimpleModule(
      id: widget.module?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      titre: _titreController.text.trim(),
      type: _selectedType,
      dateCreation: widget.module?.dateCreation ?? DateTime.now(),
      isActive: _isActive,
      question: _questionController.text.trim(),
      options: options,
      reponsesIds: widget.module?.reponsesIds ?? [],
    );
    
    widget.onModuleCreated(module);
    Navigator.of(context).pop();
  }

  IconData _getModuleIcon(ModuleType type) {
    switch (type) {
      case ModuleType.sondage:
        return Icons.poll;
      case ModuleType.quiz:
        return Icons.quiz;
      case ModuleType.qa:
        return Icons.help_outline;
      case ModuleType.chat:
        return Icons.chat;
    }
  }

  Color _getModuleColor(ModuleType type) {
    switch (type) {
      case ModuleType.sondage:
        return Colors.blue;
      case ModuleType.quiz:
        return Colors.orange;
      case ModuleType.qa:
        return Colors.green;
      case ModuleType.chat:
        return Colors.purple;
    }
  }

  String _getModuleTypeName(ModuleType type) {
    switch (type) {
      case ModuleType.sondage:
        return 'Sondage';
      case ModuleType.quiz:
        return 'Quiz';
      case ModuleType.qa:
        return 'Q&R';
      case ModuleType.chat:
        return 'Chat';
    }
  }
}

class _ModuleDetailsDialog extends StatelessWidget {
  final SimpleModule module;

  const _ModuleDetailsDialog({required this.module});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AlertDialog(
      title: Text(module.titre),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Question:',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(module.question),
            
            if (module.options.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Options:',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...module.options.asMap().entries.map((entry) =>
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('${entry.key + 1}. ${entry.value}'),
                ),
              ),
            ],
            
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'État: ',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: module.isActive 
                      ? Colors.green.withValues(alpha: 0.2)
                      : Colors.grey.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    module.isActive ? 'Actif' : 'Inactif',
                    style: TextStyle(
                      color: module.isActive ? Colors.green[700] : Colors.grey[700],
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            Text(
              'Réponses: ${module.reponsesIds.length}',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fermer'),
        ),
      ],
    );
  }
}

class _ModuleResultsDialog extends StatelessWidget {
  final SimpleModule module;

  const _ModuleResultsDialog({required this.module});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AlertDialog(
      title: Text('Résultats - ${module.titre}'),
      content: SizedBox(
        width: double.maxFinite,
        height: 300,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (module.options.isNotEmpty) ...[
                Text(
                  'Répartition des réponses:',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ..._buildResultBars(context),
              ] else ...[
                Text(
                  'Questions posées: ${module.reponsesIds.length}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                // Simulation de questions
                ...List.generate(3, (index) =>
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Question ${index + 1}: Comment améliorer cet événement ?'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Export en cours de développement'),
              ),
            );
          },
          child: const Text('Exporter'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fermer'),
        ),
      ],
    );
  }

  List<Widget> _buildResultBars(BuildContext context) {
    final theme = Theme.of(context);
    final totalResponses = module.reponsesIds.length;
    
    return module.options.asMap().entries.map((entry) {
      final index = entry.key;
      final option = entry.value;
      final responses = (totalResponses * (0.8 - index * 0.2)).round(); // Simulation
      final percentage = totalResponses > 0 ? responses / totalResponses : 0.0;
      
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    option,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  '$responses (${(percentage * 100).toStringAsFixed(1)}%)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: percentage,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getOptionColor(index),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Color _getOptionColor(int index) {
    final colors = [Colors.blue, Colors.green, Colors.orange, Colors.purple, Colors.red];
    return colors[index % colors.length];
  }
}