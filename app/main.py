from fastapi import FastAPI

app = FastAPI(title="OpsNest API")


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}
