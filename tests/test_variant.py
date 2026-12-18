from app.security import check_password


def test_variant_minimum_length():
    assert check_password("Abcdef12345")["ok"] is False
    assert check_password("Abcdef123456")["ok"] is True


def test_variant_symbol_optional():
    result = check_password("Research2026")
    assert result["ok"] is True
    assert result["rules"]["has_symbol"] is False
    assert result["symbol_required"] is False


def test_variant_symbol_allowed():
    assert check_password("Abcdef12345!")["ok"] is True


def test_variant_common_password_rejected():
    assert check_password("password123")["ok"] is False
