"""Custom errors, so every failure leaves the API in the same JSON shape."""


class AstrovaError(Exception):
    """Base class for errors we raise on purpose."""

    status_code: int = 400
    code: str = "bad_request"

    def __init__(self, message: str) -> None:
        super().__init__(message)
        self.message = message


class NotFoundError(AstrovaError):
    status_code = 404
    code = "not_found"
