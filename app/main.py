from fastapi import FastAPI, Query

APP_VERSION = "1.0.0"

app = FastAPI(title="TP CI/CD FastAPI", version=APP_VERSION)


@app.get("/")
def read_root():
    return {"message": "Hello depuis FastAPI", "version": APP_VERSION}


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/add")
def add(a: int = Query(...), b: int = Query(...)):
    return {"a": a, "b": b, "result": a + b}

@app.get("/direct")
def direct():
    return{"message": "Preuve en direct"}

@app.get("/test")
def direct():
    return{"message": "test reussi"}
