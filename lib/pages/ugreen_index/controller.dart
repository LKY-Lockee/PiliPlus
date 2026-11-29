import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/ugreen/all.dart';
import 'package:PiliPlus/models_new/ugreen/filter_options.dart';
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:PiliPlus/plugin/ugreen/http/ugreen_media.dart';
import 'package:PiliPlus/plugin/ugreen/ugreen_service.dart';
import 'package:get/get.dart';

typedef UgreenYearOption = ({String label, int hi, int lo});

class UgreenIndexController
    extends CommonListController<UgreenAllData, UgreenAllVideo> {
  UgreenIndexController(int indexType)
    : indexParams = <String, dynamic>{
        'classification': indexType,
        'ug_style_id': 0,
        'ug_country_id': 0,
        'identify_status': 0,
        'watch_status': -1,
        'release_date_begin': _allDate,
        'release_date_end': _allDate,
        'sort_type': 1,
        'order_type': 1,
      }.obs;

  static const int pageSize = 50;
  static const int _allDate = -9999999999;

  final service = UgreenService.to;

  final Rx<LoadingState<UgreenFilterOptions>> conditionState =
      LoadingState<UgreenFilterOptions>.loading().obs;

  final RxBool isExpand = false.obs;

  final RxMap<String, dynamic> indexParams;

  late final List<UgreenYearOption> years = buildYears();

  int _conditionSeq = 0;

  @override
  void onInit() {
    super.onInit();
    getUgreenIndexCondition();
  }

  Future<void> getUgreenIndexCondition() async {
    final seq = ++_conditionSeq;
    conditionState.value = LoadingState<UgreenFilterOptions>.loading();
    final current = service.session.value;
    if (current == null) {
      conditionState.value = const Error('请先登录绿联云');
      return;
    }
    final res = await UgreenMediaHttp.filterOptions(current);
    if (isClosed || seq != _conditionSeq) {
      return;
    }
    conditionState.value = res;
    if (res is Success<UgreenFilterOptions>) {
      queryData();
    }
  }

  @override
  Future<LoadingState<UgreenAllData>> customGetData() {
    final current = service.session.value;
    if (current == null) {
      return Future.value(const Error('请先登录绿联云'));
    }
    final params = indexParams;
    return UgreenMediaHttp.allVideos(
      current,
      classification: params['classification'] as int,
      page: page,
      pageSize: pageSize,
      sortType: params['sort_type'] as int,
      orderType: params['order_type'] as int,
      styleId: params['ug_style_id'] as int,
      countryId: params['ug_country_id'] as int,
      identifyStatus: params['identify_status'] as int,
      watchStatus: params['watch_status'] as int,
      releaseDateBegin: params['release_date_begin'] as int,
      releaseDateEnd: params['release_date_end'] as int,
    );
  }

  @override
  List<UgreenAllVideo>? getDataList(UgreenAllData response) {
    isEnd = response.isLastPage;
    return response.videoArr;
  }

  Future<void> setFilter(String key, dynamic value) {
    if (value is UgreenYearOption) {
      indexParams['release_date_begin'] = value.lo;
      indexParams['release_date_end'] = value.hi;
    } else {
      indexParams[key] = value;
    }
    if (key == 'classification' &&
        (value == -102 || value == -103) &&
        indexParams['identify_status'] == 4) {
      indexParams['identify_status'] = 0;
    }
    animateToTop();
    supersedePendingRequests();
    return onReload();
  }

  String coverUrl(UgreenAllVideo item) {
    final current = service.session.value;
    if (current == null) {
      return '';
    }
    return UgreenMediaHttp.coverUrl(
      current,
      categoryId: item.categoryId,
      posterPath: item.posterPath,
    );
  }

  static List<UgreenYearOption> buildYears([int? now]) {
    final out = <UgreenYearOption>[
      (label: '全部', hi: _allDate, lo: _allDate),
    ];
    void add(int year) {
      if (year <= 1980) {
        out.add((label: '更早', hi: 1980, lo: 0));
        return;
      }
      final remainder = year % 10;
      if (remainder == 0) {
        out.add((label: '$year-${year - 9}', hi: year, lo: year - 9));
        add(year - 10);
      } else {
        for (var i = 0; i < remainder; i++) {
          final value = year - i;
          out.add((label: '$value', hi: value, lo: value));
        }
        add(year - remainder);
      }
    }

    add(now ?? DateTime.now().year);
    return out;
  }
}
