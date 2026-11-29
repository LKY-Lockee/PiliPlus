import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/button/more_btn.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/loading_widget/loading_widget.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/fav_type.dart';
import 'package:PiliPlus/pages/history/ugreen/view.dart';
import 'package:PiliPlus/pages/ugreen/controller.dart';
import 'package:PiliPlus/pages/ugreen/widgets/ugreen_card_v.dart';
import 'package:PiliPlus/pages/ugreen/widgets/ugreen_card_wide.dart';
import 'package:PiliPlus/pages/ugreen_index/view.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class UgreenPage extends StatefulWidget {
  const UgreenPage({super.key});

  @override
  State<UgreenPage> createState() => _UgreenPageState();
}

class _UgreenPageState extends State<UgreenPage>
    with AutomaticKeepAliveClientMixin {
  late final UgreenController controller;

  @override
  void initState() {
    controller = Get.put(UgreenController());
    super.initState();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final ThemeData theme = Theme.of(context);
    return Obx(
      () => refreshIndicator(
        onRefresh: controller.onRefresh,
        child: CustomScrollView(
          controller: controller.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: _buildSlivers(theme),
        ),
      ),
    );
  }

  List<Widget> _buildSlivers(ThemeData theme) {
    final sections = _buildSections(theme);
    if (sections.isNotEmpty) {
      final padding = MediaQuery.viewPaddingOf(context);
      return [
        ...sections,
        SliverToBoxAdapter(
          child: SizedBox(height: padding.bottom + 100),
        ),
      ];
    }
    if (_anyLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: m3eLoading,
        ),
      ];
    }
    return [
      HttpError(onReload: controller.onRefresh),
    ];
  }

  bool get _anyLoading {
    return [
      controller.homeState.value,
      controller.folderState.value,
      controller.mediaLibState.value,
      controller.movieState.value,
      controller.tvState.value,
      controller.otherState.value,
    ].any((state) => state is Loading);
  }

  List<Widget> _buildSections(ThemeData theme) {
    final sections = <Widget>[];
    void addRail<T, U>({
      required String title,
      required LoadingState<T> state,
      required double itemWidth,
      required double coverAspectRatio,
      required List<U> Function(T value) items,
      required Widget Function(U item) itemBuilder,
      VoidCallback? onRefresh,
      String moreText = '查看全部',
      VoidCallback? onMore,
    }) {
      if (state is! Success<T>) {
        return;
      }
      final list = items(state.response);
      if (list.isEmpty) {
        return;
      }
      sections
        ..add(
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 10, 10, 10),
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const Spacer(),
                  if (onRefresh != null)
                    IconButton(
                      tooltip: '刷新',
                      onPressed: onRefresh,
                      icon: const Icon(
                        Icons.refresh,
                        size: 20,
                      ),
                    ),
                  if (onMore != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: moreTextButton(
                        text: moreText,
                        onTap: onMore,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        )
        ..add(
          SliverToBoxAdapter(
            child: SizedBox(
              height:
                  itemWidth / coverAspectRatio +
                  MediaQuery.textScalerOf(context).scale(50),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: list.length,
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) {
                  return Container(
                    width: itemWidth,
                    margin: EdgeInsets.only(
                      left: Style.safeSpace,
                      right: index == list.length - 1 ? Style.safeSpace : 0,
                    ),
                    child: itemBuilder(list[index]),
                  );
                },
              ),
            ),
          ),
        );
    }

    addRail(
      title: '最近播放',
      state: controller.homeState.value,
      itemWidth: Grid.smallCardWidth / 1.25,
      coverAspectRatio: Style.aspectRatio16x9,
      items: (data) => data.recentlyPlayedArr.videoArr,
      itemBuilder: (item) => _buildWideVideoCard(
        title: item.name,
        categoryId: item.categoryId,
        coverPath: item.coverPath,
        backdropPath: item.backdropPath,
        posterPath: item.posterPath,
        score: item.score,
        year: item.year,
        subtitle: item.type == 1
            ? '已看 ${(item.progress * 100).toStringAsFixed(1)}%'
            : [
                '看到第${item.episode}集',
                if (item.epName.isNotEmpty) (item.epName),
                '共${item.localCount}集',
              ].join(' · '),
        ugVideoInfoId: item.ugVideoInfoId,
        mediaLibSetId: item.mediaLibSetId,
        type: item.type,
        initialFilePath: item.recentlyPlayedFilePath,
        initialEpisode: item.episode,
      ),
      onRefresh: controller.refreshHome,
      onMore: () => Get.toNamed(
        '/history',
        arguments: HistoryUgreenPage,
      ),
    );
    addRail(
      title: '我的收藏',
      state: controller.homeState.value,
      itemWidth: Grid.smallCardWidth / 2,
      coverAspectRatio: 0.75,
      items: (data) => data.favoritesArr.videoArr,
      itemBuilder: (item) => _buildVideoCard(
        title: item.name,
        categoryId: item.categoryId,
        posterPath: item.posterPath,
        score: item.score,
        year: item.year,
        subtitle: item.type == 1
            ? item.clarity.label
            : item.localCount <= 0
            ? ''
            : '共${item.localCount}集',
        ugVideoInfoId: item.ugVideoInfoId,
        mediaLibSetId: item.mediaLibSetId,
        type: item.type,
      ),
      onRefresh: controller.refreshHome,
      onMore: () => Get.toNamed(
        '/fav',
        arguments: FavTabType.ugreen.index,
      ),
    );
    addRail(
      title: '最近更新',
      state: controller.homeState.value,
      itemWidth: Grid.smallCardWidth / 2,
      coverAspectRatio: 0.75,
      items: (data) => data.recentlyUpdateArr.videoArr,
      itemBuilder: (item) => _buildVideoCard(
        title: item.name,
        categoryId: item.categoryId,
        posterPath: item.posterPath,
        score: item.score,
        year: item.year,
        subtitle: item.type == 1
            ? item.clarity.label
            : item.localCount <= 0
            ? ''
            : '共${item.localCount}集',
        ugVideoInfoId: item.ugVideoInfoId,
        mediaLibSetId: item.mediaLibSetId,
        type: item.type,
      ),
      moreText: '查看更多',
      onMore: () => Get.to(
        const UgreenIndexPage(indexType: -101),
      ),
    );
    addRail(
      title: '文件夹',
      state: controller.folderState.value,
      itemWidth: Grid.smallCardWidth / 1.25,
      coverAspectRatio: Style.aspectRatio16x9,
      items: (data) => data.folderArr,
      itemBuilder: (item) => _buildWideLibCard(
        title: item.showPath.split('/').last,
        covers: item.covers,
        itemCount: item.count,
      ),
    );
    addRail(
      title: '媒体库',
      state: controller.mediaLibState.value,
      itemWidth: Grid.smallCardWidth / 1.25,
      coverAspectRatio: Style.aspectRatio16x9,
      items: (data) => data.mediaLibInfoList,
      itemBuilder: (item) => _buildWideLibCard(
        title: item.mediaName,
        covers: item.videoCount < 3 ? item.backdropPaths : item.posterPaths,
        itemCount: item.videoCount,
      ),
    );
    addRail(
      title: '电影',
      state: controller.movieState.value,
      itemWidth: Grid.smallCardWidth / 2,
      coverAspectRatio: 0.75,
      items: (data) => data.videoArr,
      itemBuilder: (item) => _buildVideoCard(
        title: item.name,
        categoryId: item.categoryId,
        posterPath: item.posterPath,
        score: item.score,
        year: item.year,
        subtitle: item.type == 1
            ? item.clarity.label
            : item.localCount <= 0
            ? ''
            : '共${item.localCount}集',
        ugVideoInfoId: item.ugVideoInfoId,
        mediaLibSetId: item.mediaLibSetId,
        type: item.type,
      ),
      moreText: '查看更多',
      onMore: () => Get.to(
        const UgreenIndexPage(indexType: -102),
      ),
    );
    addRail(
      title: '电视剧',
      state: controller.tvState.value,
      itemWidth: Grid.smallCardWidth / 2,
      coverAspectRatio: 0.75,
      items: (data) => data.videoArr,
      itemBuilder: (item) => _buildVideoCard(
        title: item.name,
        categoryId: item.categoryId,
        posterPath: item.posterPath,
        score: item.score,
        year: item.year,
        subtitle: item.type == 1
            ? item.clarity.label
            : item.localCount <= 0
            ? ''
            : '共${item.localCount}集',
        ugVideoInfoId: item.ugVideoInfoId,
        mediaLibSetId: item.mediaLibSetId,
        type: item.type,
      ),
      moreText: '查看更多',
      onMore: () => Get.to(
        const UgreenIndexPage(indexType: -103),
      ),
    );
    addRail(
      title: '其它',
      state: controller.otherState.value,
      itemWidth: Grid.smallCardWidth / 2,
      coverAspectRatio: 0.75,
      items: (data) => data.videoArr,
      itemBuilder: (item) => _buildVideoCard(
        title: item.name,
        categoryId: item.categoryId,
        posterPath: item.posterPath,
        score: item.score,
        year: item.year,
        subtitle: item.type == 1
            ? item.clarity.label
            : item.localCount <= 0
            ? ''
            : '共${item.localCount}集',
        ugVideoInfoId: item.ugVideoInfoId,
        mediaLibSetId: item.mediaLibSetId,
        type: item.type,
      ),
      moreText: '查看更多',
      onMore: () => Get.to(
        const UgreenIndexPage(indexType: -104),
      ),
    );
    return sections;
  }

  Widget _buildVideoCard({
    required String title,
    required String categoryId,
    required String posterPath,
    required num score,
    required int year,
    required String? subtitle,
    required int ugVideoInfoId,
    required int mediaLibSetId,
    required int type,
    String? initialFilePath,
    int? initialEpisode,
  }) {
    return UgreenCardV(
      title: title,
      cover: controller.coverUrl(
        categoryId: categoryId,
        posterPath: posterPath,
      ),
      score: score <= 0 ? null : '${score.toStringAsFixed(1)} 分',
      badge: year <= 0 ? null : year.toString(),
      subtitle: subtitle,
      onTap: () => PageUtils.toUgreenPage(
        ugVideoInfoId: ugVideoInfoId,
        mediaLibSetId: mediaLibSetId,
        type: type,
        initialFilePath: initialFilePath,
        initialEpisode: initialEpisode,
      ),
    );
  }

  Widget _buildWideVideoCard({
    required String title,
    required String categoryId,
    required String coverPath,
    required String backdropPath,
    required String posterPath,
    required num score,
    required int year,
    required String? subtitle,
    required int ugVideoInfoId,
    required int mediaLibSetId,
    required int type,
    String? initialFilePath,
    int? initialEpisode,
  }) {
    return UgreenCardWide(
      title: title,
      covers: [
        controller.coverUrl(
          categoryId: categoryId,
          posterPath: coverPath.isEmpty
              ? backdropPath.isEmpty
                    ? posterPath
                    : backdropPath
              : coverPath,
        ),
      ],
      score: score <= 0 ? null : '${score.toStringAsFixed(1)} 分',
      badge: year <= 0 ? null : year.toString(),
      subtitle: subtitle,
      onTap: () => PageUtils.toUgreenPage(
        ugVideoInfoId: ugVideoInfoId,
        mediaLibSetId: mediaLibSetId,
        type: type,
        initialFilePath: initialFilePath,
        initialEpisode: initialEpisode,
      ),
    );
  }

  Widget _buildWideLibCard({
    required String title,
    required List<String> covers,
    required int itemCount,
  }) {
    return UgreenCardWide(
      title: title,
      covers: covers.map((e) => controller.coverUrl(posterPath: e)).toList(),
      subtitle: '共$itemCount项',
    );
  }
}
