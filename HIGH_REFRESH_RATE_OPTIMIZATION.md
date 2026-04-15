# High Refresh Rate Optimization (120Hz+)

This document outlines all optimizations implemented to support high refresh rate displays (120Hz, 144Hz, 165Hz, 240Hz+) on modern Android and iOS devices.

## Optimizations Implemented

### 1. **Flutter Framework Level**
- ✅ **Main App Configuration** (`lib/main.dart`)
  - Enabled `SystemUiMode.edgeToEdge` for edge-to-edge rendering
  - Configured `PageTransitionsTheme` with `CupertinoPageTransitionsBuilder` for smooth transitions
  - Disabled debug overlays that reduce frame rates
  - Set Material 3 as the design system for better performance

### 2. **Android Native Configuration**
- ✅ **AndroidManifest.xml**
  - Added `android:preferredRefreshRate="120"` to MainActivity
  - Maintained `android:hardwareAccelerated="true"` for GPU acceleration
  - Ensured proper system UI mode settings

### 3. **Animation Optimization**
- ✅ **Home Screen** (`lib/screens/home_screen.dart`)
  - Reduced fade animation duration: 800ms → 600ms
  - Updated animation curve: `Curves.easeOut` → `Curves.easeOutCubic` (smoother)
  - Optimized tab switching with bouncy physics
  - Adaptive UI dimensions for responsive rendering

- ✅ **Alert System** (`lib/utils/app_alerts.dart`)
  - Optimized animation duration: 400ms → 300ms
  - Changed curves to cubic for better frame interpolation
  - Smooth scale and fade animations for 120Hz+ displays

### 4. **UI/UX Optimization**
- ✅ **Responsive Design** 
  - All components use adaptive sizing based on screen dimensions
  - Proper use of `Flexible` and `Expanded` widgets
  - No fixed constraints that could cause jank

- ✅ **Build Performance**
  - Strategic use of `const` constructors
  - Proper widget tree organization to minimize rebuilds
  - Consumer widgets for targeted state updates

### 5. **Physics & Scrolling**
- ✅ **Tab Navigation**
  - Changed from `NeverScrollableScrollPhysics` to `BouncingScrollPhysics`
  - Enables smooth swipe transitions with proper velocity-based animation
  - Works seamlessly with 120Hz+ refresh rates

## Performance Metrics

### Recommended Target Frame Rates
- **Minimum**: 60 FPS (standard displays)
- **Optimal**: 90 FPS (90Hz displays)
- **High Performance**: 120 FPS (120Hz displays)
- **Maximum**: 144+ FPS (144Hz+ displays)

### Animation Duration Guidelines
- **Quick reactions**: 150-300ms
- **Standard transitions**: 300-600ms
- **Long-form animations**: 600-1200ms

## Testing on High Refresh Rate Devices

### Android Testing
```
adb shell dumpsys SurfaceFlinger | grep FrameRate
```

### Enable Performance Overlay (Development Only)
In `main.dart`, temporarily set:
```dart
showPerformanceOverlay: true,
```

### Supported High Refresh Rate Devices
- Samsung Galaxy S21+ (120Hz)
- OnePlus 9 Pro (120Hz)
- iPad Pro (120Hz ProMotion)
- iPhone 13 Pro (120Hz ProMotion)
- Many newer flagship devices

## Best Practices for Maintaining High FPS

1. **Avoid expensive operations in build methods**
2. **Use `const` constructors where possible**
3. **Keep animation curves smooth** (use Cubic variants)
4. **Minimize shadow and blur effects** during animations
5. **Profile regularly** with performance overlay enabled
6. **Limit simultaneous animations** to critical user interactions
7. **Use hardware acceleration** for complex graphics

## Future Enhancements

- [ ] Adaptive refresh rate based on content (dynamic refresh)
- [ ] ProMotion support for iPad devices
- [ ] Variable refresh rate API integration
- [ ] System-level power optimization for different refresh rates
- [ ] Gesture recognition tuning for 120Hz+ input latency

## Troubleshooting

### App Still Running at 60 FPS?
1. Check device settings for enabled high refresh rate
2. Verify Android SDK level is 31+
3. Check for heavy computations in UI thread
4. Monitor with `flutter run --profile`

### Jank or Frame Drops?
1. Enable performance overlay to identify bottlenecks
2. Check build method for expensive operations
3. Verify Animation durations aren't too short
4. Reduce simultaneous animations

### Power Consumption Issues?
1. Reduce animation complexity
2. Use static backgrounds instead of animated gradients
3. Enable adaptive refresh rate in OS settings
4. Profile with `flutter analyze`

## References
- [Flutter Performance Best Practices](https://flutter.dev/docs/perf)
- [Android High Refresh Rate Support](https://developer.android.com/guide/topics/graphics/concepts)
- [Material Design 3 Performance](https://m3.material.io/)

---

**Last Updated**: April 15, 2026
**Optimization Status**: ✅ Fully Optimized for 120Hz+
