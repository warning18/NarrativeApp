// The dark iron pop-up kit (Art's set B, the user's choice of 24 December
// 2026, art/handoff/popup-iron/BRIEF.md): the frame, the bottom sheet with an
// open foot, the one-line notice, the tooltip and its tail, the buttons
// (Take, second, disabled) and the close mark. Nine-slice pictures drawn at a
// whole number of device pixels per art pixel, so no edge blurs or seams.
// Nothing uses it yet: the screens take it one by one (the consistency plan).
import 'weather_holes.dart' show NoWeather;

import 'package:flutter/material.dart';

import '../theme/frame_style.dart' show FrameImages;
import '../theme/palette.dart' show Palette;

const String _dir = 'assets/ui/frames/popup_iron';

/// The text on the iron's dark centre, and on a disabled button.
const Color inkPopupText = Palette.apolloCream;
const Color inkPopupTextOff = Palette.apolloSteel;

/// The logical size of one art pixel at about [times] dp, rounded to whole
/// device pixels (a 2.625 phone draws ×2 as 5 device pixels, not 5.25).
double inkPopupPixel(BuildContext context, {int times = 2}) {
  final ratio = MediaQuery.devicePixelRatioOf(context);
  final device = (times * ratio).roundToDouble();
  return (device < 1 ? 1.0 : device) / ratio;
}

/// The iron frame's dark centre, which a dialog wearing [InkPopupBorder]
/// fills with.
const Color inkPopupFill = Palette.apolloNight;

/// The kit's framed pieces a [InkPopupBorder] draws: the file, the
/// 9-slice's margin, its middle and the edge a box inside keeps clear of.
enum InkPopupPiece {
  frame('frame_9slice_24', 8, 5, Rect.fromLTRB(8, 8, 16, 16)),
  sheet('sheet_9slice_24x16', 8, 5, Rect.fromLTRB(8, 8, 16, 16)),
  notice('notice_9slice_16x12', 4, 3, Rect.fromLTRB(4, 4, 12, 8)),
  tooltip('tooltip_9slice_16', 5, 2, Rect.fromLTRB(5, 5, 11, 11));

  const InkPopupPiece(this.file, this.slice, this.edge, this.middle);
  final String file;
  final int slice;
  final int edge;
  final Rect middle;
}

/// Marks a theme as the Tower's iron pop-ups' (its notices draw the iron
/// frame), with the size of one art pixel.
@immutable
class InkPopupLook extends ThemeExtension<InkPopupLook> {
  const InkPopupLook({this.pixel = 2});
  final double pixel;

  static InkPopupLook? of(BuildContext context) =>
      Theme.of(context).extension<InkPopupLook>();

  @override
  InkPopupLook copyWith({double? pixel}) =>
      InkPopupLook(pixel: pixel ?? this.pixel);

  @override
  InkPopupLook lerp(InkPopupLook? other, double t) =>
      t < 0.5 ? this : other ?? this;
}

/// The iron pop-up frame (frame_9slice_24) as a shape, for a [Dialog] or any
/// [Material]: the nine-slice drawn [pixel] logical pixels per art pixel
/// (pass [inkPopupPixel]), its centre the fill. The text inside keeps
/// [inset] clear of the edge, the width of the corner rivets.
class InkPopupBorder extends OutlinedBorder {
  const InkPopupBorder({this.pixel = 2})
      : piece = InkPopupPiece.frame,
        super(side: BorderSide.none);

  /// The bottom sheet's frame (sheet_9slice_24x16): the top corners, the top
  /// and the sides, its foot open on the screen's edge.
  const InkPopupBorder.sheet({this.pixel = 2})
      : piece = InkPopupPiece.sheet,
        super(side: BorderSide.none);

  /// The thin one-line notice (notice_9slice_16x12): a toast.
  const InkPopupBorder.notice({this.pixel = 2})
      : piece = InkPopupPiece.notice,
        super(side: BorderSide.none);

  /// The tooltip's body (tooltip_9slice_16).
  const InkPopupBorder.tooltip({this.pixel = 2})
      : piece = InkPopupPiece.tooltip,
        super(side: BorderSide.none);

  final double pixel;

  /// Which of the kit's pieces it draws.
  final InkPopupPiece piece;

  /// Whether this is the bottom sheet's frame, open at its foot.
  bool get sheet => piece == InkPopupPiece.sheet;

  /// Starts loading the pictures, so the first one shown is framed.
  static void preload() {
    for (final p in InkPopupPiece.values) {
      FrameImages.image('popup_iron', p.file);
    }
  }

  /// The ring's width, corners included (none at a sheet's foot).
  double get inset => piece.slice * pixel;

  EdgeInsets get _ring => sheet
      ? EdgeInsets.fromLTRB(inset, inset, inset, 0)
      : EdgeInsets.all(inset);

  @override
  EdgeInsetsGeometry get dimensions {
    final e = piece.edge * pixel;
    return sheet ? EdgeInsets.fromLTRB(e, e, e, 0) : EdgeInsets.all(e);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect((dimensions as EdgeInsets).deflateRect(rect));

  /// The box with its corners cut by one art pixel, as the art's are (a
  /// sheet's foot square, on the screen's edge).
  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final c = pixel;
    final foot = sheet ? 0.0 : c;
    return Path()
      ..moveTo(rect.left + c, rect.top)
      ..lineTo(rect.right - c, rect.top)
      ..lineTo(rect.right, rect.top + c)
      ..lineTo(rect.right, rect.bottom - foot)
      ..lineTo(rect.right - foot, rect.bottom)
      ..lineTo(rect.left + foot, rect.bottom)
      ..lineTo(rect.left, rect.bottom - foot)
      ..lineTo(rect.left, rect.top + c)
      ..close();
  }

  @override
  InkPopupBorder copyWith({BorderSide? side}) => this;

  @override
  InkPopupBorder scale(double t) => this;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final img = FrameImages.image('popup_iron', piece.file);
    if (img == null) return;
    // Drawn in art pixels, then scaled: the corners keep their pixels, the
    // edges (one colour along their run) stretch. A Material paints its
    // border over its child, so only the ring is drawn: the centre is the
    // dialog's own fill.
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect)
        ..addRect(_ring.deflateRect(rect)),
    );
    canvas.translate(rect.left, rect.top);
    canvas.scale(pixel);
    canvas.drawImageNine(
      img,
      // The middle: the slice in from each side (a sheet's art ends at
      // its middle's foot, open).
      piece.middle,
      Rect.fromLTWH(0, 0, rect.width / pixel, rect.height / pixel),
      Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false,
    );
    canvas.restore();
  }

  @override
  bool operator ==(Object other) =>
      other is InkPopupBorder && other.pixel == pixel && other.piece == piece;

  @override
  int get hashCode => Object.hash(pixel, piece);
}

/// [theme] with its dialogs in the iron pop-up frame: the frame, its dark
/// centre and the kit's light text.
ThemeData inkPopupDialogs(ThemeData theme, {required double pixel}) =>
    theme.copyWith(
      dialogTheme: theme.dialogTheme.copyWith(
        backgroundColor: inkPopupFill,
        surfaceTintColor: Colors.transparent,
        shape: InkPopupBorder(pixel: pixel),
        titleTextStyle:
            (theme.dialogTheme.titleTextStyle ?? theme.textTheme.headlineSmall)
                ?.copyWith(color: inkPopupText),
        contentTextStyle:
            (theme.dialogTheme.contentTextStyle ?? theme.textTheme.bodyMedium)
                ?.copyWith(color: inkPopupText),
      ),
    );

/// [theme] with its bottom sheets in the iron sheet frame (the Tower's and
/// the Descent's, consistency PR 3): the frame open at its foot, its dark
/// centre, the drag handle in the kit's steel.
ThemeData inkPopupSheets(ThemeData theme, {required double pixel}) =>
    theme.copyWith(
      bottomSheetTheme: theme.bottomSheetTheme.copyWith(
        backgroundColor: inkPopupFill,
        modalBackgroundColor: inkPopupFill,
        surfaceTintColor: Colors.transparent,
        shape: InkPopupBorder.sheet(pixel: pixel),
        dragHandleColor: inkPopupTextOff,
      ),
    );

/// [theme] with its toasts and tooltips in the iron kit (consistency PR 4):
/// a toast in the thin notice frame, floating over the foot of the page; a
/// tooltip in the tooltip frame; and the mark that has [showImmersiveNotice]
/// draw its card in the iron frame.
ThemeData inkPopupNotices(ThemeData theme, {required double pixel}) =>
    theme.copyWith(
      extensions: [
        for (final e in theme.extensions.values)
          if (e is! InkPopupLook) e,
        InkPopupLook(pixel: pixel),
      ],
      snackBarTheme: theme.snackBarTheme.copyWith(
        backgroundColor: inkPopupFill,
        behavior: SnackBarBehavior.floating,
        shape: InkPopupBorder.notice(pixel: pixel),
        elevation: 0,
        contentTextStyle:
            (theme.snackBarTheme.contentTextStyle ?? theme.textTheme.bodyMedium)
                ?.copyWith(color: inkPopupText),
      ),
      tooltipTheme: theme.tooltipTheme.copyWith(
        decoration: ShapeDecoration(
          color: inkPopupFill,
          shape: InkPopupBorder.tooltip(pixel: pixel),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        // Never to the screen's very edge.
        margin: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: (theme.tooltipTheme.textStyle ?? theme.textTheme.bodySmall)
            ?.copyWith(color: inkPopupText),
      ),
    );

/// The Tower's single boxes (consistency PR 5: the arrival, the event to
/// choose, the d20, the gear swap, the sudden event): the iron frame and its
/// dark centre, at the page's art pixel. [thin]: the one-line notice frame
/// (the "Floor N" banner).
ShapeDecoration inkPopupPanel(BuildContext context, {bool thin = false}) {
  final pixel = InkPopupLook.of(context)?.pixel ?? inkPopupPixel(context);
  return ShapeDecoration(
    color: inkPopupFill,
    shape: thin
        ? InkPopupBorder.notice(pixel: pixel)
        : InkPopupBorder(pixel: pixel),
  );
}

/// Inside a single box: the padding of a Container wearing [inkPopupPanel],
/// [gap] clear of the iron ring. The Container adds the shape's own edge
/// (its dimensions) itself, so only the rest of the ring is asked here.
EdgeInsets inkPopupInside(
  BuildContext context, {
  double gap = 6,
  bool thin = false,
}) {
  final pixel = InkPopupLook.of(context)?.pixel ?? inkPopupPixel(context);
  final border =
      thin ? InkPopupBorder.notice(pixel: pixel) : InkPopupBorder(pixel: pixel);
  final edge = (border.dimensions as EdgeInsets).top;
  return EdgeInsets.all(border.inset - edge + gap);
}

/// [child] inside the nine-slice picture [asset] ([size] art pixels, its
/// [insets] in art pixels), with [pad] dp more around the child.
class _NineSlice extends StatelessWidget {
  const _NineSlice({
    required this.asset,
    required this.size,
    required this.insets,
    required this.child,
    this.pad = EdgeInsets.zero,
    this.times = 2,
  });

  final String asset;
  final Size size;
  final EdgeInsets insets;
  final Widget child;
  final EdgeInsets pad;
  final int times;

  @override
  Widget build(BuildContext context) => NoWeather(child: _build(context));

  Widget _build(BuildContext context) {
    final px = inkPopupPixel(context, times: times);
    final centre = Rect.fromLTRB(
      insets.left,
      insets.top,
      size.width - insets.right,
      size.height - insets.bottom,
    );
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            asset,
            // One art pixel = px dp: the image's own scale is its inverse.
            scale: 1 / px,
            centerSlice: centre,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
            isAntiAlias: false,
          ),
        ),
        Padding(padding: insets * px + pad, child: child),
      ],
    );
  }
}

/// The pop-up frame (frame_9slice_24: 8 art pixels on every side).
class InkPopupFrame extends StatelessWidget {
  const InkPopupFrame({
    super.key,
    required this.child,
    this.pad = const EdgeInsets.all(8),
    this.times = 2,
  });

  final Widget child;
  final EdgeInsets pad;
  final int times;

  @override
  Widget build(BuildContext context) => _NineSlice(
        asset: '$_dir/frame_9slice_24.png',
        size: const Size(24, 24),
        insets: const EdgeInsets.all(8),
        pad: pad,
        times: times,
        child: child,
      );
}

/// The bottom sheet (sheet_9slice_24x16): top corners, top and side edges,
/// an open foot.
class InkPopupSheet extends StatelessWidget {
  const InkPopupSheet({
    super.key,
    required this.child,
    this.pad = const EdgeInsets.fromLTRB(12, 8, 12, 16),
    this.times = 2,
  });

  final Widget child;
  final EdgeInsets pad;
  final int times;

  @override
  Widget build(BuildContext context) => _NineSlice(
        asset: '$_dir/sheet_9slice_24x16.png',
        size: const Size(24, 16),
        insets: const EdgeInsets.fromLTRB(8, 8, 8, 0),
        pad: pad,
        times: times,
        child: child,
      );
}

/// The thin one-line notice (notice_9slice_16x12, 4 on every side).
class InkPopupNotice extends StatelessWidget {
  const InkPopupNotice({
    super.key,
    required this.child,
    this.pad = const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    this.times = 2,
  });

  final Widget child;
  final EdgeInsets pad;
  final int times;

  @override
  Widget build(BuildContext context) => _NineSlice(
        asset: '$_dir/notice_9slice_16x12.png',
        size: const Size(16, 12),
        insets: const EdgeInsets.all(4),
        pad: pad,
        times: times,
        child: child,
      );
}

/// A tooltip's body (tooltip_9slice_16, 5 on every side) with its tail
/// pointing down under the middle of its foot (tooltip_tail_9x5).
class InkPopupTooltip extends StatelessWidget {
  const InkPopupTooltip({
    super.key,
    required this.child,
    this.pad = const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    this.times = 2,
    this.tail = true,
  });

  final Widget child;
  final EdgeInsets pad;
  final int times;
  final bool tail;

  @override
  Widget build(BuildContext context) {
    final px = inkPopupPixel(context, times: times);
    final body = _NineSlice(
      asset: '$_dir/tooltip_9slice_16.png',
      size: const Size(16, 16),
      insets: const EdgeInsets.all(5),
      pad: pad,
      times: times,
      child: child,
    );
    if (!tail) return body;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        body,
        // The tail's top row sits on the body's bottom edge.
        Transform.translate(
          offset: Offset(0, -px),
          child: Image.asset(
            '$_dir/tooltip_tail_9x5.png',
            key: const Key('ink_popup_tooltip_tail'),
            scale: 1 / px,
            filterQuality: FilterQuality.none,
            isAntiAlias: false,
          ),
        ),
      ],
    );
  }
}

/// The three iron buttons: Take (red, rivets), a real second choice (white
/// outline), and disabled (grey).
enum InkPopupButtonKind { take, second }

/// An iron button (btn_*: 16 x 14, 4 on every side), its pressed picture
/// while held, the disabled one without [onPressed].
class InkPopupButton extends StatefulWidget {
  const InkPopupButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = InkPopupButtonKind.take,
    this.times = 2,
  });

  final String label;
  final VoidCallback? onPressed;
  final InkPopupButtonKind kind;
  final int times;

  @override
  State<InkPopupButton> createState() => _InkPopupButtonState();
}

class _InkPopupButtonState extends State<InkPopupButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.onPressed != null;
    final name = !on
        ? 'btn_disabled'
        : '${widget.kind == InkPopupButtonKind.take ? 'btn_take' : 'btn_second'}'
            '${_down ? '_pressed' : ''}';
    return Semantics(
      button: true,
      enabled: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: on ? (_) => setState(() => _down = true) : null,
        onTapCancel: on ? () => setState(() => _down = false) : null,
        onTapUp: on ? (_) => setState(() => _down = false) : null,
        onTap: widget.onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: _NineSlice(
            asset: '$_dir/$name.png',
            size: const Size(16, 14),
            insets: const EdgeInsets.all(4),
            pad: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            times: widget.times,
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: on ? inkPopupText : inkPopupTextOff,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The close mark (close: 11 x 11), its pressed picture while held; a 44 dp
/// tap area around it.
class InkPopupClose extends StatefulWidget {
  const InkPopupClose({super.key, required this.onPressed, this.times = 2});

  final VoidCallback onPressed;
  final int times;

  @override
  State<InkPopupClose> createState() => _InkPopupCloseState();
}

class _InkPopupCloseState extends State<InkPopupClose> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final px = inkPopupPixel(context, times: widget.times);
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).closeButtonTooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Image.asset(
              '$_dir/${_down ? 'close_pressed' : 'close'}.png',
              scale: 1 / px,
              filterQuality: FilterQuality.none,
              isAntiAlias: false,
            ),
          ),
        ),
      ),
    );
  }
}
