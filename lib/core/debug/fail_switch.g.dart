// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fail_switch.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(failSwitch)
final failSwitchProvider = FailSwitchProvider._();

final class FailSwitchProvider
    extends $FunctionalProvider<FailSwitch, FailSwitch, FailSwitch>
    with $Provider<FailSwitch> {
  FailSwitchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'failSwitchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$failSwitchHash();

  @$internal
  @override
  $ProviderElement<FailSwitch> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FailSwitch create(Ref ref) {
    return failSwitch(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FailSwitch value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FailSwitch>(value),
    );
  }
}

String _$failSwitchHash() => r'4bada57324dcb05fe7f857ee34f893702e40ae76';
