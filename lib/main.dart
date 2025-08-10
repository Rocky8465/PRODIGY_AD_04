import 'package:flutter/material.dart';

void main() {
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color seed = Color(0xFF6C63FF);
    return MaterialApp(
      title: 'Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        useMaterial3: true,
        textTheme: const TextTheme(
          headlineLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
          headlineMedium: TextStyle(fontWeight: FontWeight.w700),
          titleMedium: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      home: const TicTacToePage(),
    );
  }
}

class TicTacToePage extends StatefulWidget {
  const TicTacToePage({super.key});

  @override
  State<TicTacToePage> createState() => _TicTacToePageState();
}

class _TicTacToePageState extends State<TicTacToePage> with SingleTickerProviderStateMixin {
  static const int boardSize = 9; // 3x3

  final List<String?> _board = List<String?>.filled(boardSize, null);
  String _currentPlayer = 'X';
  String? _winner; // 'X' | 'O' | 'Draw' | null
  List<int> _winningLine = <int>[];

  static const List<List<int>> _lines = <List<int>>[
    // rows
    <int>[0, 1, 2],
    <int>[3, 4, 5],
    <int>[6, 7, 8],
    // cols
    <int>[0, 3, 6],
    <int>[1, 4, 7],
    <int>[2, 5, 8],
    // diagonals
    <int>[0, 4, 8],
    <int>[2, 4, 6],
  ];

  void _reset() {
    setState(() {
      for (int i = 0; i < boardSize; i++) {
        _board[i] = null;
      }
      _currentPlayer = 'X';
      _winner = null;
      _winningLine = <int>[];
    });
  }

  void _handleTap(int index) {
    if (_board[index] != null || _winner != null) return;
    setState(() {
      _board[index] = _currentPlayer;
      _evaluateBoard();
      if (_winner == null) {
        _currentPlayer = _currentPlayer == 'X' ? 'O' : 'X';
      }
    });
  }

  void _evaluateBoard() {
    for (final List<int> line in _lines) {
      final String? a = _board[line[0]];
      final String? b = _board[line[1]];
      final String? c = _board[line[2]];
      if (a != null && a == b && b == c) {
        _winner = a; // 'X' or 'O'
        _winningLine = line;
        return;
      }
    }
    if (_board.every((String? v) => v != null)) {
      _winner = 'Draw';
    }
  }

  String _statusText() {
    if (_winner == 'Draw') return "It's a draw!";
    if (_winner == 'X' || _winner == 'O') return 'Player $_winner wins!';
    return 'Player $_currentPlayer\'s turn';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              scheme.primaryContainer.withOpacity(0.65),
              scheme.secondaryContainer.withOpacity(0.65),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: _GlassCard(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text('Tic Tac Toe', style: Theme.of(context).textTheme.headlineMedium),
                            ElevatedButton.icon(
                              onPressed: _reset,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reset'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: scheme.primary,
                                foregroundColor: scheme.onPrimary,
                                shape: const StadiumBorder(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _TurnChips(currentPlayer: _currentPlayer, winner: _winner),
                        const SizedBox(height: 16),
                        LayoutBuilder(
                          builder: (BuildContext context, BoxConstraints constraints) {
                            final double size = constraints.maxWidth; // square board
                            return Center(
                              child: SizedBox(
                                width: size,
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: _buildBoard(scheme),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        _StatusBanner(text: _statusText()),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBoard(ColorScheme scheme) {
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant, width: 1),
      ),
      padding: const EdgeInsets.all(12),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: boardSize,
        itemBuilder: (BuildContext context, int index) {
          final String? mark = _board[index];
          final bool isWinningTile = _winningLine.contains(index);
          return _BoardTile(
            mark: mark,
            highlight: isWinningTile,
            onTap: () => _handleTap(index),
          );
        },
      ),
    );
  }
}

class _BoardTile extends StatefulWidget {
  const _BoardTile({
    required this.mark,
    required this.onTap,
    this.highlight = false,
  });

  final String? mark;
  final bool highlight;
  final VoidCallback onTap;

  @override
  State<_BoardTile> createState() => _BoardTileState();
}

class _BoardTileState extends State<_BoardTile> {
  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isEmpty = widget.mark == null;
    final Color base = isEmpty
        ? scheme.surfaceContainerHigh
        : (widget.mark == 'X' ? scheme.primary : scheme.tertiary);

    return InkWell(
      onTap: isEmpty ? widget.onTap : null,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            colors: <Color>[
              base.withOpacity(0.20),
              base.withOpacity(0.10),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: widget.highlight ? base : scheme.outlineVariant,
            width: widget.highlight ? 3 : 1,
          ),
          boxShadow: widget.highlight
              ? <BoxShadow>[
                  BoxShadow(
                    color: base.withOpacity(0.45),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Center(
          child: AnimatedScale(
            duration: const Duration(milliseconds: 180),
            scale: isEmpty ? 0.6 : 1.0,
            child: Text(
              widget.mark ?? '',
              style: TextStyle(
                fontSize: 56,
                height: 1,
                fontWeight: FontWeight.w800,
                color: widget.mark == 'X'
                    ? scheme.primary
                    : (widget.mark == 'O' ? scheme.tertiary : scheme.onSurfaceVariant),
                shadows: <Shadow>[
                  Shadow(color: scheme.shadow.withOpacity(0.15), blurRadius: 2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface.withOpacity(0.65),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.7), width: 1),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withOpacity(0.10),
            blurRadius: 24,
            offset: const Offset(0, 12),
          )
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: child,
    );
  }
}

class _TurnChips extends StatelessWidget {
  const _TurnChips({required this.currentPlayer, required this.winner});
  final String currentPlayer; // 'X' | 'O'
  final String? winner; // 'X' | 'O' | 'Draw' | null

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
        _chip('X', scheme.primary, isActive: winner == null && currentPlayer == 'X', isWinner: winner == 'X'),
        const SizedBox(width: 12),
        _chip('O', scheme.tertiary, isActive: winner == null && currentPlayer == 'O', isWinner: winner == 'O'),
      ],
    );
  }

  Widget _chip(String label, Color color, {required bool isActive, required bool isWinner}) {
    final Color bg = isWinner
        ? color
        : (isActive ? color.withOpacity(0.25) : color.withOpacity(0.12));
    final Color fg = isWinner ? Colors.white : color;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            isWinner
                ? Icons.emoji_events_rounded
                : (isActive ? Icons.play_arrow_rounded : Icons.circle_outlined),
            size: 18,
            color: fg,
          ),
          const SizedBox(width: 6),
            Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: fg,
            ),
            ),
          ],
        ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(Icons.info_outline_rounded, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

