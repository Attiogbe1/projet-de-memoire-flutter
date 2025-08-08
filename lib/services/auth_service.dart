import 'package:uuid/uuid.dart';
import 'package:eventflow/models/models.dart';
import 'package:eventflow/services/storage_service.dart';

class AuthService {
  static const Uuid _uuid = Uuid();

  // Inscription d'un organisateur
  static Future<User?> registerOrganizer(String email, String password, String nom) async {
    // Vérifier si l'utilisateur existe déjà
    final existingUsers = await StorageService.getUsers();
    final userExists = existingUsers.any((user) => user.email == email);
    
    if (userExists) {
      return null; // Utilisateur déjà existant
    }

    // Créer le nouvel utilisateur
    final user = User(
      id: _uuid.v4(),
      email: email,
      nom: nom,
      role: Role.admin,
      dateCreation: DateTime.now(),
    );

    await StorageService.saveUser(user);
    await StorageService.setCurrentUser(user);
    
    return user;
  }

  // Connexion d'un organisateur
  static Future<User?> loginOrganizer(String email, String password) async {
    final users = await StorageService.getUsers();
    
    try {
      final user = users.firstWhere(
        (user) => user.email == email && user.role == Role.admin,
      );
      
      // Dans une vraie app, on vérifierait le mot de passe hashé
      // Ici on simule juste la connexion
      await StorageService.setCurrentUser(user);
      return user;
    } catch (e) {
      return null; // Utilisateur non trouvé
    }
  }

  // Connexion rapide d'un participant via code
  static Future<Participant?> joinEventAsParticipant(String eventCode, String pseudo) async {
    // Vérifier si l'événement existe
    final event = await StorageService.getEventByCode(eventCode);
    if (event == null) {
      return null;
    }

    // Vérifier si le participant existe déjà pour cet événement
    final existingParticipants = await StorageService.getParticipantsByEventId(event.id);
    final existingParticipant = existingParticipants.where(
      (p) => p.pseudo.toLowerCase() == pseudo.toLowerCase(),
    ).firstOrNull;

    if (existingParticipant != null) {
      // Participant existant, le reconnecter
      await StorageService.setCurrentParticipant(existingParticipant);
      return existingParticipant;
    }

    // Créer un nouveau participant
    final participant = Participant(
      id: _uuid.v4(),
      pseudo: pseudo,
      eventId: event.id,
      reponses: [],
      dateJoin: DateTime.now(),
    );

    await StorageService.saveParticipant(participant);
    await StorageService.setCurrentParticipant(participant);

    // Ajouter le participant à l'événement
    final updatedEvent = Event(
      id: event.id,
      titre: event.titre,
      description: event.description,
      dateDebut: event.dateDebut,
      dateFin: event.dateFin,
      codeAcces: event.codeAcces,
      organisateurId: event.organisateurId,
      modulesIds: event.modulesIds,
      participantsIds: [...event.participantsIds, participant.id],
      dateCreation: event.dateCreation,
    );
    await StorageService.saveEvent(updatedEvent);

    return participant;
  }

  // Obtenir l'utilisateur actuel
  static Future<User?> getCurrentUser() async {
    return await StorageService.getCurrentUser();
  }

  // Obtenir le participant actuel
  static Future<Participant?> getCurrentParticipant() async {
    return await StorageService.getCurrentParticipant();
  }

  // Déconnexion
  static Future<void> logout() async {
    await StorageService.clearCurrentUser();
    await StorageService.clearCurrentParticipant();
  }

  // Déconnexion participant
  static Future<void> logoutParticipant() async {
    await StorageService.clearCurrentParticipant();
  }

  // Vérifier si un utilisateur est connecté
  static Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }

  // Vérifier si un participant est connecté
  static Future<bool> isParticipantLoggedIn() async {
    final participant = await getCurrentParticipant();
    return participant != null;
  }

  // Générer un code d'accès unique pour un événement
  static String generateEventCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    var result = '';
    
    for (int i = 0; i < 6; i++) {
      result += chars[(random + i) % chars.length];
    }
    
    return result;
  }

  // Valider un code d'événement
  static Future<bool> isEventCodeValid(String code) async {
    final event = await StorageService.getEventByCode(code);
    return event != null;
  }

  // Obtenir l'événement par code
  static Future<Event?> getEventByCode(String code) async {
    return await StorageService.getEventByCode(code);
  }
}