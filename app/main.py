from fastapi import FastAPI, HTTPException, status
from prometheus_fastapi_instrumentator import Instrumentator
from pydantic import BaseModel, Field, model_validator

app = FastAPI(title="OpsNest API")

# Prometheus exposition at /metrics (scraped via ServiceMonitor, see monitoring/).
Instrumentator().instrument(app).expose(app)


class ItemCreate(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    description: str | None = None


class ItemUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=100)
    description: str | None = None

    @model_validator(mode="after")
    def reject_null_name(self) -> "ItemUpdate":
        if "name" in self.model_fields_set and self.name is None:
            raise ValueError("name cannot be null")
        return self


class Item(ItemCreate):
    id: int


_items: dict[int, Item] = {}
_next_id = 1


def reset_store() -> None:
    """Clear the in-memory store (used by tests)."""
    global _next_id
    _items.clear()
    _next_id = 1


def _get_item_or_404(item_id: int) -> Item:
    item = _items.get(item_id)
    if item is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Item not found")
    return item


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/items", response_model=list[Item])
def list_items() -> list[Item]:
    return list(_items.values())


@app.post("/items", response_model=Item, status_code=status.HTTP_201_CREATED)
def create_item(payload: ItemCreate) -> Item:
    global _next_id
    item = Item(id=_next_id, **payload.model_dump())
    _items[item.id] = item
    _next_id += 1
    return item


@app.get("/items/{item_id}", response_model=Item)
def get_item(item_id: int) -> Item:
    return _get_item_or_404(item_id)


@app.put("/items/{item_id}", response_model=Item)
def replace_item(item_id: int, payload: ItemCreate) -> Item:
    _get_item_or_404(item_id)
    item = Item(id=item_id, **payload.model_dump())
    _items[item_id] = item
    return item


@app.patch("/items/{item_id}", response_model=Item)
def update_item(item_id: int, payload: ItemUpdate) -> Item:
    item = _get_item_or_404(item_id)
    updated = item.model_copy(update=payload.model_dump(exclude_unset=True))
    _items[item_id] = updated
    return updated


@app.delete("/items/{item_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_item(item_id: int) -> None:
    _get_item_or_404(item_id)
    del _items[item_id]
