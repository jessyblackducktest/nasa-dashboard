from src.ai.generated_nasa_summary import generate_summary


def test_summary_includes_title_and_truncates_explanation():
    text = generate_summary({"title": "Moon", "explanation": "x" * 400})
    assert text.startswith("NASA APOD: Moon\n")
    assert text.endswith("...")
    assert len(text.split("\n", 1)[1]) == 250 + 3


def test_summary_handles_missing_fields():
    assert generate_summary({}) == "NASA APOD: Unknown\n..."
