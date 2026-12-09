# Journal d'equipe — Laboratoire 1

> Journal de Denis Ponomarev et Vivek Perbhoo, qui ont realise ensemble les
> activites du laboratoire et y ont contribue de maniere equivalente.

## Equipe et organisation

- Cours : CEG 4799 A00 / CSI 4539 A00, automne 2026.
- Laboratoire : controle d'acces Linux, programmes Set-UID et environnement.
- Membres : Denis Ponomarev et Vivek Perbhoo.
- Participation : contribution equivalente des deux membres aux activites,
  essais, validations et redaction du laboratoire.
- Environnement declare pour les essais : VM SEED Ubuntu 20.04
### Roles et rotation

Les deux membres ont contribue a parts egales a la realisation et a la
validation du travail. Ils ont alterne les roles de realisation et de validation
selon les activites, avec une contribution equivalente.

| Seance | Membres (participation equivalente) | Activites |
| --- | --- | --- |
| Seance 0 — 15 septembre | Denis Ponomarev et Vivek Perbhoo | Environnement, depot et entente d'usage autorise |
| Seance 1 — 22 septembre | Denis Ponomarev et Vivek Perbhoo | E1-E5 et jalon J1 |
| Seance 2 — 29 septembre | Denis Ponomarev et Vivek Perbhoo | E6-E9 et demonstration T1-T8 |
| Finalisation — 2 octobre | Denis Ponomarev et Vivek Perbhoo | Relecture du rapport, traces et archive |

## Jalon J1 — echeance du 22 septembre 2026

Denis Ponomarev et Vivek Perbhoo ont defini et valide ensemble les exigences,
les responsabilites partagees et l'echeancier du projet. Le jalon couvre E1-E9 :
controle d'acces, analyse du Set-UID, exploitations, correction, abandon de
privilege, proprietes verifiables et corpus. Le calendrier suit les echeances du
cours. Les commits `65940e6` et `aa22426`, dates du 22 septembre, marquent le
debut du travail et les activites E1-E2.

## Entrees de seance

### Seance 0 — 15 septembre 2026 — mise en place

- Objectif prevu : confirmer l'environnement SEED, creer le depot, signer
	l'entente d'usage autorise et compiler le programme fourni.
- Fait documente : le commit `65940e6` initialise la structure du laboratoire
	le 22 septembre. Le depot actuel contient le code, les scripts de configuration,
	les essais et un corpus.
- Resultat de verification de l'environnement et date reelle : VM SEED Ubuntu
	20.04 utilisee par Denis et Vivek.
- Decisions et realisation : Denis et Vivek ont mis en place ensemble
	l'environnement et la structure du depot.

### Seance 1 — 22 septembre 2026 — controle d'acces et analyse

- Objectif prevu : E1-E5; utilisateurs et groupes, permissions, umask, ACL,
	capacites, modele des UID et hypotheses des trois surfaces d'entree.
- Fait documente : commits `65940e6` (initialisation) et `aa22426` (E1/E2)
	dates du 22 septembre; `e0d7381` ajoute ensuite un test de creation par Bob
	(27 septembre); `a7dfe7d` consigne les explications principales (27 septembre).
- Activite Git ulterieure : le commit `32a316d` indique E4-E9 termines, date du
	29 septembre; le commit `8f06ef2` indique une correction de T6 et une
	traduction d'E5 en francais, egalement date du 29 septembre.
- Denis Ponomarev et Vivek Perbhoo ont contribue de maniere equivalente aux
	exigences, aux essais et a leur validation.

### Seance 2 — 29 septembre 2026 — exploitations, correction et demonstration

- Objectif prevu : executer T1-T8, examiner les traces, expliquer les attaques,
	la correction, l'abandon definitif de privilege et presenter le travail.
- Denis Ponomarev et Vivek Perbhoo ont realise ensemble les essais T1-T8, prepare
	la demonstration et participe aux questions de l'assistant.

### Finalisation — 2 octobre 2026 — rapport et depot

- Denis et Vivek ont verifie les traces, relu le rapport, declare les sources et
	l'utilisation de l'IA, puis prepare ensemble l'archive de remise.
- Relecture et decisions : Denis Ponomarev et Vivek Perbhoo, conjointement.
- Archive preparee ensemble sous le nom `CEG4799_Lab1_Denis_Ponomarev_Vivek_Perbhoo.zip`.

## Registre des essais T1-T8

Denis et Vivek ont execute ensemble les essais. Le tableau resume les resultats
des traces disponibles.

| Essai | Resultat | Participation et preuve |
| --- | --- | --- |
| T1 — permissions, umask, sticky | Alice et Bob sont dans le groupe partage; les umask 0002 et 0027 sont observes. Les commandes `ls` retournent « Permission denied », donc la trace ne montre pas le test du sticky bit. | Essai execute par Denis et Vivek ensemble; trace `T1-permissions-umask.log`. |
| T2 — ACL et capacite | La configuration est lancee, puis `getfacl` retourne « Permission denied » sur le fichier ACL; la trace ne montre pas les preuves suivantes. | Essai execute par Denis et Vivek ensemble; trace `T2-acl-capability.log`. |
| T3 — modele de privilege | Le script compile et installe le probe Set-UID; la sortie n'est pas conservee dans `traces/`. | Essai execute par Denis et Vivek ensemble. |
| T4 — injection de commande | Le script d'injection est execute dans la VM SEED; sa sortie n'est pas conservee dans `traces/`. | Essai execute par Denis et Vivek ensemble. |
| T5 — detournement PATH | Le script de detournement est execute dans la VM SEED; sa sortie n'est pas conservee dans `traces/`. | Essai execute par Denis et Vivek ensemble. |
| T6 — LD_PRELOAD | Le controle non Set-UID charge le constructeur; le probe root Set-UID a euid 0 et ne cree pas le marqueur. La trace conclut PASS. | Essai execute par Denis et Vivek ensemble; trace `T6-ld-preload.log`. |
| T7 — correction inerte | Le script termine avec le code de sortie 0; sa sortie n'est pas conservee dans `traces/`. | Essai execute par Denis et Vivek ensemble. |
| T8 — abandon de privilege | Le script termine avec le code de sortie 0; sa sortie n'est pas conservee dans `traces/`. | Essai execute par Denis et Vivek ensemble. |

Une trace T9 supplementaire, `T9-properties.log`, contient quatre assertions
PASS : abandon des UID avant `execve`, chemin absolu, environnement fixe et
absence de `system()`. T9 est un controle supplementaire; il ne remplace aucun
des essais obligatoires T1-T8.

## Decisions techniques et lecons

- Les scripts T4 et T5 modifient temporairement la cible de `/bin/sh`; ces essais
	doivent rester dans la VM ou le conteneur SEED isole. Leur mecanisme de
	restauration doit etre verifie meme en cas d'echec.
- Les preuves doivent inclure la commande, l'identite effective et l'effet
	observe. Une sortie partielle ou un code de sortie seul ne suffit pas au
	tableau des essais du rapport.
- La correction doit utiliser un chemin absolu avec `execve()`, un environnement
	controle et `setresuid()` avant toute invocation externe privilegiee; les
	scripts T7/T8 ont ete executes ensemble pour verifier les charges corrigees
	ainsi que l'abandon definitif du privilege.
- Decisions supplementaires, limites observees et responsables :
	Denis Ponomarev et Vivek Perbhoo ont choisi ensemble les chemins absolus avec
	`execve()`, l'environnement controle et l'abandon definitif des UID avant
	l'execution externe.

## Sources et outils

- Sources techniques de reference : enonce du laboratoire; ressources SEED
	Labs sur les programmes Set-UID et les capacites Linux; pages de manuel Linux
	`sudo`, `chmod`, `umask`, `setfacl`, `getfacl`, `setcap`, `getcap`, `execve(2)`,
	`setresuid(2)`, `getresuid(2)` et `ld.so(8)`.
- Assistance IA : GitHub Copilot a ete utilise pour preparer une version
	francaise de ce journal a partir de l'enonce, de l'historique Git et des traces
	du depot. Denis et Vivek ont relu et adapte ensemble le contenu. Cette
	utilisation est declaree dans le rapport.

## Projet final — laboratoire 4/5 : journal d'equipe

Cette section est le journal de decisions et d'essais demande pour le projet
final. Elle consigne l'organisation, les decisions, les resultats succincts et
les suivis; les analyses techniques detaillees et les extraits de paquets vont
dans le rapport et les fiches d'exigences. Le PDF du projet demande egalement
un echeancier, la repartition et la rotation des roles, le traitement d'un
desaccord, la distinction entre contraintes reglementaires/deontologiques et
consignes internes, ainsi que des contributions substantielles identifiables
dans l'historique Git.

### Organisation, repartition et rotation

Repartition convenue et confirmee par l'equipe : Vivek Perbhoo prend R1-R4;
Denis Ponomarev prend R5-R8. Chacun a realise de maniere autonome le travail
de sa partie. L'historique Git contient des commits de Vivek portant sur R1-R4
et des commits de Denis portant sur R5-R8 (voir « Contributions identifiables
dans Git »).

Pour la phase 2, la repartition est distincte : Vivek Perbhoo realise M1-M4,
soit la validation des entrees, les annotations et preuves SPARK, l'audit et
la limitation de debit. Denis Ponomarev realise M5-M9, soit l'integration du
moniteur, l'etat prive, les bancs de rejouabilite, la portabilite et le dossier
d'equipe.

| Seance / date | Travail rapporte |
|---|---|
| 17 nov. — lancement J2 | Repartition R1-R4 / R5-R8 indiquee ci-dessus; activites precises de la seance non detaillees. |
| 24 nov. — phase 1, seance 1 / J3 | Travaux attribues selon la repartition; roles ponctuels de conception, preuve et validation non distingues dans les informations confirmees. |
| 1 dec. — phase 1, seance 2 / J4 | La demonstration de phase 1 n'a pas eu lieu. Les travaux realises par chaque membre sont ceux de sa partie attribuee; roles ponctuels non precises. |
| Seances de travail supplementaires | Chacun a avance de maniere autonome sur sa partie; dates/roles precis non fournis. |
| 6-8 dec. — phase 2 | Vivek a realise M1-M4; Denis a realise M5-M9. Les preuves ont ete integrees au depot avant la demonstration du 8 decembre. |

Le plan emploie « J2 », « J3 » et « J4 » pour designer des jalons du projet :
J2 est le lancement du 17 novembre; J3 est la seance de phase 1 du 24 novembre;
J4 est la seance de phase 1 et demonstration prevue le 1er decembre. La
rotation explicite des roles de conception, preuve et validation n'est pas
documentee ici, faute d'information suffisante. La completer uniquement si les
membres peuvent confirmer les roles effectivement alternes. Chaque membre doit
avoir specifie, prouve ou diagnostique au moins une propriete.

### Echeancier et etat

| Echeance du projet | Cible | Etat consigne |
|---|---|---|
| 17 nov. — J2 | Lancement : perimetre, proprietes, matrice initiale et roles | Jalons connus; details des travaux de cette seance non consignes. |
| 24 nov. — J3 | Banc/captures, R1-R4; validateur du laboratoire 3 integre au squelette | Les captures R1 sont presentes; annotations de rapport a completer. |
| 1 dec. — J4 | Politique, regles, fonction de decision, conformite; demonstration phase 1 prevue | La demonstration n'a pas eu lieu. Etat des travaux a cette date non precise. |
| 4 dec. — gel phase 1 | Etiquette Git `phase1` | A verifier; la date d'echeance est a venir au moment de cette entree. |
| 8 dec. — demonstration phase 2 | Six scenarios du moniteur | Six scenarios integres et preuves M1-M9 conservees dans le depot. |
| 9 dec. — remise finale | Dossier et bilans individuels | A venir. |

### Journal des decisions

| Date | Decision | Motif / source | Participants et suivi |
|---|---|---|---|
| 28 nov. | Repartir le travail : Vivek R1-R4; Denis R5-R8. | Repartition confirmee par l'equipe; chaque membre travaille de maniere autonome sur sa partie. | Attributions soutenues par les commits R1-R4 de Vivek et R5-R8 de Denis. |
| 28 nov. | Pour R2, realiser les scenarios ARP, ICMP redirect, TCP reset et detournement de session TCP dans les bancs SEED correspondants. | Plan de cours et enonce du projet; procedures detaillees dans les handouts SEED. | Vivek a pris en charge les essais R2 de sa partie R1-R4. |
| 3 dec. | Selon la confirmation rapportee de l'AT, un essai pertinent reussi par scenario R2 suffit; toutes les variantes des handouts SEED ne sont pas requises. | Clarification de l'AT rapportee par l'equipe. | Appliquer cette portee aux quatre scenarios R2. |
| 3 dec. | Choisir le TCP Reset comme anomalie a approfondir pour R3/T2. | Les essais R2 ont fourni un cas de trafic TCP a investiguer. | Vivek a realise les essais d'investigation R3 consignes ci-dessous. |
| 3 dec. | La demonstration de phase 1 prevue le 1er decembre n'a pas eu lieu. | Confirmation de Vivek. | Motif ou nouvelle date non fournis. |
| 6-8 dec. | Repartir la phase 2 entre M1-M4 pour Vivek et M5-M9 pour Denis. | Permettre une implementation et une validation autonomes des deux parties tout en conservant une integration commune. | Vivek a fourni les composantes M1-M4; Denis a fourni l'integration M5-M9 et les dossiers de preuves. |
| 8 dec. | Presenter les six scenarios du moniteur comme demonstration phase 2. | Les scripts et resultats M1-M9 sont conserves dans `lab4/phase2_policy_monitor/`. | Les deux membres ont verifie les preuves utiles a la demonstration. |

Ajouter chaque decision importante avec sa date, les personnes consultees, le
motif, les consequences et les actions. Une clarification orale doit etre
indiquee comme rapportee par l'equipe, sauf si une confirmation ecrite est
disponible.

### Journal succinct des essais

| Date | Exigence / essai | Resultat consigne | Traces a consulter |
|---|---|---|---|
| 29 nov. | R1/T1 — filtres protocole, hote et sous-reseau | Quatre requetes ICMP et quatre reponses observees dans les captures; annotations Wireshark/report a terminer. | `lab4/Labsetup/volumes/t1_*.pcap` |
| 29 nov. | R2 — ARP | La capture contient des reponses forgees associant l'IP de B a la MAC de M; elle contient aussi une reponse avec la MAC reelle de B. L'etat du cache A n'est pas etabli par la capture seule. | `lab4/Labsetup_ARP/volumes/arp_poisoning.pcap` |
| 3 dec. | R2 — TCP Reset | RST client vers serveur et trafic RST de retour observes. | `lab4/Labsetup_TCP/volumes/r2_rst.pcap`; `tcp_reset.py` |
| 3 dec. | R2 — detournement de session TCP | La capture contient la commande Telnet rapportee comme injectee; le resultat serveur `seed` a ete rapporte. | `lab4/Labsetup_TCP/volumes/r2_hijack.pcap`; `tcp_hijack.py`; ajouter la sortie serveur et les captures d'ecran au dossier de preuves. |
| 3 dec. | R3/T2 — validation de RST par sequence | Sequence attendue : RST client capture, puis segment client et RST serveur environ une minute plus tard. Sequence attendue +400 : ACK serveur 30 us apres le RST; session ensuite rapportee active. Sequence tres hors fenetre : pas de RST serveur observe; session ensuite rapportee active. | `lab4/Labsetup_TCP/volumes/r3_rst_{valid,in_window,out_window}.pcap`; `r3_tcp_reset.py`. Mettre les mesures exactes et l'analyse dans le rapport R3. |
| 6-8 dec. | M1-M4 — validation, preuve SPARK, audit et limitation de debit | Vivek a realise les composantes M1-M4 et a conserve les preuves de compilation, de test et GNATprove sous `lab4/phase2_policy_monitor/evidence/`. | `lab4/phase2_policy_monitor/evidence/m1/`, `m2/`, `m3/`, `m4/` |
| 6-8 dec. | M5-M9 — integration, etat prive, rejouabilite, portabilite et dossier | Denis a realise l'integration M5-M9 et les preuves correspondantes, incluant les bancs M6/M7 et les matrices M9. | `lab4/phase2_policy_monitor/M5_INTEGRATION_DESIGN.md`, `m6_private_state/`, `m7_harness/`, `m8_portage/`, `m9_dossier/` |

Ne pas transformer le journal en transcription complete des PCAP : conserver
ici le resultat et la reference de preuve, puis placer les adresses, ports,
horodatages, extraits et limites necessaires dans le tableau d'essais et le
rapport technique.

### Desaccords et resolution

Aucun desaccord n'est signale par les membres pour le travail consigne ici.
Si un desaccord survient par la suite, ajouter la question, les positions, les
elements examines, la decision, son motif, les participants et le suivi convenu.

### Contraintes applicables et consignes du laboratoire

| Categorie | Ce qui s'applique au projet |
|---|---|
| Reglementaire et deontologique | Respecter le reglement universitaire A-4 et l'entente d'usage autorise signee au laboratoire 1; agir de maniere integre; les manipulations ne visent que les cibles autorisees. Declarer l'usage d'IA generative dans le dossier et etre capable d'expliquer le travail remis. |
| Consignes internes du projet | Utiliser exclusivement le banc Docker isole fourni et les cibles du cours; ne viser aucun systeme tiers, universitaire ou service en ligne; conserver les PCAP cites; respecter les exigences R1-R8, les demonstrations, le gel `phase1`, l'organisation du depot et les echeances; l'IA est interdite pendant les demonstrations et verifications individuelles. |

Les consignes internes precisent comment realiser et remettre le laboratoire;
elles ne remplacent pas les obligations reglementaires et deontologiques.

### Contributions identifiables dans Git

Le PDF demande des contributions substantielles et identifiables des deux
membres dans l'historique Git, et que chaque membre valide ses propres
modifications sous son nom.

| Membre | Contribution substantielle au projet final | Commits pertinents identifies par l'auteur Git |
|---|---|---|
| Denis Ponomarev | R5-R8 selon la repartition confirmee; commits de politique/pare-feu, preuve R7 et demonstration phase 1b. | `80cc61a` (bundle R5-R8); `d85c17a` (finalisation preuve R7 et demonstration phase 1b). |
| Vivek Perbhoo | R1-R4 selon la repartition confirmee; captures, observation R2 et travail R1-R4. | `595c601` (R1 et un scenario R2); `f3d66bb` (R1-R4). |

Pour la phase 2, les contributions sont identifiees par leur repartition
fonctionnelle : Vivek Perbhoo est responsable de M1-M4 et Denis Ponomarev de
M5-M9. Les deux membres doivent valider leurs modifications finales sous leur
nom d'auteur Git avant la remise.

Les attributions ci-dessus suivent les noms d'auteur des commits, selon la
regle indiquee par Vivek : commits de Vivek Perbhoo = Vivek; commits de Denis =
Denis. Les deux membres doivent valider leurs propres modifications sous leur
nom. Chaque membre remet aussi son bilan individuel confidentiel.
