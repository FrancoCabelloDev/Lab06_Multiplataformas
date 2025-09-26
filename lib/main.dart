import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator (UI only)',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontWeight: FontWeight.w700),
          displayMedium: TextStyle(fontWeight: FontWeight.w700),
          headlineSmall: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      home: const CalculatorUIScreen(),
    );
  }
}

class CalculatorUIScreen extends StatelessWidget {
  const CalculatorUIScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              cs.primaryContainer.withOpacity(0.35),
              cs.secondaryContainer.withOpacity(0.25),
              cs.surfaceContainerHighest.withOpacity(0.2),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;
              final maxPanelWidth = isWide ? 520.0 : 720.0;

              final content = isWide
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: maxPanelWidth),
                              child: const _DisplayPanel(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 28),
                        Flexible(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: maxPanelWidth),
                              child: const _KeypadPanel(),
                            ),
                          ),
                        ),
                      ],
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      child: Column(
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: maxPanelWidth),
                            child: const _DisplayPanel(),
                          ),
                          const SizedBox(height: 20),
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: maxPanelWidth),
                            child: const _KeypadPanel(),
                          ),
                        ],
                      ),
                    );

              // ✅ Sin barra superior (_HeaderBar) ni chips bajo el display
              return content;
            },
          ),
        ),
      ),
    );
  }
}

class _DisplayPanel extends StatelessWidget {
  const _DisplayPanel();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isNarrow = MediaQuery.of(context).size.width < 380;

    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest.withOpacity(0.7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Display',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                    letterSpacing: 0.4,
                  ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surface.withOpacity(0.8),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cs.outlineVariant.withOpacity(0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Línea de operación previa (mock)
                  Opacity(
                    opacity: 0.6,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        '123 × 7 + 5',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: isNarrow ? 16 : 18,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Resultado (mock)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '861',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: isNarrow ? 48 : 64,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeypadPanel extends StatelessWidget {
  const _KeypadPanel();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest.withOpacity(0.7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: cs.outlineVariant.withOpacity(0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Teclado',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                    letterSpacing: 0.4,
                  ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                // Reglas de responsividad
                final w = constraints.maxWidth;
                final isCompact = w < 360;
                final isComfort = w >= 360 && w < 640;

                final buttonHeight = isCompact ? 52.0 : (isComfort ? 64.0 : 76.0);
                final textSize = isCompact ? 18.0 : (isComfort ? 22.0 : 26.0);
                final opTextSize = textSize + 2;

                // ✅ Solo operaciones principales (sin ± ni %)
                final buttons = <_BtnSpec>[
                  _BtnSpec('C', variant: _BtnVariant.tonal),
                  _BtnSpec.spacer(),
                  _BtnSpec.spacer(),
                  _BtnSpec('÷', variant: _BtnVariant.primary),

                  _BtnSpec('7'),
                  _BtnSpec('8'),
                  _BtnSpec('9'),
                  _BtnSpec('×', variant: _BtnVariant.primary),

                  _BtnSpec('4'),
                  _BtnSpec('5'),
                  _BtnSpec('6'),
                  _BtnSpec('-', variant: _BtnVariant.primary),

                  _BtnSpec('1'),
                  _BtnSpec('2'),
                  _BtnSpec('3'),
                  _BtnSpec('+', variant: _BtnVariant.primary),

                  _BtnSpec('0', span: 2),
                  _BtnSpec('.'),
                  _BtnSpec('=', variant: _BtnVariant.filled),
                ];

                return _ResponsiveGrid(
                  columns: 4,
                  gap: 10,
                  children: buttons.map((b) {
                    if (b.isSpacer) {
                      return const SizedBox.shrink();
                    }
                    final isOperator = ['÷', '×', '-', '+', '='].contains(b.label);
                    final size = isOperator ? opTextSize : textSize;
                    return _CalcButton(
                      label: b.label,
                      height: buttonHeight,
                      variant: b.variant,
                      textSize: size,
                      span: b.span,
                      onTap: () {},
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Modelo de botón (para grid)
class _BtnSpec {
  final String label;
  final _BtnVariant variant;
  final int span;
  final bool isSpacer;
  const _BtnSpec(this.label, {this.variant = _BtnVariant.outlined, this.span = 1})
      : isSpacer = false;

  const _BtnSpec._spacer()
      : label = '',
        variant = _BtnVariant.outlined,
        span = 1,
        isSpacer = true;

  factory _BtnSpec.spacer() => const _BtnSpec._spacer();
}

enum _BtnVariant { outlined, tonal, primary, filled }

/// Grid responsivo con soporte de "span" horizontal.
class _ResponsiveGrid extends StatelessWidget {
  final int columns;
  final double gap;
  final List<Widget> children;

  const _ResponsiveGrid({
    super.key,
    required this.columns,
    required this.gap,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[];
    int i = 0;
    while (i < children.length) {
      int used = 0;
      final rowChildren = <Widget>[];
      while (i < children.length && used < columns) {
        final child = children[i];
        int span = 1;
        if (child is _CalcButton) span = child.span;
        if (used + span > columns) break;
        rowChildren.add(Expanded(flex: span, child: child));
        used += span;
        i++;
      }
      if (used < columns) {
        rowChildren.add(Expanded(flex: columns - used, child: const SizedBox.shrink()));
      }
      tiles.add(Row(children: _withGaps(rowChildren, gap)));
      tiles.add(SizedBox(height: gap));
    }
    if (tiles.isNotEmpty) tiles.removeLast();
    return Column(children: tiles);
  }

  List<Widget> _withGaps(List<Widget> items, double gap) {
    final out = <Widget>[];
    for (var j = 0; j < items.length; j++) {
      out.add(items[j]);
      if (j != items.length - 1) out.add(SizedBox(width: gap));
    }
    return out;
  }
}

/// Botón con variantes visuales y estados hover/pressed para web.
class _CalcButton extends StatefulWidget {
  final String label;
  final double height;
  final _BtnVariant variant;
  final double textSize;
  final int span;
  final VoidCallback onTap;

  const _CalcButton({
    super.key,
    required this.label,
    required this.height,
    required this.variant,
    required this.textSize,
    required this.onTap,
    this.span = 1,
  });

  @override
  State<_CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<_CalcButton> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // Colores por variante
    Color bg;
    Color fg;
    Color border;
    switch (widget.variant) {
      case _BtnVariant.outlined:
        bg = cs.surface;
        fg = cs.onSurface;
        border = cs.outlineVariant.withOpacity(0.7);
        break;
      case _BtnVariant.tonal:
        bg = cs.secondaryContainer;
        fg = cs.onSecondaryContainer;
        border = cs.secondary.withOpacity(0.15);
        break;
      case _BtnVariant.primary:
        bg = cs.primaryContainer;
        fg = cs.onPrimaryContainer;
        border = cs.primary.withOpacity(0.2);
        break;
      case _BtnVariant.filled:
        bg = cs.primary;
        fg = cs.onPrimary;
        border = cs.primary;
        break;
    }

    if (_hover) bg = _mix(bg, cs.primary.withOpacity(0.08));
    if (_pressed) bg = _mix(bg, cs.primary.withOpacity(0.16));

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          height: widget.height,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: 1),
            boxShadow: [
              if (!_pressed)
                BoxShadow(
                  color: cs.shadow.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: widget.textSize,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }

  Color _mix(Color a, Color b) {
    return Color.fromARGB(
      255,
      ((a.red + b.red) / 2).round(),
      ((a.green + b.green) / 2).round(),
      ((a.blue + b.blue) / 2).round(),
    );
  }
}
