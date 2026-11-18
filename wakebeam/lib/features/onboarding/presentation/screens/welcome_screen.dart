import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.onStart});

  final Future<void> Function() onStart;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _page = 0;

  static const _pages = [
    _OnboardingPage(
      title: 'Hubungkan Perangkat IoT',
      mascot: 'assets/images/wakebeam_iot_mascot.png',
      description: [
        _DescriptionPart('Sambungkan '),
        _DescriptionPart('Wakebeam!', highlighted: true),
        _DescriptionPart(' dengan\nperangkat IoT secara cepat via Wi-Fi.'),
      ],
    ),
    _OnboardingPage(
      title: 'Atur Alarm Fleksibel',
      mascot: 'assets/images/wakebeam_alarm_mascot.png',
      description: [
        _DescriptionPart(
          'Sesuaikan jam alarm, nada\ndering dan juga kustomisasi\ngambar perangkat IoT.',
        ),
      ],
    ),
    _OnboardingPage(
      title: 'Bangun Tepat Waktu',
      mascot: 'assets/images/wakebeam_welcome_mascot.png',
      description: [
        _DescriptionPart('Mulai hari dengan\n'),
        _DescriptionPart('Wakebeam! ', highlighted: true),
        _DescriptionPart('Dapatkan\nenergi positif setiap pagi!'),
      ],
    ),
  ];

  Future<void> _next() async {
    if (_page < _pages.length - 1) {
      setState(() => _page++);
      return;
    }
    await widget.onStart();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(child: _buildPageContent(_pages[_page])),
              _buildPageIndicator(),
              Padding(
                padding: const EdgeInsets.fromLTRB(34, 14, 34, 28),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _next,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC900),
                      foregroundColor: Colors.black,
                      elevation: 2,
                      shadowColor: const Color(0x40FFC900),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(_page == _pages.length - 1 ? 'Mulai' : 'Lanjut'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (_page > 0)
              InkWell(
                onTap: () => setState(() => _page--),
                child: const Row(
                  children: [
                    Icon(Icons.chevron_left, color: Color(0xFF858585), size: 20),
                    Text(
                      'Kembali',
                      style: TextStyle(color: Color(0xFF858585), fontSize: 16),
                    ),
                  ],
                ),
              )
            else
              const SizedBox(width: 80),
            if (_page < _pages.length - 1)
              InkWell(
                onTap: widget.onStart,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Lewati',
                    style: TextStyle(color: Color(0xFF858585), fontSize: 16),
                  ),
                ),
              )
            else
              const SizedBox(width: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent(_OnboardingPage page) {
    return Column(
      children: [
        const Spacer(flex: 5),
        Image.asset(page.mascot, width: 190, height: 190, fit: BoxFit.contain),
        const SizedBox(height: 48),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF111111),
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 38),
          child: Text.rich(
            TextSpan(
              style: const TextStyle(
                color: Color(0xFF858585),
                fontSize: 18,
                height: 1.4,
                fontWeight: FontWeight.w400,
              ),
              children: [
                for (final part in page.description)
                  TextSpan(
                    text: part.text,
                    style: part.highlighted
                        ? const TextStyle(
                            color: Color(0xFFFFC900),
                            fontWeight: FontWeight.w700,
                          )
                        : null,
                  ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const Spacer(flex: 4),
      ],
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        final selected = index == _page;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: selected ? 28 : 11,
          height: 11,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFC900) : const Color(0xFFCDD4DE),
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }
}

class _OnboardingPage {
  const _OnboardingPage({
    required this.title,
    required this.mascot,
    required this.description,
  });

  final String title;
  final String mascot;
  final List<_DescriptionPart> description;
}

class _DescriptionPart {
  const _DescriptionPart(this.text, {this.highlighted = false});

  final String text;
  final bool highlighted;
}
