import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

/// A simple widget for displaying Rive animations from asset files.
/// 
/// This is a convenience wrapper for the Rive 0.14.x API that handles
/// file loading and cleanup automatically.
class RiveSimpleAsset extends StatefulWidget {
  final String assetPath;
  final Fit fit;
  final Alignment alignment;

  const RiveSimpleAsset({
    super.key,
    required this.assetPath,
    this.fit = Fit.contain,
    this.alignment = Alignment.center,
  });

  @override
  State<RiveSimpleAsset> createState() => _RiveSimpleAssetState();
}

class _RiveSimpleAssetState extends State<RiveSimpleAsset> {
  RiveWidgetController? _controller;
  File? _file;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFile();
  }

  @override
  void didUpdateWidget(RiveSimpleAsset oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _disposeRive();
      _loadFile();
    }
  }

  Future<void> _loadFile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final file = await File.asset(
        widget.assetPath,
        riveFactory: Factory.flutter, // Use Flutter renderer for compatibility
      );
      
      if (file == null) {
        throw Exception('Failed to load Rive file: ${widget.assetPath}');
      }

      if (!mounted) {
        file.dispose();
        return;
      }

      _file = file;
      _controller = RiveWidgetController(file);
      
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  void _disposeRive() {
    _controller?.dispose();
    _controller = null;
    _file?.dispose();
    _file = null;
  }

  @override
  void dispose() {
    _disposeRive();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox.shrink();
    }

    if (_error != null || _controller == null) {
      // Return empty widget on error - don't crash the app
      return const SizedBox.shrink();
    }

    return RiveWidget(
      controller: _controller!,
      fit: widget.fit,
      alignment: widget.alignment,
    );
  }
}
