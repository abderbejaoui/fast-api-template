"""
MongoDB collection name and index definitions for the Demo module.

In NestJS terms, this is the Schema — it defines the shape of the document
at the database level and any indexes the collection needs.
"""

DEMO_COLLECTION = "demos"

DEMO_INDEXES: list[dict[str, object]] = [
    {"keys": [("title", 1)], "unique": False},
]
