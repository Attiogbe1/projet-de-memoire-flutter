import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:eventflow/models/models.dart';
import 'package:eventflow/services/storage_service.dart';
import 'package:eventflow/services/auth_service.dart';

class AnalyticsScreen extends StatefulWidget {
  final Event? event; // Si null, affiche les stats globales
  
  const AnalyticsScreen({super.key, this.event});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with TickerProviderStateMixin {
  bool _isLoading = true;
  List<Event> _events = [];
  User? _currentUser;
  late TabController _tabController;
  
  // Statistiques calculées
  int _totalEvents = 0;
  int _activeEvents = 0;
  int _totalParticipants = 0;
  int _totalModules = 0;
  double _averageRating = 0.0;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.event != null ? 2 : 4, 
      vsync: this,
    );
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final user = await AuthService.getCurrentUser();
      final allEvents = await StorageService.getEvents();
      
      setState(() {
        _currentUser = user;
        _events = widget.event != null 
          ? [widget.event!]
          : allEvents.where((e) => e.organisateurId == user?.id).toList();
        
        _calculateStatistics();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _calculateStatistics() {
    _totalEvents = _events.length;
    _activeEvents = _events.where((e) => 
      DateTime.now().isAfter(e.dateDebut) && 
      DateTime.now().isBefore(e.dateFin)
    ).length;
    
    _totalParticipants = _events.fold(0, (sum, event) => 
      sum + event.participantsIds.length);
    
    _totalModules = _events.fold(0, (sum, event) => 
      sum + event.modulesIds.length);
    
    // Simulation d'une note moyenne (à remplacer par de vraies données)
    _averageRating = 4.2;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEventAnalytics = widget.event != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEventAnalytics 
            ? 'Analyses - ${widget.event!.titre}' 
            : 'Analyses & Statistiques',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: isEventAnalytics ? [
            const Tab(icon: Icon(Icons.insights), text: 'Vue d\'ensemble'),
            const Tab(icon: Icon(Icons.timeline), text: 'Temps réel'),
          ] : [
            const Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
            const Tab(icon: Icon(Icons.trending_up), text: 'Tendances'),
            const Tab(icon: Icon(Icons.people), text: 'Participants'),
            const Tab(icon: Icon(Icons.event), text: 'Événements'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _exportData,
            icon: const Icon(Icons.download),
            tooltip: 'Exporter les données',
          ),
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : TabBarView(
            controller: _tabController,
            children: isEventAnalytics ? [
              _buildEventOverview(),
              _buildRealTimeView(),
            ] : [
              _buildDashboardTab(),
              _buildTrendsTab(),
              _buildParticipantsTab(),
              _buildEventsTab(),
            ],
          ),
    );
  }

  Widget _buildDashboardTab() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte de bienvenue avec gradient
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondary,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.analytics,
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Tableau de Bord',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Vue d\'ensemble de vos performances',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now()),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Statistiques principales en grille
            Text(
              'Statistiques principales',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildStatsGrid(),
            
            const SizedBox(height: 24),
            
            // Graphiques et tendances
            Text(
              'Tendances récentes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildTrendsChart(),
            
            const SizedBox(height: 24),
            
            // Événements récents
            Text(
              'Activité récente',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildRecentActivity(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildStatCard(
          'Événements',
          _totalEvents.toString(),
          Icons.event,
          Theme.of(context).colorScheme.primary,
          '$_activeEvents actifs',
        ),
        _buildStatCard(
          'Participants',
          _totalParticipants.toString(),
          Icons.people,
          Theme.of(context).colorScheme.secondary,
          'Total cumulé',
        ),
        _buildStatCard(
          'Modules',
          _totalModules.toString(),
          Icons.extension,
          Theme.of(context).colorScheme.tertiary,
          'Créés au total',
        ),
        _buildStatCard(
          'Satisfaction',
          '${_averageRating.toStringAsFixed(1)}/5',
          Icons.star,
          Colors.orange,
          'Note moyenne',
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsChart() {
    final theme = Theme.of(context);
    
    return Container(
      height: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Évolution des participants',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bar_chart,
                    size: 48,
                    color: theme.colorScheme.primary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Graphique interactif',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    'Données des 30 derniers jours',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    final recentEvents = _events.take(3).toList();
    
    if (recentEvents.isEmpty) {
      return _buildEmptyState(
        'Aucune activité récente',
        'Créez votre premier événement pour voir l\'activité',
        Icons.timeline,
      );
    }

    return Column(
      children: recentEvents.map((event) => _buildActivityItem(event)).toList(),
    );
  }

  Widget _buildActivityItem(Event event) {
    final theme = Theme.of(context);
    final isActive = DateTime.now().isAfter(event.dateDebut) && 
                    DateTime.now().isBefore(event.dateFin);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive 
            ? theme.colorScheme.primary.withValues(alpha: 0.3)
            : theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isActive 
                ? theme.colorScheme.primary.withValues(alpha: 0.1)
                : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isActive ? Icons.play_circle : Icons.event,
              color: isActive 
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.titre,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  DateFormat('dd MMM yyyy • HH:mm', 'fr_FR').format(event.dateDebut),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive 
                    ? Colors.green.withValues(alpha: 0.2)
                    : Colors.grey.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isActive ? 'En cours' : 'Terminé',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isActive ? Colors.green[700] : Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${event.participantsIds.length} participants',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Analyses des tendances',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildTrendsChart(),
          const SizedBox(height: 24),
          Text(
            'Insights et recommandations',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildInsightCard(
            'Meilleur moment pour organiser',
            'Les mardis et jeudis entre 14h-16h ont le plus de participants',
            Icons.schedule,
            Colors.blue,
          ),
          _buildInsightCard(
            'Durée optimale',
            'Les événements de 1h30 à 2h ont le meilleur taux d\'engagement',
            Icons.timer,
            Colors.green,
          ),
          _buildInsightCard(
            'Modules populaires',
            'Les sondages et Q&R sont les plus utilisés par vos participants',
            Icons.trending_up,
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(String title, String description, IconData icon, Color color) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Analyse des participants',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildParticipantStats(),
          const SizedBox(height: 24),
          Text(
            'Participants les plus actifs',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildTopParticipants(),
        ],
      ),
    );
  }

  Widget _buildParticipantStats() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildStatCard(
          'Total',
          _totalParticipants.toString(),
          Icons.people,
          Colors.blue,
          'Tous événements',
        ),
        _buildStatCard(
          'Moyenne',
          _events.isNotEmpty 
            ? (_totalParticipants / _events.length).round().toString()
            : '0',
          Icons.person,
          Colors.green,
          'Par événement',
        ),
      ],
    );
  }

  Widget _buildTopParticipants() {
    // Simulation de données de participants actifs
    final topParticipants = [
      {'name': 'Marie Dubois', 'score': 245, 'events': 12},
      {'name': 'Jean Martin', 'score': 189, 'events': 8},
      {'name': 'Sophie Laurent', 'score': 156, 'events': 6},
    ];

    return Column(
      children: topParticipants.asMap().entries.map((entry) {
        final index = entry.key;
        final participant = entry.value;
        final theme = Theme.of(context);
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: index == 0 
                    ? Colors.amber.withValues(alpha: 0.2)
                    : theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    '#${index + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: index == 0 ? Colors.amber[700] : theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      participant['name'] as String,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${participant['events']} événements',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${participant['score']} pts',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEventsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Performance des événements',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (_events.isEmpty)
            _buildEmptyState(
              'Aucun événement',
              'Créez votre premier événement pour voir les analyses',
              Icons.event,
            )
          else
            ..._events.map((event) => _buildEventAnalyticsCard(event)).toList(),
        ],
      ),
    );
  }

  Widget _buildEventAnalyticsCard(Event event) {
    final theme = Theme.of(context);
    final isActive = DateTime.now().isAfter(event.dateDebut) && 
                    DateTime.now().isBefore(event.dateFin);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.titre,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd MMM yyyy', 'fr_FR').format(event.dateDebut),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive 
                    ? Colors.green.withValues(alpha: 0.2)
                    : Colors.grey.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isActive ? 'En cours' : 'Terminé',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isActive ? Colors.green[700] : Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildEventStat('Participants', '${event.participantsIds.length}', Icons.people),
              const SizedBox(width: 16),
              _buildEventStat('Modules', '${event.modulesIds.length}', Icons.extension),
              const SizedBox(width: 16),
              _buildEventStat('Durée', '${event.dateFin.difference(event.dateDebut).inHours}h', Icons.schedule),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEventStat(String label, String value, IconData icon) {
    final theme = Theme.of(context);
    
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 16,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventOverview() {
    if (widget.event == null) return Container();
    
    final event = widget.event!;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête de l'événement
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.titre,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Code d\'accès: ${event.codeAcces}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Statistiques de l'événement
          _buildStatsGrid(),
          
          const SizedBox(height: 24),
          
          // Modules de l'événement
          Text(
            'Modules actifs',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildEventModules(event),
        ],
      ),
    );
  }

  Widget _buildEventModules(Event event) {
    if (event.modulesIds.isEmpty) {
      return _buildEmptyState(
        'Aucun module actif',
        'Ajoutez des modules pour rendre votre événement interactif',
        Icons.extension,
      );
    }

    // Simulation des modules (à remplacer par de vraies données)
    final modules = [
      {'type': 'Sondage', 'title': 'Sondage d\'ouverture', 'responses': 23},
      {'type': 'Q&R', 'title': 'Questions/Réponses', 'responses': 15},
      {'type': 'Quiz', 'title': 'Quiz de connaissance', 'responses': 18},
    ];

    return Column(
      children: modules.map((module) => _buildModuleCard(module)).toList(),
    );
  }

  Widget _buildModuleCard(Map<String, dynamic> module) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getModuleIcon(module['type']),
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  module['title'],
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  module['type'],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${module['responses']} réponses',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getModuleIcon(String type) {
    switch (type) {
      case 'Sondage':
        return Icons.poll;
      case 'Q&R':
        return Icons.help_outline;
      case 'Quiz':
        return Icons.quiz;
      case 'Chat':
        return Icons.chat;
      default:
        return Icons.extension;
    }
  }

  Widget _buildRealTimeView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Données en temps réel',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildRealTimeStats(),
          const SizedBox(height: 24),
          Text(
            'Activité récente',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildRealTimeActivity(),
        ],
      ),
    );
  }

  Widget _buildRealTimeStats() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.3,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildRealTimeStatCard(
          'En ligne',
          '12',
          Icons.circle,
          Colors.green,
          'participants actifs',
        ),
        _buildRealTimeStatCard(
          'Questions',
          '3',
          Icons.help_outline,
          Colors.blue,
          'en attente',
        ),
        _buildRealTimeStatCard(
          'Sondage',
          '85%',
          Icons.poll,
          Colors.orange,
          'taux de participation',
        ),
        _buildRealTimeStatCard(
          'Chat',
          '24',
          Icons.chat,
          Colors.purple,
          'messages envoyés',
        ),
      ],
    );
  }

  Widget _buildRealTimeStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRealTimeActivity() {
    final activities = [
      {'action': 'Marie a rejoint l\'événement', 'time': 'Il y a 2 min', 'type': 'join'},
      {'action': 'Nouveau message dans le chat', 'time': 'Il y a 3 min', 'type': 'chat'},
      {'action': 'Question posée par Jean', 'time': 'Il y a 5 min', 'type': 'question'},
      {'action': 'Sondage complété par Sophie', 'time': 'Il y a 7 min', 'type': 'poll'},
    ];

    return Column(
      children: activities.map((activity) => _buildActivityItem2(activity)).toList(),
    );
  }

  Widget _buildActivityItem2(Map<String, dynamic> activity) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _getActivityIcon(activity['type']),
            size: 16,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              activity['action'],
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            activity['time'],
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getActivityIcon(String type) {
    switch (type) {
      case 'join':
        return Icons.person_add;
      case 'chat':
        return Icons.chat_bubble_outline;
      case 'question':
        return Icons.help_outline;
      case 'poll':
        return Icons.poll;
      default:
        return Icons.circle;
    }
  }

  Widget _buildEmptyState(String title, String description, IconData icon) {
    final theme = Theme.of(context);
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _exportData() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fonctionnalité d\'export en cours de développement'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}