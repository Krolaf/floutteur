# Configuration Supabase pour Floutteur

Ce guide vous explique comment configurer Supabase pour votre application Floutteur.

## 1. Créer un projet Supabase

1. Allez sur [supabase.com](https://supabase.com)
2. Créez un compte ou connectez-vous
3. Cliquez sur "New Project"
4. Choisissez votre organisation
5. Donnez un nom à votre projet (ex: "floutteur")
6. Créez un mot de passe fort pour la base de données
7. Choisissez une région proche de vos utilisateurs
8. Cliquez sur "Create new project"

floutteurdb**


## 2. Configurer les variables d'environnement

1. Dans votre projet Supabase, allez dans **Settings** > **API**
2. Copiez l'**URL** et la **anon public** key
3. Ouvrez le fichier `lib/config/supabase_config.dart`
4. Remplacez les valeurs par défaut :

```dart
class SupabaseConfig {
  static const String supabaseUrl = 'VOTRE_URL_SUPABASE';
  static const String supabaseAnonKey = 'VOTRE_CLE_ANON_SUPABASE';
  
  // Tables
  static const String usersTable = 'users';
  static const String favoritesTable = 'favorites';
}
```

## 3. Configurer la base de données

1. Dans votre projet Supabase, allez dans **SQL Editor**
2. Copiez et exécutez le contenu du fichier `supabase_setup.sql`
3. Vérifiez que les tables `users` et `favorites` ont été créées dans **Table Editor**

## 4. Configurer l'authentification

1. Dans votre projet Supabase, allez dans **Authentication** > **Settings**
2. Dans **Site URL**, ajoutez : `http://localhost:3000` (pour le développement)
3. Dans **Redirect URLs**, ajoutez :
   - `http://localhost:3000`
   - `io.supabase.flutterquickstart://login-callback/` (pour mobile)
4. Activez **Email** dans **Auth Providers**

## 5. Installer les dépendances

Exécutez la commande suivante dans le terminal :

```bash
flutter pub get
```

## 6. Tester l'application

1. Lancez l'application : `flutter run`
2. Testez l'inscription d'un nouvel utilisateur
3. Testez la connexion
4. Testez l'ajout/suppression de favoris

## Structure de la base de données

### Table `users`
- `id` : UUID (clé primaire, référence auth.users)
- `email` : TEXT (email de l'utilisateur)
- `full_name` : TEXT (nom complet, optionnel)
- `avatar_url` : TEXT (URL de l'avatar, optionnel)
- `created_at` : TIMESTAMP (date de création)
- `updated_at` : TIMESTAMP (date de mise à jour)

### Table `favorites`
- `id` : UUID (clé primaire)
- `user_id` : UUID (référence users.id)
- `movie_id` : INTEGER (ID du film TMDB)
- `movie_title` : TEXT (titre du film)
- `movie_poster_path` : TEXT (chemin de l'affiche)
- `movie_backdrop_path` : TEXT (chemin de l'image de fond)
- `movie_vote_average` : DECIMAL (note moyenne)
- `movie_release_date` : TEXT (date de sortie)
- `created_at` : TIMESTAMP (date d'ajout aux favoris)

## Fonctionnalités implémentées

✅ **Authentification**
- Inscription avec email/mot de passe
- Connexion avec email/mot de passe
- Déconnexion
- Gestion de session persistante

✅ **Gestion des favoris**
- Ajouter un film aux favoris
- Retirer un film des favoris
- Voir la liste des favoris
- Vérifier si un film est en favori

✅ **Interface utilisateur**
- Écrans de connexion/inscription
- Boutons de favoris sur les cartes de films
- Gestion des états de chargement
- Messages d'erreur et de succès

## Dépannage

### Erreur de connexion à Supabase
- Vérifiez que l'URL et la clé sont correctes
- Vérifiez que votre projet Supabase est actif

### Erreur d'authentification
- Vérifiez que l'authentification par email est activée
- Vérifiez les URLs de redirection

### Erreur de base de données
- Vérifiez que les tables ont été créées
- Vérifiez que les politiques RLS sont correctes
- Vérifiez que l'utilisateur a les bonnes permissions

## Support

Pour toute question ou problème, consultez la [documentation Supabase](https://supabase.com/docs) ou créez une issue sur le repository du projet.
