-- Script de correction pour les politiques RLS Supabase
-- Exécutez ce script dans l'éditeur SQL de Supabase

-- 1. Supprimer les politiques existantes
DROP POLICY IF EXISTS "Users can view own profile" ON users;
DROP POLICY IF EXISTS "Users can update own profile" ON users;
DROP POLICY IF EXISTS "Users can insert own profile" ON users;

-- 2. Recréer les politiques avec les bonnes permissions
-- Politique pour permettre la lecture de son propre profil
CREATE POLICY "Users can view own profile" ON users
  FOR SELECT USING (auth.uid() = id);

-- Politique pour permettre la mise à jour de son propre profil
CREATE POLICY "Users can update own profile" ON users
  FOR UPDATE USING (auth.uid() = id);

-- Politique pour permettre l'insertion de son propre profil
CREATE POLICY "Users can insert own profile" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);

-- 3. Donner les permissions nécessaires à la fonction handle_new_user
GRANT INSERT ON users TO postgres;
GRANT USAGE ON SCHEMA public TO postgres;

-- 4. Vérifier que RLS est activé
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;
