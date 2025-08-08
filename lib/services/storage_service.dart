import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eventflow/models/models.dart';

class StorageService {
  static const String _usersKey = 'users';
  static const String _eventsKey = 'events';
  static const String _modulesKey = 'modules';
  static const String _participantsKey = 'participants';
  static const String _questionsChatKey = 'questions_chat';
  static const String _currentUserKey = 'current_user';
  static const String _currentParticipantKey = 'current_participant';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Gestion des utilisateurs
  static Future<List<User>> getUsers() async {
    await init();
    final usersJson = _prefs?.getString(_usersKey) ?? '[]';
    final usersData = jsonDecode(usersJson) as List;
    return usersData.map((data) => User.fromJson(data)).toList();
  }

  static Future<void> saveUser(User user) async {
    await init();
    final users = await getUsers();
    final index = users.indexWhere((u) => u.id == user.id);
    if (index >= 0) {
      users[index] = user;
    } else {
      users.add(user);
    }
    final usersJson = jsonEncode(users.map((u) => u.toJson()).toList());
    await _prefs?.setString(_usersKey, usersJson);
  }

  static Future<User?> getCurrentUser() async {
    await init();
    final userJson = _prefs?.getString(_currentUserKey);
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  static Future<void> setCurrentUser(User user) async {
    await init();
    await _prefs?.setString(_currentUserKey, jsonEncode(user.toJson()));
  }

  static Future<void> clearCurrentUser() async {
    await init();
    await _prefs?.remove(_currentUserKey);
  }

  // Gestion des événements
  static Future<List<Event>> getEvents() async {
    await init();
    final eventsJson = _prefs?.getString(_eventsKey) ?? '[]';
    final eventsData = jsonDecode(eventsJson) as List;
    return eventsData.map((data) => Event.fromJson(data)).toList();
  }

  static Future<void> saveEvent(Event event) async {
    await init();
    final events = await getEvents();
    final index = events.indexWhere((e) => e.id == event.id);
    if (index >= 0) {
      events[index] = event;
    } else {
      events.add(event);
    }
    final eventsJson = jsonEncode(events.map((e) => e.toJson()).toList());
    await _prefs?.setString(_eventsKey, eventsJson);
  }

  static Future<Event?> getEventByCode(String code) async {
    final events = await getEvents();
    try {
      return events.firstWhere((e) => e.codeAcces == code);
    } catch (e) {
      return null;
    }
  }

  static Future<void> deleteEvent(String eventId) async {
    await init();
    final events = await getEvents();
    events.removeWhere((e) => e.id == eventId);
    final eventsJson = jsonEncode(events.map((e) => e.toJson()).toList());
    await _prefs?.setString(_eventsKey, eventsJson);

    // Nettoyer aussi les modules associés
    final modules = await getModules();
    modules.removeWhere((m) => m.eventId == eventId);
    await _saveModules(modules);

    // Nettoyer les participants
    final participants = await getParticipants();
    participants.removeWhere((p) => p.eventId == eventId);
    await _saveParticipants(participants);

    // Nettoyer les questions chat
    final questionsChat = await getQuestionsChat();
    questionsChat.removeWhere((q) => q.eventId == eventId);
    await _saveQuestionsChat(questionsChat);
  }

  // Gestion des modules
  static Future<List<Module>> getModules() async {
    await init();
    final modulesJson = _prefs?.getString(_modulesKey) ?? '[]';
    final modulesData = jsonDecode(modulesJson) as List;
    return modulesData.map((data) => Module.fromJson(data)).toList();
  }

  static Future<void> saveModule(Module module) async {
    await init();
    final modules = await getModules();
    final index = modules.indexWhere((m) => m.id == module.id);
    if (index >= 0) {
      modules[index] = module;
    } else {
      modules.add(module);
    }
    await _saveModules(modules);
  }

  static Future<void> _saveModules(List<Module> modules) async {
    final modulesJson = jsonEncode(modules.map((m) => m.toJson()).toList());
    await _prefs?.setString(_modulesKey, modulesJson);
  }

  static Future<List<Module>> getModulesByEventId(String eventId) async {
    final modules = await getModules();
    return modules.where((m) => m.eventId == eventId).toList();
  }

  static Future<void> deleteModule(String moduleId) async {
    await init();
    final modules = await getModules();
    modules.removeWhere((m) => m.id == moduleId);
    await _saveModules(modules);
  }

  // Gestion des participants
  static Future<List<Participant>> getParticipants() async {
    await init();
    final participantsJson = _prefs?.getString(_participantsKey) ?? '[]';
    final participantsData = jsonDecode(participantsJson) as List;
    return participantsData.map((data) => Participant.fromJson(data)).toList();
  }

  static Future<void> saveParticipant(Participant participant) async {
    await init();
    final participants = await getParticipants();
    final index = participants.indexWhere((p) => p.id == participant.id);
    if (index >= 0) {
      participants[index] = participant;
    } else {
      participants.add(participant);
    }
    await _saveParticipants(participants);
  }

  static Future<void> _saveParticipants(List<Participant> participants) async {
    final participantsJson = jsonEncode(participants.map((p) => p.toJson()).toList());
    await _prefs?.setString(_participantsKey, participantsJson);
  }

  static Future<Participant?> getCurrentParticipant() async {
    await init();
    final participantJson = _prefs?.getString(_currentParticipantKey);
    if (participantJson != null) {
      return Participant.fromJson(jsonDecode(participantJson));
    }
    return null;
  }

  static Future<void> setCurrentParticipant(Participant participant) async {
    await init();
    await _prefs?.setString(_currentParticipantKey, jsonEncode(participant.toJson()));
  }

  static Future<void> clearCurrentParticipant() async {
    await init();
    await _prefs?.remove(_currentParticipantKey);
  }

  static Future<List<Participant>> getParticipantsByEventId(String eventId) async {
    final participants = await getParticipants();
    return participants.where((p) => p.eventId == eventId).toList();
  }

  // Gestion des questions chat
  static Future<List<QuestionChat>> getQuestionsChat() async {
    await init();
    final questionsChatJson = _prefs?.getString(_questionsChatKey) ?? '[]';
    final questionsChatData = jsonDecode(questionsChatJson) as List;
    return questionsChatData.map((data) => QuestionChat.fromJson(data)).toList();
  }

  static Future<void> saveQuestionChat(QuestionChat question) async {
    await init();
    final questions = await getQuestionsChat();
    final index = questions.indexWhere((q) => q.id == question.id);
    if (index >= 0) {
      questions[index] = question;
    } else {
      questions.add(question);
    }
    await _saveQuestionsChat(questions);
  }

  static Future<void> _saveQuestionsChat(List<QuestionChat> questions) async {
    final questionsChatJson = jsonEncode(questions.map((q) => q.toJson()).toList());
    await _prefs?.setString(_questionsChatKey, questionsChatJson);
  }

  static Future<List<QuestionChat>> getQuestionsChatByEventId(String eventId) async {
    final questions = await getQuestionsChat();
    return questions.where((q) => q.eventId == eventId && !q.estMasquee).toList()
      ..sort((a, b) => b.votes.compareTo(a.votes));
  }

  // Méthodes utilitaires
  static Future<void> clearAllData() async {
    await init();
    await _prefs?.clear();
  }

  // Générer des données d'exemple pour les tests
  static Future<void> generateSampleData() async {
    // Vérifier si des données existent déjà
    final existingUsers = await getUsers();
    if (existingUsers.isNotEmpty) return; // Ne pas régénérer si des données existent
    
    // Créer un utilisateur admin par défaut
    final adminUser = User(
      id: 'admin_1',
      email: 'admin@eventflow.com',
      nom: 'Organisateur Demo',
      role: Role.admin,
      dateCreation: DateTime.now().subtract(const Duration(days: 30)),
    );
    await saveUser(adminUser);

    // Créer plusieurs événements d'exemple
    final events = [
      Event(
        id: 'event_1',
        titre: 'Conférence Tech 2024',
        description: 'Découvrez les dernières innovations technologiques avec nos experts internationaux',
        dateDebut: DateTime.now().add(const Duration(days: 1)),
        dateFin: DateTime.now().add(const Duration(days: 1, hours: 4)),
        codeAcces: 'TECH2024',
        organisateurId: adminUser.id,
        modulesIds: [],
        participantsIds: [],
        dateCreation: DateTime.now().subtract(const Duration(days: 10)),
      ),
      Event(
        id: 'event_2',
        titre: 'Formation Flutter Avancée',
        description: 'Apprenez les techniques avancées de développement Flutter',
        dateDebut: DateTime.now().add(const Duration(days: 5)),
        dateFin: DateTime.now().add(const Duration(days: 5, hours: 6)),
        codeAcces: 'FLUTTER01',
        organisateurId: adminUser.id,
        modulesIds: [],
        participantsIds: [],
        dateCreation: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Event(
        id: 'event_3',
        titre: 'Webinaire UX/UI Design',
        description: 'Les meilleures pratiques en design d\'interface utilisateur',
        dateDebut: DateTime.now().subtract(const Duration(days: 2)),
        dateFin: DateTime.now().subtract(const Duration(days: 2, hours: -3)),
        codeAcces: 'DESIGN2024',
        organisateurId: adminUser.id,
        modulesIds: [],
        participantsIds: [],
        dateCreation: DateTime.now().subtract(const Duration(days: 15)),
      ),
    ];

    for (final event in events) {
      await saveEvent(event);
    }

    // Créer des modules d'exemple pour le premier événement
    final sampleModules = [
      Module(
        id: 'module_1',
        titre: 'Sondage - Vos attentes',
        type: TypeModule.poll,
        questions: [
          Question(
            id: 'question_1',
            intitule: 'Quel sujet vous intéresse le plus ?',
            categorie: 'Général',
            typeReponse: TypeReponse.choixUnique,
            propositions: ['IA et Machine Learning', 'Développement Mobile', 'Cloud Computing', 'Cybersécurité'],
            bonnesReponses: [],
          ),
        ],
        eventId: 'event_1',
        dateCreation: DateTime.now().subtract(const Duration(days: 8)),
        estActif: true,
      ),
      Module(
        id: 'module_2',
        titre: 'Quiz - Connaissances Flutter',
        type: TypeModule.quiz,
        questions: [
          Question(
            id: 'question_2',
            intitule: 'Quel langage est utilisé pour Flutter ?',
            categorie: 'Technique',
            typeReponse: TypeReponse.choixUnique,
            propositions: ['Java', 'Dart', 'Kotlin', 'Swift'],
            bonnesReponses: [1], // Dart
          ),
          Question(
            id: 'question_3',
            intitule: 'Flutter permet de créer des apps pour quelles plateformes ?',
            categorie: 'Technique',
            typeReponse: TypeReponse.choixMultiple,
            propositions: ['iOS', 'Android', 'Web', 'Desktop'],
            bonnesReponses: [0, 1, 2, 3], // Toutes
          ),
        ],
        eventId: 'event_1',
        dateCreation: DateTime.now().subtract(const Duration(days: 6)),
        estActif: true,
      ),
      Module(
        id: 'module_3',
        titre: 'Questions & Réponses',
        type: TypeModule.chat,
        questions: [],
        eventId: 'event_1',
        dateCreation: DateTime.now().subtract(const Duration(days: 4)),
        estActif: true,
      ),
    ];

    for (final module in sampleModules) {
      await saveModule(module);
    }

    // Créer quelques participants d'exemple
    final sampleParticipants = [
      Participant(
        id: 'participant_1',
        pseudo: 'Marie Dupont',
        eventId: 'event_1',
        reponses: [],
        dateJoin: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Participant(
        id: 'participant_2',
        pseudo: 'Jean Martin',
        eventId: 'event_1',
        reponses: [],
        dateJoin: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Participant(
        id: 'participant_3',
        pseudo: 'Sophie Bernard',
        eventId: 'event_1',
        reponses: [],
        dateJoin: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    ];

    for (final participant in sampleParticipants) {
      await saveParticipant(participant);
    }

    // Créer quelques questions dans le chat
    final sampleQuestions = [
      QuestionChat(
        id: 'chat_1',
        contenu: 'Quelle est la différence entre StatefulWidget et StatelessWidget ?',
        participantId: 'participant_1',
        pseudoParticipant: 'Marie Dupont',
        eventId: 'event_1',
        dateCreation: DateTime.now().subtract(const Duration(hours: 2)),
        votes: 3,
        votantsIds: ['participant_2', 'participant_3', 'participant_1'],
      ),
      QuestionChat(
        id: 'chat_2',
        contenu: 'Comment optimiser les performances d\'une app Flutter ?',
        participantId: 'participant_2',
        pseudoParticipant: 'Jean Martin',
        eventId: 'event_1',
        dateCreation: DateTime.now().subtract(const Duration(minutes: 45)),
        votes: 2,
        votantsIds: ['participant_1', 'participant_3'],
        estEpinglee: true,
      ),
      QuestionChat(
        id: 'chat_3',
        contenu: 'Avez-vous des recommandations pour les packages de state management ?',
        participantId: 'participant_3',
        pseudoParticipant: 'Sophie Bernard',
        eventId: 'event_1',
        dateCreation: DateTime.now().subtract(const Duration(minutes: 15)),
        votes: 1,
        votantsIds: ['participant_2'],
      ),
    ];

    for (final question in sampleQuestions) {
      await saveQuestionChat(question);
    }
  }
}