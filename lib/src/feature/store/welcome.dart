import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/style/store_theme.dart';
import '../../core/helper/cash_data.dart';

class StoreEntry extends StatefulWidget {
  const StoreEntry({super.key, required this.home});
  final Widget home;
  @override
  State<StoreEntry> createState() => _StoreEntryState();
}

class _StoreEntryState extends State<StoreEntry> {
  late final Timer _timer;
  int stage = 0;
  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => stage = Cash.welcomed ? 2 : 1);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
      child: switch (stage) {
        0 => const Scaffold(
            key: ValueKey('splash'),
            body: Center(child: Reveal(child: Wordmark(size: 64)))),
        1 => Welcome(onDone: () async {
            try {
              await Cash.finishWelcome();
            } catch (_) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Welcome preference could not be saved.')));
              }
            }
            if (mounted) setState(() => stage = 2);
          }),
        _ => widget.home,
      });
}

class Welcome extends StatefulWidget {
  const Welcome({super.key, required this.onDone});
  final Future<void> Function() onDone;
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  final pages = PageController();
  int index = 0;
  bool leaving = false;
  static const slides = [
    (
      heroImage,
      'Discover your next device',
      'Explore the latest electronics in one place.'
    ),
    (
      'assets/storefront/smartwatch.webp',
      'Keep your favorites',
      'Save the products you like and revisit them on this device.'
    ),
    (
      'assets/storefront/laptop.webp',
      'Build your bag',
      'Add what you need and adjust quantities as you shop.'
    ),
  ];
  Future<void> finish() async {
    if (leaving) return;
    setState(() => leaving = true);
    await widget.onDone();
  }

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(children: [
                        Row(children: [
                          const Expanded(child: Wordmark()),
                          TextButton(
                              onPressed: finish, child: const Text('Skip'))
                        ]),
                        const SizedBox(height: 16),
                        Expanded(
                            child: PageView.builder(
                                controller: pages,
                                itemCount: slides.length,
                                onPageChanged: (v) => setState(() => index = v),
                                itemBuilder: (_, i) {
                                  final slide = slides[i];
                                  return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      child: Glass(
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: [
                                            Expanded(
                                                flex: 3,
                                                child: Image.asset(slide.$1,
                                                    fit: BoxFit.cover)),
                                            Flexible(
                                                flex: 2,
                                                child: SingleChildScrollView(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            24),
                                                    child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(slide.$2,
                                                              style: const TextStyle(
                                                                  fontSize: 32,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  height: 1.1,
                                                                  letterSpacing:
                                                                      -1.4)),
                                                          const SizedBox(
                                                              height: 10),
                                                          Text(slide.$3,
                                                              style:
                                                                  const TextStyle(
                                                                      color:
                                                                          mist,
                                                                      fontSize:
                                                                          16)),
                                                        ])))
                                          ])));
                                })),
                        const SizedBox(height: 20),
                        Row(children: [
                          for (var i = 0; i < slides.length; i++)
                            AnimatedContainer(
                                margin: const EdgeInsets.only(right: 5),
                                duration: const Duration(milliseconds: 190),
                                width: i == index ? 24 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                    color: i == index ? lilac : Colors.white38,
                                    borderRadius: BorderRadius.circular(6))),
                          const Spacer(),
                          FilledButton(
                              onPressed: leaving
                                  ? null
                                  : () => index == slides.length - 1
                                      ? finish()
                                      : pages.nextPage(
                                          duration:
                                              MediaQuery.disableAnimationsOf(
                                                      context)
                                                  ? Duration.zero
                                                  : const Duration(
                                                      milliseconds: 260),
                                          curve: Curves.easeOut),
                              child: Text(index == slides.length - 1
                                  ? 'Start shopping'
                                  : 'Continue'))
                        ])
                      ]))))));
}
