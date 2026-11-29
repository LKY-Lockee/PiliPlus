import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/animated_height.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/loading_widget/loading_widget.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/self_sized_horizontal_list.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/ugreen/all.dart';
import 'package:PiliPlus/models_new/ugreen/filter_options.dart';
import 'package:PiliPlus/models_new/ugreen/index_condition.dart';
import 'package:PiliPlus/pages/search/widgets/search_text.dart';
import 'package:PiliPlus/pages/ugreen/widgets/ugreen_card_v.dart';
import 'package:PiliPlus/pages/ugreen_index/controller.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

const _classificationOptions = <({String label, int value})>[
  (label: '全部', value: -101),
  (label: '电影', value: -102),
  (label: '电视剧', value: -103),
  (label: '其它', value: -104),
];

const progressOptions = <({String label, int value})>[
  (label: '全部', value: -1),
  (label: '未观看', value: 0),
  (label: '已观看', value: 2),
];

const _sortFieldOptions = <({String label, int value})>[
  (label: '名称', value: 1),
  (label: '添加时间', value: 2),
  (label: '上映日期', value: 3),
  (label: '评分', value: 4),
];

const _sortOrderOptions = <({String label, int value})>[
  (label: '升序', value: 1),
  (label: '降序', value: 2),
];

class UgreenIndexPage extends StatefulWidget {
  const UgreenIndexPage({super.key, this.indexType = -101});

  final int indexType;

  @override
  State<UgreenIndexPage> createState() => _UgreenIndexPageState();
}

class _UgreenIndexPageState extends State<UgreenIndexPage> {
  late final UgreenIndexController _ctr;

  @override
  void initState() {
    super.initState();
    _ctr = Get.put(
      UgreenIndexController(widget.indexType),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SimpleScaffold(
      appBar: AppBar(title: const Text('索引')),
      body: Obx(() => _buildBody(theme, _ctr.conditionState.value)),
    );
  }

  Widget _buildBody(
    ThemeData theme,
    LoadingState<UgreenFilterOptions> loadingState,
  ) {
    final padding = MediaQuery.viewPaddingOf(context);
    return switch (loadingState) {
      Loading() => m3eLoading,
      Success(:final response) => Builder(
        builder: (context) {
          return Padding(
            padding: EdgeInsets.only(left: padding.left, right: padding.right),
            child: CustomScrollView(
              controller: _ctr.scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Obx(() {
                    final data = _buildConditionData(response);
                    final count = data.filter.length;
                    if (count == 0) return const SizedBox.shrink();
                    return count > 5
                        ? AnimatedHeightWidget(
                            curve: Curves.easeInOut,
                            expand: _ctr.isExpand.value,
                            duration: const Duration(milliseconds: 200),
                            child: _buildSortsWidget(theme, count, data),
                          )
                        : _buildSortsWidget(theme, count, data);
                  }),
                ),
                SliverPadding(
                  padding: EdgeInsets.only(
                    left: Style.safeSpace,
                    right: Style.safeSpace,
                    top: 12,
                    bottom: padding.bottom + 100,
                  ),
                  sliver: Obx(() => _buildList(_ctr.loadingState.value)),
                ),
              ],
            ),
          );
        },
      ),
      Error(:final errMsg) => scrollErrorWidget(
        errMsg: errMsg,
        onReload: _ctr.getUgreenIndexCondition,
        controller: _ctr.scrollController,
      ),
    };
  }

  UgreenIndexConditionData _buildConditionData(
    UgreenFilterOptions options,
  ) {
    // ignore: invalid_use_of_protected_member
    final indexParams = _ctr.indexParams.value;
    final classification = indexParams['classification'] as int;
    final identifyList = classification == -102 || classification == -103
        ? options.identifyList.where((e) => e.id != 4).toList()
        : options.identifyList;
    return UgreenIndexConditionData(
      filter: [
        UgreenConditionFilter(
          field: 'classification',
          values: [
            for (final e in _classificationOptions)
              UgreenConditionValue(name: e.label, keyword: e.value),
          ],
        ),
        if (options.styleList.isNotEmpty)
          UgreenConditionFilter(
            field: 'ug_style_id',
            values: [
              for (final e in options.styleList)
                UgreenConditionValue(name: e.name, keyword: e.id),
            ],
          ),
        if (options.countryList.isNotEmpty)
          UgreenConditionFilter(
            field: 'ug_country_id',
            values: [
              for (final e in options.countryList)
                UgreenConditionValue(name: e.name, keyword: e.id),
            ],
          ),
        UgreenConditionFilter(
          field: 'release_date',
          values: [
            for (final e in _ctr.years)
              UgreenConditionValue(name: e.label, keyword: e),
          ],
        ),
        if (identifyList.isNotEmpty)
          UgreenConditionFilter(
            field: 'identify_status',
            values: [
              for (final e in identifyList)
                UgreenConditionValue(name: e.name, keyword: e.id),
            ],
          ),
        UgreenConditionFilter(
          field: 'watch_status',
          values: [
            for (final e in progressOptions)
              UgreenConditionValue(name: e.label, keyword: e.value),
          ],
        ),
        UgreenConditionFilter(
          field: 'sort_type',
          values: [
            for (final e in _sortFieldOptions)
              UgreenConditionValue(name: e.label, keyword: e.value),
          ],
        ),
        UgreenConditionFilter(
          field: 'order_type',
          values: [
            for (final e in _sortOrderOptions)
              UgreenConditionValue(name: e.label, keyword: e.value),
          ],
        ),
      ],
    );
  }

  Widget _buildSortWidget(
    ThemeData theme,
    int index,
    UgreenIndexConditionData data,
    UgreenConditionValue item,
    Map<String, dynamic> indexParams,
  ) {
    final filter = data.filter[index];
    final String text = item.name;
    final String key = filter.field;
    final dynamic value = item.keyword;
    final bool isCurr = value is UgreenYearOption
        ? indexParams['release_date_begin'] == value.lo &&
              indexParams['release_date_end'] == value.hi
        : indexParams[key] == value;

    return SearchText(
      bgColor: isCurr
          ? theme.colorScheme.secondaryContainer
          : Colors.transparent,
      textColor: isCurr
          ? theme.colorScheme.onSecondaryContainer
          : theme.colorScheme.onSurfaceVariant,
      text: text,
      padding: const .symmetric(horizontal: 6, vertical: 3),
      onTap: (_) => _ctr.setFilter(key, value),
    );
  }

  Widget _buildSortsWidget(
    ThemeData theme,
    int count,
    UgreenIndexConditionData data,
  ) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ...List.generate(
        count > 5
            ? _ctr.isExpand.value
                  ? count
                  : count ~/ 2
            : count,
        (index) {
          final isFirst = index == 0;
          final item = data.filter[index].values;
          if (item.isNotEmpty) {
            return Obx(() {
              // ignore: invalid_use_of_protected_member
              final indexParams = _ctr.indexParams.value;
              return SelfSizedHorizontalList(
                padding: isFirst
                    ? const .symmetric(horizontal: 12)
                    : const .fromLTRB(12, 10, 12, 0),
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, childIndex) => _buildSortWidget(
                  theme,
                  index,
                  data,
                  item[childIndex],
                  indexParams,
                ),
                itemCount: item.length,
              );
            });
          }
          return const SizedBox.shrink();
        },
      ),
      if (count > 5) ...[
        const SizedBox(height: 8),
        GestureDetector(
          behavior: .opaque,
          onTap: _ctr.isExpand.toggle,
          child: Center(
            child: Row(
              mainAxisSize: .min,
              children: [
                Text(
                  _ctr.isExpand.value ? '收起' : '展开',
                  style: TextStyle(color: theme.colorScheme.outline),
                ),
                Icon(
                  _ctr.isExpand.value
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: theme.colorScheme.outline,
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );

  late final gridDelegate = SliverGridDelegateWithExtentAndRatio(
    mainAxisSpacing: Style.cardSpace,
    crossAxisSpacing: Style.cardSpace,
    maxCrossAxisExtent: Grid.smallCardWidth * 0.6,
    childAspectRatio: 0.75,
    mainAxisExtent: MediaQuery.textScalerOf(context).scale(50),
  );

  Widget _buildList(LoadingState<List<UgreenAllVideo>?> loadingState) {
    return switch (loadingState) {
      Loading() => linearLoading,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? SliverGrid.builder(
                gridDelegate: gridDelegate,
                itemBuilder: (context, index) {
                  if (index == response.length - 1) {
                    _ctr.onLoadMore();
                  }
                  final item = response[index];
                  return UgreenCardV(
                    title: item.name,
                    cover: _ctr.coverUrl(item),
                    score: item.score <= 0
                        ? null
                        : '${item.score.toStringAsFixed(1)} 分',
                    badge: item.year <= 0 ? null : '${item.year}',
                    subtitle: item.type == 1
                        ? item.clarity.label
                        : item.localCount <= 0
                        ? null
                        : '共${item.localCount}集',
                    onTap: () => PageUtils.toUgreenPage(
                      ugVideoInfoId: item.ugVideoInfoId,
                      mediaLibSetId: item.mediaLibSetId,
                      type: item.type,
                    ),
                  );
                },
                itemCount: response.length,
              )
            : HttpError(onReload: _ctr.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: _ctr.onReload,
      ),
    };
  }
}
