static class Env
{
    import std.stdio;
    import std.string;

    public:
    static string name = import("_env_projName.txt").strip();
    static string gitHash = import("_env_gitHash.txt").strip();
    static string gitTag = import("_env_gitTag.txt").strip();
}
