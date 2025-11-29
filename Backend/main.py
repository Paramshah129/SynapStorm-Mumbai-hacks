from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

# (Optional) allow your Flutter app to call this API
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # you can tighten this later
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
def root():
    return {"status": "ok", "message": "ChronoCancer backend is running"}


@app.post("/analyze")
async def analyze():
    return {"success": True, "analysis": "Backend wired correctly 🚀"}
