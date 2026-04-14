import 'package:flutter/material.dart';

/// Animated icon widget for the Play tab
class AnimatedPlayIcon extends StatefulWidget {
  final bool isSelected;
  final Color color;
  final double size;

  const AnimatedPlayIcon({
    Key? key,
    required this.isSelected,
    this.color = const Color(0xFF6B5FFF),
    this.size = 24,
  }) : super(key: key);

  @override
  State<AnimatedPlayIcon> createState() => _AnimatedPlayIconState();
}

class _AnimatedPlayIconState extends State<AnimatedPlayIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _rotateAnimation = Tween<double>(begin: -0.2, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    if (widget.isSelected) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AnimatedPlayIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _controller.forward();
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Transform.rotate(
        angle: _rotateAnimation.value,
        child: Icon(
          Icons.play_circle_filled_rounded,
          color: widget.color,
          size: widget.size,
        ),
      ),
    );
  }
}

/// Animated icon widget for the History tab
class AnimatedHistoryIcon extends StatefulWidget {
  final bool isSelected;
  final Color color;
  final double size;

  const AnimatedHistoryIcon({
    Key? key,
    required this.isSelected,
    this.color = const Color(0xFF6B5FFF),
    this.size = 24,
  }) : super(key: key);

  @override
  State<AnimatedHistoryIcon> createState() => _AnimatedHistoryIconState();
}

class _AnimatedHistoryIconState extends State<AnimatedHistoryIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _rotateAnimation = Tween<double>(begin: -0.3, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    if (widget.isSelected) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AnimatedHistoryIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _controller.forward();
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Transform.rotate(
        angle: _rotateAnimation.value,
        child: Icon(
          Icons.history_rounded,
          color: widget.color,
          size: widget.size,
        ),
      ),
    );
  }
}

/// Animated icon widget for the Library tab
class AnimatedLibraryIcon extends StatefulWidget {
  final bool isSelected;
  final Color color;
  final double size;

  const AnimatedLibraryIcon({
    Key? key,
    required this.isSelected,
    this.color = const Color(0xFF6B5FFF),
    this.size = 24,
  }) : super(key: key);

  @override
  State<AnimatedLibraryIcon> createState() => _AnimatedLibraryIconState();
}

class _AnimatedLibraryIconState extends State<AnimatedLibraryIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _slideAnimation = Tween<double>(begin: 0.15, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    if (widget.isSelected) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AnimatedLibraryIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _controller.forward();
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Transform.translate(
        offset: Offset(_slideAnimation.value, 0),
        child: Icon(
          Icons.video_library_rounded,
          color: widget.color,
          size: widget.size,
        ),
      ),
    );
  }
}

/// Animated icon widget for New Download
class AnimatedDownloadIcon extends StatefulWidget {
  final bool isSelected;
  final Color color;
  final double size;

  const AnimatedDownloadIcon({
    Key? key,
    required this.isSelected,
    this.color = const Color(0xFF6B5FFF),
    this.size = 24,
  }) : super(key: key);

  @override
  State<AnimatedDownloadIcon> createState() => _AnimatedDownloadIconState();
}

class _AnimatedDownloadIconState extends State<AnimatedDownloadIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 650),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _bounceAnimation = Tween<double>(begin: -0.1, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    if (widget.isSelected) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AnimatedDownloadIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _controller.forward();
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Transform.translate(
        offset: Offset(0, _bounceAnimation.value),
        child: Icon(
          Icons.cloud_upload_rounded,
          color: widget.color,
          size: widget.size,
        ),
      ),
    );
  }
}

/// Animated icon widget for Active Downloads
class AnimatedActiveIcon extends StatefulWidget {
  final bool isSelected;
  final Color color;
  final double size;

  const AnimatedActiveIcon({
    Key? key,
    required this.isSelected,
    this.color = const Color(0xFF6B5FFF),
    this.size = 24,
  }) : super(key: key);

  @override
  State<AnimatedActiveIcon> createState() => _AnimatedActiveIconState();
}

class _AnimatedActiveIconState extends State<AnimatedActiveIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _pulseAnimation = Tween<double>(begin: 0.0, end: 0.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.isSelected) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AnimatedActiveIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _controller.forward();
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Pulse effect
        ScaleTransition(
          scale: Tween<double>(begin: 1.0, end: 1.3).animate(_pulseAnimation),
          child: Opacity(
            opacity: 1.0 - _pulseAnimation.value,
            child: Container(
              width: widget.size + 8,
              height: widget.size + 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withOpacity(0.2),
              ),
            ),
          ),
        ),
        // Main icon
        ScaleTransition(
          scale: _scaleAnimation,
          child: Icon(
            Icons.downloading_rounded,
            color: widget.color,
            size: widget.size,
          ),
        ),
      ],
    );
  }
}
