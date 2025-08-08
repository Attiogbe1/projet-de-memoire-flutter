import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:eventflow/models/models.dart';
import 'package:eventflow/services/storage_service.dart';
import 'package:eventflow/services/auth_service.dart';

class ChatWidget extends StatefulWidget {
  final String eventId;
  final bool isAdmin;

  const ChatWidget({
    super.key,
    required this.eventId,
    this.isAdmin = false,
  });

  @override
  State<ChatWidget> createState() => _ChatWidgetState();
}

class _ChatWidgetState extends State<ChatWidget> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  List<QuestionChat> _questions = [];
  Participant? _participant;
  User? _user;
  bool _isLoading = true;
  bool _allowAnonymous = true;
  bool _isAnonymousMode = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      if (widget.isAdmin) {
        _user = await AuthService.getCurrentUser();
      } else {
        _participant = await AuthService.getCurrentParticipant();
      }
      
      final questions = await StorageService.getQuestionsChatByEventId(widget.eventId);
      
      setState(() {
        _questions = questions;
        _isLoading = false;
      });
      
      _scrollToBottom();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendQuestion() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _participant == null) return;

    final question = QuestionChat(
      id: const Uuid().v4(),
      contenu: content,
      participantId: _participant!.id,
      pseudoParticipant: _isAnonymousMode ? 'Anonyme' : _participant!.pseudo,
      eventId: widget.eventId,
      dateCreation: DateTime.now(),
      estAnonyme: _isAnonymousMode,
      votantsIds: [],
    );

    await StorageService.saveQuestionChat(question);
    _messageController.clear();
    await _loadData();
  }

  Future<void> _voteQuestion(QuestionChat question) async {
    if (_participant == null) return;
    
    final hasVoted = question.votantsIds.contains(_participant!.id);
    final newVotants = hasVoted
      ? question.votantsIds.where((id) => id != _participant!.id).toList()
      : [...question.votantsIds, _participant!.id];

    final updatedQuestion = QuestionChat(
      id: question.id,
      contenu: question.contenu,
      participantId: question.participantId,
      pseudoParticipant: question.pseudoParticipant,
      eventId: question.eventId,
      dateCreation: question.dateCreation,
      estEpinglee: question.estEpinglee,
      estRepondue: question.estRepondue,
      estMasquee: question.estMasquee,
      estAnonyme: question.estAnonyme,
      votes: newVotants.length,
      votantsIds: newVotants,
    );

    await StorageService.saveQuestionChat(updatedQuestion);
    await _loadData();
  }

  Future<void> _togglePin(QuestionChat question) async {
    if (!widget.isAdmin) return;
    
    final updatedQuestion = QuestionChat(
      id: question.id,
      contenu: question.contenu,
      participantId: question.participantId,
      pseudoParticipant: question.pseudoParticipant,
      eventId: question.eventId,
      dateCreation: question.dateCreation,
      estEpinglee: !question.estEpinglee,
      estRepondue: question.estRepondue,
      estMasquee: question.estMasquee,
      estAnonyme: question.estAnonyme,
      votes: question.votes,
      votantsIds: question.votantsIds,
    );

    await StorageService.saveQuestionChat(updatedQuestion);
    await _loadData();
  }

  Future<void> _toggleAnswered(QuestionChat question) async {
    if (!widget.isAdmin) return;
    
    final updatedQuestion = QuestionChat(
      id: question.id,
      contenu: question.contenu,
      participantId: question.participantId,
      pseudoParticipant: question.pseudoParticipant,
      eventId: question.eventId,
      dateCreation: question.dateCreation,
      estEpinglee: question.estEpinglee,
      estRepondue: !question.estRepondue,
      estMasquee: question.estMasquee,
      estAnonyme: question.estAnonyme,
      votes: question.votes,
      votantsIds: question.votantsIds,
    );

    await StorageService.saveQuestionChat(updatedQuestion);
    await _loadData();
  }

  Future<void> _hideQuestion(QuestionChat question) async {
    if (!widget.isAdmin) return;
    
    final updatedQuestion = QuestionChat(
      id: question.id,
      contenu: question.contenu,
      participantId: question.participantId,
      pseudoParticipant: question.pseudoParticipant,
      eventId: question.eventId,
      dateCreation: question.dateCreation,
      estEpinglee: question.estEpinglee,
      estRepondue: question.estRepondue,
      estMasquee: true,
      estAnonyme: question.estAnonyme,
      votes: question.votes,
      votantsIds: question.votantsIds,
    );

    await StorageService.saveQuestionChat(updatedQuestion);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Questions & Réponses'),
        backgroundColor: theme.colorScheme.surface,
        actions: widget.isAdmin ? [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'toggle_anonymous') {
                setState(() {
                  _allowAnonymous = !_allowAnonymous;
                });
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'toggle_anonymous',
                child: Row(
                  children: [
                    Icon(
                      _allowAnonymous ? Icons.visibility_off : Icons.visibility,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _allowAnonymous 
                        ? 'Désactiver l\'anonymat'
                        : 'Activer l\'anonymat',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ] : null,
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              // Options pour les participants
              if (!widget.isAdmin && _allowAnonymous)
                Container(
                  padding: const EdgeInsets.all(16),
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  child: Row(
                    children: [
                      Icon(
                        Icons.visibility_off,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      const Text('Mode anonyme:'),
                      const SizedBox(width: 16),
                      Switch(
                        value: _isAnonymousMode,
                        onChanged: (value) {
                          setState(() {
                            _isAnonymousMode = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              
              // Liste des questions
              Expanded(
                child: _buildQuestionsList(),
              ),
              
              // Zone de saisie pour les participants
              if (!widget.isAdmin)
                _buildInputArea(),
            ],
          ),
    );
  }

  Widget _buildQuestionsList() {
    if (_questions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.question_answer,
                size: 64,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'Aucune question posée',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.isAdmin
                  ? 'Les questions des participants apparaîtront ici'
                  : 'Soyez le premier à poser une question !',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _questions.length,
      itemBuilder: (context, index) => _buildQuestionCard(_questions[index]),
    );
  }

  Widget _buildQuestionCard(QuestionChat question) {
    final theme = Theme.of(context);
    final hasVoted = _participant != null && 
                    question.votantsIds.contains(_participant!.id);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header avec pseudo et timestamp
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: question.estAnonyme
                    ? Colors.grey.withValues(alpha: 0.3)
                    : theme.colorScheme.primary.withValues(alpha: 0.2),
                  child: Icon(
                    question.estAnonyme ? Icons.help_outline : Icons.person,
                    size: 16,
                    color: question.estAnonyme
                      ? Colors.grey[600]
                      : theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  question.pseudoParticipant,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatTimestamp(question.dateCreation),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const Spacer(),
                
                // Indicateurs de statut
                if (question.estEpinglee)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Épinglé',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.orange[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                
                if (question.estRepondue)
                  Container(
                    margin: const EdgeInsets.only(left: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Répondue',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.green[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Contenu de la question
            Text(
              question.contenu,
              style: theme.textTheme.bodyMedium,
            ),
            
            const SizedBox(height: 12),
            
            // Actions
            Row(
              children: [
                // Vote (pour les participants)
                if (!widget.isAdmin)
                  TextButton.icon(
                    onPressed: () => _voteQuestion(question),
                    icon: Icon(
                      hasVoted ? Icons.thumb_up : Icons.thumb_up_outlined,
                      size: 16,
                      color: hasVoted ? theme.colorScheme.primary : null,
                    ),
                    label: Text(
                      '${question.votes}',
                      style: TextStyle(
                        color: hasVoted ? theme.colorScheme.primary : null,
                      ),
                    ),
                  ),
                
                if (!widget.isAdmin)
                  const Spacer(),
                
                // Actions admin
                if (widget.isAdmin) ...[
                  Text(
                    '${question.votes} votes',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const Spacer(),
                  
                  IconButton(
                    onPressed: () => _togglePin(question),
                    icon: Icon(
                      question.estEpinglee ? Icons.push_pin : Icons.push_pin_outlined,
                      size: 20,
                    ),
                    tooltip: question.estEpinglee ? 'Désépingler' : 'Épingler',
                  ),
                  
                  IconButton(
                    onPressed: () => _toggleAnswered(question),
                    icon: Icon(
                      question.estRepondue ? Icons.check_circle : Icons.check_circle_outline,
                      size: 20,
                    ),
                    tooltip: question.estRepondue 
                      ? 'Marquer comme non répondue' 
                      : 'Marquer comme répondue',
                  ),
                  
                  IconButton(
                    onPressed: () => _hideQuestion(question),
                    icon: const Icon(Icons.visibility_off, size: 20),
                    tooltip: 'Masquer',
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              maxLines: null,
              decoration: InputDecoration(
                hintText: 'Posez votre question...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              onSubmitted: (_) => _sendQuestion(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _sendQuestion,
            icon: Icon(
              Icons.send,
              color: theme.colorScheme.primary,
            ),
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'À l\'instant';
    } else if (difference.inHours < 1) {
      return 'Il y a ${difference.inMinutes}m';
    } else if (difference.inDays < 1) {
      return 'Il y a ${difference.inHours}h';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}