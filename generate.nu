let gir_path = $env.GIR_PATH;

let paths = glob $'($gir_path)/*.gir';

let root = git rev-parse --show-toplevel;

for $path in $paths {
    rm -rf ($root)/bindings/*;

    if not (($path | str contains "Gtk-4") or ($path | str contains "GLib")) {
        continue;
    }

    print $'Generating bindings for ($path)';
    do -i {
        gir2pas -i $path -p $env.GIR_PATH -o $'($root)/bindings' --overwrite-files --no-default -e Enum -D
    }
}
