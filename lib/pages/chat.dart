import 'package:flutter/material.dart';
import 'perfil.dart';
import 'menu_page.dart';

const kBubbleColor = Color(0xFFD9D9D9);
const kMyBubbleColor = Color(0xFFDCF8C6);
const kInputColor = Color(0xFF4CBF6B);
const kDateChipColor = Color(0xFF3FBF7F);

class ChatMessage {
  final String text;
  final String time;
  final String avatarUrl;
  final bool isMine; // true = mensagem enviada por mim (lado direito)

  ChatMessage({
    required this.text,
    required this.time,
    required this.avatarUrl,
    this.isMine = false,
  });
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  final List<ChatMessage> _messages = [
    ChatMessage(
      text: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Quisque '
          'vitae tristique velit, nec laoreet sem. Praesent tortor sapien, '
          'malesuada id sodales vitae, volutpat ut arcu. Nullam at dolor a '
          'diam accumsan tempus a in justo.',
      time: '10:10',
      avatarUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT5CJj0pVLJOiSLpWdErvNvoB-QOUweuo58ijlDO4Dm8w&s=10',
    ),
    ChatMessage(
      text: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Quisque '
          'vitae tristique velit, nec laoreet sem.',
      time: '10:10',
      avatarUrl: 'https://i.pravatar.cc/100?img=12',
    ),
    ChatMessage(
      text: 'Lorem ipsum dolor!',
      time: '10:10',
      avatarUrl: 'https://i.pravatar.cc/100?img=32',
    ),
  ];

  final List<String> _typingAvatars = const [
    'https://i.pravatar.cc/100?img=15',
    'https://i.pravatar.cc/100?img=5',
    'https://i.pravatar.cc/100?img=60',
  ];

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        time: TimeOfDay.now().format(context),
        avatarUrl: 'https://i.pravatar.cc/100?img=68',
        isMine: true,
      ));
    });
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 31, 140, 120),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 8, 76, 65),
        centerTitle: true,
        leadingWidth: 70,
        leading: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MenuPage()),
            );
          },
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.menu, color: Colors.white, size: 22),
              Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ),
        title: Image.asset('assets/img/img01.png', height: 50, width: 50),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PerfilPage()),
              );
            },
            icon: const Icon(Icons.person),
            color: Colors.white,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
                children: [
                  const Center(child: DateChip(label: 'Hoje 14:18')),
                  const SizedBox(height: 16),
                  for (final m in _messages) MessageRow(message: m),
                  TypingRow(avatars: _typingAvatars),
                ],
              ),
            ),
            MessageInput(controller: _controller, onSend: _send),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets do chat
// ---------------------------------------------------------------------------

class DateChip extends StatelessWidget {
  final String label;
  const DateChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: kDateChipColor,
      child: Text(label, style: const TextStyle(color: Colors.white)),
    );
  }
}

class MessageRow extends StatelessWidget {
  final ChatMessage message;
  const MessageRow({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    // Mensagem minha: balão à direita, sem avatar.
    if (message.isMine) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(width: 48), // respiro à esquerda
            Flexible(child: MessageBubble(message: message)),
            const SizedBox(width: 8), // espaço para o rabinho
          ],
        ),
      );
    }

    // Mensagem dos outros: avatar + balão à esquerda.
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundImage: NetworkImage(message.avatarUrl),
          ),
          const SizedBox(width: 10),
          Flexible(child: MessageBubble(message: message)),
          const SizedBox(width: 24),
        ],
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;
    final color = isMine ? kMyBubbleColor : kBubbleColor;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // rabinho: à direita nas minhas, à esquerda nas dos outros
        Positioned(
          top: 0,
          left: isMine ? null : -8,
          right: isMine ? -8 : null,
          child: CustomPaint(
            size: const Size(10, 12),
            painter: _TailPainter(color, pointsRight: isMine),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(isMine ? 12 : 0),
              topRight: Radius.circular(isMine ? 0 : 12),
              bottomLeft: const Radius.circular(12),
              bottomRight: const Radius.circular(12),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                message.text,
                style: const TextStyle(color: Colors.black, fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(
                message.time,
                style: const TextStyle(color: Colors.black54, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TailPainter extends CustomPainter {
  final Color color;
  final bool pointsRight;
  _TailPainter(this.color, {this.pointsRight = false});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (pointsRight) {
      path
        ..moveTo(0, 0)
        ..lineTo(0, size.height)
        ..lineTo(size.width, 0);
    } else {
      path
        ..moveTo(size.width, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(0, 0);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TailPainter old) =>
      old.color != color || old.pointsRight != pointsRight;
}

class TypingRow extends StatelessWidget {
  final List<String> avatars;
  const TypingRow({super.key, required this.avatars});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final url in avatars)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: CircleAvatar(radius: 18, backgroundImage: NetworkImage(url)),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: kBubbleColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text('...', style: TextStyle(fontSize: 14)),
        ),
      ],
    );
  }
}

class MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  const MessageInput({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Material(
        color: kInputColor,
        elevation: 4,
        borderRadius: BorderRadius.circular(14),
        child: TextField(
          controller: controller,
          onSubmitted: (_) => onSend(),
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.white,
          decoration: InputDecoration(
            hintText: 'Mensagem',
            hintStyle: const TextStyle(color: Colors.white70),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            suffixIcon: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: onSend,
            ),
          ),
        ),
      ),
    );
  }
}