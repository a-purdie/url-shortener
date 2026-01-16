from fastapi import FastAPI, HTTPException
from fastapi.responses import RedirectResponse
from pydantic import BaseModel
from google.cloud import firestore
import string
import secrets
import os

if os.environ.get("ENV") == "local":
    os.environ["FIRESTORE_EMULATOR_HOST"] = "localhost:8080"
    db = firestore.Client(project="demo-project")
else:
    db = firestore.Client()

class LongURL(BaseModel):
    url: str

alphabet = string.ascii_letters + string.digits

def generate_short_url():
    return ''.join(secrets.choice(alphabet) for i in range(8))

app = FastAPI()

@app.post("/")
def create_record(long_url: LongURL):
    if not long_url.url.startswith(('https://', 'http://')):
        raise HTTPException(status_code=400, detail="URLs must begin with https:// or http://")
    short = generate_short_url()
    new_document = db.collection("urls").document(short)
    new_document.set({"long_url": long_url.url})
    return short

@app.get("/{short_url}")
def get_record(short_url):
    doc_ref = db.collection("urls").document(short_url)
    doc = doc_ref.get()
    if doc.exists:
        return RedirectResponse(doc.to_dict()["long_url"])
    else:
        raise HTTPException(status_code=404, detail="URL not found")