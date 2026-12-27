# Relevé automatique des Shorts (OUTILLEUR, 27/12/2026)

François (27/12, 2 h 34) : « relevé auto ». Une tâche programmée le fait deux fois par jour ; on peut aussi le lancer à la main.

## Ce qu'il relève

**YouTube**, pour chaque Short publié depuis moins de 72 h. Les chiffres sont lus dans la réponse que YouTube Studio reçoit lui-même :
- les vues 30 min, 1 h, 2 h et 24 h après la publication, tirées de la courbe « Vues » de Studio (un point par minute les premières heures) ;
- les vues totales ;
- la part qui a « continué de regarder » ;
- les abonnés gagnés et les j'aime ;
- le total d'abonnés de la chaîne (« Abonnés actuels » du tableau de bord, `ndAbonnesChaine()`).

**TikTok**, par le connecteur Windsor (`tiktok_organic`) :
- les vues et le temps moyen ;
- la part qui a regardé jusqu'au bout ;
- la part encore là à 2 s (`video_view_retention_second` = 2).

## Comment le lancer à la main

1. Ouvrir dans le navigateur intégré `https://studio.youtube.com/channel/UCgbTa2aDeAQ7X8HWxtx2xQg/videos/short`, avec le compte de la chaîne déjà connecté.
2. Coller dans l'outil JavaScript le contenu de `studio_releve.js`, suivi de `ndReleveRecents(72)`.
3. Le résultat est une liste : une ligne par Short.

## Ce qu'il ne fait pas

- Il ne modifie rien, ne publie rien et ne répond à rien.
- Il ne se connecte pas tout seul. Si Studio demande une connexion, il s'arrête et le dit.
- `v24h`, `v2h`, etc. valent `null` tant que la vidéo n'a pas cet âge-là. `v30min` vaut aussi `null` quand Studio ne donne plus qu'un point par heure.

Le tableau à jour est dans le doc du projet `claude/releve-clips.md`.
