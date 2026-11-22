module msg;

import std.stdio, std.conv : text;
import env;
import std.string;

enum ErrKind {
    NoReposFound = 1,
    NotPartOfGitRepo = 2,
    RemoteAlreadyExists = 3,
    NoArgumentsProvided = 4,
    StorageEmptyOrMalformed = 5,
    StorageNotFound = 6,
    StorageFailedToWrite = 7,
    Unknown = 404,
    NotImplemented = 999, // default case in switch
}

void msgErr(ErrKind kind) {
    string RESET_CONF = format("run command '%s config' to reset.", Env.name);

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
        msg = "storage file was empty or malformed - " ~ RESET_CONF;
        break;
    case ErrKind.StorageNotFound:
        msg = "storage file could not be found - " ~ RESET_CONF;
        break;
    case ErrKind.StorageFailedToWrite:
        msg = "failed to write storage file to disk.";
        break;
    case ErrKind.Unknown:
        msg = "unknown error occurred.";
        break;
    default:
        msg = "not implemented yet.";
    }

    stderr.writefln("Error [%d]: %s", cast(int) kind, msg);
}

void msgInfo(Args...)(Args args) {
    string msg = text(args);
    stderr.writefln("Info: %s", text(msg));
}
