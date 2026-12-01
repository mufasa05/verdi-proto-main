import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../widgets/verdi_logo.dart';
import '../../state/auth_state.dart';

/// BladeAuthCard matching the exact high-end design specification:
/// - Screen-filling 8K agricultural estate background with golden sunlight
/// - Slanted diagonal laser blade with emerald gradient lighting
/// - Pixel-perfect brand header: "Verdi: Smart Agriculture. Better Tomorrow."
/// - Rounded pill form fields (borderRadius 24) with dark teal background & green accents
/// - Full-width Google authentication button with right arrow indicator
/// - Prominent green highlight headers ("Create Account", "Sign In", "Welcome to Verdi")
/// - 4 Feature badges at bottom ("Greater Food Security", "Fairer Markets", "More Transparency", "Sustainable Futures")
class BladeAuthCard extends StatefulWidget {
  final bool isSignUp;
  final ValueChanged<bool> onModeChanged;
  final AuthState authState;
  final GlobalKey<FormState> signInFormKey;
  final GlobalKey<FormState> signUpFormKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onToggleObscurePassword;
  final bool rememberMe;
  final ValueChanged<bool?> onToggleRememberMe;
  final VoidCallback onSubmit;
  final VoidCallback onGoogleAuth;
  final VoidCallback onAppleAuth;
  final VoidCallback onForgotPassword;
  final VoidCallback onDemoMode;
  final VoidCallback? onAdminPasskey;
  final bool Function(String) isValidInput;

  const BladeAuthCard({
    super.key,
    required this.isSignUp,
    required this.onModeChanged,
    required this.authState,
    required this.signInFormKey,
    required this.signUpFormKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onToggleObscurePassword,
    required this.rememberMe,
    required this.onToggleRememberMe,
    required this.onSubmit,
    required this.onGoogleAuth,
    required this.onAppleAuth,
    required this.onForgotPassword,
    required this.onDemoMode,
    this.onAdminPasskey,
    required this.isValidInput,
  });

  @override
  State<BladeAuthCard> createState() => _BladeAuthCardState();
}

class _BladeAuthCardState extends State<BladeAuthCard>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  late final AnimationController _tickerController;
  late final List<_AgParticle> _particles;

  bool _internalIsSignUp = false;
  Timer? _slideshowTimer;
  int _currentSlide = 0;

  // 5 High Quality Agriculture Images on continuous auto-slideshow
  static const List<String> _slides = [
    'assets/images/verdi_hero_field.jpg',      // High-res agricultural field
    'assets/images/verdi_farm_sunrise.jpg',     // Golden hour sunrise farm
    'assets/images/verdi_seedling_hands.jpg',   // Farmer seedling macro
    'assets/images/agri_drone.jpg',             // Autonomous farm field drone
    'assets/images/agri_satellite.jpg',         // Orbital pivot irrigation satellite
  ];

  @override
  void initState() {
    super.initState();
    _internalIsSignUp = widget.isSignUp;

    // Main Blade Slide Controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 640),
      value: widget.isSignUp ? 1.0 : 0.0,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubicEmphasized,
      reverseCurve: Curves.easeInOutCubicEmphasized.flipped,
    );

    _controller.addListener(() {
      final isPastHalf = _controller.value >= 0.5;
      if (isPastHalf != _internalIsSignUp) {
        setState(() {
          _internalIsSignUp = isPastHalf;
        });
      }
    });

    // Continuous Ticker Controller for subtle particles and laser energy nodes
    _tickerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();

    // Initialize subtle background particles
    final random = math.Random();
    _particles = List.generate(24, (index) {
      return _AgParticle(
        x: random.nextDouble(),
        y: random.nextDouble(),
        radius: random.nextDouble() * 2.5 + 1.0,
        speedY: random.nextDouble() * 0.05 + 0.02,
        speedX: (random.nextDouble() - 0.5) * 0.03,
        opacity: random.nextDouble() * 0.45 + 0.20,
        pulseOffset: random.nextDouble() * math.pi * 2,
      );
    });

    // Auto slideshow continuous rotation
    _slideshowTimer = Timer.periodic(const Duration(milliseconds: 4800), (_) {
      if (!mounted) return;
      setState(() {
        _currentSlide = (_currentSlide + 1) % _slides.length;
      });
    });
  }

  @override
  void didUpdateWidget(covariant BladeAuthCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSignUp != oldWidget.isSignUp) {
      if (widget.isSignUp) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _slideshowTimer?.cancel();
    _controller.dispose();
    _tickerController.dispose();
    super.dispose();
  }

  void _toggle() {
    final next = !widget.isSignUp;
    widget.onModeChanged(next);
    if (next) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 850;
        if (isWide) {
          return _buildWideBladeCard(constraints.maxWidth, constraints.maxHeight);
        } else {
          return _buildMobileBladeCard(constraints.maxWidth, constraints.maxHeight);
        }
      },
    );
  }

  // ===========================================================================
  // WIDE / DESKTOP / TABLET: DIAGONAL BLADE SCREEN-FILLING EXPERIENCE
  // ===========================================================================
  Widget _buildWideBladeCard(double availableWidth, double availableHeight) {
    final cardWidth = (availableWidth * 0.92).clamp(880.0, 1280.0);
    final cardHeight = (availableHeight * 0.90).clamp(660.0, 820.0);
    final halfWidth = cardWidth / 2;
    const slant = 54.0;
    final bladeWidth = cardWidth + slant;

    return Container(
      width: availableWidth,
      height: availableHeight,
      decoration: const BoxDecoration(
        color: Color(0xFF030D08),
        image: DecorationImage(
          image: AssetImage('assets/images/verdi_hero_field.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Center(
        child: Container(
          width: cardWidth,
          height: cardHeight,
          decoration: BoxDecoration(
            color: const Color(0xFF04120E).withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFF22C55E).withValues(alpha: 0.35),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.88),
                blurRadius: 52,
                offset: const Offset(0, 24),
              ),
              BoxShadow(
                color: const Color(0xFF16A34A).withValues(alpha: 0.30),
                blurRadius: 48,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // -------------------------------------------------------------
              // LAYER 1: REAL FORMS UNDERNEATH (MIRRORED, NO FADES)
              // -------------------------------------------------------------
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left Half: Sign Up Form
                    Expanded(
                      child: IgnorePointer(
                        ignoring: !_internalIsSignUp,
                        child: Center(
                          child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 42,
                              vertical: 24,
                            ),
                            child: _buildSignUpForm(),
                          ),
                        ),
                      ),
                    ),

                    // Right Half: Sign In Form
                    Expanded(
                      child: IgnorePointer(
                        ignoring: _internalIsSignUp,
                        child: Center(
                          child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 42,
                              vertical: 24,
                            ),
                            child: _buildSignInForm(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // -------------------------------------------------------------
              // LAYER 2: THE DIAGONAL SLIDING BLADE WITH HIGH-RES SLIDESHOW
              // -------------------------------------------------------------
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  final currentX =
                      (-halfWidth - (slant / 2)) + (_animation.value * cardWidth);

                  return Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: bladeWidth,
                    child: Transform.translate(
                      offset: Offset(currentX, 0),
                      child: ClipPath(
                        clipper: DiagonalParallelogramClipper(slant: slant),
                        child: child,
                      ),
                    ),
                  );
                },
                child: _buildBladeOverlay(bladeWidth, halfWidth, slant),
              ),

              // -------------------------------------------------------------
              // LAYER 3: DYNAMIC NEON LASER BLADE EDGE WITH ENERGY NODES
              // -------------------------------------------------------------
              AnimatedBuilder(
                animation: Listenable.merge([_animation, _tickerController]),
                builder: (context, child) {
                  final t = _animation.value;
                  double laserX;
                  if (t <= 0.5) {
                    laserX = halfWidth + (t * 2 * halfWidth);
                  } else {
                    laserX = (t - 0.5) * 2 * halfWidth;
                  }

                  return Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: DiagonalLaserPainter(
                          xOffset: laserX,
                          slant: slant,
                          height: cardHeight,
                          pulseProgress: _tickerController.value,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // THE BLADE OVERLAY (CONTINUOUS SLIDESHOW & CLEAN IMAGE DISPLAY)
  // ===========================================================================
  Widget _buildBladeOverlay(double bladeWidth, double halfWidth, double slant) {
    return Container(
      width: bladeWidth,
      decoration: const BoxDecoration(
        color: Color(0xFF02120C),
      ),
      child: Stack(
        children: [
          // 1. High-Quality 8K Agriculture Images slideshow
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 1400),
              child: Container(
                key: ValueKey<int>(_currentSlide),
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(_slides[_currentSlide]),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),

          // 2. Premium Emerald Vignette & Dark Contrast Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF02120C).withValues(alpha: 0.84),
                    const Color(0xFF041E14).withValues(alpha: 0.72),
                    const Color(0xFF020D08).withValues(alpha: 0.90),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // 3. Floating AgTech Bio-Luminescent Particle Canvas (Clean & Muted)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _tickerController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _ParticleCanvasPainter(
                    particles: _particles,
                    progress: _tickerController.value,
                  ),
                );
              },
            ),
          ),

          // 4. Dual Panes (Left & Right halves of the blade)
          Row(
            children: [
              // Left half of the blade (Visible in Sign Up mode)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
                  child: _buildWelcomeContent(
                    isSignUpBlade: true,
                  ),
                ),
              ),

              // Right half of the blade (Visible in Sign In mode)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
                  child: _buildWelcomeContent(
                    isSignUpBlade: false,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Welcome Content inside Blade Overlay
  Widget _buildWelcomeContent({required bool isSignUpBlade}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Spacer(),

        // Frosted Glass Verdi Leaf Logo Box (Matching Image Specification)
        Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(
            color: const Color(0xFF051D16).withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFF22C55E),
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF16A34A).withValues(alpha: 0.50),
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.eco, color: Color(0xFF22C55E), size: 36),
              const SizedBox(height: 2),
              Text(
                'Verdi',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Header: Welcome to Verdi (with green Verdi highlight)
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: GoogleFonts.outfit(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.85),
                  blurRadius: 14,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            children: const [
              TextSpan(text: 'Welcome to '),
              TextSpan(
                text: 'Verdi',
                style: TextStyle(color: Color(0xFF22C55E)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Subtitle: Helping growers track crops from field to harvest.
        Text(
          'Helping growers track crops from field to harvest.',
          style: GoogleFonts.outfit(
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF4ADE80),
            height: 1.35,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.8),
                blurRadius: 10,
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),

        // Body: Connecting farmers, buyers, transporters, and markets across the agriculture value chain.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Text(
            'Connecting farmers, buyers, transporters, and markets across the agriculture value chain.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.88),
              height: 1.48,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.8),
                  blurRadius: 8,
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 24),

        // Action CTA Button
        ElevatedButton(
          onPressed: _toggle,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF0F172A),
            elevation: 10,
            shadowColor: Colors.black.withValues(alpha: 0.6),
            padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isSignUpBlade ? '← Switch to Sign In' : 'Get Started',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Slide Indicator Dots (4 circular dots + 1 active green pill)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < _slides.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == _currentSlide ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == _currentSlide ? const Color(0xFF22C55E) : Colors.white38,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),

        const Spacer(),

        // 4 Feature Badges at Bottom (Matching attached image specification)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildFeatureBadge(
              icon: Icons.eco_outlined,
              label: 'Greater\nFood Security',
            ),
            _buildFeatureBadge(
              icon: Icons.handshake_outlined,
              label: 'Fairer\nMarkets',
            ),
            _buildFeatureBadge(
              icon: Icons.verified_user_outlined,
              label: 'More\nTransparency',
            ),
            _buildFeatureBadge(
              icon: Icons.energy_savings_leaf_outlined,
              label: 'Sustainable\nFutures',
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  // Feature Badge Widget
  Widget _buildFeatureBadge({
    required IconData icon,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF052017).withValues(alpha: 0.8),
            border: Border.all(
              color: const Color(0xFF22C55E),
              width: 1.5,
            ),
          ),
          child: Icon(icon, color: const Color(0xFF22C55E), size: 18),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 10.5,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // MOBILE / NARROW LAYOUT
  // ===========================================================================
  Widget _buildMobileBladeCard(double availableWidth, double availableHeight) {
    const mobileSlant = 24.0;
    final isShortScreen = availableHeight < 750;
    final topHeaderHeight = isShortScreen ? 165.0 : 210.0;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      color: const Color(0xFF030D08),
      child: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Visual Section with Diagonal Slanted Cut & Glowing Laser
              Stack(
                children: [
                  ClipPath(
                    clipper: _MobileDiagonalTopClipper(slant: mobileSlant),
                    child: Container(
                      height: topHeaderHeight,
                      decoration: const BoxDecoration(color: Color(0xFF02120C)),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 1400),
                              child: Container(
                                key: ValueKey<int>(_currentSlide),
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage(_slides[_currentSlide]),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withValues(alpha: 0.70),
                                    Colors.black.withValues(alpha: 0.88),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: isShortScreen ? 44 : 54,
                                    height: isShortScreen ? 44 : 54,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Center(
                                      child: VerdiLogo(size: isShortScreen ? 28 : 34),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  RichText(
                                    text: TextSpan(
                                      style: GoogleFonts.outfit(
                                        fontSize: isShortScreen ? 20 : 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                      children: const [
                                        TextSpan(text: 'Welcome to '),
                                        TextSpan(
                                          text: 'Verdi',
                                          style: TextStyle(color: Color(0xFF22C55E)),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Helping growers track crops from field to harvest.',
                                    style: GoogleFonts.outfit(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF4ADE80),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      for (int i = 0; i < _slides.length; i++)
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 350),
                                          margin: const EdgeInsets.symmetric(horizontal: 3),
                                          width: i == _currentSlide ? 16 : 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: i == _currentSlide ? const Color(0xFF22C55E) : Colors.white38,
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Mobile Diagonal Laser Line
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: mobileSlant + 4,
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _MobileLaserDividerPainter(slant: mobileSlant),
                      ),
                    ),
                  ),
                ],
              ),

              // Switcher Tab Pill
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: widget.isSignUp ? _toggle : null,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: !widget.isSignUp
                                  ? const Color(0xFF16A34A).withValues(alpha: 0.3)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              border: !widget.isSignUp
                                  ? Border.all(color: const Color(0xFF4ADE80), width: 1.5)
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                'Sign In',
                                style: TextStyle(
                                  color: !widget.isSignUp ? const Color(0xFF4ADE80) : Colors.white70,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: !widget.isSignUp ? _toggle : null,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: widget.isSignUp
                                  ? const Color(0xFF16A34A).withValues(alpha: 0.3)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              border: widget.isSignUp
                                  ? Border.all(color: const Color(0xFF4ADE80), width: 1.5)
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                'Register',
                                style: TextStyle(
                                  color: widget.isSignUp ? const Color(0xFF4ADE80) : Colors.white70,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Form Area
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: _internalIsSignUp ? _buildSignUpForm() : _buildSignInForm(),
              ),
              SizedBox(height: bottomInset > 0 ? bottomInset + 20 : 32),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // REAL SIGN IN FORM
  // ===========================================================================
  Widget _buildSignInForm() {
    return Form(
      key: widget.signInFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Brand Header Inside Card
          _buildFormHeaderBrand(),
          const SizedBox(height: 16),

          // Title: Sign In
          RichText(
            text: TextSpan(
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
              children: const [
                TextSpan(text: 'Sign '),
                TextSpan(
                  text: 'In',
                  style: TextStyle(color: Color(0xFF22C55E)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Enter your credentials to access your agricultural network.',
            style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.70)),
          ),
          const SizedBox(height: 20),

          // PROMINENT GOOGLE SIGN IN OPTION
          _buildGoogleAuthButton(
            label: 'Sign in with Google',
            onPressed: widget.onGoogleAuth,
          ),
          const SizedBox(height: 16),

          // Divider
          _buildDividerRow('or continue with email'),
          const SizedBox(height: 16),

          // Email Input
          TextFormField(
            controller: widget.emailController,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter your email or phone';
              }
              if (!widget.isValidInput(value)) {
                return 'Enter a valid email address or phone number';
              }
              return null;
            },
            decoration: _buildInputDecoration(
              labelText: 'Email Address or Phone',
              hintText: 'grower@verdi.ag',
              icon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 14),

          // Password Input
          TextFormField(
            controller: widget.passwordController,
            obscureText: widget.obscurePassword,
            validator: (value) => (value == null || value.length < 6)
                ? 'Password must be at least 6 characters'
                : null,
            decoration: _buildInputDecoration(
              labelText: 'Password',
              hintText: '••••••••',
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  widget.obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: widget.obscurePassword ? Colors.white60 : const Color(0xFF4ADE80),
                  size: 19,
                ),
                onPressed: widget.onToggleObscurePassword,
                tooltip: widget.obscurePassword ? 'Show password' : 'Hide password',
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Remember Me & Forgot Password
          Row(
            children: [
              SizedBox(
                height: 22,
                width: 22,
                child: Checkbox(
                  value: widget.rememberMe,
                  activeColor: const Color(0xFF16A34A),
                  side: const BorderSide(color: Colors.white60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  onChanged: widget.onToggleRememberMe,
                ),
              ),
              const SizedBox(width: 6),
              const Text('Remember me', style: TextStyle(color: Colors.white70, fontSize: 12)),
              const Spacer(),
              TextButton(
                onPressed: widget.onForgotPassword,
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(color: Color(0xFF4ADE80), fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Sign In Submit Button
          _buildSubmitButton(
            label: 'Sign In →',
            isLoading: widget.authState.isLoading,
            onPressed: widget.onSubmit,
          ),
          const SizedBox(height: 14),

          // Toggle link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Don't have an account?",
                style: TextStyle(color: Colors.white.withValues(alpha: 0.70), fontSize: 12.5),
              ),
              TextButton(
                onPressed: _toggle,
                child: const Text(
                  'Sign Up',
                  style: TextStyle(
                    color: Color(0xFF22C55E),
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),

          // Offline Demo & Admin Passkey
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                onPressed: widget.onDemoMode,
                icon: const Icon(Icons.explore_outlined, size: 14, color: Color(0xFFF59E0B)),
                label: const Text(
                  'Offline Demo',
                  style: TextStyle(color: Color(0xFFF59E0B), fontSize: 11.5),
                ),
              ),
              if (widget.onAdminPasskey != null) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: widget.onAdminPasskey,
                  icon: const Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 14,
                    color: Color(0xFF64748B),
                  ),
                  label: const Text(
                    'Admin Passkey',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 11.5),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // REAL SIGN UP FORM
  // ===========================================================================
  Widget _buildSignUpForm() {
    return Form(
      key: widget.signUpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Brand Header Inside Card
          _buildFormHeaderBrand(),
          const SizedBox(height: 16),

          // Title: Create Account (with green Account highlight)
          RichText(
            text: TextSpan(
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
              children: const [
                TextSpan(text: 'Create '),
                TextSpan(
                  text: 'Account',
                  style: TextStyle(color: Color(0xFF22C55E)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Join thousands of farmers, buyers and markets across the agriculture chain.',
            style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.70)),
          ),
          const SizedBox(height: 20),

          // PROMINENT GOOGLE SIGN UP OPTION
          _buildGoogleAuthButton(
            label: 'Sign up with Google',
            onPressed: widget.onGoogleAuth,
          ),
          const SizedBox(height: 16),

          // Divider
          _buildDividerRow('or register with email'),
          const SizedBox(height: 16),

          // Full Name Input
          TextFormField(
            controller: widget.nameController,
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'Enter your full name'
                : null,
            decoration: _buildInputDecoration(
              labelText: 'Full Name',
              hintText: 'Tendai Moyo',
              icon: Icons.person_outline,
            ),
          ),
          const SizedBox(height: 14),

          // Email Input
          TextFormField(
            controller: widget.emailController,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter your email address';
              }
              if (!widget.isValidInput(value)) {
                return 'Enter a valid email address or phone number';
              }
              return null;
            },
            decoration: _buildInputDecoration(
              labelText: 'Work Email or Phone',
              hintText: 'user@verdi.ag',
              icon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 14),

          // Password Input
          TextFormField(
            controller: widget.passwordController,
            obscureText: widget.obscurePassword,
            validator: (value) => (value == null || value.length < 6)
                ? 'Password must be at least 6 characters'
                : null,
            decoration: _buildInputDecoration(
              labelText: 'Set Password',
              hintText: '••••••••',
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  widget.obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: widget.obscurePassword ? Colors.white60 : const Color(0xFF4ADE80),
                  size: 19,
                ),
                onPressed: widget.onToggleObscurePassword,
                tooltip: widget.obscurePassword ? 'Show password' : 'Hide password',
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Sign Up Action Button
          _buildSubmitButton(
            label: 'Next: Choose Stakeholder Role →',
            isLoading: widget.authState.isLoading,
            onPressed: widget.onSubmit,
          ),
          const SizedBox(height: 14),

          // Toggle link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Already have an account?',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.70), fontSize: 12.5),
              ),
              TextButton(
                onPressed: _toggle,
                child: const Text(
                  'Sign In',
                  style: TextStyle(
                    color: Color(0xFF22C55E),
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Top Left Brand Logo Header inside the Card
  Widget _buildFormHeaderBrand() {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFF22C55E).withValues(alpha: 0.20),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFF22C55E).withValues(alpha: 0.5),
              width: 1.2,
            ),
          ),
          child: const Icon(Icons.eco, color: Color(0xFF22C55E), size: 20),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Verdi',
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              'Smart Agriculture. Better Tomorrow.',
              style: GoogleFonts.outfit(
                color: Colors.white.withValues(alpha: 0.60),
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Custom Input Decoration matching image specification
  InputDecoration _buildInputDecoration({
    required String labelText,
    required String hintText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      labelStyle: const TextStyle(color: Colors.white70, fontSize: 13),
      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 13),
      prefixIcon: Icon(icon, size: 19, color: Colors.white70),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFF071913),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: Color(0xFF1B3B30), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: Color(0xFF22C55E), width: 1.8),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: Color(0xFF1B3B30), width: 1.2),
      ),
    );
  }

  // ===========================================================================
  // GOOGLE AUTH BUTTON WITH RIGHT ARROW
  // ===========================================================================
  Widget _buildGoogleAuthButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(30),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            child: Row(
              children: [
                const _GoogleIcon(),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: GoogleFonts.outfit(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    letterSpacing: 0.2,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward,
                  size: 18,
                  color: Color(0xFF0F172A),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDividerRow(String text) {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.20))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 11.5,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.20))),
      ],
    );
  }

  Widget _buildSubmitButton({
    required String label,
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF16A34A).withValues(alpha: 0.45),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      label,
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        letterSpacing: 0.4,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// AGTECH BIO-LUMINESCENT PARTICLE MODEL & CANVAS PAINTER
// =============================================================================
class _AgParticle {
  double x;
  double y;
  double radius;
  double speedY;
  double speedX;
  double opacity;
  double pulseOffset;

  _AgParticle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speedY,
    required this.speedX,
    required this.opacity,
    required this.pulseOffset,
  });
}

class _ParticleCanvasPainter extends CustomPainter {
  final List<_AgParticle> particles;
  final double progress;

  _ParticleCanvasPainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final currentY = (p.y - (progress * p.speedY)) % 1.0;
      final currentX = (p.x + math.sin((progress * math.pi * 2) + p.pulseOffset) * p.speedX) % 1.0;

      final px = currentX * size.width;
      final py = currentY * size.height;

      final pulseOpacity = (p.opacity + math.sin(progress * math.pi * 4 + p.pulseOffset) * 0.25).clamp(0.1, 0.9);

      // Particle outer glow
      final glowPaint = Paint()
        ..color = const Color(0xFF4ADE80).withValues(alpha: pulseOpacity * 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(Offset(px, py), p.radius * 2.0, glowPaint);

      // Core particle
      final corePaint = Paint()
        ..color = Color.lerp(const Color(0xFF86EFAC), const Color(0xFF22D3EE), (p.x + progress) % 1.0)!
            .withValues(alpha: pulseOpacity);
      canvas.drawCircle(Offset(px, py), p.radius, corePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleCanvasPainter oldDelegate) => true;
}

// =============================================================================
// DIAGONAL PARALLELOGRAM CLIPPER FOR THE SLIDING BLADE
// =============================================================================
class DiagonalParallelogramClipper extends CustomClipper<Path> {
  final double slant;
  DiagonalParallelogramClipper({required this.slant});

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(slant, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width - slant, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant DiagonalParallelogramClipper oldClipper) =>
      slant != oldClipper.slant;
}

// =============================================================================
// DIAGONAL NEON LASER BLADE PAINTER WITH TRAVELING ENERGY NODES
// =============================================================================
class DiagonalLaserPainter extends CustomPainter {
  final double xOffset;
  final double slant;
  final double height;
  final double pulseProgress;

  DiagonalLaserPainter({
    required this.xOffset,
    required this.slant,
    required this.height,
    required this.pulseProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final xTop = xOffset + (slant / 2);
    final xBottom = xOffset - (slant / 2);

    final pTop = Offset(xTop, 0);
    final pBottom = Offset(xBottom, height);

    // 1. Wide Ambient Glow
    final glowPaint = Paint()
      ..color = const Color(0xFF22C55E).withValues(alpha: 0.45)
      ..strokeWidth = 20.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    canvas.drawLine(pTop, pBottom, glowPaint);

    // 2. Vibrant Emerald Neon Line
    final neonPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF22C55E),
          Color(0xFF4ADE80),
          Color(0xFF10B981),
          Color(0xFF22C55E),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromPoints(pTop, pBottom))
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawLine(pTop, pBottom, neonPaint);

    // 3. Crisp Bright White-Emerald Laser Core
    final corePaint = Paint()
      ..color = const Color(0xFFDCFCE7)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(pTop, pBottom, corePaint);

    // 4. Traveling Energy Spark Nodes along the laser slash edge
    for (int i = 0; i < 3; i++) {
      final nodeT = (pulseProgress + (i / 3.0)) % 1.0;
      final nodePos = Offset.lerp(pTop, pBottom, nodeT)!;
      final nodeAlpha = math.sin(nodeT * math.pi);

      // Node aura
      canvas.drawCircle(
        nodePos,
        12.0 * nodeAlpha,
        Paint()
          ..color = const Color(0xFF4ADE80).withValues(alpha: 0.45 * nodeAlpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );

      // Node core spark
      canvas.drawCircle(
        nodePos,
        3.5 * nodeAlpha,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant DiagonalLaserPainter oldDelegate) => true;
}

// =============================================================================
// MOBILE DIAGONAL CLIPPERS & PAINTERS
// =============================================================================
class _MobileDiagonalTopClipper extends CustomClipper<Path> {
  final double slant;
  _MobileDiagonalTopClipper({required this.slant});

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height - slant);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _MobileDiagonalTopClipper oldClipper) =>
      slant != oldClipper.slant;
}

class _MobileLaserDividerPainter extends CustomPainter {
  final double slant;
  _MobileLaserDividerPainter({required this.slant});

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Offset(0, size.height - slant);
    final p2 = Offset(size.width, size.height);

    final glowPaint = Paint()
      ..color = const Color(0xFF4ADE80).withValues(alpha: 0.45)
      ..strokeWidth = 10.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawLine(p1, p2, glowPaint);

    final neonPaint = Paint()
      ..color = const Color(0xFF22C55E)
      ..strokeWidth = 3.5;
    canvas.drawLine(p1, p2, neonPaint);

    final corePaint = Paint()
      ..color = const Color(0xFFDCFCE7)
      ..strokeWidth = 1.8;
    canvas.drawLine(p1, p2, corePaint);
  }

  @override
  bool shouldRepaint(covariant _MobileLaserDividerPainter oldDelegate) =>
      slant != oldDelegate.slant;
}

// =============================================================================
// CRISP GOOGLE ICON WITH 4 AUTHENTIC BRAND COLORS
// =============================================================================
class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(
        painter: _GoogleIconPainter(),
      ),
    );
  }
}

class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = size.width * 0.22;

    final rect = Rect.fromCircle(center: center, radius: radius - (strokeWidth / 2));

    // Red sector (top-left)
    final redPaint = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 3.14159 * 1.15, 3.14159 * 0.55, false, redPaint);

    // Yellow sector (bottom-left)
    final yellowPaint = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 3.14159 * 0.70, 3.14159 * 0.45, false, yellowPaint);

    // Green sector (bottom-right)
    final greenPaint = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 3.14159 * 0.15, 3.14159 * 0.55, false, greenPaint);

    // Blue sector & horizontal bar (right)
    final bluePaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, -3.14159 * 0.30, 3.14159 * 0.45, false, bluePaint);

    // Blue horizontal crossbar
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx - (radius * 0.1),
        center.dy - (strokeWidth / 2),
        radius * 1.05,
        strokeWidth,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
