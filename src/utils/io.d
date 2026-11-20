module io;

import std.stdio, std.string, std.process;
import std.file : FileException;

string userInput(string promptHeader) {
    writeln(promptHeader);
    write(">>> ");
    return stdin.readln().strip();
}

string homeDir() {
    string home = environment.get("HOME");
    if (home == null)
        throw new FileException("env variable $HOME was not set or failed to be found");
    return home.strip();
}
