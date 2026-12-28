import 'dart:async';

import 'package:blocx_core/blocx_core.dart';
import 'package:blocx_core/form_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blocx/form_widget.dart';
import 'package:flutter_test/flutter_test.dart';

import '../flutter_blocx_test.dart';

enum TestFormField { name, bio }

class TestFormEntity
    extends BlocxBaseFormEntity<TestFormEntity, TestFormField> {
  final String name;
  final String bio;

  const TestFormEntity({this.name = '', this.bio = ''});

  @override
  String get identifier => 'test-form';

  @override
  TestFormEntity updateByKey(TestFormField key, dynamic value) => switch (key) {
    TestFormField.name => TestFormEntity(name: value as String, bio: bio),
    TestFormField.bio => TestFormEntity(name: name, bio: value as String),
  };

  @override
  dynamic getValueByKey(TestFormField key) => switch (key) {
    TestFormField.name => name,
    TestFormField.bio => bio,
  };
}

class _DummySubmitUseCase extends BlocxBaseUseCase<Object?, Object?> {
  @override
  Future<BlocxUseCaseResult<Object?>> perform(Object? input) async =>
      success(null);
}

class FakeFormBloc extends BlocxFormBloc<TestFormEntity, void, TestFormField> {
  FakeFormBloc([super.initial = const TestFormEntity()]);

  @override
  BlocxUseCaseTask<Object?, Object?> get submitUseCaseTask =>
      BlocxUseCaseTask<Object?, Object?>(
        useCase: _DummySubmitUseCase(),
        inputBuilder: () => null,
      );
}

class TestFormWidget extends BlocxFormWidget<void> {
  const TestFormWidget({super.key, super.bloc});

  @override
  State<TestFormWidget> createState() => _TestFormWidgetState();
}

class _TestFormWidgetState
    extends
        BlocxFormWidgetState<
          TestFormWidget,
          TestFormEntity,
          void,
          TestFormField
        > {
  @override
  List<TestFormField> get keys => [TestFormField.name, TestFormField.bio];

  @override
  Widget formWidget(
    BuildContext context,
    BlocxFormState<TestFormEntity, TestFormField> state,
  ) {
    return Column(
      children: [
        textField(TestFormField.name),
        textField(TestFormField.bio),
        submitButton('Save', formState: state),
        formButtonRow('Save Row', formState: state),
      ],
    );
  }
}

class ToggleableFieldsFormWidget extends StatefulWidget {
  final FakeFormBloc bloc;

  const ToggleableFieldsFormWidget({super.key, required this.bloc});

  @override
  State<ToggleableFieldsFormWidget> createState() =>
      _ToggleableFieldsFormWidgetState();
}

class _ToggleableFieldsFormWidgetState
    extends State<ToggleableFieldsFormWidget> {
  bool showBio = false;

  void toggleBio() {
    setState(() {
      showBio = !showBio;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _InnerToggleableFormWidget(
      bloc: widget.bloc,
      showBio: showBio,
      onToggle: toggleBio,
    );
  }
}

class _InnerToggleableFormWidget extends BlocxFormWidget<void> {
  final bool showBio;
  final VoidCallback onToggle;

  const _InnerToggleableFormWidget({
    required super.bloc,
    required this.showBio,
    required this.onToggle,
  });

  @override
  State<_InnerToggleableFormWidget> createState() =>
      _InnerToggleableFormWidgetState();
}

class _InnerToggleableFormWidgetState
    extends
        BlocxFormWidgetState<
          _InnerToggleableFormWidget,
          TestFormEntity,
          void,
          TestFormField
        > {
  @override
  List<TestFormField> get keys => [TestFormField.name, TestFormField.bio];

  @override
  Widget formWidget(
    BuildContext context,
    BlocxFormState<TestFormEntity, TestFormField> state,
  ) {
    return Column(
      children: [
        textField(TestFormField.name),
        if (widget.showBio) textField(TestFormField.bio),
        ElevatedButton(onPressed: widget.onToggle, child: const Text('Toggle')),
      ],
    );
  }
}

class FakeSteppedFormBloc
    extends BlocxFormBloc<TestFormEntity, void, TestFormField>
    with BlocxFormSteppedMixin<TestFormEntity, void, TestFormField> {
  FakeSteppedFormBloc([super.initial = const TestFormEntity()]);

  @override
  int get maxStep => 1;

  @override
  BlocxUseCaseTask<Object?, Object?> get submitUseCaseTask =>
      BlocxUseCaseTask<Object?, Object?>(
        useCase: _DummySubmitUseCase(),
        inputBuilder: () => null,
      );
}

class SteppedFormWidget extends BlocxFormWidget<void> {
  const SteppedFormWidget({super.key, super.bloc});

  @override
  State<SteppedFormWidget> createState() => _SteppedFormWidgetState();
}

class _SteppedFormWidgetState
    extends
        BlocxFormWidgetState<
          SteppedFormWidget,
          TestFormEntity,
          void,
          TestFormField
        > {
  @override
  List<TestFormField> get keys => [TestFormField.name, TestFormField.bio];

  @override
  Widget formWidget(
    BuildContext context,
    BlocxFormState<TestFormEntity, TestFormField> state,
  ) {
    final currentStep = state.step;
    return Column(
      children: [
        if (currentStep == 0) textField(TestFormField.name),
        if (currentStep == 1) textField(TestFormField.bio),
      ],
    );
  }
}

void main() {
  setUpAll(() {
    BlocXLocalizations.localizations = TestLocalizations();
  });

  group('U5 & U6 / U-C.1: Form widget hydration & controller lifecycle', () {
    testWidgets(
      'applyInitialDataToForm preserves cursor selection when text matches',
      (tester) async {
        final bloc = FakeFormBloc();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: TestFormWidget(bloc: bloc)),
          ),
        );
        await tester.pumpAndSettle();

        final state = tester.state<_TestFormWidgetState>(
          find.byType(TestFormWidget),
        );
        final controller = state.getTextEditingController(TestFormField.name);

        // User types and places cursor in the middle
        controller.value = const TextEditingValue(
          text: 'Antigravity',
          selection: TextSelection.collapsed(offset: 4),
        );

        // Hydrate with identical text
        state.applyInitialDataToForm(
          const TestFormEntity(name: 'Antigravity', bio: 'Bio details'),
        );

        // Selection must remain intact (not reset to 0 or end)
        expect(controller.text, equals('Antigravity'));
        expect(controller.selection.baseOffset, equals(4));

        // Hydrate with updated text, cursor should be clamped and preserved
        state.applyInitialDataToForm(
          const TestFormEntity(name: 'Anti', bio: 'Bio details'),
        );
        expect(controller.text, equals('Anti'));
        expect(controller.selection.baseOffset, equals(4));

        // Hydrate with shorter text, cursor clamped to end
        state.applyInitialDataToForm(
          const TestFormEntity(name: 'An', bio: 'Bio details'),
        );
        expect(controller.text, equals('An'));
        expect(controller.selection.baseOffset, equals(2));
      },
    );

    testWidgets('submitButton and formButtonRow accept snapshot formState', (
      tester,
    ) async {
      final bloc = FakeFormBloc(const TestFormEntity(name: 'Test Name'));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: TestFormWidget(bloc: bloc)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Save Row'), findsOneWidget);
    });

    testWidgets(
      'getTextEditingController hydrates value from current form data when requested late',
      (tester) async {
        final bloc = FakeFormBloc(
          const TestFormEntity(name: 'Initial Name', bio: 'Hydrated Bio'),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: TestFormWidget(bloc: bloc)),
          ),
        );
        await tester.pumpAndSettle();

        final state = tester.state<_TestFormWidgetState>(
          find.byType(TestFormWidget),
        );

        // Controller for bio was created and pre-hydrated from bloc.formData
        final bioController = state.getTextEditingController(TestFormField.bio);
        expect(bioController.text, equals('Hydrated Bio'));
      },
    );

    testWidgets(
      'U-C.1 (a & c): field B built after setState toggle hydrates from formData and does not overwrite typed text in field A',
      (tester) async {
        final bloc = FakeFormBloc(
          const TestFormEntity(name: 'Init A', bio: 'Hydrated Late Bio'),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: ToggleableFieldsFormWidget(bloc: bloc)),
          ),
        );
        await tester.pumpAndSettle();

        // Field B is not yet built
        expect(find.text('Hydrated Late Bio'), findsNothing);

        // User types text into field A
        final nameField = find.byType(TextFormField).first;
        await tester.enterText(nameField, 'User Typed Into Field A');
        await tester.pumpAndSettle();

        // Toggle to reveal field B
        await tester.tap(find.text('Toggle'));
        await tester.pumpAndSettle();

        // (a) Field B is now built and hydrated with formData value
        expect(find.text('Hydrated Late Bio'), findsOneWidget);

        // (c) Text in field A is preserved and not overwritten
        expect(find.text('User Typed Into Field A'), findsOneWidget);
      },
    );

    testWidgets(
      'U-C.1 (b): stepped form step 2 fields appear after step change with the right hydrated text',
      (tester) async {
        final bloc = FakeSteppedFormBloc(
          const TestFormEntity(name: 'Step 1 Name', bio: 'Step 2 Hydrated Bio'),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: SteppedFormWidget(bloc: bloc)),
          ),
        );
        await tester.pumpAndSettle();

        // Step 1: name field is visible, bio is not
        expect(find.text('Step 1 Name'), findsOneWidget);
        expect(find.text('Step 2 Hydrated Bio'), findsNothing);

        // Transition to step 2
        bloc.add(BlocxFormEventNextStep());
        await tester.pumpAndSettle();

        // Step 2: bio field is rendered with hydrated value
        expect(find.text('Step 2 Hydrated Bio'), findsOneWidget);
        expect(find.text('Step 1 Name'), findsNothing);
      },
    );
  });

  group('Responsive Manager form lifecycle across Mobile/Tablet/Windows', () {
    testWidgets(
      'preserves edits, dirty status, and pending uniqueness check across 3 distinct layout classes',
      (tester) async {
        final uniqueCompleter = Completer<bool>();
        final bloc = _ResponsiveFormBloc(uniqueCompleter);
        final rmKey = GlobalKey<_ResponsiveFormRMState>();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: _ResponsiveFormRM(key: rmKey, bloc: bloc, payload: 'A'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(bloc.initCalls, equals(1));

        // Edit field and start pending uniqueness check.
        await tester.enterText(
          find.byType(TextFormField).first,
          'Edited Draft',
        );
        await tester.pump();
        bloc.add(
          BlocxFormEventCheckUniqueValue(
            key: TestFormField.name,
            data: 'Edited Draft',
          ),
        );
        await tester.pump();

        expect(bloc.state.isDirty, isTrue);
        expect(bloc.uniqueKeysBeingChecked, contains(TestFormField.name));

        // Switch Mobile -> Tablet -> Windows -> Mobile.
        for (final layout in ['tablet', 'windows', 'mobile']) {
          rmKey.currentState!.setLayout(layout);
          await tester.pump();
          expect(find.text('layout:$layout'), findsOneWidget);
          expect(find.text('Edited Draft'), findsOneWidget);
          expect(bloc.initCalls, equals(1));
          expect(bloc.state.isDirty, isTrue);
          expect(bloc.closeCalls, equals(0));
        }

        // Complete pending uniqueness check on the remounted Mobile layout.
        uniqueCompleter.complete(false);
        await tester.pump();
        await tester.pump();
        expect(bloc.uniqueKeysBeingChecked, isEmpty);
        expect(bloc.errors[TestFormField.name], isNotEmpty);

        // Genuine payload change A -> B -> A re-initializes each time.
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: _ResponsiveFormRM(key: rmKey, bloc: bloc, payload: 'B'),
            ),
          ),
        );
        await tester.pump();
        expect(bloc.initCalls, equals(2));

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: _ResponsiveFormRM(key: rmKey, bloc: bloc, payload: 'A'),
            ),
          ),
        );
        await tester.pump();
        expect(bloc.initCalls, equals(3));

        // Explicit retry still triggers re-initialization.
        rmKey.currentState!.retry();
        await tester.pump();
        expect(bloc.initCalls, equals(4));

        // Unmount RM: closes BLoC exactly once.
        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
        await tester.pump();
        expect(bloc.closeCalls, equals(1));
        expect(bloc.isClosed, isTrue);
      },
    );

    testWidgets('standalone BlocxFormWidget keeps initOnMount default true', (
      tester,
    ) async {
      final bloc = _ResponsiveFormBloc(Completer<bool>());
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: _StandaloneDefaultForm(bloc: bloc)),
        ),
      );
      await tester.pump();
      expect(bloc.initCalls, equals(1));

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      expect(bloc.isClosed, isFalse);
      bloc.close();
      await tester.pump();
    });
  });
}

class _UniqueCheckUseCase extends BlocxBaseUseCase<String, bool> {
  final Completer<bool> completer;
  _UniqueCheckUseCase(this.completer);

  @override
  Future<BlocxUseCaseResult<bool>> perform(String input) async =>
      success(await completer.future);
}

class _ResponsiveFormBloc
    extends BlocxFormBloc<TestFormEntity, String, TestFormField>
    with BlocxUniqueFieldValidatorMixin<TestFormEntity, String, TestFormField> {
  final Completer<bool> uniqueCompleter;
  int initCalls = 0;
  int closeCalls = 0;

  _ResponsiveFormBloc(this.uniqueCompleter) : super(const TestFormEntity());

  @override
  List<TestFormField> get uniqueFieldKeys => const [TestFormField.name];

  @override
  FutureOr<void> initForm(
    BlocxFormEventInit<String> event,
    Emitter<BlocxFormState<TestFormEntity, TestFormField>> emit,
  ) {
    initCalls++;
    return super.initForm(event, emit);
  }

  @override
  Future<void> close() async {
    closeCalls++;
    return super.close();
  }

  @override
  BlocxUseCaseTask<dynamic, bool>? useCaseIsUniqueValueAvailable(
    TestFormEntity formData,
    TestFormField key,
    dynamic value,
  ) => BlocxUseCaseTask<String, bool>(
    useCase: _UniqueCheckUseCase(uniqueCompleter),
    inputBuilder: () => value?.toString() ?? '',
  );

  @override
  BlocxUseCaseTask<Object?, Object?> get submitUseCaseTask =>
      BlocxUseCaseTask<Object?, Object?>(
        useCase: _DummySubmitUseCase(),
        inputBuilder: () => null,
      );
}

class _ResponsiveFormRM extends StatefulWidget {
  final _ResponsiveFormBloc bloc;
  final String payload;
  const _ResponsiveFormRM({
    super.key,
    required this.bloc,
    required this.payload,
  });

  @override
  State<_ResponsiveFormRM> createState() => _ResponsiveFormRMState();
}

class _ResponsiveFormRMState extends State<_ResponsiveFormRM> {
  String _layout = 'mobile';

  @override
  void initState() {
    super.initState();
    widget.bloc.add(BlocxFormEventInit<String>(payload: widget.payload));
  }

  @override
  void didUpdateWidget(covariant _ResponsiveFormRM oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.payload != oldWidget.payload) {
      widget.bloc.add(BlocxFormEventInit<String>(payload: widget.payload));
    }
  }

  void setLayout(String next) => setState(() => _layout = next);
  void retry() =>
      widget.bloc.add(BlocxFormEventInit<String>(payload: widget.payload));

  @override
  void dispose() {
    widget.bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch (_layout) {
    'tablet' => _FormChildTablet(bloc: widget.bloc, payload: widget.payload),
    'windows' => _FormChildWindows(bloc: widget.bloc, payload: widget.payload),
    _ => _FormChildMobile(bloc: widget.bloc, payload: widget.payload),
  };
}

class _FormChildMobile extends BlocxFormWidget<String> {
  const _FormChildMobile({required super.bloc, required super.payload});
  @override
  State<_FormChildMobile> createState() => _FormChildMobileState();
}

class _FormChildTablet extends BlocxFormWidget<String> {
  const _FormChildTablet({required super.bloc, required super.payload});
  @override
  State<_FormChildTablet> createState() => _FormChildTabletState();
}

class _FormChildWindows extends BlocxFormWidget<String> {
  const _FormChildWindows({required super.bloc, required super.payload});
  @override
  State<_FormChildWindows> createState() => _FormChildWindowsState();
}

abstract class _BaseRMChildFormState<W extends BlocxFormWidget<String>>
    extends BlocxFormWidgetState<W, TestFormEntity, String, TestFormField> {
  String get label;
  @override
  bool get initOnMount => false;
  @override
  bool get shouldReloadOnPayloadChange => false;
  @override
  List<TestFormField> get keys => const [TestFormField.name];
  @override
  Widget formWidget(
    BuildContext context,
    BlocxFormState<TestFormEntity, TestFormField> state,
  ) => Column(children: [Text('layout:$label'), textField(TestFormField.name)]);
}

class _FormChildMobileState extends _BaseRMChildFormState<_FormChildMobile> {
  @override
  String get label => 'mobile';
}

class _FormChildTabletState extends _BaseRMChildFormState<_FormChildTablet> {
  @override
  String get label => 'tablet';
}

class _FormChildWindowsState extends _BaseRMChildFormState<_FormChildWindows> {
  @override
  String get label => 'windows';
}

class _StandaloneDefaultForm extends BlocxFormWidget<String> {
  const _StandaloneDefaultForm({required super.bloc});
  @override
  State<_StandaloneDefaultForm> createState() => _StandaloneDefaultFormState();
}

class _StandaloneDefaultFormState
    extends
        BlocxFormWidgetState<
          _StandaloneDefaultForm,
          TestFormEntity,
          String,
          TestFormField
        > {
  @override
  List<TestFormField> get keys => const [TestFormField.name];
  @override
  Widget formWidget(
    BuildContext context,
    BlocxFormState<TestFormEntity, TestFormField> state,
  ) => textField(TestFormField.name);
}
