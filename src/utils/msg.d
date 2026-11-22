module msg;

import std.stdio, std.conv : text;
import std.string;

// immutable string _RESET_CONF;
// _RESET_CONF = format("run command '%s config' to reset.", Env.name);

enum ErrKind {
    NoReposFound,
    NotPartOfGitRepo,
    RemoteAlreadyExists,
    NoArgumentsProvided,
    StorageEmptyOrMalformed,
    StorageNotFound,
    StorageFailedToWrite,
    Unknown,
    NotImplemented, // default case in switch
}

void msgErr(ErrKind kind) {
    string msg;
    switch (kind) {
    case ErrKind.NoReposFound:
        msg = "no repositories were found.";
        break;
    case ErrKind.NotPartOfGitRepo:
        msg = "directory is not a git repo.";
        break;
    case ErrKind.RemoteAlreadyExists:
        msg = "remote already exists.";
        break;
    case ErrKind.NoArgumentsProvided:
        msg = "no arguments were provided.";
        break;
    case ErrKind.StorageEmptyOrMalformed:
        msg = "storage file was empty or malformed.";
        break;
    case ErrKind.StorageNotFound:
        msg= "storage file could not be found.";
        break;
    case ErrKind.StorageFailedToWrite:
        msg= "failed to write storage file to disk.";
        break;
    case ErrKind.Unknown:
        msg= "unknown error occurred.";
        break;
    default:
        msg= "not implemented yet.";
    }

    stderr.writefln("Error [%d]: %s", cast(int) kind, msg);

}

void msgInfo(Args...)(Args args) {
    string msg = text(args);
    stderr.writefln("Info: %s", text(msg));
}
