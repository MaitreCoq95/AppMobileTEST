# Guide de Test - MOx2 MVP

## 🧪 Comment tester l'application

### Option 1 : Démarrage à partir de zéro

1. Lancer l'app
2. Voir l'écran d'onboarding
3. Cliquer sur "Créer mon premier objectif"
4. Suivre le flow de création en 2 étapes
5. Valider "Fait" ou "Raté" depuis l'écran Home

### Option 2 : Avec données de démo

Pour tester rapidement avec des données préchargées :

**Étape 1** - Modifier `lib/main.dart`

Décommenter ces lignes dans la méthode `_initializeApp()` :

```dart
// DEMO DATA - Uncomment to seed demo data
await SeedData.seed(
  goalRepo: ref.read(goalRepositoryProvider),
  checkInRepo: ref.read(checkInRepositoryProvider),
  ledgerRepo: ref.read(ledgerRepositoryProvider),
);
```

**Étape 2** - Relancer l'app

L'app sera préchargée avec :
- ✅ Un objectif quotidien actif avec 7 jours d'historique (sport)
- ⏳ Un objectif hebdomadaire en mode buddy (lecture)
- 🆕 Un nouvel objectif du jour (méditation)
- 🏆 Un objectif complété avec succès (eau)

## 📋 Scénarios de test

### Test 1 : Création d'objectif simple

1. Cliquer sur "Nouvel objectif"
2. Remplir le titre : "Méditer 10 minutes"
3. Choisir "Quotidien"
4. Choisir "30 jours"
5. Activer le stake : 50€
6. Choisir une association : "Enfance / Santé"
7. Validation : "Solo"
8. Créer l'objectif
9. **Résultat attendu** : Objectif créé, stake deposit dans le ledger

### Test 2 : Validation quotidienne

1. Depuis Home, voir un objectif actif
2. Cliquer sur "Fait"
3. **Résultat attendu** : CheckIn créé avec status "success"
4. Relancer l'app
5. **Résultat attendu** : L'objectif ne s'affiche plus dans "À valider"

### Test 3 : Échec avec pénalité

1. Depuis Home, cliquer sur "Raté"
2. Lire le message de confirmation avec montant et association
3. Confirmer
4. **Résultat attendu** :
   - CheckIn créé avec status "failed"
   - Ledger entry de type "penalty"
   - Montant attribué à l'association

### Test 4 : Réconciliation automatique

1. Créer un objectif avec date de début = 3 jours avant aujourd'hui
2. Activer pénalité : 5€
3. Créer l'objectif
4. Relancer l'app
5. **Résultat attendu** :
   - 3 CheckIns "missed" créés automatiquement
   - 3 pénalités de 5€ dans le ledger
   - Total pénalités = 15€

### Test 5 : Buddy Mode

1. Créer un objectif en mode "Buddy"
2. Cliquer "Fait" depuis Home
3. **Résultat attendu** : Status "En attente buddy"
4. Aller dans le menu Buddy (icône personne)
5. Voir le check-in en attente
6. Approuver
7. **Résultat attendu** : Status passe à "success"

**Alternative** :
- Refuser le check-in
- **Résultat attendu** : Status "failed" + pénalité si configurée

### Test 6 : Détails d'objectif

1. Depuis Home, cliquer sur une carte d'objectif
2. **Résultat attendu** :
   - Résumé avec stats (streak, taux réussite, solde, pénalités)
   - Calendrier avec historique
   - Ledger avec transactions

### Test 7 : Fin d'objectif réussie

1. Créer un objectif court (2-3 jours)
2. Valider tous les jours
3. Aller dans Détails > Menu > "Terminer l'objectif"
4. **Résultat attendu** :
   - Écran de bilan "Objectif réussi !"
   - Taux de réussite = 100%
   - Stake remboursé
   - Message positif

### Test 8 : Fin d'objectif avec échecs

1. Créer un objectif court avec stake et pénalité
2. Rater 1-2 jours
3. Terminer l'objectif
4. **Résultat attendu** :
   - Écran "Objectif terminé"
   - Taux de réussite < 100%
   - Pénalités affichées
   - Montant attribué à l'association
   - Message responsable et non-culpabilisant

### Test 9 : Objectif hebdomadaire

1. Créer objectif "Hebdomadaire"
2. Sélectionner : Lundi, Mercredi, Vendredi
3. **Résultat attendu** :
   - Ne s'affiche dans Home que ces jours-là
   - Réconciliation ne crée des missed que pour ces jours

### Test 10 : Persistance des données

1. Créer plusieurs objectifs
2. Valider quelques check-ins
3. Fermer complètement l'app
4. Relancer
5. **Résultat attendu** : Toutes les données sont conservées (Hive)

## 🐛 Points à vérifier

### Reconciliation
- [ ] Détecte les jours manqués au lancement
- [ ] Applique les pénalités correctement
- [ ] Ne crée pas de doublons
- [ ] Respecte la fréquence (daily vs weekly)

### Ledger
- [ ] Stake deposit créé à la création du goal
- [ ] Pénalités créées sur échec/missed
- [ ] Refund créé sur goal completed
- [ ] Calcul du solde protégé correct

### Metrics
- [ ] Streak calculé correctement
- [ ] Taux de réussite exact
- [ ] Break du streak sur échec

### UX
- [ ] Messages de confirmation clairs
- [ ] Montants et associations affichés
- [ ] Navigation fluide
- [ ] Pas de crash

## 📊 Résultats attendus des tests unitaires

```bash
flutter test
```

Tous les tests devraient passer :
- ✅ Reconciliation crée missed check-ins
- ✅ Reconciliation applique pénalités
- ✅ Pas de doublons sur reconciliation multiple
- ✅ Respect de la fréquence hebdomadaire
- ✅ Calcul du streak correct
- ✅ Break du streak sur échec
- ✅ Taux de réussite exact

## 🔧 Reset des données

Pour repartir de zéro :

**Android** :
```bash
flutter clean
flutter run
# Ou : Clear app data depuis les Settings Android
```

**iOS** :
```bash
flutter clean
flutter run
# Ou : Uninstall and reinstall
```

## 📝 Notes

- Toutes les transactions financières sont **simulées**
- Le mode buddy est **local** (pas de backend)
- Les dates sont basées sur **DateTime.now()** - tester à différents moments de la journée
- Le fuseau horaire est celui du device

## 🎯 Checklist complète avant release

- [ ] Onboarding s'affiche au premier lancement
- [ ] Création d'objectif fonctionne
- [ ] Home affiche les objectifs du jour
- [ ] Validation "Fait" fonctionne
- [ ] Validation "Raté" avec confirmation
- [ ] Réconciliation au lancement
- [ ] Pénalités appliquées correctement
- [ ] Buddy mode fonctionne
- [ ] Détails d'objectif complets
- [ ] Fin d'objectif avec bilan
- [ ] Persistance des données
- [ ] Tests unitaires passent
- [ ] Pas de crash
- [ ] README à jour
