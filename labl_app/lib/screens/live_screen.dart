import 'dart:async';

import 'package:flutter/material.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:web_socket_channel/web_socket_channel.dart';

enum LiveStatus { connecting, live, disconnected }

class LiveScreen extends StatefulWidget {
  const LiveScreen({super.key});

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  // emulatorul vede localhost-ul laptopului la 10.0.2.2
  static final _url = Uri.parse('ws://10.0.2.2:8080/echo');
  static const _maxMessages = 50;
  static const _retryDelay = Duration(seconds: 3);

  final _input = TextEditingController();
  final _messages = <String>[];
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  Timer? _retry;
  var _status = LiveStatus.connecting;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  @override
  void dispose() {
    _retry?.cancel();
    // intai cancel, apoi sink.close, altfel setState dupa dispose
    _sub?.cancel();
    _channel?.sink.close(status.normalClosure);
    _input.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (_status != LiveStatus.connecting) {
      setState(() => _status = LiveStatus.connecting);
    }
    final channel = WebSocketChannel.connect(_url);
    _channel = channel;
    // connect() nu arunca, eroarea de handshake apare la ready
    try {
      await channel.ready;
    } catch (_) {
      _onClosed(channel);
      return;
    }
    if (!mounted || channel != _channel) {
      channel.sink.close(status.normalClosure);
      return;
    }
    setState(() => _status = LiveStatus.live);
    _sub = channel.stream.listen(
      (data) => setState(() {
        _messages.insert(0, data.toString());
        if (_messages.length > _maxMessages) _messages.removeLast();
      }),
      onError: (_) => _onClosed(channel),
      onDone: () => _onClosed(channel),
    );
  }

  // server oprit sau airplane mode: reincearca pana revine
  void _onClosed(WebSocketChannel channel) {
    if (!mounted || channel != _channel) return;
    if (_status == LiveStatus.disconnected) return;
    _sub?.cancel();
    _sub = null;
    setState(() => _status = LiveStatus.disconnected);
    _retry = Timer(_retryDelay, _connect);
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty || _status != LiveStatus.live) return;
    _channel!.sink.add(text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live')),
      body: Column(
        children: [
          _StatusBanner(status: _status),
          Expanded(
            child: _messages.isEmpty
                ? const Center(child: Text('Waiting...'))
                : ListView.builder(
                    reverse: true,
                    itemCount: _messages.length,
                    itemBuilder: (context, index) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.chat_bubble_outline),
                      title: Text(_messages[index]),
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Mesaj...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Trimite',
                    icon: const Icon(Icons.send),
                    onPressed: _status == LiveStatus.live ? _send : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status});
  final LiveStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, text) = switch (status) {
      LiveStatus.connecting => (Colors.amber, 'Se conectează...'),
      LiveStatus.live => (Colors.green, 'Live'),
      LiveStatus.disconnected => (Colors.red, 'Deconectat, reîncerc...'),
    };
    return Container(
      width: double.infinity,
      color: color,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
