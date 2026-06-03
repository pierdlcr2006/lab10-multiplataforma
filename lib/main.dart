import 'dart:async';
import 'package:flutter/cupertino.dart';

void main() {
  runApp(const MyApp());
}

/// Custom TextStyle subclass that forces the font family to 'monospace'
class MonoTextStyle extends TextStyle {
  const MonoTextStyle({
    super.color,
    super.backgroundColor,
    super.fontSize,
    super.fontWeight,
    super.fontStyle,
    super.letterSpacing,
    super.wordSpacing,
    super.textBaseline,
    super.height,
    super.leadingDistribution,
    super.locale,
    super.foreground,
    super.background,
    super.shadows,
    super.fontFeatures,
    super.fontVariations,
    super.decoration,
    super.decorationColor,
    super.decorationStyle,
    super.decorationThickness,
    super.debugLabel,
    super.overflow,
  }) : super(fontFamily: 'monospace');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const MonoTextStyle monospaceTextStyle = MonoTextStyle(
      color: CupertinoColors.white,
    );

    return CupertinoApp(
      title: 'Piero+ Streaming',
      theme: CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF00E5FF), // Cyan primary color
        scaffoldBackgroundColor: const Color(0xFF040714), // Disney+ dark background
        textTheme: CupertinoTextThemeData(
          textStyle: monospaceTextStyle,
          actionTextStyle: monospaceTextStyle.copyWith(color: const Color(0xFF00E5FF)),
          navTitleTextStyle: monospaceTextStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
          navLargeTitleTextStyle: monospaceTextStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 32),
          pickerTextStyle: monospaceTextStyle,
          dateTimePickerTextStyle: monospaceTextStyle,
        ),
      ),
      home: const StreamingHome(),
    );
  }
}

/// Helper class to manage network and local images.
/// If you want to use local images, copy your image files to
/// `assets/images/` and change [useLocal] to true.
class StreamImages {
  static const bool useLocal = false; // Toggle this to true to use local assets

  static final List<String> heroTitles = [
    'Conmebol Libertadores',
    'Daredevil S2',
    'UEFA Champions League',
    'National Geographic'
  ];

  static const List<String> heroBgPaths = [
    'assets/images/background/socc.png',
    'assets/images/background/hero.png',
    'assets/images/background/uefa.png',
    'assets/images/background/zoo.png',
  ];

  static String heroBgPath(int index) {
    return heroBgPaths[index % heroBgPaths.length];
  }

  static ImageProvider heroBgImage(int index) {
    return AssetImage(heroBgPaths[index % heroBgPaths.length]);
  }

  static ImageProvider get espnBg => useLocal
      ? const AssetImage('assets/images/espn_bg.jpg') as ImageProvider
      : const NetworkImage('https://images.unsplash.com/photo-1518063319789-7217e6706b04?q=80&w=800&auto=format&fit=crop');

  static ImageProvider moviePoster(int index) {
    final localPaths = [
      'assets/images/show1.jpg',
      'assets/images/show2.jpg',
      'assets/images/show3.jpg',
      'assets/images/show4.jpg',
      'assets/images/show5.jpg',
    ];
    final networkUrls = [
      'https://images.unsplash.com/photo-1618336753974-aae8e04506aa?q=80&w=600&auto=format&fit=crop', // Action dark
      'https://images.unsplash.com/photo-1505118380757-91f5f5632de0?q=80&w=600&auto=format&fit=crop', // Beach / Island Adventure
      'https://images.unsplash.com/photo-1536440136628-849c177e76a1?q=80&w=600&auto=format&fit=crop', // Classic Cinema Neon
      'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?q=80&w=600&auto=format&fit=crop', // Theater Screen
      'https://images.unsplash.com/photo-1574267431647-c72400db9683?q=80&w=600&auto=format&fit=crop', // Sci-fi Neon Cyberpunk
    ];
    if (useLocal) {
      return AssetImage(localPaths[index % localPaths.length]) as ImageProvider;
    } else {
      return NetworkImage(networkUrls[index % networkUrls.length]) as ImageProvider;
    }
  }

  static ImageProvider sportCategory(int index) {
    final networkUrls = [
      'https://images.unsplash.com/photo-1518091043644-c1d4457512c6?q=80&w=400&auto=format&fit=crop', // Soccer match
      'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?q=80&w=400&auto=format&fit=crop', // Tennis court
      'https://images.unsplash.com/photo-1546519638-68e109498ffc?q=80&w=400&auto=format&fit=crop', // Basketball
    ];
    return NetworkImage(networkUrls[index % networkUrls.length]);
  }
}

/// Custom painter to draw a glowing Disney-like swoosh arc above our logo.
class DisneyArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00E5FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final path = Path()
      ..moveTo(size.width * 0.05, size.height * 0.8)
      ..quadraticBezierTo(
        size.width * 0.45,
        -size.height * 0.35,
        size.width * 0.95,
        size.height * 0.3,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class StreamingHome extends StatefulWidget {
  const StreamingHome({super.key});

  @override
  State<StreamingHome> createState() => _StreamingHomeState();
}

class _StreamingHomeState extends State<StreamingHome> {
  final TextEditingController _emailController = TextEditingController();
  int _selectedPlanIndex = 0; // 0 = Premium, 1 = Estándar
  int _currentHeroIndex = 0;
  bool _isHeroAutoplay = true;
  late Timer _heroTimer;

  @override
  void initState() {
    super.initState();
    _startHeroTimer();
  }

  void _startHeroTimer() {
    _heroTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_isHeroAutoplay && mounted) {
        setState(() {
          _currentHeroIndex = (_currentHeroIndex + 1) % 4;
        });
      }
    });
  }

  @override
  void dispose() {
    _heroTimer.cancel();
    _emailController.dispose();
    super.dispose();
  }

  void _handleSubscribe() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Campo Requerido', style: MonoTextStyle()),
          content: const Text('Por favor, ingresa tu correo electrónico para suscribirte.', style: MonoTextStyle()),
          actions: [
            CupertinoDialogAction(
              child: const Text('Entendido', style: MonoTextStyle()),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Correo Inválido', style: MonoTextStyle()),
          content: const Text('Por favor, ingresa un correo electrónico válido.', style: MonoTextStyle()),
          actions: [
            CupertinoDialogAction(
              child: const Text('Entendido', style: MonoTextStyle()),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
      return;
    }

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('¡Suscripción Exitosa!', style: MonoTextStyle()),
        content: Text(
          '¡Hola Piero De la Cruz!\n\nGracias por suscribirte al plan ${_selectedPlanIndex == 0 ? "Premium" : "Estándar"}.\nHemos registrado el correo:\n\n$email\n\nComienza a disfrutar del mejor streaming.',
          style: const MonoTextStyle(),
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cerrar', style: MonoTextStyle()),
            onPressed: () {
              Navigator.pop(context);
              _emailController.clear();
            },
          ),
        ],
      ),
    );
  }

  void _showDummyAlert(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title, style: const MonoTextStyle()),
        content: Text(message, style: const MonoTextStyle()),
        actions: [
          CupertinoDialogAction(
            child: const Text('Ok', style: MonoTextStyle()),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFF040714),
      child: Stack(
        children: [
          // Dynamic Gradient Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0A1128),
                    Color(0xFF050818),
                    Color(0xFF040714),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          
          // Scrollable Body
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeroSection(),
                const SizedBox(height: 20),
                _buildEspnSection(),
                const SizedBox(height: 30),
                _buildTop10Section(),
                const SizedBox(height: 30),
                _buildPlanSelectionSection(),
                _buildPieroFooter(),
              ],
            ),
          ),

          // Floating Navigation Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildFloatingHeader(),
          ),
        ],
      ),
    );
  }

  /// Floating transparent Header with blur and outline Login Button
  Widget _buildFloatingHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            CupertinoColors.black.withOpacity(0.6),
            CupertinoColors.transparent,
          ],
        ),
      ),
      padding: const EdgeInsets.only(top: 50, left: 24, right: 24, bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Background Show Title (Left Side of Header)
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  StreamImages.heroTitles[_currentHeroIndex],
                  key: ValueKey<String>(StreamImages.heroTitles[_currentHeroIndex]),
                  style: const MonoTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color: CupertinoColors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 4.0,
                        color: CupertinoColors.black,
                        offset: Offset(0, 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Outline Sign In button (Right Side of Header)
          GestureDetector(
            onTap: () => _showDummyAlert('Iniciar Sesión', 'Acción simulada: Abre el panel de inicio de sesión de usuario.'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xE610121A), // Solid dark-grey/black background from screenshot
                border: Border.all(color: CupertinoColors.white.withOpacity(0.55), width: 1.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'INICIAR SESIÓN',
                style: MonoTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                  letterSpacing: 1.2,
                  color: CupertinoColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 1. Hero & Sign-up Banner
  Widget _buildHeroSection() {
    final activeColor = CupertinoTheme.of(context).primaryColor;

    return Container(
      height: 800,
      color: const Color(0xFF040714),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Background Hero Image — fills the entire container so the blue spacing is fully displayed
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 1000),
              transitionBuilder: (Widget child, Animation<double> animation) {
                // Keep the outgoing child fully visible underneath the incoming child
                // to prevent the blue background from showing during the fade transition
                final isIncoming = (child.key as ValueKey<int>).value == _currentHeroIndex;
                if (isIncoming) {
                  return FadeTransition(opacity: animation, child: child);
                } else {
                  return child;
                }
              },
              child: Image.asset(
                StreamImages.heroBgPath(_currentHeroIndex),
                key: ValueKey<int>(_currentHeroIndex),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                alignment: Alignment.topCenter,
              ),
            ),
          ),

          // Top gradient overlay for header contrast
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 140,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    CupertinoColors.black.withOpacity(0.7),
                    CupertinoColors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Dark Gradient overlay at the bottom of the container to fade into page background
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 350,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    CupertinoColors.transparent,
                    Color(0xFF040714),
                  ],
                ),
              ),
            ),
          ),



          // Slide Page Dash Indicators & Pause/Play (right-side) — aligned below the header area
          Positioned(
            right: 16,
            top: 180, // Positioned beautifully below the login button
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...List.generate(4, (index) {
                  final isSelected = _currentHeroIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentHeroIndex = index;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      width: isSelected ? 4 : 2,

                      height: isSelected ? 24 : 12,
                      decoration: BoxDecoration(
                        color: isSelected ? activeColor : CupertinoColors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isHeroAutoplay = !_isHeroAutoplay;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      _isHeroAutoplay ? '||' : '|>',
                      style: MonoTextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: CupertinoColors.white.withOpacity(0.6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Hero Sign-up Form Content — aligned at the bottom (y=500 to y=950)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 40, top: 20),
              color: const Color(0xFF040714), // Solid background at the bottom
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Glowing Piero+ Logo (pushed down)
                  CustomPaint(
                    painter: DisneyArcPainter(),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 24, left: 32, right: 32, bottom: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'PIERO',
                            style: MonoTextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3,
                              color: CupertinoColors.white,
                            ),
                          ),
                          Text(
                            '+',
                            style: MonoTextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: activeColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Main Headline
                  const Text(
                    'Series exclusivas, éxitos del cine, el deporte de ESPN y más',
                    textAlign: TextAlign.center,
                    style: MonoTextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      height: 1.3,
                      color: CupertinoColors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Subtitle
                  const Text(
                    'Ingresa tu correo para comenzar',
                    textAlign: TextAlign.center,
                    style: MonoTextStyle(
                      fontSize: 15,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Email textfield
                  SizedBox(
                    width: 400,
                    child: CupertinoTextField(
                      controller: _emailController,
                      placeholder: 'Correo electrónico',
                      placeholderStyle: const MonoTextStyle(
                        color: CupertinoColors.systemGrey,
                      ),
                      style: const MonoTextStyle(
                        color: CupertinoColors.white,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                      decoration: BoxDecoration(
                        color: const Color(0xFF31343E),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Subscribe Button
                  SizedBox(
                    width: 400,
                    child: CupertinoButton(
                      color: activeColor,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      borderRadius: BorderRadius.circular(4),
                      onPressed: _handleSubscribe,
                      child: const Text(
                        'SUSCRIBIRME AHORA',
                        style: MonoTextStyle(
                          color: CupertinoColors.black,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Disclaimer / annual plan link
                  const Text(
                    'Ahorra desde 30% en Disney+ Premium Anual.',
                    style: MonoTextStyle(
                      fontSize: 13,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedPlanIndex = 0;
                      });
                      _showDummyAlert('Detalles de Planes', 'Seleccionando el Plan Premium para visualizar sus detalles en la tabla.');
                    },
                    child: Text(
                      'Ver detalles de los planes',
                      style: MonoTextStyle(
                        fontSize: 13,
                        color: activeColor,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Local partner brands logo strip
                  Image.asset(
                    'assets/images/plataformas.png',
                    height: 28,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  /// 2. ESPN section with sports category items
  Widget _buildEspnSection() {
    final sportsCategories = [
      {'title': 'CHAMPIONS LEAGUE', 'subtitle': 'Fútbol Europeo'},
      {'title': 'ROLAND GARROS', 'subtitle': 'Tenis Grand Slam'},
      {'title': 'NBA FINALS', 'subtitle': 'Básquetbol'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F1424).withOpacity(0.5),
        border: Border.symmetric(
          horizontal: BorderSide(color: CupertinoColors.white.withOpacity(0.08), width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Special Live Event Banner Block
          Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Background Image
              Container(
                height: 220,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: StreamImages.espnBg,
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                  ),
                ),
              ),
              // Fade overlay
              Container(
                height: 220,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFF0A0F1D),
                      Color(0xCC0A0F1D),
                      CupertinoColors.transparent,
                    ],
                    stops: [0.0, 0.45, 1.0],
                  ),
                ),
              ),
              // Info Text over Live Section
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: SizedBox(
                  width: 280,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'ESPN',
                            style: MonoTextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: CupertinoColors.white,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const Text(' EN ', style: MonoTextStyle(color: CupertinoColors.systemGrey, fontSize: 12)),
                          Text(
                            'PIERO+',
                            style: MonoTextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: CupertinoTheme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Toda la cobertura del mundial las 24 horas: partidos en vivo, análisis y resúmenes exclusivos.',
                        style: MonoTextStyle(
                          fontSize: 12,
                          height: 1.3,
                          color: CupertinoColors.systemGrey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _handleSubscribe,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: CupertinoTheme.of(context).primaryColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'SUSCRIBIRME AHORA',
                            style: MonoTextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: CupertinoColors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Horizontal category items
          Padding(
            padding: const EdgeInsets.only(top: 16.0, bottom: 20.0),
            child: SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: sportsCategories.length,
                itemBuilder: (context, index) {
                  final cat = sportsCategories[index];
                  return GestureDetector(
                    onTap: () => _showDummyAlert('Transmisión Deportiva', 'Iniciando reproducción simulada de ${cat['title']}.'),
                    child: Container(
                      width: 160,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        image: DecorationImage(
                          image: StreamImages.sportCategory(index),
                          fit: BoxFit.cover,
                          colorFilter: ColorFilter.mode(
                            CupertinoColors.black.withOpacity(0.5),
                            BlendMode.darken,
                          ),
                        ),
                        border: Border.all(
                          color: CupertinoColors.white.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              cat['title']!,
                              textAlign: TextAlign.center,
                              style: const MonoTextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: CupertinoColors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              cat['subtitle']!,
                              style: const MonoTextStyle(
                                fontSize: 8,
                                color: CupertinoColors.systemGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 3. Top 10 Section with layered ranking numbers
  Widget _buildTop10Section() {
    final showNames = ['THE PUNISHER', 'SEND HELP', 'CYBER RUNNER', 'FILM FEST', 'SPACE QUEST'];
    final showAges = ['18+', '16+', '18+', '14+', '13+'];
    final showTags = ['Superhéroes', 'Comedia', 'Sci-fi', 'Documental', 'Aventura'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Top 10 Hoy',
            style: MonoTextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: CupertinoColors.white,
            ),
          ),
        ),
        SizedBox(
          height: 250,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 5,
            itemBuilder: (context, index) {
              final activeColor = CupertinoTheme.of(context).primaryColor;
              return GestureDetector(
                onTap: () => _showDummyAlert('Detalles del Show', 'Abriendo la ficha técnica y reproducción de "${showNames[index]}".'),
                child: Container(
                  width: 145,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C0F1D),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: CupertinoColors.white.withOpacity(0.08),
                      width: 1.0,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      // Poster Image area with stacked ribbon and watermark overlays
                      Stack(
                        children: [
                          // Poster Image
                          Container(
                            height: 185,
                            width: 145,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: StreamImages.moviePoster(index),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          // Gradient overlay on poster for title readability
                          Container(
                            height: 185,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  CupertinoColors.transparent,
                                  Color(0xCC000000),
                                  Color(0xFF000000),
                                ],
                                stops: [0.5, 0.9, 1.0],
                              ),
                            ),
                          ),
                          // Corner Ribbon Clipper
                          ClipPath(
                            clipper: TriangleClipper(),
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    activeColor.withOpacity(0.9),
                                    activeColor.withOpacity(0.1),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Dynamic Number inside Diagonal Ribbon
                          Positioned(
                            left: 8,
                            top: 5,
                            child: Text(
                              '${index + 1}',
                              style: MonoTextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: activeColor,
                              ),
                            ),
                          ),
                          // Disney+ Style ORIGINAL Watermark in top-right
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Text(
                              'ORIGINAL',
                              style: MonoTextStyle(
                                fontSize: 6.5,
                                fontWeight: FontWeight.bold,
                                color: CupertinoColors.white.withOpacity(0.7),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          // Movie stylized overlay title text
                          Positioned(
                            bottom: 8,
                            left: 8,
                            right: 8,
                            child: Text(
                              showNames[index],
                              textAlign: TextAlign.center,
                              style: MonoTextStyle(
                                fontSize: index == 1 ? 12 : 9.5,
                                fontWeight: FontWeight.w900,
                                color: index == 1 ? const Color(0xFFE5D595) : CupertinoColors.white,
                                letterSpacing: 0.5,
                                shadows: const [
                                  Shadow(
                                    blurRadius: 4.0,
                                    color: CupertinoColors.black,
                                    offset: Offset(0, 1.5),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Solid Black Bottom Metadata area
                      Expanded(
                        child: Container(
                          color: CupertinoColors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            children: [
                              // Rating Badge
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E2330),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: CupertinoColors.white.withOpacity(0.12),
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  showAges[index],
                                  style: const MonoTextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.bold,
                                    color: CupertinoColors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Genre/Year
                              Expanded(
                                child: Text(
                                  '2026 • ${showTags[index]}',
                                  style: const MonoTextStyle(
                                    fontSize: 8.5,
                                    color: CupertinoColors.systemGrey,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// 4. Choose your Plan comparison table
  Widget _buildPlanSelectionSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '¿Qué plan vas a elegir?',
            textAlign: TextAlign.center,
            style: MonoTextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: CupertinoColors.white,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Podrás modificarlo o cancelarlo cuando quieras.',
            textAlign: TextAlign.center,
            style: MonoTextStyle(
              fontSize: 12,
              color: CupertinoColors.systemGrey,
            ),
          ),
          const SizedBox(height: 25),

          // Plan Selection Pill Cards
          Row(
            children: [
              Expanded(
                child: _buildPlanSelectionCard(
                  index: 0,
                  name: 'PREMIUM',
                  badge: 'Más popular',
                  price: 'PEN 68,90/mes*',
                  description: 'ESPN, 4K, 4 pantallas simultáneas',
                  isSelected: _selectedPlanIndex == 0,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildPlanSelectionCard(
                  index: 1,
                  name: 'ESTÁNDAR',
                  badge: null,
                  price: 'PEN 49,90/mes*',
                  description: 'ESPN, Full HD, 2 pantallas simultáneas',
                  isSelected: _selectedPlanIndex == 1,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Feature Grid Table
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F1424).withOpacity(0.6),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: CupertinoColors.white.withOpacity(0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Plan anual: Disfruta de 12 meses al precio de 9**',
                  style: MonoTextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: CupertinoColors.systemGrey),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMatrixCell('PREMIUM ANUAL', 'PEN 577,90/año**', isHighlighted: _selectedPlanIndex == 0),
                    _buildMatrixCell('ESTÁNDAR ANUAL', 'PEN 418,90/año**', isHighlighted: _selectedPlanIndex == 1),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),

                // Row 1
                _buildComparisonRow(
                  label: 'Todos los canales de ESPN, torneos y eventos exclusivos por mes',
                  hasPremium: true,
                  hasStandard: false,
                ),
                // Row 2
                _buildComparisonRow(
                  label: 'Estrenos, películas exclusivas, clásicos, series originales y Pixar/Marvel',
                  hasPremium: true,
                  hasStandard: true,
                ),
                // Row 3
                _buildComparisonRow(
                  label: 'Calidad de video hasta 4K UHD/HDR y audio Dolby Atmos premium',
                  hasPremium: true,
                  hasStandard: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget _buildPlanSelectionCard({
    required int index,
    required String name,
    required String? badge,
    required String price,
    required String description,
    required bool isSelected,
  }) {
    final activeColor = CupertinoTheme.of(context).primaryColor;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlanIndex = index;
        });
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF16222F) : const Color(0xFF0F1424),
              border: Border.all(
                color: isSelected ? activeColor : CupertinoColors.white.withOpacity(0.08),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 4),
                Text(
                  name,
                  style: MonoTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: isSelected ? activeColor : CupertinoColors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  price,
                  style: const MonoTextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: CupertinoColors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const MonoTextStyle(
                    fontSize: 8.5,
                    height: 1.3,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
              ],
            ),
          ),

          // Badge tag
          if (badge != null)
            Positioned(
              top: -9,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: CupertinoColors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Más popular',
                  style: MonoTextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: CupertinoColors.black,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMatrixCell(String planTitle, String priceText, {required bool isHighlighted}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFF16222F) : CupertinoColors.transparent,
        border: Border.all(
          color: isHighlighted ? CupertinoTheme.of(context).primaryColor.withOpacity(0.5) : CupertinoColors.transparent,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            planTitle,
            style: const MonoTextStyle(fontSize: 8, color: CupertinoColors.systemGrey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            priceText,
            style: MonoTextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isHighlighted ? CupertinoTheme.of(context).primaryColor : CupertinoColors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow({
    required String label,
    required bool hasPremium,
    required bool hasStandard,
  }) {
    final activeColor = CupertinoTheme.of(context).primaryColor;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const MonoTextStyle(fontSize: 9.5, height: 1.3, color: CupertinoColors.white),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              // Premium Column check
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: _selectedPlanIndex == 0 ? const Color(0xFF16222F) : CupertinoColors.transparent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('PREMIUM: ', style: MonoTextStyle(fontSize: 7.5, color: CupertinoColors.systemGrey)),
                      Icon(
                        hasPremium ? CupertinoIcons.checkmark_alt : CupertinoIcons.minus,
                        color: hasPremium ? activeColor : CupertinoColors.systemGrey,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Standard Column check
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: _selectedPlanIndex == 1 ? const Color(0xFF16222F) : CupertinoColors.transparent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('ESTÁNDAR: ', style: MonoTextStyle(fontSize: 7.5, color: CupertinoColors.systemGrey)),
                      Icon(
                        hasStandard ? CupertinoIcons.checkmark_alt : CupertinoIcons.minus,
                        color: hasStandard ? activeColor : CupertinoColors.systemGrey,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Divider(),
        ],
      ),
    );
  }

  /// 5. Footer (Branded for Piero De la Cruz - No Disney reference)
  Widget _buildPieroFooter() {
    return Container(
      color: const Color(0xFF04060F),
      padding: const EdgeInsets.only(top: 40, left: 24, right: 24, bottom: 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Language Selector Button
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => _showDummyAlert('Idioma', 'Configuración de idioma: Español (Simulado).'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: CupertinoColors.systemGrey, width: 1.0),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.globe, color: CupertinoColors.white, size: 14),
                    SizedBox(width: 8),
                    Text(
                      'Español',
                      style: MonoTextStyle(fontSize: 12, color: CupertinoColors.white),
                    ),
                    SizedBox(width: 4),
                    Icon(CupertinoIcons.chevron_down, color: CupertinoColors.white, size: 10),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 25),

          const Text(
            'Más información',
            style: MonoTextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: CupertinoColors.white),
          ),
          const SizedBox(height: 15),

          // Footnotes links list
          _buildFooterLink('Términos de uso'),
          _buildFooterLink('Política de privacidad'),
          _buildFooterLink('Publicidad personalizada'),
          _buildFooterLink('Acuerdo de Suscripción'),
          _buildFooterLink('Complemento de Política de Privacidad'),

          const SizedBox(height: 15),
          const Divider(),
          const SizedBox(height: 15),

          // Interactive Collapsible list tiles (Custom iOS-like)
          _buildCollapsibleTile('Ayuda'),
          _buildCollapsibleTile('Marcas'),
          _buildCollapsibleTile('Colecciones'),

          const SizedBox(height: 30),

          // Social icons row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSocialIcon('X'),
              _buildSocialIcon('f'),
              _buildSocialIcon('ig'),
              _buildSocialIcon('tk'),
              _buildSocialIcon('yt'),
            ],
          ),

          const SizedBox(height: 30),

          // Custom Piero Logo at bottom
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'PIERO DE LA CRUZ',
                  style: MonoTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
                Text(
                  '+',
                  style: MonoTextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: CupertinoTheme.of(context).primaryColor.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Copyright disclaimer
          const Text(
            '© 2026 Piero De la Cruz. Todos los derechos reservados.\nEsta aplicación es una demostración educativa de interfaz de usuario de streaming (Laboratorio 10). Las imágenes utilizadas son de libre atribución.',
            textAlign: TextAlign.center,
            style: MonoTextStyle(
              fontSize: 10,
              height: 1.4,
              color: CupertinoColors.systemGrey2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterLink(String label) {
    return GestureDetector(
      onTap: () => _showDummyAlert('Enlace Legal', 'Redirigiendo a los términos simulados de: "$label".'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          label,
          style: const MonoTextStyle(fontSize: 12, color: CupertinoColors.systemGrey),
        ),
      ),
    );
  }

  Widget _buildCollapsibleTile(String title) {
    return GestureDetector(
      onTap: () => _showDummyAlert(title, 'Abriendo la sección interactiva expandible de "$title".'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14.0),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: CupertinoColors.white.withOpacity(0.05), width: 1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const MonoTextStyle(fontSize: 13, color: CupertinoColors.white),
            ),
            const Icon(
              CupertinoIcons.chevron_right,
              color: CupertinoColors.systemGrey,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialIcon(String label) {
    return GestureDetector(
      onTap: () => _showDummyAlert('Redes Sociales', 'Abriendo la cuenta oficial en red social para "$label".'),
      child: Container(
        width: 38,
        height: 38,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: CupertinoColors.systemGrey, width: 1),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const MonoTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: CupertinoColors.white,
          ),
        ),
      ),
    );
  }
}

/// A simple divider line mimicking material divider in cupertino style
class Divider extends StatelessWidget {
  const Divider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      color: CupertinoColors.white.withOpacity(0.08),
    );
  }
}

class TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
