module exec;

auto dmd = execute(["dmd", "myapp.d"]);
if (dmd.status != 0)
    writeln("Compilation failed:\n", dmd.output);
