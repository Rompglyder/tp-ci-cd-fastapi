from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_root():
    response = client.get("/")
    assert response.status_code == 200
    payload = response.json()
    assert payload["message"] == "Hello depuis FastAPI"
    assert "version" in payload


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_add():
    response = client.get("/add", params={"a": 2, "b": 3})
    assert response.status_code == 200
    assert response.json()["result"] == 5

def test_direct():
    response = client.get("/direct")
    assert response.status_code == 200
    payload = response.json()
    assert payload["message"] == "Preuve en direct"

def test_test():
    response = client.get("/direct")
    assert response.status_code == 200
    payload = response.json()
    assert payload["message"] == "Test echoué"
