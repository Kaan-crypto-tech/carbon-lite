import 'package:carbonlite_api/api.dart' as api;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'log_rules.dart';
import 'log_text.dart';

/// Lets the user choose a food by group or by name. Pops with the choice.
class FoodPickerPage extends StatefulWidget {
  const FoodPickerPage({required this.groups, super.key});

  final List<api.FoodGroup> groups;

  @override
  State<FoodPickerPage> createState() => _FoodPickerPageState();
}

class _FoodPickerPageState extends State<FoodPickerPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final groups = searchFoods(widget.groups, _query);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.foodChoose)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                decoration: InputDecoration(
                  labelText: l10n.foodSearch,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (text) => setState(() => _query = text),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  if (groups.isEmpty) Text(l10n.foodNoMatch),
                  for (final group in groups) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Semantics(
                        header: true,
                        child: Text(
                          nameText(context, group.name),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ),
                    for (final food in group.foods)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(nameText(context, food.name)),
                        onTap: () => Navigator.pop(context, food),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
