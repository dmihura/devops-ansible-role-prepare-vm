# Role Prepare VM

![Licence Status](https://img.shields.io/badge/Licence-MIT-blue)
![Platform](https://img.shields.io/badge/Platform-Docker-blue)
![Language](https://img.shields.io/badge/Language-Python-green)

Rôle Ansible pour préparer le socle système de VMs AlmaLinux.

## Fonctionnalités

- ✅ Installation de packages système de base
- ✅ Génération et distribution de clés SSH entre VMs
- ✅ Configuration des sudoers avec contrôle NOPASSWD

## Prérequis

- Ansible 2.9+
- AlmaLinux 9.7+ uniquement
- Les utilisateurs dans `sudoers_users` doivent exister
- Accès root/sudo

## Installation

```bash
ansible-galaxy install dmihura.prepare_vm
```

## Configuration des credentials locaux

Pour utiliser ce rôle sur vos VMs, vous devez configurer vos credentials personnels :

- **Créer le fichier de credentials local** (non versionné) :

```bash
cp inventories/production/group_vars/local_credentials.yml.example inventories/production/group_vars/local_credentials.yml
```

- **Éditer le fichier avec vos credentials** :

```yaml
# inventories/production/group_vars/local_credentials.yml
ansible_user: votre_username
ansible_password: votre_password
```

⚠️ **Important** : Ce fichier est automatiquement ignoré par Git (`.gitignore`) et ne sera jamais versionné.

## Utilisation rapide

```yaml
- hosts: all
  become: true
  roles:
    - dmihura.prepare_vm
  vars:
    ssh_users:
      - user1
      - user2
    sudoers_users:
      - name: admin
        nopasswd: true
      - name: developer
        nopasswd: false
```

## Variables principales

| Variable | Description | Défaut |
|----------|-------------|--------|
| `ssh_users` | Liste des utilisateurs pour SSH sans mot de passe | `[]` |
| `sudoers_users` | Liste des utilisateurs sudoers | `[]` |
| `ssh_key_type` | Type de clé SSH | `ed25519` |
| `ssh_distribute_keys` | Distribuer les clés entre hôtes | `true` |

### Configuration SSH

Définit les utilisateurs pour lesquels générer des clés SSH et permettre la connexion entre VMs sans mot de passe :

```yaml
ssh_users:
  - user1
  - user2
  - serviceuser
```

**Note** : Root n'est jamais configuré pour SSH sans mot de passe.

### Configuration sudoers

**Format simple** (NOPASSWD par défaut) :

```yaml
sudoers_users:
  - user1
  - user2
```

**Format avancé** (contrôle par utilisateur) :

```yaml
sudoers_users:
  - name: admin
    nopasswd: true
  - name: developer
    nopasswd: false
```

## Tags

- `packages` - Installation des packages
- `ssh` - Configuration SSH
- `sudoers` - Configuration sudoers
- `cleanup` - Nettoyage

## Tests et validation

Le rôle est testé avec **Molecule**, un framework de test pour Ansible qui permet de :

- Créer des environnements de test isolés (conteneurs Docker)
- Valider l'idempotence et la syntaxe du rôle
- Vérifier le bon fonctionnement sur AlmaLinux 9.7

Les tests s'exécutent sur 4 conteneurs Docker simulant un parc de VMs avec différents utilisateurs et configurations.

## Commandes disponibles

Toutes les commandes principales sont documentées dans le `Makefile` :

| Commande | Description |
|----------|-------------|
| `make help` | Afficher l'aide avec toutes les cibles disponibles |
| `make install-deps` | Installer les dépendances de test dans un environnement virtuel |
| `make lint` | Exécuter ansible-lint et yamllint |
| `make test` | Exécuter les tests Molecule complets |
| `make test-create` | Créer les instances de test |
| `make test-converge` | Appliquer le rôle sur les instances de test |
| `make test-verify` | Vérifier que les tests passent |
| `make test-destroy` | Détruire les instances de test |
| `make clean` | Nettoyer tous les artefacts de test |
| `make debug` | Afficher les informations de debug de l'environnement |
| `make deploy` | Déployer le rôle sur l'inventaire de production |
| `make ping-hosts` | Vérifier la connectivité des hôtes |
| `make check-inventory` | Vérifier la structure de l'inventaire |

## Tests

```bash
make install-deps  # Installer les dépendances
make test          # Lancer les tests Molecule
make lint          # Vérifier le code
```

## Licence

MIT License
