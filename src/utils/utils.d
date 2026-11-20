module utils;

import std.string;

/// get last element after splitting by delim
string splitLast(string s, char delim) {
    return s.strip().split(delim)[$ - 1];
}

bool contains(string bigS, string smallS) {
    return (indexOf(bigS, smallS) != -1);
}
