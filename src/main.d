import std.stdio, std.string;
import msg, args, commands, env;

int main() {
    Args args = new Args();

    if (!args.argsProvided()) {
        msgErr("no arguments were provided!");
        return 1;
    }

    while (args.argsAreLeft()) {
        string current = args.next().strip();
        foreach (Cmd c; commands.COMMANDS) {
            if (c.name == current || c.nameAlt == current) {
                if (c.cmd(args.remaining()))
                    return 0;
                return 1;
            }
        }
        msgErr("illegal argument '", current, "' - run '", Env.name, " help' if you're feeling lost!");
        return 1;
    }

    return 0;
}
