import 'package:blocx_core/blocx_core.dart';
import 'package:blocx_core/collection_bloc.dart'
    show
        BlocxInfiniteListBloc,
        BlocxInfiniteListState,
        BlocxInfiniteListStateRefresh,
        BlocxInfiniteListEventVerticalDragUpdated,
        BlocxInfiniteListEventVerticalDragStarted,
        BlocxInfiniteListEventVerticalDragEnded,
        BlocxInfiniteListEventOnScroll;
import 'package:flutter_blocx/src/widgets/collection/options/infinite_list_options.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scroll_to_index/scroll_to_index.dart';
import 'package:visibility_detector/visibility_detector.dart';

class InfiniteList<Entity extends BlocxBaseEntity> extends StatefulWidget {
  final InfiniteListOptions options;

  final List<Entity> items;
  final BlocxInfiniteListBloc bloc;
  final bool isRefreshable;
  final Widget Function(BuildContext context, Entity item) itemBuilder;
  final Widget Function(BuildContext context, int index)? separatorBuilder;

  final void Function()? loadBottomData;
  final void Function()? loadTopData;
  final void Function()? refreshOnSwipe;

  final ScrollController? scrollController;
  final Widget? Function(BuildContext context, bool isLoadingMore)?
  loadMoreWidgetBuilder;
  final Widget? Function(BuildContext context, double swipeRefreshHeight)?
  refreshWidgetBuilder;

  const InfiniteList({
    super.key,
    required this.options,
    required this.items,
    required this.itemBuilder,
    required this.bloc,
    required this.isRefreshable,
    this.separatorBuilder,
    this.refreshOnSwipe,
    this.loadBottomData,
    this.loadTopData,
    this.scrollController,
    this.loadMoreWidgetBuilder,
    this.refreshWidgetBuilder,
  });

  @override
  InfiniteListWidgetState<Entity> createState() =>
      InfiniteListWidgetState<Entity>();
}

class InfiniteListWidgetState<Entity extends BlocxBaseEntity>
    extends State<InfiniteList<Entity>> {
  late final String uuid;

  // Only used if no external controller is provided for any internal checks.
  late final ScrollController _internalController = ScrollController();

  BlocxInfiniteListBloc get bloc => widget.bloc;
  InfiniteListOptions get options => widget.options;

  ScrollController get effectiveController =>
      widget.scrollController ?? _internalController;

  @override
  void initState() {
    super.initState();
    uuid = 'InfiniteList-${identityHashCode(this)}';
  }

  @override
  void dispose() {
    super.dispose();
    if (widget.scrollController == null) _internalController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BlocxInfiniteListBloc>.value(
      value: widget.bloc,
      child: BlocConsumer<BlocxInfiniteListBloc, BlocxInfiniteListState>(
        bloc: widget.bloc,
        listener: blocListener,
        buildWhen: (_, c) => c.shouldRebuild,
        builder: (context, state) {
          var core = _plainList(context, state);
          core = maybeSetupRefresh(state, child: core);
          core = putInExpandedIfNotShrunk(context, state, core);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              options.reverse
                  ? loadMoreWidget(context, state)
                  : swipeRefreshWidget(context, state),
              core,
              options.reverse
                  ? swipeRefreshWidget(context, state)
                  : loadMoreWidget(context, state),
            ],
          );
        },
      ),
    );
  }

  Widget putInExpandedIfNotShrunk(
    BuildContext context,
    BlocxInfiniteListState state,
    Widget child,
  ) {
    if (options.shrinkWrap) return child;
    return Expanded(child: child);
  }

  Widget maybeSetupRefresh(
    BlocxInfiniteListState state, {
    required Widget child,
  }) {
    if (!widget.isRefreshable) return child;
    return Listener(
      onPointerDown: (d) => bloc.add(
        BlocxInfiniteListEventVerticalDragStarted(globalY: d.position.dy),
      ),
      onPointerUp: (d) => bloc.add(BlocxInfiniteListEventVerticalDragEnded()),
      onPointerMove: maySwipe
          ? (d) => bloc.add(
              BlocxInfiniteListEventVerticalDragUpdated(globalY: d.position.dy),
            )
          : null,
      onPointerCancel: maySwipe
          ? (_) => bloc.add(
              BlocxInfiniteListEventVerticalDragUpdated(globalY: null),
            )
          : null,
      child: child,
    );
  }

  bool _handleScrollNotification(
    ScrollNotification n,
    BlocxInfiniteListState state,
  ) {
    if (n is UserScrollNotification) {
      onScroll(n);
    }
    _checkScrollExtentLoadMore(n.metrics, state);
    return false;
  }

  bool _isTriggeringLoadMore = false;

  void _checkScrollExtentLoadMore(
    ScrollMetrics metrics,
    BlocxInfiniteListState state,
  ) {
    if (!state.isLoadingMore && !bloc.state.isLoadingMore) {
      _isTriggeringLoadMore = false;
    }

    if (_isTriggeringLoadMore ||
        state.isLoadingMore ||
        bloc.state.isLoadingMore ||
        state.hasReachedEnd ||
        state.isScrollingUp ||
        widget.loadBottomData == null) {
      return;
    }

    final nearBottom = options.reverse
        ? metrics.extentBefore <= 150.0
        : metrics.extentAfter <= 150.0;

    if (nearBottom && metrics.maxScrollExtent > 0) {
      _isTriggeringLoadMore = true;
      bloc.setLoadingBottomStatus(true);
      widget.loadBottomData!();
    }
  }

  bool get _atTopByController =>
      effectiveController.hasClients &&
      effectiveController.position.pixels <= 0.0;

  bool get _atBottomByController =>
      effectiveController.hasClients &&
      (effectiveController.position.pixels >=
          effectiveController.position.maxScrollExtent - 1.0);

  bool get _atRefreshEdge {
    return options.reverse
        ? (bloc.state.isAtBottom || _atBottomByController)
        : (bloc.state.isAtTop || _atTopByController);
  }

  bool get maySwipe =>
      _atRefreshEdge &&
      !bloc.state.isRefreshing &&
      widget.refreshOnSwipe != null;

  @visibleForTesting
  void onVisibilityChanged(VisibilityInfo c, BlocxInfiniteListState state) {
    final currentState = bloc.state;
    if (c.visibleFraction < 0.5 ||
        currentState.isLoadingMore ||
        currentState.hasReachedEnd ||
        widget.loadBottomData == null ||
        currentState.isScrollingUp) {
      return;
    }
    bloc.setLoadingBottomStatus(true);
    widget.loadBottomData!();
  }

  bool onScroll(UserScrollNotification n) {
    final isIdle = n.direction == ScrollDirection.idle;
    final isAtTop = n.metrics.extentBefore <= 0.0;
    final isAtBottom = n.metrics.extentAfter <= 0.0;

    bool isScrollingUp;
    if (options.reverse) {
      isScrollingUp = !isIdle && n.direction == ScrollDirection.reverse;
    } else {
      isScrollingUp = !isIdle && n.direction == ScrollDirection.forward;
    }

    bloc.add(
      BlocxInfiniteListEventOnScroll(
        isAtTop: isAtTop,
        isScrollingUp: isScrollingUp,
        isAtBottom: isAtBottom,
        isIdle: isIdle,
      ),
    );
    return false;
  }

  Widget loadMoreWidget(BuildContext context, BlocxInfiniteListState state) {
    final external = widget.loadMoreWidgetBuilder?.call(
      context,
      state.isLoadingMore,
    );
    if (external != null) return external;
    final scheme = Theme.of(context).colorScheme;
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      child: state.isLoadingMore
          ? Container(
              padding: const EdgeInsets.all(16),
              color: scheme.primary,
              child: Center(
                child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(color: scheme.onPrimary),
                ),
              ),
            )
          : const SizedBox(),
    );
  }

  Widget swipeRefreshWidget(
    BuildContext context,
    BlocxInfiniteListState state,
  ) {
    if (!widget.isRefreshable || state.swipeRefreshHeight == 0) {
      return const SizedBox.square(dimension: 0);
    }
    final external = widget.refreshWidgetBuilder?.call(
      context,
      state.swipeRefreshHeight,
    );
    if (external != null) return external;
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      color: primary,
      height: state.swipeRefreshHeight,
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(color: Colors.white),
        ),
      ),
    );
  }

  void blocListener(BuildContext context, BlocxInfiniteListState state) {
    if (state is BlocxInfiniteListStateRefresh) {
      widget.refreshOnSwipe?.call();
    }
  }

  Widget wrapInAutoScrollTag(Widget itemWidget, Entity data, int index) {
    return AutoScrollTag(
      key: ValueKey(data.identifier),
      controller: effectiveController as AutoScrollController,
      index: index,
      child: itemWidget,
    );
  }

  Widget _itemBuilder(
    BuildContext context,
    Entity data,
    int index,
    BlocxInfiniteListState state,
  ) {
    final isBottomLoadingTrigger =
        index == (widget.items.length - options.loadMoreTriggerItemDistance) &&
        !state.hasReachedEnd;

    Widget itemWidget = KeyedSubtree(
      key: ValueKey<String>('blocx_item_${data.identifier}'),
      child: widget.itemBuilder(context, data),
    );
    if (widget.scrollController is AutoScrollController) {
      itemWidget = wrapInAutoScrollTag(itemWidget, data, index);
    }

    if (isBottomLoadingTrigger && !state.hasReachedEnd) {
      return VisibilityDetector(
        key: Key("$uuid-LoadMore"),
        onVisibilityChanged: (c) => onVisibilityChanged(c, state),
        child: itemWidget,
      );
    }

    return itemWidget;
  }

  Widget _plainList(BuildContext context, BlocxInfiniteListState state) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) => _handleScrollNotification(n, state),
      child: ListView.separated(
        controller: widget.scrollController ?? effectiveController,
        physics: options.scrollPhysics ?? const AlwaysScrollableScrollPhysics(),
        shrinkWrap: options.shrinkWrap,
        itemCount: widget.items.length,
        padding: options.padding,
        reverse: options.reverse,
        separatorBuilder:
            widget.separatorBuilder ?? (_, _) => const SizedBox(height: 8),
        itemBuilder: (c, i) => _itemBuilder(c, widget.items[i], i, state),
      ),
    );
  }
}
