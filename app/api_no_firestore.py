from fastapi import FastAPI, HTTPException
from fastapi.responses import RedirectResponse
from pydantic import BaseModel
import string
import secrets

class LongURL(BaseModel):
	url: str

alphabet = string.ascii_letters + string.digits

def generate_short_url():
	return ''.join(secrets.choice(alphabet) for i in range(8))

url_map = {}

app = FastAPI()

@app.post("/")
def create_record(long_url: LongURL):
	if not long_url.url.startswith(('https://', 'http://')): 
		raise HTTPException(
			status_code=400, 
			detail="URLs must begin with https:// or http://"
		)
	short = generate_short_url()
	url_map[short] = long_url.url
	return short

@app.get("/{short_url}")
def get_record(short_url):
	if short_url in url_map:
		return RedirectResponse(url_map[short_url])
	else:
		raise HTTPException(status_code=404, detail="URL not found")