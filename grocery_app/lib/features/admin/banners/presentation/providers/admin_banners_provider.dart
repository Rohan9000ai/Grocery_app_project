import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/di/providers.dart';
import '../../../../../core/errors/app_exception.dart';
import '../../../../../core/errors/error_mapper.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../data/models/banner_model.dart';
import '../../../../../data/repositories/banner_repository.dart';

// The live list of all banners, in slide order.
final adminBannersProvider = StreamProvider<List<BannerModel>>((ref) {
  return ref.watch(bannerRepositoryProvider).streamAll();
});

// Runs save, delete, on/off and reorder.
// Every method returns null on success, or a friendly error message.
// The state is one bool: "is a request running?" (shows the button spinner).
class AdminBannerActionsNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  BannerRepository get _repository => ref.read(bannerRepositoryProvider);

  // existing == null means a new banner.
  // nextOrder is the slide number a new banner gets (last + 1).
  Future<String?> save({
    BannerModel? existing,
    required String title,
    required String subtitle,
    required String linkType,
    required String linkId,
    required int nextOrder,
    Uint8List? newImage,
  }) {
    return _run(() async {
      // 1. Use the old picture, unless a new one was chosen.
      var imageUrl = existing?.imageUrl ?? '';
      if (newImage != null) {
        imageUrl = await ref.read(imageUploadServiceProvider).uploadImage(newImage);
      }
      if (imageUrl.isEmpty) {
        throw const AppException('Please choose a banner image.');
      }
      if (linkType == 'category' && linkId.isEmpty) {
        throw const AppException('Please choose which category the banner opens.');
      }

      // 2. Build the banner and save it.
      final banner = BannerModel(
        id: existing?.id ?? '',
        title: title.trim(),
        subtitle: subtitle.trim(),
        imageUrl: imageUrl,
        linkType: linkType,
        linkId: linkType == 'none' ? '' : linkId,
        displayOrder: existing?.displayOrder ?? nextOrder,
        isActive: existing?.isActive ?? true,
        startAt: existing?.startAt,
        endAt: existing?.endAt,
      );

      if (existing == null) {
        await _repository.addBanner(banner);
      } else {
        await _repository.updateBanner(banner);
      }
    });
  }

  Future<String?> delete(String id) => _run(() => _repository.deleteBanner(id));

  Future<String?> setActive(BannerModel banner, bool isActive) {
    return _run(() => _repository.setActive(banner.id, isActive));
  }

  // current = the list as shown now. Moves one banner and saves the new order.
  Future<String?> reorder(List<BannerModel> current, int oldIndex, int newIndex) {
    return _run(() => _repository.saveOrder(current.moved(oldIndex, newIndex)));
  }

  Future<String?> _run(Future<void> Function() action) async {
    state = true;
    try {
      await action();
      return null;
    } catch (e) {
      return ErrorMapper.toMessage(e);
    } finally {
      state = false;
    }
  }
}

final adminBannerActionsProvider =
    NotifierProvider<AdminBannerActionsNotifier, bool>(
  AdminBannerActionsNotifier.new,
);