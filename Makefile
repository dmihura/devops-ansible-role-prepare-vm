.PHONY: help test test-all lint clean install-deps

# Variables
MOLECULE_SCENARIO ?= default
ANSIBLE_ROLE_NAME = prepare-vm
VENV_PATH = ~/.venvs/ansible-env
VENV_ACTIVATE = . $(VENV_PATH)/bin/activate

help: ## Afficher ce message d'aide
	@echo 'Usage: make [cible]'
	@echo ''
	@echo 'Cibles:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install-deps: ## Installer les dépendances de test
	@echo "Création de l'environnement virtuel et installation des dépendances..."
	mkdir -p ~/.venvs
	python3 -m venv $(VENV_PATH)
	$(VENV_ACTIVATE) && pip install --upgrade pip && pip install -r requirements.txt
	@echo "Environnement virtuel créé dans $(VENV_PATH)"

lint: ## Exécuter les tests de qualité de code
	@echo "Exécution d'Ansible lint..."
	$(VENV_ACTIVATE) && ansible-lint .
	@echo "Exécution de YAML lint..."
	$(VENV_ACTIVATE) && yamllint .

test: ## Exécuter les tests Molecule
	@echo "Exécution des tests Molecule pour le scénario: $(MOLECULE_SCENARIO)"
	$(VENV_ACTIVATE) && molecule test -s $(MOLECULE_SCENARIO)

test-create: ## Créer les instances de test
	$(VENV_ACTIVATE) && molecule create -s $(MOLECULE_SCENARIO)

test-converge: ## Exécuter converge sur les instances de test
	$(VENV_ACTIVATE) && molecule converge -s $(MOLECULE_SCENARIO)

test-verify: ## Exécuter verify sur les instances de test
	$(VENV_ACTIVATE) && molecule verify -s $(MOLECULE_SCENARIO)

test-destroy: ## Détruire les instances de test
	$(VENV_ACTIVATE) && molecule destroy -s $(MOLECULE_SCENARIO)

clean: ## Nettoyer les artefacts de test
	@echo "Nettoyage des artefacts de test..."
	$(VENV_ACTIVATE) && molecule destroy --all || true
	docker system prune -f

deploy: ## Déployer le rôle sur l'inventaire de production
	@echo "Déploiement du rôle sur l'inventaire de production..."
	$(VENV_ACTIVATE) && ansible-playbook playbook-main.yml -i inventories/production/hosts.yml -e @inventories/production/local_credentials.yml

check-inventory: ## Vérifier l'inventaire de production
	@echo "Vérification de l'inventaire de production..."
	$(VENV_ACTIVATE) && ansible-inventory -i inventories/production/hosts.yml -e @inventories/production/local_credentials.yml --graph

ping-hosts: ## Vérifier la connectivité des hôtes
	@echo "Vérification de la connectivité des hôtes..."
	$(VENV_ACTIVATE) && ansible target_hosts -i inventories/production/hosts.yml -e @inventories/production/local_credentials.yml -m ping

debug: ## Déboguer l'environnement de test
	@echo "Version de Molecule:"
	$(VENV_ACTIVATE) && molecule --version
	@echo "Version de Docker:"
	docker --version
	@echo "Scénarios disponibles:"
	$(VENV_ACTIVATE) && molecule list

# Cibles legacy supprimées - utiliser les commandes molecule standard

test-verbose: ## Exécuter les tests avec sortie détaillée
	@echo "Exécution des tests avec sortie détaillée..."
	$(VENV_ACTIVATE) && MOLECULE_NO_LOG=false molecule test -s default

# Cible pour vérifier l'environnement virtuel
check-venv: ## Vérifier que l'environnement virtuel existe
	@if [ ! -d "$(VENV_PATH)" ]; then \
		echo "Environnement virtuel non trouvé. Exécutez 'make install-deps' d'abord."; \
		exit 1; \
	fi
