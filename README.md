# MOx2 (WYXO) - MVP Flutter

## 🎯 Concept

MOx2 (WYXO) est une application de **money motivation** qui transforme vos objectifs en engagements concrets.

### Principe

1. **Définis** un objectif clair (sport, lecture, méditation...)
2. **Mets de l'argent en jeu** (simulé dans ce MVP)
3. **Valide ou échoue** chaque jour
4. **Récupère ton argent** si tu tiens ton engagement
5. **Contribue à une association** si tu échoues - l'échec devient porteur de sens

> L'abandon a un coût. L'échec reste humain et responsable.

## 🚀 Features MVP

### ✅ Implémentées

- **Onboarding** - Introduction simple au concept
- **Création d'objectif** (2 étapes)
  - Définition (titre, fréquence, durée)
  - Enjeu (stake, pénalité, association)
- **Home "Aujourd'hui"** - Écran central avec objectifs actifs
- **Validation** - Actions "Fait" / "Raté" avec confirmation
- **Buddy Mode** - Validation par un buddy (local, sans backend)
- **Réconciliation automatique** - Détection et pénalité des jours manqués
- **Détails d'objectif** - Stats, calendrier, historique financier
- **Fin d'objectif** - Bilan final avec récupération stake ou attribution association

### 💰 Système financier (Simulé)

- **Stake deposit** - Montant mis en jeu au départ
- **Penalties** - Pénalités sur échecs/jours manqués
- **Refund** - Remboursement du stake si objectif complété
- **Ledger** - Historique de toutes les transactions

### 📊 Métriques

- **Streak** - Nombre de jours consécutifs réussis
- **Taux de réussite** - Pourcentage de succès
- **Solde protégé** - Argent encore en jeu
- **Total pénalités** - Montant attribué à l'association

## 🏗️ Architecture

### Stack Technique

- **Flutter** stable (null-safety)
- **Dart** récent
- **Riverpod** - State management
- **Hive** - Stockage local
- **Material 3** - Design system

### Structure

```
lib/
├── core/
│   ├── providers/       # Riverpod providers
│   ├── services/        # Business logic
│   ├── theme/           # Material 3 theme
│   └── utils/           # Hive init, seed data
├── data/
│   └── repositories/    # Data access layer
├── domain/
│   └── models/          # Data models (Hive)
└── features/
    ├── onboarding/
    ├── home/
    ├── goal/
    └── buddy/
```

### Modèles de données

- `UserProfile` - Utilisateur (id, name, role)
- `Goal` - Objectif (titre, fréquence, enjeu, etc.)
- `CheckIn` - Validation quotidienne (status: pending/success/failed/missed)
- `LedgerEntry` - Entrée financière (type: stake/penalty/refund/adjustment)

## 🧪 Tests

Tests unitaires sur la logique critique :

- Réconciliation des jours manqués
- Application des pénalités
- Calcul du streak
- Calcul du taux de réussite

```bash
flutter test
```

## 🎮 Demo Data

Pour tester l'app avec des données de démo :

Décommenter dans `main.dart` :

```dart
// In debug mode, seed demo data
// await SeedData.seed(
//   goalRepo: ref.read(goalRepositoryProvider),
//   checkInRepo: ref.read(checkInRepositoryProvider),
//   ledgerRepo: ref.read(ledgerRepositoryProvider),
// );
```

Ceci créera :
- Un objectif quotidien actif avec historique
- Un objectif hebdomadaire en mode buddy
- Un nouvel objectif du jour
- Un objectif complété avec succès

## 📱 Installation

### Prérequis

- Flutter SDK 3.0+
- Dart SDK

### Setup

```bash
# Clone le repo
git clone [repo-url]
cd AppMobileTEST

# Install dependencies
flutter pub get

# Run code generation (Hive adapters)
flutter pub run build_runner build

# Run the app
flutter run
```

## 🎯 Utilisation

1. **Premier lancement** - Écran d'onboarding
2. **Créer un objectif** - Flow en 2 étapes
3. **Home** - Liste des objectifs du jour
4. **Valider** - "Fait" ou "Raté" avec confirmation
5. **Détails** - Stats et historique d'un objectif
6. **Buddy** - Valider les check-ins en attente

## ⚠️ Limitations MVP

### Pas implémenté

- ❌ **Authentification** - Pas de login/register
- ❌ **Paiements réels** - Tout est simulé
- ❌ **Backend** - Stockage 100% local
- ❌ **Buddy réel** - Mode buddy local uniquement
- ❌ **Push notifications** - Pas de rappels
- ❌ **Partage** - Pas de social features
- ❌ **Analytics** - Pas de tracking
- ❌ **Onboarding avancé** - Version minimaliste

### Points d'amélioration

- Meilleure gestion des fuseaux horaires
- Internationalisation (i18n)
- Animations et transitions
- Accessibilité (a11y)
- Tests d'intégration et e2e
- CI/CD

## 🚀 Next Steps

### Phase 2 - Backend & Auth

- Authentification (Firebase Auth ou Supabase)
- Backend API (Node.js, Supabase, ou Firebase)
- Sync multi-device
- Buddy system réel avec invitations

### Phase 3 - Paiements

- Intégration Stripe
- Gestion des vraies transactions
- KYC / AML compliance
- Partenariat avec associations

### Phase 4 - Social & Gamification

- Profils publics
- Leaderboards
- Défis entre amis
- Badges et achievements

### Phase 5 - Advanced Features

- IA pour recommandations
- Coach virtuel
- Intégrations (Apple Health, Google Fit)
- Widgets natifs

## 📄 License

MIT

## 👤 Author

Senior Flutter Engineer - Product-minded MVP

---

**Note** : Ce projet est un MVP destiné à tester le concept. Il n'est pas production-ready et ne gère pas de vrais paiements.
