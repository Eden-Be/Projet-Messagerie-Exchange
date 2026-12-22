# Messagerie MediLog – Exchange Server SE, DAG de 2 serveurs

![Exchange](https://img.shields.io/badge/Exchange-Server%20SE-0078D4?logo=microsoftexchange&logoColor=white)
![Active Directory](https://img.shields.io/badge/Active%20Directory-medilog.local-0078D6)
![VMware](https://img.shields.io/badge/VMware-Workstation-607078?logo=vmware&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?logo=powershell&logoColor=white)
![Status](https://img.shields.io/badge/Status-Lab%20termin%C3%A9-success)

Mise en place d'une messagerie Exchange Server SE haute disponibilité pour MediLog, société de 12 salariés : boîtes aux lettres, nom d'accès unique, flux externe sécurisé, délégations et audit.

## Vue d'ensemble

Projet réalisé sur un lab virtualisé (VMware) à partir d'un cahier des charges détaillé. Il couvre l'installation, la configuration, la vérification de chaque besoin par un test, la documentation d'exploitation et le traitement de tickets de support de niveau 2.

## Architecture

```mermaid
flowchart LR
  subgraph Interne["Réseau interne 192.168.20.0/24"]
    AD["MLG-AD01 .10<br/>AD DS, DNS, AC MEDILOG-CA<br/>Témoin du DAG<br/>Logiciel de colis (relais)"]
    MBX1["MLG-MBX01 .20<br/>Exchange SE<br/>DB-Personnel, DB-Direction"]
    MBX2["MLG-MBX02 .21<br/>Exchange SE<br/>Copies des bases"]
  end
  Clients["Clients Outlook / OWA<br/>mail.medilog.fr"] --> MBX1
  Clients --> MBX2
  MBX1 <-- "DAG-MEDILOG" --> MBX2
  AD -. témoin .-> MBX1
  AD -- "relais SMTP autorisé" --> MBX1
  MBX1 --> Ext["Internet (connecteur d'envoi)"]
  MBX2 --> Ext
```

## Compétences démontrées

- **Exchange Server SE** : installation, préparation d'Active Directory, bases de données, quotas et rétention.
- **Haute disponibilité** : DAG de deux serveurs, copies de bases, serveur témoin.
- **Certificats et noms** : certificat de l'AC interne, `mail.medilog.fr` et Autodiscover sur les deux serveurs (DNS round robin).
- **Flux de messagerie** : connecteur d'envoi, relais applicatif restreint, règles de transport, limite de taille.
- **Sécurité** : anti-malware, anti-spam, SPF et DMARC, délégation par étendue (RBAC), audit des administrateurs.
- **Automatisation** : création en série de 12 boîtes depuis un CSV, rapport d'état en une commande.
- **Support niveau 2** : diagnostic et correction d'incidents, fiches d'incident.

## Ce qui a été mis en place

| Composant | Détail |
|---|---|
| Machines | MLG-AD01 (contrôleur de domaine, DNS, AC), MLG-MBX01 et MLG-MBX02 (Exchange SE, build 15.02.2562) |
| Domaines | AD `medilog.local`, adresses mail `prenom.nom@medilog.fr` |
| Boîtes | 12 salariés créés depuis `employes.csv`, boîte partagée `exploitation@`, salle `Calanques` |
| Bases | `DB-Direction` (quotas 9 / 9,5 / 10 Go) et `DB-Personnel` (1,8 / 2 / 2,3 Go), rétention 30 jours |
| Haute disponibilité | DAG `DAG-MEDILOG`, copies de chaque base sur MLG-MBX02 |
| Accès | `mail.medilog.fr` et `autodiscover.medilog.fr`, certificat de l'AC interne |
| Listes | `commercial@` et `tous@` en listes dynamiques |
| Flux externe | Connecteur d'envoi Internet, relais restreint à l'IP du logiciel de colis |
| Règles de transport | Préfixe `[EXTERNE]`, blocage des pièces jointes exécutables, mention de confidentialité |
| Sécurité | Anti-malware avec alerte vers `securite@`, anti-spam, SPF, DMARC |
| Délégation et audit | Prestataire limité à l'Exploitation, auditeur en lecture seule, audit des administrateurs et de `exploitation@` |
| Rapports | `Rapport.ps1` et Health Checker sur les deux serveurs |

## Aperçu

Les captures sont dans [`screenshots/`](screenshots/), classées par besoin. Chacune prouve un test réalisé sur le laboratoire.

### Création des comptes depuis un CSV

| Les boîtes, leur base de données et leur unité d'organisation, avec le service et la fonction de chaque salarié. |
|:--|
| ![boites adresses](screenshots/B01-boites-adresses.png) |

| Julie Lambert est connectée à sa boîte dans la messagerie web. |
|:--|
| ![owa julie](screenshots/B01-owa-julie.png) |

### Adresse principale prenom.nom@medilog.fr

| Le message « Test externe » envoyé depuis client@exemple.com est arrivé dans la boîte de Julie. |
|:--|
| ![telnet externe](screenshots/B02-telnet-externe.png) |

### Haute disponibilité (DAG)

| Avant la panne (22:13), les bases sont montées sur MLG-MBX01 et leurs copies sont saines sur MLG-MBX02, files vides. Le témoin du DAG est MLG-AD01. |
|:--|
| ![avant panne](screenshots/B03-avant-panne.png) |

| Après l'arrêt de MLG-MBX01 à 22:14, ses copies sont en ServiceDown et les deux bases sont Mounted sur MLG-MBX02. |
|:--|
| ![copie mbx02](screenshots/B03-copie-mbx02.png) |

### Nom d'accès unique et certificat

| Avant le certificat commun, le navigateur signale une connexion non privée sur le nom du serveur. |
|:--|
| ![avant alerte](screenshots/B04-avant-alerte.png) |

| La page de connexion sur https://mail.medilog.fr/owa s'affiche avec le cadenas, sans alerte. |
|:--|
| ![owa sans alerte](screenshots/B04-owa-sans-alerte.png) |

| Https://autodiscover.medilog.fr/Autodiscover/Autodiscover.xml répond sans alerte de certificat (le message « Demande non valide » est normal sans identifiants). |
|:--|
| ![autodiscover](screenshots/B04-autodiscover.png) |

| Le certificat de mail.medilog.fr a la même empreinte (9AD6D478…) sur MLG-MBX01 et MLG-MBX02. |
|:--|
| ![thumbprints](screenshots/B04-thumbprints.png) |

### Bases et quotas

| DB-Personnel avertit à 1,8 Go, interdit l'envoi à 2 Go et l'envoi et la réception à 2,3 Go. DB-Direction : 9 Go, 9,5 Go et 10 Go. Conservation des éléments supprimés : 30 jours. |
|:--|
| ![quotas](screenshots/B05-quotas.png) |

### Boîte partagée exploitation@

| Exploitation@medilog.fr est une boîte partagée ; le groupe gs-exploitation a l'accès total et le droit « Envoyer en tant que ». |
|:--|
| ![config](screenshots/B06-config.png) |

| Les éléments envoyés de la boîte Exploitation contiennent le message de test envoyé à Karim Haddad. |
|:--|
| ![envoi en tant que](screenshots/B06-envoi-en-tant-que.png) |

| Thomas Girard, qui n'est pas dans le groupe, reçoit « Vous ne disposez pas de l'autorisation nécessaire pour ouvrir cette boîte aux lettres ». |
|:--|
| ![thomas avant](screenshots/B06-thomas-avant.png) |

### Listes de distribution

| Le groupe dynamique commercial compte 4 personnes ; tous compte les 12 salariés, sans le compte d'administration. |
|:--|
| ![apercu groupes](screenshots/B07-apercu-groupes.png) |

| Un salarié de test ajouté (Pierre Martin) apparaît tout seul dans tous, qui passe à 13 ; il a ensuite été supprimé. |
|:--|
| ![13e salarie](screenshots/B07-13e-salarie.png) |

### Salle Calanques

| La demande de réunion de Julie dans la Salle Calanques le 10/12 de 20:30 à 21:30 est acceptée automatiquement. |
|:--|
| ![accepte](screenshots/B08-accepte.png) |

| La demande de Karim sur le même créneau est refusée en raison d'un conflit avec la réunion de Julie. |
|:--|
| ![conflit](screenshots/B08-conflit.png) |

| Une réunion de trois heures (12:00 à 15:00) est refusée : la ressource n'accepte pas les réunions de plus de 120 minutes. |
|:--|
| ![3h](screenshots/B08-3h.png) |

### Flux externe et relais

| Depuis MLG-AD01 (192.168.20.10), colis@medilog.fr peut envoyer vers client@exemple.com ; le serveur répond « Queued mail for delivery ». |
|:--|
| ![relais autorise ad01](screenshots/B09-relais-autorise-ad01.png) |

| Depuis MLG-MBX02 (192.168.20.21), le même envoi est refusé : « 550 5.7.54 Unable to relay recipient in non-accepted domain ». |
|:--|
| ![relais mbx02 refuse](screenshots/B09-relais-mbx02-refuse.png) |

| Le message relayé attend dans la file exemple.com (statut Retry : échec de résolution DNS, Internet n'est pas raccordé au pilote). |
|:--|
| ![file exemple com](screenshots/B09-file-exemple-com.png) |

### Règles de transport

| Trois règles actives : Avertissement externe (priorité 0), Bloquer exécutables (1) et Mention confidentialité (2). |
|:--|
| ![regles](screenshots/B10-regles.png) |

| Un message envoyé par client@exemple.com arrive chez Marc Rossi avec le sujet « [EXTERNE] Facture ». |
|:--|
| ![externe](screenshots/B10-externe.png) |

| L'envoi d'une pièce jointe .ps1 échoue avec l'erreur 5.7.1 « Pièces jointes exécutables interdites ». |
|:--|
| ![ps1 bloque](screenshots/B10-ps1-bloque.png) |

### Limites de taille

| La limite est de 20 Mo en envoi et en réception, sur tous les connecteurs de réception et sur le connecteur d'envoi Internet. |
|:--|
| ![limites](screenshots/B11-limites.png) |

| Marc Rossi reçoit le message « Test Mo » de Julie avec la pièce jointe plan12mo.bin de 12 Mo. |
|:--|
| ![12mo recu](screenshots/B11-12mo-recu.png) |

### Anti-malware, anti-spam, SPF, DMARC

| Les agents de transport, dont Malware Agent, sont actifs sur MLG-MBX01. |
|:--|
| ![agents mbx01](screenshots/B12-agents-mbx01.png) |

| Même vérification sur MLG-MBX02, après redémarrage du service de transport. |
|:--|
| ![agents mbx02](screenshots/B12-agents-mbx02.png) |

| Le DNS publie l'enregistrement SPF (v=spf1 mx -all) et la stratégie DMARC (p=quarantine, rapports vers securite@medilog.fr). |
|:--|
| ![spf dmarc](screenshots/B12-spf-dmarc.png) |

| Julie envoie le fichier de test EICAR à Marc ; la boîte de réception de Marc reste vide. |
|:--|
| ![eicar marc](screenshots/B12-eicar-marc.png) |

| La boîte securite@ reçoit « Message non remis » : expéditeur Julie Lambert, détection eicar.txt DOS/EICAR_Test_File. |
|:--|
| ![eicar alerte](screenshots/B12-eicar-alerte.png) |

### Délégation

| Connecté en tech.exploitation, on peut modifier les informations de contact de Julie Lambert (service Exploitation). |
|:--|
| ![Julie Accepter](screenshots/B13-Julie-Accepter.png) |

| Avec le même compte, les champs de Nadia Benali (Direction) sont grisés : modification refusée. |
|:--|
| ![Nadia refuser](screenshots/B13-Nadia-refuser.png) |

| Le compte auditeur voit les connecteurs de réception dans le centre d'administration. |
|:--|
| ![auditeur lecture](screenshots/B13-auditeur-lecture.png) |

| Le compte auditeur ne peut rien modifier dans le connecteur Relais Applications (champs grisés). |
|:--|
| ![auditeur refus](screenshots/B13-auditeur-refus.png) |

### Audit

| Le journal d'audit administrateur est activé ; l'audit de la boîte exploitation est activé et couvre FolderBind, SendAs, Create, Update, SoftDelete et HardDelete. |
|:--|
| ![config](screenshots/B14-config.png) |

| Search-AdminAuditLog liste les actions de adm.exchange et de tech.exploitation, avec date, commande et objet modifié. |
|:--|
| ![admin audit](screenshots/B14-admin-audit.png) |

| L'audit de la boîte exploitation montre les ouvertures de dossier, les créations et l'envoi en tant que par Julie Lambert. |
|:--|
| ![mailbox audit](screenshots/B14-mailbox-audit.png) |

### Rapports

| Rapport.txt du 11/12/2026 à 00:40 : DB-Personnel (14 boîtes) et DB-Direction (3), actives sur MLG-MBX01, copies saines sur MLG-MBX02. |
|:--|
| ![rapport](screenshots/B15-rapport.png) |

## Scripts

| Fichier | Rôle |
|---|---|
| [`scripts/employes.csv`](scripts/employes.csv) | Les 12 salariés (prénom, nom, service, fonction, OU, base) |
| [`scripts/Rapport.ps1`](scripts/Rapport.ps1) | Rapport d'état des bases en une commande |

## Documentation complète

| Document | Contenu |
|---|---|
| [`Compte-Rendu/MediLog_Compte_Rendu_Complet.pdf`](Compte-Rendu/MediLog_Compte_Rendu_Complet.pdf) | Compte-rendu complet : architecture, installation, configuration de chaque besoin, tests, incidents de support et synthèse |

## Environnement

- VMware Workstation, 3 machines virtuelles Windows Server
- Windows Server (contrôleur de domaine, autorité de certification interne)
- Exchange Server SE (licence d'évaluation de 180 jours)
- PowerShell, Exchange Management Shell
- Health Checker (CSS-Exchange)

## Auteur

Eden Bebe
