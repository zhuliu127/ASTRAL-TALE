import 'package:flutter/material.dart';

import '../repo/store.dart';
import '../repo/file_io.dart';
import '../rules/importer.dart';
import 'theme.dart';

const String kImportTemplateHint = '''星命物语 · 角色导入
=========================

名称：示例角色
玩家：
系别：暗
默认角色：否

--- 属性 ---
敏捷：6
洞察：10
力量：6
意志：11

--- 资源 ---
HP：55
MP：85
金币：650
物资点：8
物语点：4
经验：11

--- 职业 ---
元素使：6
游说家：1
浪客：1

--- 技能 ---
元素使|元素魔法|3|闪电击|10*目标数|1-3|雷|【高值】+15|眩晕+25

--- 装备 ---
双手-法杖|神罚之杖（+4）|武器|暗|意志+意志|高值+15|0|0|附加低值+20、眩晕+25/+10

--- 素材 ---
属性素材|电|4|武器|1|意志|属性素材|0

--- 状态 ---
眩晕|负面|0|100|10''';

Future<void> showImportCharacterSheet(BuildContext context) async {
  final app = AppState.instance;
  final controller = TextEditingController();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kSheet,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '导入单个角色',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    controller.text = kImportTemplateHint;
                  },
                  child: const Text('填入示例', style: TextStyle(fontSize: 12)),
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
            Text(
              '支持两种来源：① 按模板填好的文本（与 Word 模板同一套格式）；② 从本 App 导出的「角色卡 JSON」。粘贴后点击导入即追加一张角色卡',
              style: TextStyle(fontSize: 11.5, height: 1.5, color: kMuted),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.folder_open_outlined, size: 17),
                onPressed: () async {
                  final text = await pickJsonText(
                    onError: (m) {
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx)
                            .showSnackBar(SnackBar(content: Text(m)));
                      }
                    },
                  );
                  if (text != null && ctx.mounted) {
                    controller.text = text;
                  }
                },
                label: const Text('从本机选择 JSON 文件', style: TextStyle(fontSize: 13)),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              maxLines: 10,
              minLines: 6,
              style: const TextStyle(fontSize: 12, height: 1.4),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: '名称：\n系别：\n--- 职业 ---\n元素使：6',
                hintStyle: TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: () {
                      final raw = controller.text.trim();
                      if (raw.startsWith('{') || raw.startsWith('[')) {
                        // JSON 角色卡备份
                        final c = parseCharacterJson(raw);
                        if (c == null) {
                          showDialog<void>(
                            context: ctx,
                            builder: (dctx) => AlertDialog(
                              title: const Text('导入失败', style: TextStyle(fontSize: 16)),
                              content: const Text('JSON 中未找到角色数据，或格式不正确'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dctx),
                                  child: const Text('好'),
                                ),
                              ],
                            ),
                          );
                          return;
                        }
                        app.addCharacter(c);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('已导入「${c.name}」')),
                        );
                        return;
                      }
                      final result = parseCharacterText(controller.text);
                      if (!result.ok) {
                        showDialog<void>(
                          context: ctx,
                          builder: (dctx) => AlertDialog(
                            title: const Text('导入失败', style: TextStyle(fontSize: 16)),
                            content: Text(
                              result.errors.join('\n'),
                              style: const TextStyle(fontSize: 13, height: 1.6),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dctx),
                                child: const Text('好'),
                              ),
                            ],
                          ),
                        );
                        return;
                      }
                      final c = result.character!;
                      app.addCharacter(c);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '已导入「${c.name}」'
                            '${result.warnings.isEmpty ? '' : '（${result.warnings.length} 条提醒）'}',
                          ),
                        ),
                      );
                    },
                    child: const Text('导入'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  ).whenComplete(controller.dispose);
}
