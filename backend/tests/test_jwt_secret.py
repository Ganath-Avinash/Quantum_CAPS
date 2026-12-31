import asyncio

import jwt
import pytest
from fastapi import HTTPException
from fastapi.security import HTTPAuthorizationCredentials

import auth
from routers.auth_router import create_jwt_token


def verify(token):
    credentials = HTTPAuthorizationCredentials(scheme="Bearer", credentials=token)
    return asyncio.run(auth.get_verified_user_payload(credentials))


def test_own_secret_is_used():
    assert auth.load_jwt_secret(" my-own-secret ", is_production=True) == "my-own-secret"


@pytest.mark.parametrize("value", [None, "", "  ", auth._LEAKED_SECRET])
def test_production_refuses_a_missing_or_public_secret(value):
    with pytest.raises(RuntimeError, match="JWT_SECRET"):
        auth.load_jwt_secret(value, is_production=True)


def test_local_server_gets_a_new_random_secret_each_time():
    first, second = (auth.load_jwt_secret(None, is_production=False) for _ in range(2))
    assert first != second and len(first) >= 48


def test_real_login_works():
    assert verify(create_jwt_token("user_1", "a@example.com", "A"))["uid"] == "user_1"


def test_login_forged_with_the_old_public_secret_is_refused():
    forged = jwt.encode({"uid": "someone_else", "role": "educator"}, auth._LEAKED_SECRET, algorithm="HS256")
    with pytest.raises(HTTPException) as error:
        verify(forged)
    assert error.value.status_code == 401
