import std.stdio, std.string, std.process, std.file, std.algorithm;
import std.datetime : abs, SysTime;

bool NOB_LOG = false; // enable/disable nob log messages

bool RUN = true;

string[] programArguments = [];

struct BuildType {
    string name;
    string[] compilationFlags;
}

int main(string[] args) {
    rebuildSelf(CompilerKind.LDC);

    string[] compilationFlagsConstant = ["-Jembedded", "-w"];

    enum BuildType typeDebug = BuildType(name: "debug", compilationFlags: [
            "-d-debug", "-fsanitize=address", "--d-version=debug"
    ]);
    enum BuildType typeRelease = BuildType(name: "release", compilationFlags: [
            "-O3", "--release", "--d-version=release",
    ]);
    enum BuildType typeTest = BuildType(name: "test", compilationFlags: [
            "--unittest", "--main", "-fsanitize=address", "--d-version=test",
    ]);

    BuildType typeBuild;

    // arg parsing ------------------------------------------------------------

    if (args.length < 2) {
        typeBuild = typeDebug;
    } else {
        bool captureProgramArguments = false;
        foreach (string arg; args) {
            if (arg == "--") {
                captureProgramArguments = true;
                continue;
            }
            if (captureProgramArguments) {
                programArguments ~= arg.strip();
                continue;
            }
            switch (arg) {
                case "-n", "--no-run":
                    RUN = false;
                    break;
                case "-v", "--verbose":
                    NOB_LOG = true;
                    break;
                case "help", "-h", "--help":
                    printHelp();
                    return 0;
                case typeRelease.name:
                    typeBuild = typeRelease;
                    break;
                case typeTest.name:
                    typeBuild = typeTest;
                    break;
                case typeDebug.name:
                default:
                    typeBuild = typeDebug;
                    break;
            }
        }
    }

    // init -------------------------------------------------------------------

    const string projName = getcwd().split('/')[$ - 1]; // derive from root
    const string dirBin = "bin";
    string pathExe;

    NobCmd cmd = new NobCmd();

    string gitHash, gitTag;
    getGitHash(cmd, gitHash);
    getGitTag(cmd, gitTag);

    pathExe = format("./%s/%s-%s-%s-%s", dirBin, projName, typeBuild.name, gitTag, gitHash);

    // embedded files -----------------------------------------------------------

    if (!cmd.mkDirIfNotExists("embedded")) {
        nobLog(LogLevel.Error, "failed to create directory");
        return 1;
    }

    {
        File f = File("embedded/_env_buildType.txt", "w");
        f.write(typeBuild.name);
    }
    {
        File f = File("embedded/_env_gitHash.txt", "w");
        f.write(gitHash);
    }
    {
        File f = File("embedded/_env_gitTag.txt", "w");
        f.write(gitTag);
    }
    {
        File f = File("embedded/_env_projName.txt", "w");
        f.write(projName);
    }

    // compile ----------------------------------------------------------------

    cmd.reset(CompilerKind.LDC);

    if (!cmd.mkDirIfNotExists(dirBin)) {
        nobLog(LogLevel.Error, "failed to create directory");
        return 1;
    }

    cmd.appendDest(pathExe);
    cmd.append(compilationFlagsConstant);
    cmd.append(typeBuild.compilationFlags);
    cmd.appendSourceDir("src", "*.d");

    if (cmd.run() != 0)
        return 1;
    nobLog(LogLevel.Info, "compilation completed!");

    // run --------------------------------------------------------------------

    if (RUN) {
        cmd.reset();
        cmd.append(pathExe);
        cmd.append(programArguments);
        return cmd.run();
    }
    return 0;
}

bool getGitHash(ref NobCmd cmd, ref string buf) {
    string stderrBuf;
    cmd.reset(), cmd.append(["git", "rev-parse", "--short=7", "HEAD"]);
    if (cmd.run(buf, stderrBuf) != 0) {
        nobLog(LogLevel.Warning, "failed to fetch git hash, using default value 'unknown'");
        buf = "unknown";
    }
    buf = buf.strip();
    return true;
}

bool getGitTag(ref NobCmd cmd, ref string buf) {
    string stderrBuf;
    cmd.reset(), cmd.append(["git", "describe", "--tags", "--abbrev=0"]);
    if (cmd.run(buf, stderrBuf) != 0) {
        nobLog(LogLevel.Warning, "failed to fetch git tag, using default value 'v0.0.0'");
        buf = "v0.0.0";
    }
    buf = buf.strip();
    return true;
}

void printHelp() {
    writeln("Usage: ./nob [commands, options]");
    writeln("Execute without options to compile and run a standard build.");
    writeln("Program arguments are passed after a divider '--'.");
    writeln();
    writeln("Commands:");
    writeln("(none)               Build with constant+debug flags.");
    writeln("release              Build with constant+release flags.");
    writeln("test                 Build with constant+test flags (--unittest).");
    writeln();
    writeln("Options:");
    writeln("-n, --no-run         Don't run program after build.");
    writeln("-v, --verbose        Enable verbose build details.");
    writeln("-h, --help           Display help.");
}

/*
   ===============================================================================
   ===============================================================================

   nob.d: Single-file solution for writing build recipes in D.

   Author: Simon Danielsson <contact@simondanielsson.se>
   Mirror: https://github.com/simon-danielsson/nob.d
   License: MIT (full license found at end of file)
   Description: A rudimentary version of  for the D programming language.
   Last updated: Dec 6, 2026
   Reference: https://github.com/tsoding/nob.h

 */

enum CompilerKind {
    DMD,
    GDC,
    LDC,
    None,
}

class Compiler {

    private {
        CompilerKind _kind;
    }

    this(CompilerKind kind) {
        _kind = kind;
    }

    public:

    string[] defaultFlags() const {
        switch (_kind) {
            case CompilerKind.DMD:
                return ["-O", "-g", "-w"];
            case CompilerKind.GDC:
                return ["-g", "-O2", "-Wall", "-Wextra"];
            case CompilerKind.LDC:
                return ["--O2", "-g", "-w"];
            default:
                throw new NobCmdException("You forgot to specify the compiler! :(");
        }
    }

    string outputFileFlag() const {
        switch (_kind) {
            case CompilerKind.DMD:
                return "--of=";
            case CompilerKind.GDC:
                throw new NobCmdException("Not implemented yet");
            case CompilerKind.LDC:
                return "--of=";
            default:
                throw new NobCmdException("You forgot to specify the compiler! :(");
        }

    }

    string name() const {
        switch (_kind) {
            case CompilerKind.DMD:
                return "dmd";
            case CompilerKind.GDC:
                return "gdc";
            case CompilerKind.LDC:
                return "ldc2";
            default:
                throw new NobCmdException("You forgot to specify the compiler! :(");
        }
    }
}

final class NobCmd {
    private {
        string[] _cmdBuf;
        Compiler _compiler;
    }

    this(CompilerKind kind = CompilerKind.None) {
        _compiler = new Compiler(kind);
        if (kind != CompilerKind.None)
            append(_compiler.name());
        cdIntoCurrentDirectory();
    }

    void cdIntoCurrentDirectory() {
        chdir(getcwd());
    }

    public:

    void reset(CompilerKind kind = CompilerKind.None) {
        _cmdBuf = [];
        _compiler = new Compiler(kind);
        if (kind != CompilerKind.None)
            append(_compiler.name());
        cdIntoCurrentDirectory();
    }

    /// Appends default compile flags depending on chosen compiler.
    void appendDefaultFlags() {
        append(_compiler.defaultFlags());
    }

    /// Returns exit-code
    int run(bool printOutput = true) {
        nobLog(LogLevel.Info, format("running '%s'...", this.asString()));
        Pid pid;
        if (printOutput)
            pid = spawnProcess(_cmdBuf,
                    std.stdio.stdin,
                    std.stdio.stdout,
                    );
        else
            pid = spawnProcess(_cmdBuf,);
        return wait(pid);
    }

    // Overload to redirect stdout/err
    int run(ref string stdoutBuf, ref string stderrBuf) {
        stdoutBuf = "", stderrBuf = "";
        nobLog(LogLevel.Info, format("running '%s'...", this.asString()));
        auto pipe = pipeProcess(_cmdBuf,
                Redirect.stdout | Redirect.stderr
                );
        foreach (line; pipe.stdout.byLine)
            stdoutBuf ~= line.idup;
        foreach (line; pipe.stderr.byLine)
            stderrBuf ~= line.idup;
        return wait(pipe.pid);
    }

    /// Abstracts away input file flag from chosen compiler (if any).
    void appendSource(string file) {
        nobLog(LogLevel.Info, format("appended source '%s'.", file));
        append(file);
    }

    void appendSource(string[] files) {
        nobLog(LogLevel.Info, format("appended sources %s.", files));
        append(files);
    }

    /** Recursively collects the paths of all files with extension
      within directory , and appends them to the command buffer.*/
    void appendSourceDir(string dir, string ext) {
        string[] files;
        auto dFiles = dirEntries(dir, SpanMode.depth).filter!(f =>
                !f.name.endsWith(ext));
        foreach (d; dFiles) {
            if (!d.isDir())
                appendSource(d.name), files ~= d.name;
        }
        nobLog(LogLevel.Info, format("collected and appended files %s with extension '%s' from directory '%s'.", files, ext, dir));
    }

    /// Abstracts away the output file flag from chosen compiler.
    void appendDest(string dest) {
        append(format("%s%s", _compiler.outputFileFlag(), dest.strip()));
        nobLog(LogLevel.Info, format("defined output destination '%s'.",
                    dest));
    }

    void output(string _) {
        throw new NotImplementedException("output");
    }

    void append(string cmd) {
        _cmdBuf ~= cmd;
    }

    void append(string[] cmd) {
        _cmdBuf ~= cmd;
    }

    bool mkDirIfNotExists(string dir) {
        if (!exists(dir)) {
            try {
                mkdir(dir);
                nobLog(LogLevel.Info, format("new directory '%s' was created.",
                            dir));
            } catch (Exception e) {
                return false;
            }
        }
        return true;
    }

    string asString() const {
        string op;
        foreach (string s; _cmdBuf)
            op ~= format("%s ", s);
        return op.strip();
    }

    // public void goRebuildYourself() {
    // }
}

class NotImplementedException : Exception {
    this(string msg, string file = __FILE__, size_t line = __LINE__) {
        super(msg, file, line);
    }
}

class NobCmdException : Exception {
    this(string msg, string file = __FILE__, size_t line = __LINE__) {
        super(msg, file, line);
    }
}

enum LogLevel {
    Error,
    Warning,
    Info,
}

void nobLog(LogLevel lvl, string msg) {
    if (!NOB_LOG && lvl != LogLevel.Error)
        return;
    string lvlStr = format("%s", lvl).toLower();
    stderr.writefln("nob-%s: %s", lvlStr, msg);
}

/// Enables automatic rebuild of  binary. It detects if nob.d was
/// updated, auto rebuilds it, then runs it again.
void rebuildSelf(CompilerKind kind) {
    SysTime nobExeModTime, nobExeAccTime, nobBuildModTime, nobBuildAccTime;
    getTimes("nob", nobExeAccTime, nobExeModTime);
    getTimes("nob.d", nobBuildAccTime, nobBuildModTime);

    if (nobBuildModTime >= nobExeModTime) {
        // explicit overrides for NOB_LOG here
        bool nobLogOld = NOB_LOG;
        NOB_LOG = true;
        nobLog(LogLevel.Info, "rebuilding...");
        NOB_LOG = false;
        NobCmd compile = new NobCmd(kind);
        compile.appendDefaultFlags();
        compile.appendDest("nob");
        compile.appendSource("nob.d");
        compile.run();

        import std.file : remove;

        try {
            remove("./nob.o");
        } catch (Exception e) {

        }
        NOB_LOG = nobLogOld;
    }
}

/*

   Copyright © 2026 Simon Danielsson

   Permission is hereby granted, free of charge, to any person obtaining a copy of
   this software and associated documentation files, to deal in the Software
   without restriction, including without limitation the rights to use, copy,
   modify, merge, publish, distribute, sublicense, and/or sell copies of the
   Software, and to permit persons to whom the Software is furnished to do so,
   subject to the following conditions:

   The above copyright notice and this permission notice shall be included in all
   copies or substantial portions of the Software.

   THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
   IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
   FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
   AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
   LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
   OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
   SOFTWARE.

 */
