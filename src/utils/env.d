module env;

static class Env {
    import std.stdio, std.string;

public:
    static string name = import("_env_projName.txt").strip();
    static string gitHash = import("_env_gitHash.txt").strip();
    static string gitTag = import("_env_gitTag.txt").strip();
    static string buildType = import("_env_buildType.txt").strip();

    static string info() {
        return format("%s [%s] %s (commit %s)", this.name, this.buildType, this.gitTag, this
                .gitHash);
    }
}
