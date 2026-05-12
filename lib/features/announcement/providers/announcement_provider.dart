import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_endpoints.dart';

class AnnouncementModel {
  final String id;
  final String judul;
  final String ringkasan;
  final String? konten;
  final String? shareUrl;
  final String? publishedAt;
  final String? kategori;
  final String? author;

  const AnnouncementModel({
    required this.id,
    required this.judul,
    required this.ringkasan,
    this.konten,
    this.shareUrl,
    this.publishedAt,
    this.kategori,
    this.author,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] ?? json['uuid'] ?? '',
      judul: json['judul'] ?? '',
      ringkasan: json['ringkasan'] ?? '',
      konten: json['konten'],
      shareUrl: json['shareUrl'],
      publishedAt: json['publishedAt'] ?? json['published_at'],
      kategori: json['kategori'],
      author: json['author'] ?? json['penulis'],
    );
  }

  String get timeAgo {
    if (publishedAt == null) return '';
    final date = DateTime.tryParse(publishedAt!);
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours == 0) return '${diff.inMinutes} menit lalu';
    if (diff.inDays == 0) return '${diff.inHours} jam lalu';
    if (diff.inDays == 1) return '1 hari lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()} minggu lalu';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()} bulan lalu';
    return '${(diff.inDays / 365).floor()} tahun lalu';
  }
}

class TenantInfo {
  final String name;
  final String? logo;

  const TenantInfo({required this.name, this.logo});

  factory TenantInfo.fromJson(Map<String, dynamic> json) {
    return TenantInfo(
      name: json['name'] ?? '',
      logo: json['logo'],
    );
  }
}

class AnnouncementState {
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final List<AnnouncementModel> announcements;
  final TenantInfo? tenantInfo;
  final AnnouncementModel? selectedAnnouncement;
  final bool showDetail;
  final int page;
  final bool hasMore;
  final int total;

  static const int pageSize = 20;

  const AnnouncementState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.announcements = const [],
    this.tenantInfo,
    this.selectedAnnouncement,
    this.showDetail = false,
    this.page = 1,
    this.hasMore = true,
    this.total = 0,
  });

  AnnouncementState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    List<AnnouncementModel>? announcements,
    TenantInfo? tenantInfo,
    AnnouncementModel? selectedAnnouncement,
    bool? showDetail,
    int? page,
    bool? hasMore,
    int? total,
  }) {
    return AnnouncementState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      announcements: announcements ?? this.announcements,
      tenantInfo: tenantInfo ?? this.tenantInfo,
      selectedAnnouncement: selectedAnnouncement ?? this.selectedAnnouncement,
      showDetail: showDetail ?? this.showDetail,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      total: total ?? this.total,
    );
  }
}

class AnnouncementService {
  final _dio = DioClient.instance;

  Future<Map<String, dynamic>> getAnnouncementFeed(String tenantId, {int page = 1, int limit = AnnouncementState.pageSize}) async {
    try {
      final response = await _dio.get(
        '${ApiEndpoints.announcementFeed}/$tenantId',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return data;
      }
      return {};
    } catch (e) {
      throw Exception('Gagal memuat pengumuman: ${e.toString()}');
    }
  }

  Future<List<AnnouncementModel>> getAnnouncements() async {
    try {
      final response = await _dio.get(ApiEndpoints.announcementFeed);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final announcements = (data['announcements'] as List?)
                ?.map((a) => AnnouncementModel.fromJson(a))
                .toList() ??
            [];
        return announcements;
      }
      return [];
    } catch (e) {
      throw Exception('Gagal memuat pengumuman: ${e.toString()}');
    }
  }
}

class AnnouncementNotifier extends StateNotifier<AnnouncementState> {
  final AnnouncementService _service;

  AnnouncementNotifier(this._service) : super(const AnnouncementState());

  Future<void> loadAnnouncements(String tenantId, {bool loadMore = false}) async {
    if (loadMore && !state.hasMore) return;

    if (!loadMore) {
      state = state.copyWith(isLoading: true, error: null);
    } else {
      state = state.copyWith(isLoadingMore: true);
    }

    try {
      final nextPage = loadMore ? state.page + 1 : 1;
      final data = await _service.getAnnouncementFeed(tenantId, page: nextPage);
      final newAnnouncements = (data['announcements'] as List?)
              ?.map((a) => AnnouncementModel.fromJson(a))
              .toList() ??
          [];
      final tenantInfo = data['tenant'] != null
          ? TenantInfo.fromJson(data['tenant'])
          : null;
      final hasMore = newAnnouncements.length == AnnouncementState.pageSize;
      final total = data['total'] ?? state.total;

      final allAnnouncements = loadMore
          ? [...state.announcements, ...newAnnouncements]
          : newAnnouncements;

      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        announcements: allAnnouncements,
        tenantInfo: tenantInfo,
        page: nextPage,
        hasMore: hasMore,
        total: total,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        error: e.toString(),
      );
    }
  }

  void selectAnnouncement(AnnouncementModel announcement) {
    state = state.copyWith(
      selectedAnnouncement: announcement,
      showDetail: true,
    );
  }

  void closeDetail() {
    state = state.copyWith(
      selectedAnnouncement: null,
      showDetail: false,
    );
  }
}

final announcementServiceProvider = Provider<AnnouncementService>((ref) {
  return AnnouncementService();
});

final announcementProvider =
    StateNotifierProvider<AnnouncementNotifier, AnnouncementState>((ref) {
  return AnnouncementNotifier(ref.watch(announcementServiceProvider));
});
