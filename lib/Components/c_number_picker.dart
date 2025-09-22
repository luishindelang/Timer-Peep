import 'package:flutter/material.dart';

class CNumberPicker extends StatefulWidget {
  const CNumberPicker({
    super.key,
    required this.value,
    required this.step,
    required this.onChanged,
    this.min = 0,
    this.useMax = false,
    this.max = 0,
    this.width = 200,
    this.height = 40,
    this.additonalItemsOnEachSide = 1,
    this.vertical = false,
    this.showDezimal = 2,
    this.showBorder = true,
  }) : assert(min <= value);

  final double value;
  final double step;
  final Function(double) onChanged;
  final int min;
  final bool useMax;
  final int max;
  final double width;
  final double height;
  final int additonalItemsOnEachSide;
  final bool vertical;
  final int showDezimal;
  final bool showBorder;

  @override
  State<CNumberPicker> createState() => _CNumberPickerState();
}

class _CNumberPickerState extends State<CNumberPicker> {
  late ScrollController _scrollController;
  late int _indexOfSelectetItem;

  double get _itemWidth =>
      widget.width / (widget.additonalItemsOnEachSide * 2 + 1);

  bool get isScrolling => _scrollController.position.isScrollingNotifier.value;

  @override
  void initState() {
    final initialOffset =
        (widget.value - widget.min) / widget.step * _itemWidth;
    _scrollController = ScrollController(initialScrollOffset: initialOffset);

    _scrollController.addListener(() {
      _indexOfSelectetItem = (_scrollController.offset / _itemWidth).round();
      widget.onChanged(_indexOfSelectetItem * widget.step);
      Future.delayed(
        const Duration(microseconds: 100),
        () => _centerItem(),
      );
    });
    super.initState();
  }

  @override
  void didUpdateWidget(CNumberPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _centerItem();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _centerItem() {
    if (_scrollController.hasClients && !isScrolling) {
      _scrollController.animateTo(
        _indexOfSelectetItem * _itemWidth,
        duration: const Duration(microseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  Widget _itemBuilder(BuildContext context, int index) {
    final double output = index * widget.step;

    final TextStyle itemTextStyle = output == widget.value
        ? const TextStyle(
            color: Colors.black,
            fontSize: 22,
          )
        : const TextStyle(
            color: Colors.black26,
            fontSize: 16,
          );

    return Container(
      width: _itemWidth,
      height: _itemWidth,
      alignment: Alignment.center,
      child: Text(
        output.toStringAsFixed(widget.showDezimal),
        style: itemTextStyle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.vertical ? widget.width : widget.height,
      width: widget.vertical ? widget.height : widget.width,
      decoration: BoxDecoration(
        border: Border.all(
          color: widget.showBorder ? Colors.black54 : Colors.transparent,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: NotificationListener<ScrollEndNotification>(
        onNotification: (not) {
          if (not.dragDetails?.primaryVelocity == 0) {
            Future.microtask(
              () => _centerItem(),
            );
          }
          return true;
        },
        child: widget.useMax
            ? ListView.builder(
                controller: _scrollController,
                scrollDirection:
                    widget.vertical ? Axis.vertical : Axis.horizontal,
                itemBuilder: _itemBuilder,
                padding: widget.vertical
                    ? EdgeInsets.symmetric(
                        vertical: _itemWidth * widget.additonalItemsOnEachSide)
                    : EdgeInsets.symmetric(
                        horizontal:
                            _itemWidth * widget.additonalItemsOnEachSide),
                itemCount: widget.max + 1,
              )
            : ListView.builder(
                controller: _scrollController,
                scrollDirection:
                    widget.vertical ? Axis.vertical : Axis.horizontal,
                itemBuilder: _itemBuilder,
                padding: widget.vertical
                    ? EdgeInsets.symmetric(
                        vertical: _itemWidth * widget.additonalItemsOnEachSide)
                    : EdgeInsets.symmetric(
                        horizontal:
                            _itemWidth * widget.additonalItemsOnEachSide),
              ),
      ),
    );
  }
}
