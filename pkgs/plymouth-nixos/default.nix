{
  lib,
  stdenv,
  cantarell-fonts,
  backgroundColor ? "000000",
  textColor ? "ffffff",
  logo ? null,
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

    bg_r=$(awk "BEGIN { printf \"%.3f\", 0x''${bg_color:0:2} / 255 }")
    bg_g=$(awk "BEGIN { printf \"%.3f\", 0x''${bg_color:2:2} / 255 }")
    bg_b=$(awk "BEGIN { printf \"%.3f\", 0x''${bg_color:4:2} / 255 }")

    fg_r=$(awk "BEGIN { printf \"%.3f\", 0x''${fg_color:0:2} / 255 }")
    fg_g=$(awk "BEGIN { printf \"%.3f\", 0x''${fg_color:2:2} / 255 }")
    fg_b=$(awk "BEGIN { printf \"%.3f\", 0x''${fg_color:4:2} / 255 }")

    sed -i "s|Window.SetBackgroundTopColor(0, 0, 0)|Window.SetBackgroundTopColor($bg_r, $bg_g, $bg_b)|g" $theme_dir/nixos.script
    sed -i "s|Window.SetBackgroundBottomColor(0, 0, 0)|Window.SetBackgroundBottomColor($bg_r, $bg_g, $bg_b)|g" $theme_dir/nixos.script

    sed -i "s|Image.Text(percent + \"%\", 1, 1, 1)|Image.Text(percent + \"%\", $fg_r, $fg_g, $fg_b)|g" $theme_dir/nixos.script
    sed -i "s|Image.Text(\"Enter Password\", 1, 1, 1)|Image.Text(\"Enter Password\", $fg_r, $fg_g, $fg_b)|g" $theme_dir/nixos.script
    sed -i "s|Image.Text(\"\*\", 1, 1, 1)|Image.Text(\"*\", $fg_r, $fg_g, $fg_b)|g" $theme_dir/nixos.script
    sed -i "s|Image.Text(text, 1, 1, 1)|Image.Text(text, $fg_r, $fg_g, $fg_b)|g" $theme_dir/nixos.script

    sed -i "s|ImageDir=\(.*\)|ImageDir=$theme_dir|" $theme_dir/nixos.plymouth
    sed -i "s|ScriptFile=\(.*\)|ScriptFile=$theme_dir/nixos.script|" $theme_dir/nixos.plymouth
    sed -i "s|ConsoleLogBackgroundColor=0x000000|ConsoleLogBackgroundColor=0x$bg_color|" $theme_dir/nixos.plymouth

    runHook postInstall
  '';
}
