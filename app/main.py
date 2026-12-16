from fastapi import FastAPI

APP_VERSION = "1.0.0"

app = FastAPI(title="TP CI/CD FastAPI", version=APP_VERSION)


@app.get("/")
def read_root():
    return {"message": "Hello depuis FastAPI", "version": APP_VERSION}


@app.get("/health")
def health():
    return {"status": "ok"}
