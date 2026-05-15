// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'whisper_settings_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WhisperSettingsState {

 List<WhisperModel> get models; WhisperModelType? get activeModel; String? get activeModelId; String? get selectedLanguage; bool get isLoading;/// Model currently being loaded (null if not loading)
 String? get loadingModelId;/// Enable Voice Activity Detection (skip silence)
 bool get enableVAD;/// Enable parallel processing for long audio
 bool get enableParallelProcessing;
/// Create a copy of WhisperSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhisperSettingsStateCopyWith<WhisperSettingsState> get copyWith => _$WhisperSettingsStateCopyWithImpl<WhisperSettingsState>(this as WhisperSettingsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhisperSettingsState&&const DeepCollectionEquality().equals(other.models, models)&&(identical(other.activeModel, activeModel) || other.activeModel == activeModel)&&(identical(other.activeModelId, activeModelId) || other.activeModelId == activeModelId)&&(identical(other.selectedLanguage, selectedLanguage) || other.selectedLanguage == selectedLanguage)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.loadingModelId, loadingModelId) || other.loadingModelId == loadingModelId)&&(identical(other.enableVAD, enableVAD) || other.enableVAD == enableVAD)&&(identical(other.enableParallelProcessing, enableParallelProcessing) || other.enableParallelProcessing == enableParallelProcessing));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(models),activeModel,activeModelId,selectedLanguage,isLoading,loadingModelId,enableVAD,enableParallelProcessing);

@override
String toString() {
  return 'WhisperSettingsState(models: $models, activeModel: $activeModel, activeModelId: $activeModelId, selectedLanguage: $selectedLanguage, isLoading: $isLoading, loadingModelId: $loadingModelId, enableVAD: $enableVAD, enableParallelProcessing: $enableParallelProcessing)';
}


}

/// @nodoc
abstract mixin class $WhisperSettingsStateCopyWith<$Res>  {
  factory $WhisperSettingsStateCopyWith(WhisperSettingsState value, $Res Function(WhisperSettingsState) _then) = _$WhisperSettingsStateCopyWithImpl;
@useResult
$Res call({
 List<WhisperModel> models, WhisperModelType? activeModel, String? activeModelId, String? selectedLanguage, bool isLoading, String? loadingModelId, bool enableVAD, bool enableParallelProcessing
});




}
/// @nodoc
class _$WhisperSettingsStateCopyWithImpl<$Res>
    implements $WhisperSettingsStateCopyWith<$Res> {
  _$WhisperSettingsStateCopyWithImpl(this._self, this._then);

  final WhisperSettingsState _self;
  final $Res Function(WhisperSettingsState) _then;

/// Create a copy of WhisperSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? models = null,Object? activeModel = freezed,Object? activeModelId = freezed,Object? selectedLanguage = freezed,Object? isLoading = null,Object? loadingModelId = freezed,Object? enableVAD = null,Object? enableParallelProcessing = null,}) {
  return _then(_self.copyWith(
models: null == models ? _self.models : models // ignore: cast_nullable_to_non_nullable
as List<WhisperModel>,activeModel: freezed == activeModel ? _self.activeModel : activeModel // ignore: cast_nullable_to_non_nullable
as WhisperModelType?,activeModelId: freezed == activeModelId ? _self.activeModelId : activeModelId // ignore: cast_nullable_to_non_nullable
as String?,selectedLanguage: freezed == selectedLanguage ? _self.selectedLanguage : selectedLanguage // ignore: cast_nullable_to_non_nullable
as String?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,loadingModelId: freezed == loadingModelId ? _self.loadingModelId : loadingModelId // ignore: cast_nullable_to_non_nullable
as String?,enableVAD: null == enableVAD ? _self.enableVAD : enableVAD // ignore: cast_nullable_to_non_nullable
as bool,enableParallelProcessing: null == enableParallelProcessing ? _self.enableParallelProcessing : enableParallelProcessing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WhisperSettingsState].
extension WhisperSettingsStatePatterns on WhisperSettingsState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhisperSettingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhisperSettingsState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhisperSettingsState value)  $default,){
final _that = this;
switch (_that) {
case _WhisperSettingsState():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhisperSettingsState value)?  $default,){
final _that = this;
switch (_that) {
case _WhisperSettingsState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<WhisperModel> models,  WhisperModelType? activeModel,  String? activeModelId,  String? selectedLanguage,  bool isLoading,  String? loadingModelId,  bool enableVAD,  bool enableParallelProcessing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhisperSettingsState() when $default != null:
return $default(_that.models,_that.activeModel,_that.activeModelId,_that.selectedLanguage,_that.isLoading,_that.loadingModelId,_that.enableVAD,_that.enableParallelProcessing);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<WhisperModel> models,  WhisperModelType? activeModel,  String? activeModelId,  String? selectedLanguage,  bool isLoading,  String? loadingModelId,  bool enableVAD,  bool enableParallelProcessing)  $default,) {final _that = this;
switch (_that) {
case _WhisperSettingsState():
return $default(_that.models,_that.activeModel,_that.activeModelId,_that.selectedLanguage,_that.isLoading,_that.loadingModelId,_that.enableVAD,_that.enableParallelProcessing);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<WhisperModel> models,  WhisperModelType? activeModel,  String? activeModelId,  String? selectedLanguage,  bool isLoading,  String? loadingModelId,  bool enableVAD,  bool enableParallelProcessing)?  $default,) {final _that = this;
switch (_that) {
case _WhisperSettingsState() when $default != null:
return $default(_that.models,_that.activeModel,_that.activeModelId,_that.selectedLanguage,_that.isLoading,_that.loadingModelId,_that.enableVAD,_that.enableParallelProcessing);case _:
  return null;

}
}

}

/// @nodoc


class _WhisperSettingsState implements WhisperSettingsState {
  const _WhisperSettingsState({final  List<WhisperModel> models = const [], this.activeModel, this.activeModelId, this.selectedLanguage, this.isLoading = false, this.loadingModelId, this.enableVAD = true, this.enableParallelProcessing = true}): _models = models;
  

 final  List<WhisperModel> _models;
@override@JsonKey() List<WhisperModel> get models {
  if (_models is EqualUnmodifiableListView) return _models;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_models);
}

@override final  WhisperModelType? activeModel;
@override final  String? activeModelId;
@override final  String? selectedLanguage;
@override@JsonKey() final  bool isLoading;
/// Model currently being loaded (null if not loading)
@override final  String? loadingModelId;
/// Enable Voice Activity Detection (skip silence)
@override@JsonKey() final  bool enableVAD;
/// Enable parallel processing for long audio
@override@JsonKey() final  bool enableParallelProcessing;

/// Create a copy of WhisperSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhisperSettingsStateCopyWith<_WhisperSettingsState> get copyWith => __$WhisperSettingsStateCopyWithImpl<_WhisperSettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhisperSettingsState&&const DeepCollectionEquality().equals(other._models, _models)&&(identical(other.activeModel, activeModel) || other.activeModel == activeModel)&&(identical(other.activeModelId, activeModelId) || other.activeModelId == activeModelId)&&(identical(other.selectedLanguage, selectedLanguage) || other.selectedLanguage == selectedLanguage)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.loadingModelId, loadingModelId) || other.loadingModelId == loadingModelId)&&(identical(other.enableVAD, enableVAD) || other.enableVAD == enableVAD)&&(identical(other.enableParallelProcessing, enableParallelProcessing) || other.enableParallelProcessing == enableParallelProcessing));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_models),activeModel,activeModelId,selectedLanguage,isLoading,loadingModelId,enableVAD,enableParallelProcessing);

@override
String toString() {
  return 'WhisperSettingsState(models: $models, activeModel: $activeModel, activeModelId: $activeModelId, selectedLanguage: $selectedLanguage, isLoading: $isLoading, loadingModelId: $loadingModelId, enableVAD: $enableVAD, enableParallelProcessing: $enableParallelProcessing)';
}


}

/// @nodoc
abstract mixin class _$WhisperSettingsStateCopyWith<$Res> implements $WhisperSettingsStateCopyWith<$Res> {
  factory _$WhisperSettingsStateCopyWith(_WhisperSettingsState value, $Res Function(_WhisperSettingsState) _then) = __$WhisperSettingsStateCopyWithImpl;
@override @useResult
$Res call({
 List<WhisperModel> models, WhisperModelType? activeModel, String? activeModelId, String? selectedLanguage, bool isLoading, String? loadingModelId, bool enableVAD, bool enableParallelProcessing
});




}
/// @nodoc
class __$WhisperSettingsStateCopyWithImpl<$Res>
    implements _$WhisperSettingsStateCopyWith<$Res> {
  __$WhisperSettingsStateCopyWithImpl(this._self, this._then);

  final _WhisperSettingsState _self;
  final $Res Function(_WhisperSettingsState) _then;

/// Create a copy of WhisperSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? models = null,Object? activeModel = freezed,Object? activeModelId = freezed,Object? selectedLanguage = freezed,Object? isLoading = null,Object? loadingModelId = freezed,Object? enableVAD = null,Object? enableParallelProcessing = null,}) {
  return _then(_WhisperSettingsState(
models: null == models ? _self._models : models // ignore: cast_nullable_to_non_nullable
as List<WhisperModel>,activeModel: freezed == activeModel ? _self.activeModel : activeModel // ignore: cast_nullable_to_non_nullable
as WhisperModelType?,activeModelId: freezed == activeModelId ? _self.activeModelId : activeModelId // ignore: cast_nullable_to_non_nullable
as String?,selectedLanguage: freezed == selectedLanguage ? _self.selectedLanguage : selectedLanguage // ignore: cast_nullable_to_non_nullable
as String?,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,loadingModelId: freezed == loadingModelId ? _self.loadingModelId : loadingModelId // ignore: cast_nullable_to_non_nullable
as String?,enableVAD: null == enableVAD ? _self.enableVAD : enableVAD // ignore: cast_nullable_to_non_nullable
as bool,enableParallelProcessing: null == enableParallelProcessing ? _self.enableParallelProcessing : enableParallelProcessing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
