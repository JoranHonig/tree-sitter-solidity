const testing = @import("std").testing;

const ts = @import("tree-sitter");
const root = @import("tree-sitter-solidity");
const Language = ts.Language;
const Parser = ts.Parser;

test "can load grammar" {
    const parser = Parser.create();
    defer parser.destroy();

    const lang: *const ts.Language = Language.fromRaw(root.language());
    defer lang.destroy();

    try testing.expectEqual(void{}, parser.setLanguage(lang));
    try testing.expectEqual(lang, parser.getLanguage());
}

test "can parse solidity" {
    const parser = Parser.create();
    defer parser.destroy();

    const lang: *const ts.Language = Language.fromRaw(root.language());
    defer lang.destroy();

    try testing.expectEqual(void{}, parser.setLanguage(lang));

    const source =
        \\// SPDX-License-Identifier: MIT
        \\pragma solidity ^0.8.13;
        \\contract Counter {
        \\    uint256 public number;
        \\    function increment() public {
        \\        number++;
        \\    }
        \\}
    ;

    const tree = parser.parseString(source, null);
    defer tree.?.destroy();

    const root_node = tree.?.rootNode();
    try testing.expect(std.mem.eql(u8, root_node.kind(), "source_file"));
    try testing.expect(root_node.childCount() > 0);
}

const std = @import("std");
