import pytest
from fastapi.testclient import TestClient

from app import main


@pytest.fixture(autouse=True)
def clean_store():
    main.reset_store()
    yield
    main.reset_store()


@pytest.fixture
def client():
    with TestClient(main.app) as test_client:
        yield test_client


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_create_and_get_item(client):
    created = client.post("/items", json={"name": "gateway", "description": "Edge proxy"})
    assert created.status_code == 201
    assert created.json() == {"id": 1, "name": "gateway", "description": "Edge proxy"}

    fetched = client.get("/items/1")
    assert fetched.status_code == 200
    assert fetched.json() == created.json()


def test_create_item_without_description(client):
    created = client.post("/items", json={"name": "worker"})
    assert created.status_code == 201
    assert created.json() == {"id": 1, "name": "worker", "description": None}


def test_list_items(client):
    assert client.get("/items").json() == []

    client.post("/items", json={"name": "first"})
    client.post("/items", json={"name": "second"})
    listed = client.get("/items")
    assert listed.status_code == 200
    assert [item["name"] for item in listed.json()] == ["first", "second"]


def test_get_unknown_item_returns_404(client):
    response = client.get("/items/42")
    assert response.status_code == 404
    assert response.json() == {"detail": "Item not found"}


def test_replace_item(client):
    client.post("/items", json={"name": "old", "description": "before"})

    replaced = client.put("/items/1", json={"name": "new"})
    assert replaced.status_code == 200
    assert replaced.json() == {"id": 1, "name": "new", "description": None}
    assert client.get("/items/1").json() == replaced.json()


def test_patch_item_partial(client):
    client.post("/items", json={"name": "gateway", "description": "Edge proxy"})

    patched = client.patch("/items/1", json={"description": "Traefik"})
    assert patched.status_code == 200
    assert patched.json() == {"id": 1, "name": "gateway", "description": "Traefik"}


def test_delete_item(client):
    client.post("/items", json={"name": "temporary"})

    deleted = client.delete("/items/1")
    assert deleted.status_code == 204
    assert deleted.content == b""
    assert client.get("/items/1").status_code == 404
    assert client.get("/items").json() == []


def test_missing_item_on_write_operations_returns_404(client):
    assert client.put("/items/99", json={"name": "x"}).status_code == 404
    assert client.patch("/items/99", json={"name": "x"}).status_code == 404
    assert client.delete("/items/99").status_code == 404


def test_invalid_payload_returns_422(client):
    assert client.post("/items", json={"name": ""}).status_code == 422
    assert client.post("/items", json={}).status_code == 422

    client.post("/items", json={"name": "valid"})
    assert client.patch("/items/1", json={"name": ""}).status_code == 422


def test_patch_rejects_null_name(client):
    client.post("/items", json={"name": "gateway", "description": "Edge proxy"})

    rejected = client.patch("/items/1", json={"name": None})
    assert rejected.status_code == 422
    assert client.get("/items/1").json() == {
        "id": 1, "name": "gateway", "description": "Edge proxy"
    }
    assert client.patch("/items/1", json={"description": None}).status_code == 200


def test_metrics_endpoint(client):
    client.get("/health")
    response = client.get("/metrics")
    assert response.status_code == 200
    assert 'http_requests_total{handler="/health",method="GET",status="2xx"}' in response.text
