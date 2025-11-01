import 'dart:async';

import 'package:app_dev_temp/services/service.dart';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path/path.dart' as p;

class CalorieAnalyzerPage extends StatefulWidget {
  const CalorieAnalyzerPage({super.key});

  @override
  State<CalorieAnalyzerPage> createState() => _CalorieAnalyzerPageState();
}

class _CalorieAnalyzerPageState extends State<CalorieAnalyzerPage> {
  final ImagePicker _picker = ImagePicker();
  var clientId = '1';
  var channel = WebSocketChannel.connect(Uri.parse('ws://127.0.0.1:8000/ws/1'));
  Service service = Service();
  XFile? _pickedImage;
  bool _isLoading = false;
  int? _calories;
  String? _error;
  int? statusCode;
  late final StreamSubscription _channelSubscription;
  Future<void> _pickImage() async {
    final XFile? img = await _picker.pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() => _pickedImage = img);
    }
  }

  // ---------- 送出資料：上傳圖片 + 顯示 Loading ----------
  Future<void> _uploadAndAnalyze() async {
    if (_pickedImage == null) {
      setState(() {
        _error = '請先選擇一張圖片';
      });
      return;
    }

    setState(() {
      _isLoading = true; // 上傳前就顯示 loading
      _error = null;
      _calories = null;
    });

    try {
      int statusCode = await service.submitSubscription(
        file: _pickedImage!,
        filename: p.basename(_pickedImage!.path),
      );

      if (statusCode == 200) {
        _channelSubscription = channel.stream.listen(
          (message) {
            try {
              final int? value = int.tryParse(message);
              setState(() {
                _calories = value;
                _isLoading = false;
                _channelSubscription.cancel();
              });
            } catch (e) {
              setState(() {
                _error = '解析結果失敗: $message';
                _isLoading = false;
              });
            }
          },
          onError: (err) {
            setState(() {
              _error = 'WebSocket 錯誤: $err';
              _isLoading = false;
            });
          },
        );
      } else {
        setState(() {
          _error = '上傳失敗，狀態碼：$statusCode';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = '發生錯誤：$e';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _channelSubscription.cancel();
    channel.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('圖片卡路里分析')),
      body: Stack(
        children: [
          // 主要內容
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 選擇圖片（資料輸入端）
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('選擇圖片'),
                ),
                const SizedBox(height: 12),

                // 顯示已挑選的圖片預覽
                if (_pickedImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(_pickedImage!.path),
                      height: 220,
                      fit: BoxFit.cover,
                    ),
                  ),

                const SizedBox(height: 16),

                // 上傳並分析（傳送圖片按鈕）
                FilledButton.icon(
                  onPressed: _uploadAndAnalyze,
                  icon: const Icon(Icons.cloud_upload),
                  label: const Text('上傳並分析'),
                ),

                const SizedBox(height: 24),

                // 顯示結果或錯誤
                if (_calories != null)
                  Text(
                    '這張圖片的卡路里：約 $_calories kcal',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),

                const SizedBox(height: 100),
              ],
            ),
          ),

          // ---------- Loading 覆蓋層 ----------
          if (_isLoading)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black45,
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}
