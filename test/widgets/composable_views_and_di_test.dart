import 'package:blocx_core/blocx_core.dart';
import 'package:blocx_core/collection_bloc.dart';
import 'package:blocx_core/form_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blocx/flutter_blocx.dart';
import 'package:flutter_blocx/testing.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_collection_bloc.dart';

enum DemoField { title }

class DemoFormEntity extends BlocxBaseFormEntity<DemoFormEntity, DemoField> {
  final String title;

  const DemoFormEntity({this.title = ''});

  @override
  String get identifier => 'demo-form';

  @override
  DemoFormEntity updateByKey(DemoField key, dynamic value) => switch (key) {
    DemoField.title => DemoFormEntity(title: value as String),
  };

  @override
  dynamic getValueByKey(DemoField key) => switch (key) {
    DemoField.title => title,
  };
}

class _DummySubmitUseCase extends BlocxBaseUseCase<Object?, Object?> {
  @override
  Future<BlocxUseCaseResult<Object?>> perform(Object? input) async =>
      success(null);
}

class DemoFormBloc extends BlocxFormBloc<DemoFormEntity, void, DemoField> {
  DemoFormBloc([super.initial = const DemoFormEntity()]);

  @override
  BlocxUseCaseTask<Object?, Object?> get submitUseCaseTask =>
      BlocxUseCaseTask<Object?, Object?>(
        useCase: _DummySubmitUseCase(),
        inputBuilder: () => null,
      );
}

// Widget under test for DI collection widget with constructor bloc
class ConstructorInjectedCollectionWidget extends BlocxCollectionWidget<void> {
  const ConstructorInjectedCollectionWidget({super.key, super.bloc});

  @override
  State<ConstructorInjectedCollectionWidget> createState() =>
      _ConstructorInjectedCollectionWidgetState();
}

class _ConstructorInjectedCollectionWidgetState
    extends
        BlocxCollectionWidgetState<
          ConstructorInjectedCollectionWidget,
          TestItemEntity,
          void
        > {
  @override
  CollectionSettings get settings => CollectionSettings(
    type: CollectionWidgetStateType.list,
    options: const InfiniteListOptions(),
  );

  @override
  Widget itemBuilder(BuildContext context, TestItemEntity item) =>
      Text(item.title);
}

// Widget under test for DI collection widget with ancestor context.read
class ContextInjectedCollectionWidget extends BlocxCollectionWidget<void> {
  const ContextInjectedCollectionWidget({super.key});

  @override
  State<ContextInjectedCollectionWidget> createState() =>
      _ContextInjectedCollectionWidgetState();
}

class _ContextInjectedCollectionWidgetState
    extends
        BlocxCollectionWidgetState<
          ContextInjectedCollectionWidget,
          TestItemEntity,
          void
        > {
  @override
  CollectionSettings get settings => CollectionSettings(
    type: CollectionWidgetStateType.list,
    options: const InfiniteListOptions(),
  );

  @override
  Widget itemBuilder(BuildContext context, TestItemEntity item) =>
      Text(item.title);
}

// Widget under test for DI form widget with constructor bloc
class ConstructorInjectedFormWidget extends BlocxFormWidget<void> {
  const ConstructorInjectedFormWidget({super.key, super.bloc});

  @override
  State<ConstructorInjectedFormWidget> createState() =>
      _ConstructorInjectedFormWidgetState();
}

class _ConstructorInjectedFormWidgetState
    extends
        BlocxFormWidgetState<
          ConstructorInjectedFormWidget,
          DemoFormEntity,
          void,
          DemoField
        > {
  @override
  List<DemoField> get keys => DemoField.values;

  @override
  Widget formWidget(
    BuildContext context,
    BlocxFormState<DemoFormEntity, DemoField> state,
  ) {
    return Text('Form initialized: ${state.formData.title}');
  }
}

// Widget under test for DI form widget with context.read
class ContextInjectedFormWidget extends BlocxFormWidget<void> {
  const ContextInjectedFormWidget({super.key});

  @override
  State<ContextInjectedFormWidget> createState() =>
      _ContextInjectedFormWidgetState();
}

class _ContextInjectedFormWidgetState
    extends
        BlocxFormWidgetState<
          ContextInjectedFormWidget,
          DemoFormEntity,
          void,
          DemoField
        > {
  @override
  List<DemoField> get keys => DemoField.values;

  @override
  Widget formWidget(
    BuildContext context,
    BlocxFormState<DemoFormEntity, DemoField> state,
  ) {
    return Text('Form initialized: ${state.formData.title}');
  }
}

class DummyLocalizations extends BlocXLocalizations {
  @override
  String errorCodeMessage(BlocXErrorCode errorCode) => 'Error';
  @override
  String get close => 'Close';
  @override
  String get copyDetails => 'Copy';
  @override
  String get cancel => 'Cancel';
  @override
  String get delete => 'Delete';
  @override
  String get deleteItem => 'Delete';
  @override
  String get areYouSure => 'Are you sure?';
  @override
  String get areYouSureYouWantToDeleteThisItem => 'Are you sure?';
  @override
  String dateRangeError(DateTime minDate, DateTime maxDate) => 'Date error';
  @override
  String get details => 'Details';
  @override
  String get emptyListText => 'No items available';
  @override
  String get errorDetailsCopied => 'Copied';
  @override
  String exactLengthFieldError(int length) => 'Length error';
  @override
  String fileSizeMustBeSmallerThan(String format) => 'Size error';
  @override
  String greaterThanFieldError(int otherValue) => 'Greater error';
  @override
  String get invalidEmail => 'Invalid email';
  @override
  String get invalidPhoneNumber => 'Invalid phone';
  @override
  String get invalidUrl => 'Invalid URL';
  @override
  String lengthRangeError(minLength, maxLength) => 'Range error';
  @override
  String lessThanFieldError(int otherValue) => 'Less error';
  @override
  String get loadingText => 'Loading items...';
  @override
  String maxDateError(DateTime maxDate) => 'Max date error';
  @override
  String maxLengthError(maxLength) => 'Max length error';
  @override
  String maxNumberOfItemsCanBeSelected(int max) => 'Max select error';
  @override
  String maxValueError(num maxValue) => 'Max value error';
  @override
  String minDateError(DateTime minDate) => 'Min date error';
  @override
  String minLengthError(maxLength) => 'Min length error';
  @override
  String minNumberOfItemsMustBeSelected(int min) => 'Min select error';
  @override
  String minValueError(num minValue) => 'Min value error';
  @override
  String mustBeAfterDateField(String otherFieldName) => 'After error';
  @override
  String mustBeBeforeDateField(String otherFieldName) => 'Before error';
  @override
  String numberRangeError(num minValue, num maxValue) => 'Number error';
  @override
  String get onlyAlphanumericAllowed => 'Alphanumeric error';
  @override
  String get onlyNumbersAllowed => 'Numbers error';
  @override
  String get report => 'Report';
  @override
  String get selectedItemsMustBeUnique => 'Unique error';
  @override
  String get somethingWentWrong => 'Something went wrong';
  @override
  String get thisFieldIsRequired => 'Required';
  @override
  String get tryAgain => 'Try again';
  @override
  String get valuesDoNotMatch => 'Mismatch';
}

void main() {
  setUpAll(() {
    BlocXLocalizations.localizations = DummyLocalizations();
  });

  group('L2: Composable BlocxCollectionView & BlocxFormView', () {
    testWidgets(
      'BlocxCollectionView renders items standalone without BlocxCollectionWidgetState',
      (tester) async {
        final bloc = FakeCollectionBloc(
          initialItems: const [
            TestItemEntity(id: '1', title: 'First Item'),
            TestItemEntity(id: '2', title: 'Second Item'),
          ],
        );
        bloc.add(
          BlocxCollectionEventLoadInitialPage<TestItemEntity, void>(
            payload: null,
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BlocxCollectionView<TestItemEntity, void>(
                bloc: bloc,
                settings: CollectionSettings(
                  type: CollectionWidgetStateType.list,
                  options: const InfiniteListOptions(),
                ),
                itemBuilder: (context, item) =>
                    ListTile(key: ValueKey(item.id), title: Text(item.title)),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.text('First Item'), findsOneWidget);
        expect(find.text('Second Item'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        bloc.close();
      },
    );

    testWidgets('BlocxCollectionView renders topWidget and bottomWidget', (
      tester,
    ) async {
      final bloc = FakeCollectionBloc(
        initialItems: const [TestItemEntity(id: '1', title: 'Item 1')],
      );
      bloc.add(
        BlocxCollectionEventLoadInitialPage<TestItemEntity, void>(
          payload: null,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocxCollectionView<TestItemEntity, void>(
              bloc: bloc,
              settings: CollectionSettings(
                type: CollectionWidgetStateType.list,
                options: const InfiniteListOptions(),
              ),
              topWidget: (context, state) => const Text('TOP_HEADER'),
              bottomWidget: (context, state) => const Text('BOTTOM_FOOTER'),
              itemBuilder: (context, item) => Text(item.title),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('TOP_HEADER'), findsOneWidget);
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('BOTTOM_FOOTER'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      bloc.close();
    });

    testWidgets('BlocxCollectionView renders empty widget when list is empty', (
      tester,
    ) async {
      final bloc = FakeCollectionBloc(initialItems: const []);
      bloc.add(
        BlocxCollectionEventLoadInitialPage<TestItemEntity, void>(
          payload: null,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocxCollectionView<TestItemEntity, void>(
              bloc: bloc,
              settings: CollectionSettings(
                type: CollectionWidgetStateType.list,
                options: const InfiniteListOptions(),
              ),
              itemBuilder: (context, item) => Text(item.title),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      // Default empty widget renders Icons.data_object_rounded
      expect(find.byIcon(Icons.data_object_rounded), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      bloc.close();
    });

    testWidgets(
      'BlocxFormView renders standalone without BlocxFormWidgetState',
      (tester) async {
        final formBloc = DemoFormBloc(
          const DemoFormEntity(title: 'Standalone Profile'),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BlocxFormView<DemoFormEntity, void, DemoField>(
                bloc: formBloc,
                builder: (context, state) {
                  return Text('Value: ${state.formData.title}');
                },
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.text('Value: Standalone Profile'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        formBloc.close();
      },
    );
  });

  group('L3: DI-friendly construction for Collection and Form widgets', () {
    testWidgets(
      'BlocxCollectionWidget resolves bloc from constructor widget.bloc without subclass generateBloc override',
      (tester) async {
        final bloc = FakeCollectionBloc(
          initialItems: const [
            TestItemEntity(id: '1', title: 'Constructor DI Item'),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ConstructorInjectedCollectionWidget(bloc: bloc),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.text('Constructor DI Item'), findsOneWidget);

        // Verify that when widget is disposed, bloc is not automatically closed because it was externally provided
        await tester.pumpWidget(const MaterialApp(home: SizedBox()));
        expect(bloc.isClosed, isFalse);

        bloc.close();
      },
    );

    testWidgets(
      'BlocxCollectionWidget resolves bloc from ancestor context.read without subclass generateBloc override',
      (tester) async {
        final bloc = FakeCollectionBloc(
          initialItems: const [
            TestItemEntity(id: '1', title: 'Context DI Item'),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body:
                  BlocProvider<BlocxCollectionBloc<TestItemEntity, void>>.value(
                    value: bloc,
                    child: const ContextInjectedCollectionWidget(),
                  ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.text('Context DI Item'), findsOneWidget);

        await tester.pumpWidget(const MaterialApp(home: SizedBox()));
        expect(bloc.isClosed, isFalse);

        bloc.close();
      },
    );

    testWidgets(
      'BlocxFormWidget resolves bloc from constructor widget.bloc without subclass generateBloc override',
      (tester) async {
        final formBloc = DemoFormBloc(
          const DemoFormEntity(title: 'Injected Form'),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: ConstructorInjectedFormWidget(bloc: formBloc)),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.text('Form initialized: Injected Form'), findsOneWidget);

        await tester.pumpWidget(const MaterialApp(home: SizedBox()));
        expect(formBloc.isClosed, isFalse);

        formBloc.close();
      },
    );

    testWidgets(
      'BlocxFormWidget resolves bloc from ancestor context.read without subclass generateBloc override',
      (tester) async {
        final formBloc = DemoFormBloc(
          const DemoFormEntity(title: 'Context Form'),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body:
                  BlocProvider<
                    BlocxFormBloc<DemoFormEntity, void, DemoField>
                  >.value(
                    value: formBloc,
                    child: const ContextInjectedFormWidget(),
                  ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.text('Form initialized: Context Form'), findsOneWidget);

        await tester.pumpWidget(const MaterialApp(home: SizedBox()));
        expect(formBloc.isClosed, isFalse);

        formBloc.close();
      },
    );
  });

  group(
    'Responsive Manager collection lifecycle across Mobile/Tablet/Windows',
    () {
      testWidgets(
        'preserves pending search text, filters, and selection across 3 distinct layout classes without reloading',
        (tester) async {
          final bloc = _TrackingCollectionBloc(
            initialItems: const [
              TestItemEntity(id: '1', title: 'Alpha'),
              TestItemEntity(id: '2', title: 'Beta'),
            ],
          );
          final rmKey = GlobalKey<_ResponsiveCollectionRMState>();

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: _ResponsiveCollectionRM(key: rmKey, bloc: bloc),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(bloc.initialLoadCalls, equals(1));
          expect(find.text('Alpha'), findsOneWidget);

          // Apply filter, select item, and type search text before 300ms debounce finishes.
          bloc.add(
            BlocxCollectionEventFilter<TestItemEntity, String>(
              filter: 'active',
            ),
          );
          bloc.add(
            BlocxCollectionEventSelectItem<TestItemEntity>(
              item: const TestItemEntity(id: '1', title: 'Alpha'),
            ),
          );
          await tester.pump(const Duration(milliseconds: 600));
          final loadsBeforeResize = bloc.initialLoadCalls;
          await tester.enterText(find.blocxSearchField(), 'Al');
          await tester.pump(const Duration(milliseconds: 50));

          // Switch Mobile -> Tablet -> Windows -> Mobile before debounce completes.
          for (final layout in ['tablet', 'windows', 'mobile']) {
            rmKey.currentState!.setLayout(layout);
            await tester.pump();
            expect(find.text('layout:$layout'), findsOneWidget);
            expect(bloc.initialLoadCalls, equals(loadsBeforeResize));
            expect(bloc.closeCalls, equals(0));
            expect(rmKey.currentState!.searchController.text, equals('Al'));
            final field = tester.widget<TextField>(
              find.descendant(
                of: find.blocxSearchField(),
                matching: find.byType(TextField),
                matchRoot: true,
              ),
            );
            expect(field.controller?.text, equals('Al'));
            expect(bloc.state.selectedItemIds, contains('1'));
            expect(bloc.state.filter, equals('active'));
          }

          // Wait past debounce and verify search completes cleanly.
          await tester.pump(const Duration(milliseconds: 400));

          // Explicit retry still dispatches initial page load.
          bloc.add(
            BlocxCollectionEventLoadInitialPage<TestItemEntity, void>(
              payload: null,
            ),
          );
          await tester.pump();
          expect(bloc.initialLoadCalls, equals(loadsBeforeResize + 1));

          // Unmount RM: closes BLoC once and leaves no dangling exceptions.
          await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
          await tester.pump();
          expect(bloc.closeCalls, equals(1));
          expect(rmKey.currentState, isNull);
          await tester.runAsync(() => Future<void>.delayed(Duration.zero));
          await tester.pump(const Duration(milliseconds: 10));
          expect(bloc.infiniteListBloc.isClosed, isTrue);
        },
      );

      testWidgets(
        'standalone BlocxCollectionWidget keeps loadOnInit true and owns internal search controller',
        (tester) async {
          final bloc = _TrackingCollectionBloc(
            initialItems: const [TestItemEntity(id: '1', title: 'Alpha')],
          );
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: ConstructorInjectedCollectionWidget(bloc: bloc),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(bloc.initialLoadCalls, equals(1));
          expect(bloc.isClosed, isFalse);

          await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
          await tester.pump();
          expect(bloc.isClosed, isFalse);
          bloc.close();
          await tester.pump();
        },
      );
    },
  );
}

class _TrackingCollectionBloc extends FakeCollectionBloc
    with BlocxCollectionFilterMixin<TestItemEntity, void, String> {
  int initialLoadCalls = 0;
  int closeCalls = 0;
  final List<String> searchCalls = [];

  _TrackingCollectionBloc({super.initialItems});

  @override
  Future<void> search(
    BlocxCollectionEventSearch<TestItemEntity> event,
    Emitter<BlocxCollectionState<TestItemEntity>> emit,
  ) async {
    searchCalls.add(event.searchText);
  }

  @override
  Future<void> loadInitialPage(
    BlocxCollectionEventLoadInitialPage<TestItemEntity, void> event,
    Emitter<BlocxCollectionState<TestItemEntity>> emit,
  ) {
    initialLoadCalls++;
    return super.loadInitialPage(event, emit);
  }

  @override
  Future<void> close() async {
    closeCalls++;
    return super.close();
  }
}

class _ResponsiveCollectionRM extends StatefulWidget {
  final _TrackingCollectionBloc bloc;
  const _ResponsiveCollectionRM({super.key, required this.bloc});

  @override
  State<_ResponsiveCollectionRM> createState() =>
      _ResponsiveCollectionRMState();
}

class _ResponsiveCollectionRMState extends State<_ResponsiveCollectionRM> {
  final TextEditingController searchController = TextEditingController();
  String _layout = 'mobile';

  @override
  void initState() {
    super.initState();
    widget.bloc.add(
      BlocxCollectionEventLoadInitialPage<TestItemEntity, void>(payload: null),
    );
  }

  void setLayout(String next) => setState(() => _layout = next);

  @override
  void dispose() {
    searchController.dispose();
    widget.bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch (_layout) {
    'tablet' => _ColChildTablet(bloc: widget.bloc, search: searchController),
    'windows' => _ColChildWindows(bloc: widget.bloc, search: searchController),
    _ => _ColChildMobile(bloc: widget.bloc, search: searchController),
  };
}

class _ColChildMobile extends BlocxCollectionWidget<void> {
  final TextEditingController search;
  const _ColChildMobile({required super.bloc, required this.search});
  @override
  State<_ColChildMobile> createState() => _ColChildMobileState();
}

class _ColChildTablet extends BlocxCollectionWidget<void> {
  final TextEditingController search;
  const _ColChildTablet({required super.bloc, required this.search});
  @override
  State<_ColChildTablet> createState() => _ColChildTabletState();
}

class _ColChildWindows extends BlocxCollectionWidget<void> {
  final TextEditingController search;
  const _ColChildWindows({required super.bloc, required this.search});
  @override
  State<_ColChildWindows> createState() => _ColChildWindowsState();
}

abstract class _BaseRMChildCollectionState<
  W extends BlocxCollectionWidget<void>
>
    extends BlocxCollectionWidgetState<W, TestItemEntity, void> {
  String get label;
  TextEditingController get borrowedSearch;
  @override
  bool get loadOnInit => false;
  @override
  bool get shouldReloadOnPayloadChange => false;
  @override
  TextEditingController get externalSearchController => borrowedSearch;
  @override
  CollectionSettings get settings => CollectionSettings(
    type: CollectionWidgetStateType.list,
    options: const InfiniteListOptions(),
  );
  @override
  Widget? topWidget(
    BuildContext context,
    BlocxCollectionState<TestItemEntity> state,
  ) => Column(children: [Text('layout:$label'), searchField()]);
  @override
  Widget itemBuilder(BuildContext context, TestItemEntity item) =>
      Text(item.title);
}

class _ColChildMobileState
    extends _BaseRMChildCollectionState<_ColChildMobile> {
  @override
  String get label => 'mobile';
  @override
  TextEditingController get borrowedSearch => widget.search;
}

class _ColChildTabletState
    extends _BaseRMChildCollectionState<_ColChildTablet> {
  @override
  String get label => 'tablet';
  @override
  TextEditingController get borrowedSearch => widget.search;
}

class _ColChildWindowsState
    extends _BaseRMChildCollectionState<_ColChildWindows> {
  @override
  String get label => 'windows';
  @override
  TextEditingController get borrowedSearch => widget.search;
}
