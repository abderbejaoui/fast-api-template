from pydantic import BaseModel


class User(BaseModel):
    name: str
    age: int


def build_user(name: str, age: int) -> User:
    return User(name=name, age=age)
