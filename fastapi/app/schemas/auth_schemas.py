from pydantic import BaseModel

class RegisterRequest(BaseModel):
    email: str
    password: str
    username: str

class RegisterResponse(BaseModel):
    message: str
    user_id: str
    access_token: str
    refresh_token: str

class SignOutRequest(BaseModel):
    access_token: str

class SignInRequest(BaseModel):
    email: str
    password: str

class SignInResponse(BaseModel):
    access_token: str
    refresh_token: str