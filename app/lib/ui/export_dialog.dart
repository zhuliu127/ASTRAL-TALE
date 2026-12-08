import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../repo/file_io.dart';

/// 通用导出对话框：预览 JSON 文本，支持「复制文字」与「保存为文件」。
/// 关闭按钮统一置于右上角。
Future<void> showExportDialog({
  required BuildContext context,
  required String title,
  required String jsonText,
  String copyLabel = '复制全部',
  String defaultName = '备份',
}) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
      title: Row(
        children: [
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 16)),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            tooltip: '关闭',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 260,
        child: SingleChildScrollView(
          child: SelectableText(
            jsonText,
            style: const TextStyle(fontSize: 10.5, fontFamily: 'monospace'),
          ),
        ),
      ),
      actions: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.end,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.save_alt_outlined, size: 17),
              onPressed: () async {
                final saved = await saveJsonFile(
                  baseName: defaultName,
                  content: jsonText,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: saved == null
                          ? const Text('保存失败或已取消')
                          : Text('已保存：$saved'),
                      duration: const Duration(seconds: 5),
                    ),
                  );
                }
              },
              label: const Text('保存为文件'),
            ),
            FilledButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: jsonText));
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已复制到剪贴板')),
                  );
                }
              },
              child: Text(copyLabel),
            ),
          ],
        ),
      ],
    ),
  );
}
