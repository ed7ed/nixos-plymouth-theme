{
  lib,
  stdenv,
  cantarell-fonts,
  backgroundColor ? "000000",
  textColor ? "ffffff",
  logo ? null,
  scale ? 1.0,
}:

stdenv.mkDerivation {
  name = "plymouth-nixos";
  version = "1.0.0";
  propagatedBuildInputs = [ cantarell-fonts ];
  dontUnpack = true;
  installPhase = ''
    runHook preInstall

    theme_dir=$out/share/plymouth/themes/nixos

    mkdir -p $theme_dir
    cp -r ${./plymouth}/* $theme_dir
    chmod -R +w $theme_dir

    ${lib.optionalString (logo != null) ''
      cp ${logo} $theme_dir/logo.png
    ''}

    bg_color="${backgroundColor}"
    bg_color=''${bg_color#\#}

    fg_color="${textColor}"
    fg_color=''${fg_color#\#}

    bg_r=$(awk "BEGIN { printf \"%.6f\", 0x''${bg_color:0:2} / 255 }")
    bg_g=$(awk "BEGIN { printf \"%.6f\", 0x''${bg_color:2:2} / 255 }")
    bg_b=$(awk "BEGIN { printf \"%.6f\", 0x''${bg_color:4:2} / 255 }")

    fg_r=$(awk "BEGIN { printf \"%.6f\", 0x''${fg_color:0:2} / 255 }")
    fg_g=$(awk "BEGIN { printf \"%.6f\", 0x''${fg_color:2:2} / 255 }")
    fg_b=$(awk "BEGIN { printf \"%.6f\", 0x''${fg_color:4:2} / 255 }")

    scale_val=$(awk "BEGIN { printf \"%.4g\", ${toString scale} }")
    if awk "BEGIN { exit (${toString scale} == 1) ? 0 : 1 }"; then
      text_font=""
      plymouth_font_size="14"
    else
      text_font="Sans $(awk "BEGIN { printf \"%.1f\", 12 * ${toString scale} }")"
      plymouth_font_size=$(awk "BEGIN { printf \"%d\", 14 * ${toString scale} + 0.5 }")
    fi

    sed -i "s|Window.SetBackgroundTopColor(0, 0, 0)|Window.SetBackgroundTopColor($bg_r, $bg_g, $bg_b)|g" $theme_dir/nixos.script
    sed -i "s|Window.SetBackgroundBottomColor(0, 0, 0)|Window.SetBackgroundBottomColor($bg_r, $bg_g, $bg_b)|g" $theme_dir/nixos.script

    sed -i "s|global.scale = 1.0;|global.scale = $scale_val;|g" $theme_dir/nixos.script
    sed -i "s|global.text_font = \"\";|global.text_font = \"$text_font\";|g" $theme_dir/nixos.script
    sed -i "s|global.fg_r = 1;|global.fg_r = $fg_r;|g" $theme_dir/nixos.script
    sed -i "s|global.fg_g = 1;|global.fg_g = $fg_g;|g" $theme_dir/nixos.script
    sed -i "s|global.fg_b = 1;|global.fg_b = $fg_b;|g" $theme_dir/nixos.script

    sed -i "s|ImageDir=\(.*\)|ImageDir=$theme_dir|" $theme_dir/nixos.plymouth
    sed -i "s|ScriptFile=\(.*\)|ScriptFile=$theme_dir/nixos.script|" $theme_dir/nixos.plymouth
    sed -i "s|ConsoleLogBackgroundColor=0x000000|ConsoleLogBackgroundColor=0x$bg_color|" $theme_dir/nixos.plymouth
    sed -i "s|MonospaceFont=Cantarell 14|MonospaceFont=Cantarell $plymouth_font_size|" $theme_dir/nixos.plymouth
    sed -i "s|Font=Cantarell 14|Font=Cantarell $plymouth_font_size|" $theme_dir/nixos.plymouth

    runHook postInstall
  '';
}
