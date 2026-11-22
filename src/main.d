import std.stdio, std.string;
import msg, args, commands, env;

int main() {
    Args args = new Args();

    if (!args.argsProvided()) {
        msgErr(ErrKind.NoArgumentsProvided);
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
        stderr.writefln("illegal argument '%s' - run '%s help' if you're feeling lost!", current, Env
                .name);
        return 1;
    }

    return 0;
}
