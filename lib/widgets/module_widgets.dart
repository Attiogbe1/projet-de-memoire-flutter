import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:eventflow/models/models.dart';
import 'package:eventflow/services/storage_service.dart';

class ModuleCreatorDialog extends StatefulWidget {
  final String eventId;
  
  const ModuleCreatorDialog({super.key, required this.eventId});

  @override
  State<ModuleCreatorDialog> createState() => _ModuleCreatorDialogState();
}

class _ModuleCreatorDialogState extends State<ModuleCreatorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titreController = TextEditingController();
  
  TypeModule _selectedType = TypeModule.poll;
  final List<QuestionData> _questions = [];

  @override
  void initState() {
    super.initState();
    _addNewQuestion();
  }

  @override
  void dispose() {
    _titreController.dispose();
    for (var question in _questions) {
      question.dispose();
    }
    super.dispose();
  }

  void _addNewQuestion() {
    setState(() {
      _questions.add(QuestionData());
    });
  }

  void _removeQuestion(int index) {
    setState(() {
      _questions[index].dispose();
      _questions.removeAt(index);
    });
  }

  Future<void> _saveModule() async {
    if (!_formKey.currentState!.validate() || 
        (_selectedType != TypeModule.chat && _questions.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir tous les champs requis'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final questions = _selectedType == TypeModule.chat 
      ? <Question>[] 
      : _questions.map((questionData) {
          final uuid = const Uuid();
          return Question(
            id: uuid.v4(),
            intitule: questionData.intituleController.text.trim(),
            categorie: questionData.categorieController.text.trim(),
            typeReponse: questionData.typeReponse,
            propositions: questionData.typeReponse == TypeReponse.choixUnique || 
                         questionData.typeReponse == TypeReponse.choixMultiple
              ? questionData.propositions.map((p) => p.text.trim()).toList()
              : [],
            bonnesReponses: _selectedType == TypeModule.quiz
              ? questionData.bonnesReponses
              : [],
            valeurMin: questionData.typeReponse == TypeReponse.echelle 
              ? questionData.valeurMin : null,
            valeurMax: questionData.typeReponse == TypeReponse.echelle 
              ? questionData.valeurMax : null,
            libellePouDebut: questionData.typeReponse == TypeReponse.echelle 
              ? questionData.libelleDebutController.text.trim() : null,
            libellePourFin: questionData.typeReponse == TypeReponse.echelle 
              ? questionData.libelleFinController.text.trim() : null,
          );
        }).toList();

    final module = Module(
      id: const Uuid().v4(),
      titre: _titreController.text.trim(),
      type: _selectedType,
      questions: questions,
      eventId: widget.eventId,
      dateCreation: DateTime.now(),
      estActif: true,
    );

    await StorageService.saveModule(module);
    
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.95,
        height: MediaQuery.of(context).size.height * 0.85,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                Text(
                  'Créer un module',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            
            // Contenu scrollable
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Titre du module
                      TextFormField(
                        controller: _titreController,
                        decoration: const InputDecoration(
                          labelText: 'Titre du module *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Veuillez entrer un titre';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Type de module
                      Text(
                        'Type de module',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<TypeModule>(
                              title: const Text('Sondage'),
                              value: TypeModule.poll,
                              groupValue: _selectedType,
                              onChanged: (value) {
                                setState(() {
                                  _selectedType = value!;
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<TypeModule>(
                              title: const Text('Quiz'),
                              value: TypeModule.quiz,
                              groupValue: _selectedType,
                              onChanged: (value) {
                                setState(() {
                                  _selectedType = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      RadioListTile<TypeModule>(
                        title: const Text('Chat Q&R'),
                        subtitle: const Text('Les participants peuvent poser des questions'),
                        value: TypeModule.chat,
                        groupValue: _selectedType,
                        onChanged: (value) {
                          setState(() {
                            _selectedType = value!;
                          });
                        },
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Questions (sauf pour le chat)
                      if (_selectedType != TypeModule.chat) ...[
                        Row(
                          children: [
                            Text(
                              'Questions (${_questions.length})',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: _addNewQuestion,
                              icon: const Icon(Icons.add),
                              label: const Text('Ajouter'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        
                        // Liste des questions
                        ...(_questions.asMap().entries.map((entry) {
                          final index = entry.key;
                          final question = entry.value;
                          return _buildQuestionCard(index, question);
                        })),
                      ] else ...[
                        // Information pour le module chat
                        Card(
                          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.chat,
                                  color: theme.colorScheme.primary,
                                  size: 40,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Module Chat Q&R',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Les participants pourront poser des questions en temps réel. Vous pourrez les modérer, les épingler et les marquer comme répondues.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            
            // Actions
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveModule,
                    child: const Text('Créer le module'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(int index, QuestionData question) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header de la question
            Row(
              children: [
                Text(
                  'Question ${index + 1}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (_questions.length > 1)
                  IconButton(
                    onPressed: () => _removeQuestion(index),
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Intitulé
            TextFormField(
              controller: question.intituleController,
              decoration: const InputDecoration(
                labelText: 'Intitulé de la question *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'Veuillez entrer l\'intitulé';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            
            // Catégorie
            TextFormField(
              controller: question.categorieController,
              decoration: const InputDecoration(
                labelText: 'Catégorie',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            
            // Type de réponse
            DropdownButtonFormField<TypeReponse>(
              value: question.typeReponse,
              decoration: const InputDecoration(
                labelText: 'Type de réponse',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: TypeReponse.choixUnique,
                  child: Text('Choix unique'),
                ),
                DropdownMenuItem(
                  value: TypeReponse.choixMultiple,
                  child: Text('Choix multiple'),
                ),
                DropdownMenuItem(
                  value: TypeReponse.echelle,
                  child: Text('Échelle'),
                ),
                DropdownMenuItem(
                  value: TypeReponse.texteLibre,
                  child: Text('Texte libre'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  question.typeReponse = value!;
                });
              },
            ),
            const SizedBox(height: 12),
            
            // Options spécifiques au type
            _buildTypeSpecificOptions(question),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSpecificOptions(QuestionData question) {
    switch (question.typeReponse) {
      case TypeReponse.choixUnique:
      case TypeReponse.choixMultiple:
        return _buildChoiceOptions(question);
      case TypeReponse.echelle:
        return _buildScaleOptions(question);
      case TypeReponse.texteLibre:
        return const Text('Les participants répondront par texte libre.');
    }
  }

  Widget _buildChoiceOptions(QuestionData question) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Options de réponse:',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        
        // Options existantes
        ...question.propositions.asMap().entries.map((entry) {
          final index = entry.key;
          final controller = entry.value;
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                // Checkbox pour quiz (bonnes réponses)
                if (_selectedType == TypeModule.quiz)
                  Checkbox(
                    value: question.bonnesReponses.contains(index),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          if (question.typeReponse == TypeReponse.choixUnique) {
                            question.bonnesReponses.clear();
                          }
                          question.bonnesReponses.add(index);
                        } else {
                          question.bonnesReponses.remove(index);
                        }
                      });
                    },
                  ),
                
                // Champ texte pour l'option
                Expanded(
                  child: TextFormField(
                    controller: controller,
                    decoration: InputDecoration(
                      labelText: 'Option ${index + 1}',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Option requise';
                      }
                      return null;
                    },
                  ),
                ),
                
                // Bouton supprimer
                if (question.propositions.length > 2)
                  IconButton(
                    onPressed: () {
                      setState(() {
                        question.propositions.removeAt(index);
                        question.bonnesReponses.removeWhere((i) => i == index);
                        // Réajuster les indices des bonnes réponses
                        question.bonnesReponses = question.bonnesReponses
                            .map((i) => i > index ? i - 1 : i)
                            .toList();
                      });
                    },
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
              ],
            ),
          );
        }),
        
        // Bouton ajouter option
        TextButton.icon(
          onPressed: () {
            setState(() {
              question.propositions.add(TextEditingController());
            });
          },
          icon: const Icon(Icons.add),
          label: const Text('Ajouter une option'),
        ),
      ],
    );
  }

  Widget _buildScaleOptions(QuestionData question) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: question.valeurMin?.toString() ?? '1',
                decoration: const InputDecoration(
                  labelText: 'Valeur min',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  question.valeurMin = int.tryParse(value) ?? 1;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                initialValue: question.valeurMax?.toString() ?? '5',
                decoration: const InputDecoration(
                  labelText: 'Valeur max',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  question.valeurMax = int.tryParse(value) ?? 5;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: question.libelleDebutController,
                decoration: const InputDecoration(
                  labelText: 'Libellé début (optionnel)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: question.libelleFinController,
                decoration: const InputDecoration(
                  labelText: 'Libellé fin (optionnel)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Classe pour gérer les données d'une question en cours de création
class QuestionData {
  final TextEditingController intituleController = TextEditingController();
  final TextEditingController categorieController = TextEditingController();
  final TextEditingController libelleDebutController = TextEditingController();
  final TextEditingController libelleFinController = TextEditingController();
  
  TypeReponse typeReponse = TypeReponse.choixUnique;
  List<TextEditingController> propositions = [
    TextEditingController(),
    TextEditingController(),
  ];
  List<int> bonnesReponses = [];
  int? valeurMin = 1;
  int? valeurMax = 5;

  void dispose() {
    intituleController.dispose();
    categorieController.dispose();
    libelleDebutController.dispose();
    libelleFinController.dispose();
    for (var controller in propositions) {
      controller.dispose();
    }
  }
}