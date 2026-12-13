// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_view_state.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Selected filter and opened notice. Kept in a provider (not widget state)
/// so they survive switching between the portrait and landscape views.

@ProviderFor(NoticesView)
final noticesViewProvider = NoticesViewProvider._();

/// Selected filter and opened notice. Kept in a provider (not widget state)
/// so they survive switching between the portrait and landscape views.
final class NoticesViewProvider
    extends $NotifierProvider<NoticesView, NoticesViewState> {
  /// Selected filter and opened notice. Kept in a provider (not widget state)
  /// so they survive switching between the portrait and landscape views.
  NoticesViewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesViewProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesViewHash();

  @$internal
  @override
  NoticesView create() => NoticesView();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesViewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesViewState>(value),
    );
  }
}

String _$noticesViewHash() => r'aec87592f23a42cafd6b2dbbd5ad8541d6c98f6f';

/// Selected filter and opened notice. Kept in a provider (not widget state)
/// so they survive switching between the portrait and landscape views.

abstract class _$NoticesView extends $Notifier<NoticesViewState> {
  NoticesViewState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticesViewState, NoticesViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticesViewState, NoticesViewState>,
              NoticesViewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
