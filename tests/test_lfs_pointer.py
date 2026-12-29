"""A clone without Git LFS has a small text pointer where data/kanji.db should be."""

from __future__ import annotations

from japanophile_mcp import db, server

POINTER = (
    "version https://git-lfs.github.com/spec/v1\n"
    "oid sha256:2fddf67d8f0000000000000000000000000000000000000000000000000000000\n"
    "size 142409728\n"
)


def test_lfs_pointer_counts_as_missing(tmp_path, monkeypatch):
    (tmp_path / "kanji.db").write_text(POINTER, encoding="ascii")
    monkeypatch.setattr(db, "DATA_DIR", tmp_path)

    assert db.resolve_db("kanji.db") is None

    vocab = getattr(server.vocab, "fn", server.vocab)
    res = vocab("search", query="water")
    assert res["success"] is False
    assert "git lfs pull" in res["message"]
