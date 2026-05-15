// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transcription_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TranscriptionState {

 TranscriptionResult get result; File? get selectedFile; String? get selectedLanguage; String get streamingText; List<TranscriptionSegment> get segments; TranscriptionDisplayMode get displayMode;
/// Create a copy of TranscriptionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranscriptionStateCopyWith<TranscriptionState> get copyWith => _$TranscriptionStateCopyWithImpl<TranscriptionState>(this as TranscriptionState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranscriptionState&&(identical(other.result, result) || other.result == result)&&(identical(other.selectedFile, selectedFile) || other.selectedFile == selectedFile)&&(identical(other.selectedLanguage, selectedLanguage) || other.selectedLanguage == selectedLanguage)&&(identical(other.streamingText, streamingText) || other.streamingText == streamingText)&&const DeepCollectionEquality().equals(other.segments, segments)&&(identical(other.displayMode, displayMode) || other.displayMode == displayMode));
}


@override
int get hashCode => Object.hash(runtimeType,result,selectedFile,selectedLanguage,streamingText,const DeepCollectionEquality().hash(segments),displayMode);

@override
String toString() {
  return 'TranscriptionState(result: $result, selectedFile: $selectedFile, selectedLanguage: $selectedLanguage, streamingText: $streamingText, segments: $segments, displayMode: $displayMode)';
}


}

/// @nodoc
abstract mixin class $TranscriptionStateCopyWith<$Res>  {
  factory $TranscriptionStateCopyWith(TranscriptionState value, $Res Function(TranscriptionState) _then) = _$TranscriptionStateCopyWithImpl;
@useResult
$Res call({
 TranscriptionResult result, File? selectedFile, String? selectedLanguage, String streamingText, List<TranscriptionSegment> segments, TranscriptionDisplayMode displayMode
});




}
/// @nodoc
class _$TranscriptionStateCopyWithImpl<$Res>
    implements $TranscriptionStateCopyWith<$Res> {
  _$TranscriptionStateCopyWithImpl(this._self, this._then);

  final TranscriptionState _self;
  final $Res Function(TranscriptionState) _then;

/// Create a copy of TranscriptionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? result = null,Object? selectedFile = freezed,Object? selectedLanguage = freezed,Object? streamingText = null,Object? segments = null,Object? displayMode = null,}) {
  return _then(_self.copyWith(
result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as TranscriptionResult,selectedFile: freezed == selectedFile ? _self.selectedFile : selectedFile // ignore: cast_nullable_to_non_nullable
as File?,selectedLanguage: freezed == selectedLanguage ? _self.selectedLanguage : selectedLanguage // ignore: cast_nullable_to_non_nullable
as String?,streamingText: null == streamingText ? _self.streamingText : streamingText // ignore: cast_nullable_to_non_nullable
as String,segments: null == segments ? _self.segments : segments // ignore: cast_nullable_to_non_nullable
as List<TranscriptionSegment>,displayMode: null == displayMode ? _self.displayMode : displayMode // ignore: cast_nullable_to_non_nullable
as TranscriptionDisplayMode,
  ));
}

}


/// Adds pattern-matching-related methods to [TranscriptionState].
extension TranscriptionStatePatterns on TranscriptionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TranscriptionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TranscriptionState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TranscriptionState value)  $default,){
final _that = this;
switch (_that) {
case _TranscriptionState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TranscriptionState value)?  $default,){
final _that = this;
switch (_that) {
case _TranscriptionState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TranscriptionResult result,  File? selectedFile,  String? selectedLanguage,  String streamingText,  List<TranscriptionSegment> segments,  TranscriptionDisplayMode displayMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TranscriptionState() when $default != null:
return $default(_that.result,_that.selectedFile,_that.selectedLanguage,_that.streamingText,_that.segments,_that.displayMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TranscriptionResult result,  File? selectedFile,  String? selectedLanguage,  String streamingText,  List<TranscriptionSegment> segments,  TranscriptionDisplayMode displayMode)  $default,) {final _that = this;
switch (_that) {
case _TranscriptionState():
return $default(_that.result,_that.selectedFile,_that.selectedLanguage,_that.streamingText,_that.segments,_that.displayMode);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TranscriptionResult result,  File? selectedFile,  String? selectedLanguage,  String streamingText,  List<TranscriptionSegment> segments,  TranscriptionDisplayMode displayMode)?  $default,) {final _that = this;
switch (_that) {
case _TranscriptionState() when $default != null:
return $default(_that.result,_that.selectedFile,_that.selectedLanguage,_that.streamingText,_that.segments,_that.displayMode);case _:
  return null;

}
}

}

/// @nodoc


class _TranscriptionState extends TranscriptionState {
  const _TranscriptionState({this.result = const TranscriptionResult(status: TranscriptionStatus.idle), this.selectedFile, this.selectedLanguage, this.streamingText = '', final  List<TranscriptionSegment> segments = const [], this.displayMode = TranscriptionDisplayMode.rawText}): _segments = segments,super._();
  

@override@JsonKey() final  TranscriptionResult result;
@override final  File? selectedFile;
@override final  String? selectedLanguage;
@override@JsonKey() final  String streamingText;
 final  List<TranscriptionSegment> _segments;
@override@JsonKey() List<TranscriptionSegment> get segments {
  if (_segments is EqualUnmodifiableListView) return _segments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_segments);
}

@override@JsonKey() final  TranscriptionDisplayMode displayMode;

/// Create a copy of TranscriptionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TranscriptionStateCopyWith<_TranscriptionState> get copyWith => __$TranscriptionStateCopyWithImpl<_TranscriptionState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TranscriptionState&&(identical(other.result, result) || other.result == result)&&(identical(other.selectedFile, selectedFile) || other.selectedFile == selectedFile)&&(identical(other.selectedLanguage, selectedLanguage) || other.selectedLanguage == selectedLanguage)&&(identical(other.streamingText, streamingText) || other.streamingText == streamingText)&&const DeepCollectionEquality().equals(other._segments, _segments)&&(identical(other.displayMode, displayMode) || other.displayMode == displayMode));
}


@override
int get hashCode => Object.hash(runtimeType,result,selectedFile,selectedLanguage,streamingText,const DeepCollectionEquality().hash(_segments),displayMode);

@override
String toString() {
  return 'TranscriptionState(result: $result, selectedFile: $selectedFile, selectedLanguage: $selectedLanguage, streamingText: $streamingText, segments: $segments, displayMode: $displayMode)';
}


}

/// @nodoc
abstract mixin class _$TranscriptionStateCopyWith<$Res> implements $TranscriptionStateCopyWith<$Res> {
  factory _$TranscriptionStateCopyWith(_TranscriptionState value, $Res Function(_TranscriptionState) _then) = __$TranscriptionStateCopyWithImpl;
@override @useResult
$Res call({
 TranscriptionResult result, File? selectedFile, String? selectedLanguage, String streamingText, List<TranscriptionSegment> segments, TranscriptionDisplayMode displayMode
});




}
/// @nodoc
class __$TranscriptionStateCopyWithImpl<$Res>
    implements _$TranscriptionStateCopyWith<$Res> {
  __$TranscriptionStateCopyWithImpl(this._self, this._then);

  final _TranscriptionState _self;
  final $Res Function(_TranscriptionState) _then;

/// Create a copy of TranscriptionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? result = null,Object? selectedFile = freezed,Object? selectedLanguage = freezed,Object? streamingText = null,Object? segments = null,Object? displayMode = null,}) {
  return _then(_TranscriptionState(
result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as TranscriptionResult,selectedFile: freezed == selectedFile ? _self.selectedFile : selectedFile // ignore: cast_nullable_to_non_nullable
as File?,selectedLanguage: freezed == selectedLanguage ? _self.selectedLanguage : selectedLanguage // ignore: cast_nullable_to_non_nullable
as String?,streamingText: null == streamingText ? _self.streamingText : streamingText // ignore: cast_nullable_to_non_nullable
as String,segments: null == segments ? _self._segments : segments // ignore: cast_nullable_to_non_nullable
as List<TranscriptionSegment>,displayMode: null == displayMode ? _self.displayMode : displayMode // ignore: cast_nullable_to_non_nullable
as TranscriptionDisplayMode,
  ));
}


}

// dart format on
