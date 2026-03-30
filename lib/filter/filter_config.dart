// lib/filter/filter_config.dart

import 'package:flutter/material.dart';
import 'package:video_app/model/filter_model.dart';


final List<FilterModel> filters = [
  // ✅ Normal
  const FilterModel("Normal", [
    1, 0, 0, 0, 0,
    0, 1, 0, 0, 0,
    0, 0, 1, 0, 0,
    0, 0, 0, 1, 0,
  ], ""),

  // 🎨 Grayscale
  const FilterModel("Grayscale", [
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ], "colorchannelmixer=.2126:.7152:.0722:0:.2126:.7152:.0722:0:.2126:.7152:.0722"),

  // 🟤 Sepia
  const FilterModel("Sepia", [
    0.393, 0.769, 0.189, 0, 0,
    0.349, 0.686, 0.168, 0, 0,
    0.272, 0.534, 0.131, 0, 0,
    0, 0, 0, 1, 0,
  ], "colorchannelmixer=.393:.769:.189:0:.349:.686:.168:0:.272:.534:.131"),

  // 💥 Dramatic (Reworked)
  // We simulate high contrast by boosting each channel's self-influence.
  // This makes reds redder, greens greener, etc., increasing saturation and perceived contrast.
  const FilterModel("Dramatic", [
    1.5, -0.2, -0.2, 0, 0,
    -0.2, 1.5, -0.2, 0, 0,
    -0.2, -0.2, 1.5, 0, 0,
    0, 0, 0, 1, 0,
  ], "colorchannelmixer=1.5:-.2:-.2:0:-.2:1.5:-.2:0:-.2:-.2:1.5"),

  // 🌑 Noir (Reworked)
  // This is a high-contrast grayscale. We'll combine Grayscale weights with a contrast boost.
  const FilterModel("Noir", [
    0.4, 0.8, 0.1, 0, 0,
    0.4, 0.8, 0.1, 0, 0,
    0.4, 0.8, 0.1, 0, 0,
    0, 0, 0, 1, 0,
  ], "colorchannelmixer=.4:.8:.1:0:.4:.8:.1:0:.4:.8:.1"),

  // 🌫️ Fade (Reworked)
  // A gentle fade can be achieved by slightly mixing channels and adding brightness.
  // We use `eq=brightness` here because it has a direct, reliable matrix translation (the 5th column).
  const FilterModel("Fade", [
    0.9, 0.05, 0.05, 0, 25.5, // adds a bit of other channels + brightness
    0.05, 0.9, 0.05, 0, 25.5, // Brightness of 0.1 * 255 = 25.5
    0.05, 0.05, 0.9, 0, 25.5,
    0, 0, 0, 1, 0,
  ], "colorchannelmixer=.9:.05:.05:0:.05:.9:.05:0:.05:.05:.9, eq=brightness=0.1"),

  // 🔥 Warm
  const FilterModel("Warm", [
    1.2, 0, 0, 0, 0,
    0, 1.0, 0, 0, 0,
    0, 0, 0.9, 0, 0,
    0, 0, 0, 1, 0,
  ], "colorchannelmixer=1.2:0:0:0:0:1:0:0:0:0:0.9"),

  // ❄️ Cool
  const FilterModel("Cool", [
    0.9, 0, 0, 0, 0,
    0, 1.0, 0, 0, 0,
    0, 0, 1.2, 0, 0,
    0, 0, 0, 1, 0,
  ], "colorchannelmixer=0.9:0:0:0:0:1:0:0:0:0:1.2"),
];