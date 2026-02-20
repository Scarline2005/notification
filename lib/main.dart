import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

@pragma('vm:entry-point')
void notificationTapCallback(NotificationResponse notificationResponse) {
  // Ici vous pouvez gérer le clic sur les boutons d'action via notificationResponse.actionId
  debugPrint('Notification tap: ${notificationResponse.payload}');
  if (notificationResponse.actionId == 'id_1') {
    debugPrint('L\'utilisateur a cliqué sur ACCEPTER');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: notificationTapCallback,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Notification Lab V2',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const NotificationDemo(),
    );
  }
}

class NotificationDemo extends StatefulWidget {
  const NotificationDemo({super.key});
  @override
  State<NotificationDemo> createState() => _NotificationDemoState();
}

class _NotificationDemoState extends State<NotificationDemo> {
  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.requestNotificationsPermission();
  }

  // 1. NOTIFICATION AVEC IMAGE (BigPictureStyle)
  Future<void> _showBigPictureNotification() async {
    const BigPictureStyleInformation bigPictureStyle =
        BigPictureStyleInformation(
      DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      contentTitle: '<b>Style Visuel</b>',
      summaryText: 'Une image pour illustrer votre message',
      htmlFormatContentTitle: true,
      htmlFormatSummaryText: true,
    );

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'image_channel',
      'Notifications Images',
      styleInformation: bigPictureStyle,
      importance: Importance.max,
      priority: Priority.high,
    );

    await flutterLocalNotificationsPlugin.show(
      10,
      'Regardez cette image !',
      'Le contenu est enrichi graphiquement',
      const NotificationDetails(android: androidDetails),
    );
  }

  // 2. NOTIFICATION AVEC BOUTONS D'ACTION
  Future<void> _showActionNotification() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'action_channel',
      'Actions Rapides',
      importance: Importance.max,
      priority: Priority.high,
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction('id_1', 'Accepter', showsUserInterface: true),
        AndroidNotificationAction('id_2', 'Refuser', titleColor: Colors.red),
      ],
    );

    await flutterLocalNotificationsPlugin.show(
      11,
      'Invitation en attente',
      'Souhaitez-vous rejoindre le groupe ?',
      const NotificationDetails(android: androidDetails),
    );
  }

  // 3. NOTIFICATION AVEC BARRE DE PROGRESSION
  Future<void> _showProgressNotification() async {
    const int maxProgress = 100;
    
    for (int i = 0; i <= maxProgress; i += 20) {
      await Future.delayed(const Duration(milliseconds: 800));
      
      final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'progress_channel',
        'Téléchargements',
        channelDescription: 'Suivi de progression',
        importance: Importance.low,
        priority: Priority.low,
        showProgress: true,
        maxProgress: maxProgress,
        progress: i,
        onlyAlertOnce: true, // Évite de vibrer à chaque mise à jour
      );

      await flutterLocalNotificationsPlugin.show(
        12,
        'Mise à jour du système',
        'Téléchargement en cours : $i%',
        NotificationDetails(android: androidDetails),
      );
    }
  }

  // 4. NOTIFICATION GROUPÉE (Inbox Style)
  Future<void> _showGroupedNotifications() async {
    const String groupKey = 'com.example.MESSAGES';

    const InboxStyleInformation inboxStyle = InboxStyleInformation(
      [
        '<b>Alex</b>: Tu viens ce soir ?',
        '<b>Sarah</b>: Le dossier est prêt.',
        '<b>Marc</b>: On mange où ?'
      ],
      contentTitle: '3 nouveaux messages',
      summaryText: 'notifications@app.com',
      htmlFormatLines: true,
      htmlFormatContentTitle: true,
    );

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'group_channel',
      'Messagerie',
      styleInformation: inboxStyle,
      groupKey: groupKey,
      setAsGroupSummary: true,
      importance: Importance.max,
      priority: Priority.high,
    );

    await flutterLocalNotificationsPlugin.show(
      13,
      'Nouveaux Messages',
      'Vous avez reçu des messages de 3 contacts',
      const NotificationDetails(android: androidDetails),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Lab V2', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            _buildButton('Image Notification', 'Affiche une image (Style BigPicture)', 
                _showBigPictureNotification, Colors.purple),
            const SizedBox(height: 25),
            _buildButton('Action Notification', 'Ajoute des boutons interactifs', 
                _showActionNotification, Colors.orangeAccent),
            const SizedBox(height: 25),
            _buildButton('Progress Notification', 'Simule une barre de chargement', 
                _showProgressNotification, Colors.teal),
            const SizedBox(height: 25),
            _buildButton('Inbox Notification', 'Regroupe plusieurs lignes de texte', 
                _showGroupedNotifications, Colors.indigoAccent),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(String title, String desc, VoidCallback action, Color color) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          ElevatedButton(
            onPressed: action,
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              minimumSize: const Size(double.infinity, 60),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 5),
          Text(desc, style: TextStyle(fontSize: 13, color: Colors.grey[600], fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}