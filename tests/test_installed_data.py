"""User data of an installer up to 0.3.1 moves to the new folder once."""

from japanophile_mcp import db


def test_old_progress_is_copied_once(tmp_path) -> None:
    old, new = tmp_path / "resources" / "data", tmp_path / "appdata" / "data"
    old.mkdir(parents=True)
    (old / "progress.db").write_bytes(b"old")
    (old / "jlpt_questions.db").write_bytes(b"seed copy")

    db.adopt_old_data(old, new)
    assert (new / "progress.db").read_bytes() == b"old"
    assert not (new / "jlpt_questions.db").exists()

    (new / "progress.db").write_bytes(b"newer")
    db.adopt_old_data(old, new)
    assert (new / "progress.db").read_bytes() == b"newer"
