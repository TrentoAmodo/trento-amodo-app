import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/address_candidate.dart';
import '../services/address_service.dart';
import '../theme/colors.dart';

class AddressAutocompleteField extends StatefulWidget {
  const AddressAutocompleteField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.onSelected,
    this.onUseCurrentLocation,
    this.addressService,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final ValueChanged<AddressCandidate>? onSelected;
  final Future<void> Function()? onUseCurrentLocation;
  final AddressService? addressService;

  @override
  State<AddressAutocompleteField> createState() =>
      _AddressAutocompleteFieldState();
}

class _AddressAutocompleteFieldState extends State<AddressAutocompleteField> {
  late final AddressService _service =
      widget.addressService ?? AddressService();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  final OverlayPortalController _overlayController = OverlayPortalController();
  final GlobalKey _fieldKey = GlobalKey();

  Timer? _debounce;
  List<AddressCandidate> _suggestions = [];
  int _requestId = 0;
  String? _lastSelectedText;
  bool _isInteractingWithSuggestions = false;

  bool get _isSearching =>
      (_focusNode.hasFocus || _isInteractingWithSuggestions) &&
      widget.controller.text.trim().length >= 2 &&
      widget.controller.text != _lastSelectedText;

  bool get _shouldShowOverlay => _isSearching && _suggestions.isNotEmpty;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant AddressAutocompleteField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChanged);
      widget.controller.addListener(_onChanged);
    }
  }

  void _syncOverlay() {
    if (!_shouldShowOverlay) {
      if (_overlayController.isShowing) {
        _overlayController.hide();
      }
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_shouldShowOverlay && !_overlayController.isShowing) {
        _overlayController.show();
      }
    });
  }

  void _onFocusChanged() {
    if (_isInteractingWithSuggestions) return;

    if (!_focusNode.hasFocus) {
      _debounce?.cancel();
      _requestId++;
    }
    _syncOverlay();
  }

  void _onChanged() {
    final rawText = widget.controller.text;

    if (rawText == _lastSelectedText) return;
    _lastSelectedText = null;

    _debounce?.cancel();
    final query = rawText.trim();

    if (!_focusNode.hasFocus || query.length < 2) {
      setState(() {
        _suggestions = [];
      });
      _syncOverlay();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 300), () => _search(query));
    _syncOverlay();
  }

  Future<void> _search(String query) async {
    final requestId = ++_requestId;

    try {
      final results = await _service.search(query);
      if (!mounted || requestId != _requestId || !_focusNode.hasFocus) return;
      setState(() {
        _suggestions = results.take(2).toList();
      });
      _syncOverlay();
    } catch (_) {
      if (!mounted || requestId != _requestId || !_focusNode.hasFocus) return;
      setState(() {
        _suggestions = [];
      });
      _syncOverlay();
    }
  }

  void _select(AddressCandidate candidate) {
    _debounce?.cancel();
    _isInteractingWithSuggestions = false;
    _lastSelectedText = candidate.label;
    widget.controller.text = candidate.label;
    widget.controller.selection = TextSelection.collapsed(
      offset: widget.controller.text.length,
    );
    setState(() {
      _suggestions = [];
    });
    if (_overlayController.isShowing) {
      _overlayController.hide();
    }
    widget.onSelected?.call(candidate);
    _focusNode.unfocus();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.controller.removeListener(_onChanged);
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    if (widget.addressService == null) _service.close();
    super.dispose();
  }

  Widget _buildOverlay(BuildContext context) {
    final renderBox =
        _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    final width = renderBox?.size.width ?? 300;

    return Positioned(
      width: width,
      child: CompositedTransformFollower(
        link: _layerLink,
        showWhenUnlinked: false,
        targetAnchor: Alignment.bottomLeft,
        followerAnchor: Alignment.topLeft,
        offset: const Offset(0, 6),
        child: Listener(
          onPointerDown: (_) => _isInteractingWithSuggestions = true,
          onPointerUp: (_) {
            _isInteractingWithSuggestions = false;
            Future.microtask(() {
              if (mounted && !_focusNode.hasFocus) {
                _syncOverlay();
              }
            });
          },
          onPointerCancel: (_) {
            _isInteractingWithSuggestions = false;
            if (mounted && !_focusNode.hasFocus) {
              _syncOverlay();
            }
          },
          child: Material(
            color: AppColors.surface,
            elevation: 8,
            shadowColor: Colors.black54,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: _suggestions.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, color: AppColors.border),
              itemBuilder: (context, index) {
                final candidate = _suggestions[index];

                return ListTile(
                  dense: true,
                  textColor: AppColors.textPrimary,
                  iconColor: AppColors.textSecondary,
                  leading: const Icon(Icons.location_on_outlined, size: 20),
                  title: Text(candidate.label),
                  onTap: () => _select(candidate),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        OverlayPortal(
          controller: _overlayController,
          overlayChildBuilder: _buildOverlay,
          child: CompositedTransformTarget(
            link: _layerLink,
            child: TextField(
              key: _fieldKey,
              controller: widget.controller,
              focusNode: _focusNode,
              style: const TextStyle(color: AppColors.textPrimary),
              cursorColor: AppColors.primary,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                prefixIcon: widget.onUseCurrentLocation == null
                    ? Icon(widget.icon)
                    : IconButton(
                        tooltip: 'Usa la posizione attuale',
                        icon: Icon(widget.icon),
                        onPressed: widget.onUseCurrentLocation,
                      ),
                prefixIconColor: AppColors.textSecondary,
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
