from fastapi import HTTPException

def supabaseError(e: Exception):
    raise HTTPException(status_code=400, detail=str(e))

def not_found(resource: str):
    raise HTTPException(status_code=404, detail=f"{resource} not found")

def already_exists(resource: str):
    raise HTTPException(status_code=409, detail=f"{resource} already exists")