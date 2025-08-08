import 'dart:convert';

// Énumération pour les types de réponses
enum TypeReponse {
  choixUnique,
  choixMultiple,
  echelle,
  texteLibre
}

// Énumération pour les types de modules
enum TypeModule {
  poll,
  quiz,
  chat
}

// Énumération pour les types de modules (nouvelle version)
enum ModuleType {
  sondage,
  quiz,
  qa,
  chat
}

// Énumération pour les rôles utilisateur
enum Role {
  admin,
  participant
}

extension RoleExtension on Role {
  String get displayName {
    switch (this) {
      case Role.admin:
        return 'Organisateur';
      case Role.participant:
        return 'Participant';
    }
  }
}

// Modèle User
class User {
  final String id;
  final String email;
  final String nom;
  final Role role;
  final DateTime dateCreation;

  User({
    required this.id,
    required this.email,
    required this.nom,
    required this.role,
    required this.dateCreation,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'nom': nom,
    'role': role.name,
    'dateCreation': dateCreation.millisecondsSinceEpoch,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    email: json['email'],
    nom: json['nom'],
    role: Role.values.firstWhere((r) => r.name == json['role']),
    dateCreation: DateTime.fromMillisecondsSinceEpoch(json['dateCreation']),
  );
}

// Modèle Event
class Event {
  final String id;
  final String titre;
  final String description;
  final DateTime dateDebut;
  final DateTime dateFin;
  final String codeAcces;
  final String organisateurId;
  final List<String> modulesIds;
  final List<String> participantsIds;
  final DateTime dateCreation;

  Event({
    required this.id,
    required this.titre,
    required this.description,
    required this.dateDebut,
    required this.dateFin,
    required this.codeAcces,
    required this.organisateurId,
    required this.modulesIds,
    required this.participantsIds,
    required this.dateCreation,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'titre': titre,
    'description': description,
    'dateDebut': dateDebut.millisecondsSinceEpoch,
    'dateFin': dateFin.millisecondsSinceEpoch,
    'codeAcces': codeAcces,
    'organisateurId': organisateurId,
    'modulesIds': modulesIds,
    'participantsIds': participantsIds,
    'dateCreation': dateCreation.millisecondsSinceEpoch,
  };

  factory Event.fromJson(Map<String, dynamic> json) => Event(
    id: json['id'],
    titre: json['titre'],
    description: json['description'],
    dateDebut: DateTime.fromMillisecondsSinceEpoch(json['dateDebut']),
    dateFin: DateTime.fromMillisecondsSinceEpoch(json['dateFin']),
    codeAcces: json['codeAcces'],
    organisateurId: json['organisateurId'],
    modulesIds: List<String>.from(json['modulesIds']),
    participantsIds: List<String>.from(json['participantsIds']),
    dateCreation: DateTime.fromMillisecondsSinceEpoch(json['dateCreation']),
  );
}

// Modèle Question
class Question {
  final String id;
  final String intitule;
  final String categorie;
  final TypeReponse typeReponse;
  final List<String> propositions;
  final List<int> bonnesReponses; // Index des bonnes réponses pour les quiz
  final int? valeurMin; // Pour les échelles
  final int? valeurMax; // Pour les échelles
  final String? libellePouDebut; // Pour les échelles
  final String? libellePourFin; // Pour les échelles

  Question({
    required this.id,
    required this.intitule,
    required this.categorie,
    required this.typeReponse,
    required this.propositions,
    required this.bonnesReponses,
    this.valeurMin,
    this.valeurMax,
    this.libellePouDebut,
    this.libellePourFin,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'intitule': intitule,
    'categorie': categorie,
    'typeReponse': typeReponse.name,
    'propositions': propositions,
    'bonnesReponses': bonnesReponses,
    'valeurMin': valeurMin,
    'valeurMax': valeurMax,
    'libellePouDebut': libellePouDebut,
    'libellePourFin': libellePourFin,
  };

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    id: json['id'],
    intitule: json['intitule'],
    categorie: json['categorie'],
    typeReponse: TypeReponse.values.firstWhere((t) => t.name == json['typeReponse']),
    propositions: List<String>.from(json['propositions']),
    bonnesReponses: List<int>.from(json['bonnesReponses']),
    valeurMin: json['valeurMin'],
    valeurMax: json['valeurMax'],
    libellePouDebut: json['libellePouDebut'],
    libellePourFin: json['libellePourFin'],
  );
}

// Modèle Module
class Module {
  final String id;
  final String titre;
  final TypeModule type;
  final List<Question> questions;
  final String eventId;
  final DateTime dateCreation;
  final bool estActif;

  Module({
    required this.id,
    required this.titre,
    required this.type,
    required this.questions,
    required this.eventId,
    required this.dateCreation,
    required this.estActif,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'titre': titre,
    'type': type.name,
    'questions': questions.map((q) => q.toJson()).toList(),
    'eventId': eventId,
    'dateCreation': dateCreation.millisecondsSinceEpoch,
    'estActif': estActif,
  };

  factory Module.fromJson(Map<String, dynamic> json) => Module(
    id: json['id'],
    titre: json['titre'],
    type: TypeModule.values.firstWhere((t) => t.name == json['type']),
    questions: (json['questions'] as List).map((q) => Question.fromJson(q)).toList(),
    eventId: json['eventId'],
    dateCreation: DateTime.fromMillisecondsSinceEpoch(json['dateCreation']),
    estActif: json['estActif'],
  );
}

// Modèle Réponse
class Reponse {
  final String id;
  final String questionId;
  final String participantId;
  final dynamic valeur; // Peut être String, List<String>, int selon le type
  final DateTime dateReponse;

  Reponse({
    required this.id,
    required this.questionId,
    required this.participantId,
    required this.valeur,
    required this.dateReponse,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'questionId': questionId,
    'participantId': participantId,
    'valeur': valeur,
    'dateReponse': dateReponse.millisecondsSinceEpoch,
  };

  factory Reponse.fromJson(Map<String, dynamic> json) => Reponse(
    id: json['id'],
    questionId: json['questionId'],
    participantId: json['participantId'],
    valeur: json['valeur'],
    dateReponse: DateTime.fromMillisecondsSinceEpoch(json['dateReponse']),
  );
}

// Modèle Participant
class Participant {
  final String id;
  final String pseudo;
  final String eventId;
  final List<Reponse> reponses;
  final DateTime dateJoin;

  Participant({
    required this.id,
    required this.pseudo,
    required this.eventId,
    required this.reponses,
    required this.dateJoin,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'pseudo': pseudo,
    'eventId': eventId,
    'reponses': reponses.map((r) => r.toJson()).toList(),
    'dateJoin': dateJoin.millisecondsSinceEpoch,
  };

  factory Participant.fromJson(Map<String, dynamic> json) => Participant(
    id: json['id'],
    pseudo: json['pseudo'],
    eventId: json['eventId'],
    reponses: (json['reponses'] as List).map((r) => Reponse.fromJson(r)).toList(),
    dateJoin: DateTime.fromMillisecondsSinceEpoch(json['dateJoin']),
  );
}

// Modèle Question Chat
class QuestionChat {
  final String id;
  final String contenu;
  final String participantId;
  final String pseudoParticipant;
  final String eventId;
  final DateTime dateCreation;
  final bool estEpinglee;
  final bool estRepondue;
  final bool estMasquee;
  final bool estAnonyme;
  final int votes;
  final List<String> votantsIds;

  QuestionChat({
    required this.id,
    required this.contenu,
    required this.participantId,
    required this.pseudoParticipant,
    required this.eventId,
    required this.dateCreation,
    this.estEpinglee = false,
    this.estRepondue = false,
    this.estMasquee = false,
    this.estAnonyme = false,
    this.votes = 0,
    required this.votantsIds,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'contenu': contenu,
    'participantId': participantId,
    'pseudoParticipant': pseudoParticipant,
    'eventId': eventId,
    'dateCreation': dateCreation.millisecondsSinceEpoch,
    'estEpinglee': estEpinglee,
    'estRepondue': estRepondue,
    'estMasquee': estMasquee,
    'estAnonyme': estAnonyme,
    'votes': votes,
    'votantsIds': votantsIds,
  };

  factory QuestionChat.fromJson(Map<String, dynamic> json) => QuestionChat(
    id: json['id'],
    contenu: json['contenu'],
    participantId: json['participantId'],
    pseudoParticipant: json['pseudoParticipant'],
    eventId: json['eventId'],
    dateCreation: DateTime.fromMillisecondsSinceEpoch(json['dateCreation']),
    estEpinglee: json['estEpinglee'] ?? false,
    estRepondue: json['estRepondue'] ?? false,
    estMasquee: json['estMasquee'] ?? false,
    estAnonyme: json['estAnonyme'] ?? false,
    votes: json['votes'] ?? 0,
    votantsIds: List<String>.from(json['votantsIds'] ?? []),
  );
}

// Modèle SimpleModule (version simplifiée pour les nouveaux écrans)
class SimpleModule {
  final String id;
  final String titre;
  final ModuleType type;
  final DateTime dateCreation;
  final bool isActive;
  final String question;
  final List<String> options;
  final List<String> reponsesIds;

  SimpleModule({
    required this.id,
    required this.titre,
    required this.type,
    required this.dateCreation,
    required this.isActive,
    required this.question,
    this.options = const [],
    this.reponsesIds = const [],
  });

  SimpleModule copyWith({
    String? id,
    String? titre,
    ModuleType? type,
    DateTime? dateCreation,
    bool? isActive,
    String? question,
    List<String>? options,
    List<String>? reponsesIds,
  }) {
    return SimpleModule(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      type: type ?? this.type,
      dateCreation: dateCreation ?? this.dateCreation,
      isActive: isActive ?? this.isActive,
      question: question ?? this.question,
      options: options ?? this.options,
      reponsesIds: reponsesIds ?? this.reponsesIds,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'titre': titre,
    'type': type.name,
    'dateCreation': dateCreation.millisecondsSinceEpoch,
    'isActive': isActive,
    'question': question,
    'options': options,
    'reponsesIds': reponsesIds,
  };

  factory SimpleModule.fromJson(Map<String, dynamic> json) => SimpleModule(
    id: json['id'],
    titre: json['titre'],
    type: ModuleType.values.firstWhere((t) => t.name == json['type']),
    dateCreation: DateTime.fromMillisecondsSinceEpoch(json['dateCreation']),
    isActive: json['isActive'] ?? true,
    question: json['question'],
    options: List<String>.from(json['options'] ?? []),
    reponsesIds: List<String>.from(json['reponsesIds'] ?? []),
  );
}