import 'package:flutter/material.dart';

import 'element_tab.dart';
import 'equipment_tab.dart';
import 'material_tab.dart';
import 'skill_tab.dart';

class DataPage extends StatelessWidget {
  const DataPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 4, 8, 0),
            child: TabBar(
              labelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              unselectedLabelStyle: TextStyle(fontSize: 13),
              indicatorSize: TabBarIndicatorSize.label,
              tabs: [
                Tab(text: '技能'),
                Tab(text: '装备'),
                Tab(text: '素材'),
                Tab(text: '克制'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                SkillTab(),
                EquipmentTab(),
                MaterialTab(),
                ElementTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
